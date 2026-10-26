public with sharing class NotificationService implements TriggerAction.AfterInsert,TriggerAction.AfterUpdate {

    public static void notify(
        String eventName,
        List<SObject> records
    ) {

         Feature_Control__c config = Feature_Control__c.getOrgDefaults();

        if (config == null || config.Lock_Universal_Notification__c) {
            return;
        }

        if (String.isBlank(eventName) || records == null || records.isEmpty()) {
            return;
        }
        processNotifications(
            new Set<String>{ eventName },
            records
        );
    }
  
    public void afterInsert(List<SObject> newRecords ) 
    {
        processTriggerNotifications( 'After Insert', newRecords );
    }

    public void afterUpdate( List<SObject> newRecords, List<SObject> oldRecords) 
    {
        processTriggerNotifications( 'After Update', newRecords);
    }

 // read notification master
    private static void processTriggerNotifications(
        String triggerEvent,
        List<SObject> records
    ) {
        Feature_Control__c config = Feature_Control__c.getOrgDefaults();

        if (config == null || config.Lock_Universal_Notification__c) {
            return;
        }

        if (records == null || records.isEmpty()) {
            return;
        }

     //   String objectApiName = records[0].getSObjectType().getDescribe().getName();

        Set<String> eventNames =
            new Set<String>();

        List<Notification_Master__c> masters = [

            SELECT Id, Event_Name__c,Trigger_Event__c,Object__c
            FROM Notification_Master__c
            WHERE Active__c = true
           // AND Object_API_Name__c = :objectApiName
        ];

        String objectApiName =
            records[0]
            .getSObjectType()
            .getDescribe()
            .getName();

        for (Notification_Master__c master : masters) {

            if (String.isBlank(master.Trigger_Event__c)) {
                continue;
            }
            if(
                    String.isNotBlank(master.Object__c)
                    &&
                    master.Object__c != objectApiName
                ){
                    continue;
                }
            List<String> configuredEvents =
                master.Trigger_Event__c.split(';');

            if (configuredEvents.contains(triggerEvent)) {
                eventNames.add(
                    master.Event_Name__c
                );
            }
        }

        if (!eventNames.isEmpty()) {
            processNotifications(eventNames,records);
        }
    }
  
    // * 1. Read Notification Masters
    // * 2. Read Notification Channels
    //* 3. Generate Merge Data
    // * 4. Route to appropriate Channel
    
   private static void processNotifications(
    Set<String> eventNames,
    List<SObject> records
) {
    List<Notification_Master__c> notifications = [

        SELECT Id, Name, Event_Name__c, Condition__c,Object__c,
               (
                   SELECT Id, Name, Channel__c, Email_Template__c,Requires_Merge_Data__c,
                          Recepient_Type__c, Recipient_Field__c,Static_Email__c,Custom_Notification_Name__c,
                          Notification_Title__c, Notification_Body__c,Email_Subject__c,Email_Body__c,Public_Group_API_Name__c                          
                   FROM Notification_Channels__r
                   WHERE Active__c = true
               )
        FROM Notification_Master__c
        WHERE Active__c = true
        AND Event_Name__c IN :eventNames
    ];


    String objectApiName =
        records[0]
        .getSObjectType()
        .getDescribe()
        .getName();

    for(Notification_Master__c notification : notifications){


        // Optional Object API filtering
        if( String.isNotBlank(notification.Object__c)  &&  notification.Object__c != objectApiName  ){
            continue;
        }

        Boolean requiresMerge = false;

        for(Notification_Channel__c channel : notification.Notification_Channels__r){

            if(channel.Requires_Merge_Data__c){
                requiresMerge = true;
                break;
            }
        }

        Map<Id,Map<String,Object>> mergeData = new Map<Id,Map<String,Object>>();

        // if(requiresMerge){

        //     mergeData =
        //         NotificationMergeService.getMergeData(
        //             notification.Event_Name__c,
        //             records
        //         );
        // }

        Map<Id,User> users = NotificationRecipientService.loadUsers( records, notification.Notification_Channels__r );

        List<SObject> eligibleRecords =  new List<SObject>();

        for(SObject record : records){

            if(!evaluateCondition( record, notification.Condition__c)){
                continue;
            }
            eligibleRecords.add(record);
        }
        if(eligibleRecords.isEmpty()){
            continue;
        }

        for(Notification_Channel__c channel :
            notification.Notification_Channels__r){

            switch on channel.Channel__c{

                when 'Email Alert'{
                    sendEmail( eligibleRecords, channel, mergeData, users );
                }

                when 'Salesforce Notification'{
                    sendSalesforceNotification( eligibleRecords, channel, mergeData, users);
                }

                when 'Email'{
                    sendEmailAlert( eligibleRecords, channel );
               }
               when else{
                    System.debug( 'Unsupported Notification Channel : ' + channel.Channel__c);
                }
            }
        }
    }
}
//channel methods
  private static void sendEmail(
    List<SObject> records,
    Notification_Channel__c channel,
    Map<Id,Map<String,Object>> mergeData,
    Map<Id,User> users
){

    EmailTemplate template;

    // Use Email Template if configured
    if(String.isNotBlank(channel.Email_Template__c)){

        List<EmailTemplate> templates = [
            SELECT Subject,
                   HtmlValue,
                   Body
            FROM EmailTemplate
            WHERE DeveloperName = :channel.Email_Template__c
            LIMIT 1
        ];

        if(!templates.isEmpty()){
            template = templates[0];
        }
    }

    List<Messaging.SingleEmailMessage> emails =
        new List<Messaging.SingleEmailMessage>();

    for(SObject record : records){

        List<String> recipients =
            NotificationRecipientService.resolveRecipients(
                record,
                channel,
                users
            );

        if(recipients.isEmpty()){
            continue;
        }

        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();

        mail.setToAddresses(recipients);

        String subject;
        String body;

        // Use Email Template
        if(template != null){

            subject = template.Subject;

            body = String.isNotBlank(template.HtmlValue)
                ? template.HtmlValue
                : template.Body;
        }

        else{
            subject = mergeFields(
                channel.Email_Subject__c,
                record
            );
            body = mergeFields(
                channel.Email_Body__c,
                record
            );
        }

        mail.setSubject(subject);
        mail.setHtmlBody(body);

        mail.setSaveAsActivity(false);
        emails.add(mail);
    }

    if(!emails.isEmpty()){
        Messaging.sendEmail(emails,false);
    }
}


  private static void sendSalesforceNotification(
    List<SObject> records,
    Notification_Channel__c channel,
    Map<Id,Map<String,Object>> mergeData,
    Map<Id,User> users
){
    if (channel == null ||
        String.isBlank(channel.Custom_Notification_Name__c)) {
        return;
    }

 CustomNotificationType notificationType = [
    SELECT Id
    FROM CustomNotificationType
    WHERE DeveloperName = :channel.Custom_Notification_Name__c
    LIMIT 1
];
if (notificationType == null) {
    return;
}

for (SObject record : records) {
    // Resolve recipients as strings
    List<String> recipients = NotificationRecipientService.resolveRecipients(
        record,
        channel,
        users
    );

    Set<String> recipientIds = new Set<String>();
    for (String r : recipients) {
        if (r != null && (r.length() == 15 || r.length() == 18) && r.startsWith('005')) {
            recipientIds.add(r);
        }
    }
    if (recipientIds.isEmpty()) {
        continue;
    }

    Messaging.CustomNotification n = new Messaging.CustomNotification();
    n.setNotificationTypeId(notificationType.Id);
    n.setTitle(channel.pflexmet__Notification_Title__c);
    n.setBody(channel.pflexmet__Notification_Body__c);
    n.setTargetId((Id)record.get('Id'));

    try {
        n.send(recipientIds); // Set<String>
    } catch (Exception ex) {
        System.debug('Custom Notification Error: ' + ex.getMessage());
            System.debug(ex.getStackTraceString());
    }
}
}
    private static void sendEmailAlert(
        List<SObject> records,
        Notification_Channel__c channel
    ) {

        // Email Alert implementation

    }

    @TestVisible
   private static String mergeFields(
    String text,
    SObject record
) {
    if (String.isBlank(text) || record == null) {
        return text;
    }

    Pattern p = Pattern.compile('\\{\\{(.*?)\\}\\}');
    Matcher m = p.matcher(text);

    while (m.find()) {

        String fieldName = m.group(1).trim();
        String value = '';

        try {

            if (fieldName.equalsIgnoreCase('RecordLink')) {
                value = URL.getOrgDomainUrl().toExternalForm() + '/' + record.Id;
            } else {
                Object fieldValue = record.get(fieldName);
                value = fieldValue == null
                    ? ''
                    : String.valueOf(fieldValue);
            }

        } catch (Exception e) {
            value = '';
        }

        text = text.replace(
            '{{' + fieldName + '}}',
            value
        );
    }

    return text;
}
@TestVisible
private static Boolean evaluateCondition( SObject record, String condition) {

    if (String.isBlank(condition)) {
        return true;
    }

    String[] operators = new String[]{
        '>=', '<=', '!=', '>', '<', '=', ' contains ', ' startswith ', ' endswith '
    };

    String operator;

    for (String op : operators) {
        if (condition.toLowerCase().contains(op.trim().toLowerCase())) {
            operator = op;
            break;
        }
    }

    if (String.isBlank(operator)) {
        return true;
    }

    List<String> parts = condition.split(operator);

    if (parts.size() != 2) {
        return true;
    }

    String fieldName = parts[0].trim();
    String expected = parts[1].trim();

    Object actual;

    try {
        actual = record.get(fieldName);
    } catch (Exception e) {
        return false;
    }

    if (expected.equalsIgnoreCase('null')) {
        return operator.contains('!')
            ? actual != null
            : actual == null;
    }

    if (actual == null) {
        return false;
    }

    String actualValue = String.valueOf(actual);

    if (operator == '=') return actualValue == expected;
    if (operator == '!=') return actualValue != expected;
    if (operator == '>') return Decimal.valueOf(actualValue) > Decimal.valueOf(expected);
    if (operator == '<') return Decimal.valueOf(actualValue) < Decimal.valueOf(expected);
    if (operator == '>=') return Decimal.valueOf(actualValue) >= Decimal.valueOf(expected);
    if (operator == '<=') return Decimal.valueOf(actualValue) <= Decimal.valueOf(expected);
    if (operator.trim() == 'contains') return actualValue.contains(expected);
    if (operator.trim() == 'startswith') return actualValue.startsWith(expected);
    if (operator.trim() == 'endswith') return actualValue.endsWith(expected);

    return true;
}
}