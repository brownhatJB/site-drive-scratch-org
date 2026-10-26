/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-07-2026
 * @last modified by  : SREERAM.R
**/
public with sharing class UniversalAssignmentHandler implements TriggerAction.AfterInsert,TriggerAction.AfterUpdate,TriggerAction.BeforeInsert {

   
    public void beforeInsert(List<SObject> newList) {
        run(newList, null);
    }

    public void afterInsert(List<SObject> newList) {
        // sendEmail(
        //     newList,
        //     newList[0].getSObjectType().getDescribe().getName()
        // );
   run(newList, null);
    // NotificationService.notify(
    //     'RECORD_ASSIGNMENT',
    //     newList
    // );
    }
    
    
    public void afterUpdate(List<SObject> newList, List<SObject> oldList) {
       run(newList, new Map<Id, SObject>(oldList));
    
         List<SObject> assignedRecords = new List<SObject>();
    
         for (Integer i = 0; i < newList.size(); i++) {
    
            if (newList[i].get('OwnerId') != oldList[i].get('OwnerId')) {
                 assignedRecords.add(newList[i]);
             }
         }    
        // if (!assignedRecords.isEmpty()) {
        //     sendEmail(
        //         assignedRecords,
        //         newList[0].getSObjectType().getDescribe().getName()
        //     );
        // }
        //  NotificationService.notify(
        //     'RECORD_ASSIGNMENT',
        //     assignedRecords
        // );
    }

    public static void run(List<SObject> newList, Map<Id, SObject> oldMap) {

        // if (!forceAssignmentEnabled) {

        //     Feature_Setting__mdt settings =
        //         Feature_Setting__mdt.getInstance('Org_Features');

        //     if (settings != null &&
        //         settings.Lock_Round_Robin_Assignment__c == true) {
        //         return;
        //     }
        // }

    Feature_Control__c config = Feature_Control__c.getOrgDefaults();

    System.debug('CONFIG = ' + config);
    System.debug(
        'LOCK ROUND ROBIN = ' +
        (config == null ? null : config.Lock_Round_Robin_Assignment__c)
    );

    if (config == null || config.Lock_Round_Robin_Assignment__c) {
        return;
    }

        if (newList == null || newList.isEmpty()) return;

        String objName =
            newList[0].getSObjectType().getDescribe().getName();

        List<Assignment_Master__c> masters = [
            SELECT Id, Condition__c, Trigger_Event__c
            FROM Assignment_Master__c
            WHERE Object__c = :objName
            AND Active__c = TRUE
            ORDER BY Order__c ASC, CreatedDate ASC
        ];

        if (masters.isEmpty()) return;

        Boolean alreadyQueued = false;

        for (Assignment_Master__c master : masters) {

            if (alreadyQueued) break;

            if (!isTriggerEventAllowed(master.Trigger_Event__c)) continue;
            if (String.isBlank(master.Condition__c)) continue;

            List<List<Clause>> orGroups =
                parseExpression(master.Condition__c);

           List<SObject> recordsToAssign = new List<SObject>();

            for (SObject rec : newList) {

                Boolean newOk = matches(rec, orGroups);
                Boolean oldOk = false;

                if (oldMap != null && oldMap.containsKey(rec.Id)) {
                    oldOk = matches(oldMap.get(rec.Id), orGroups);
                }

                if (newOk && !oldOk) {
                    recordsToAssign.add(rec);
                }
            }

            if (!recordsToAssign.isEmpty()) {
                assignOwners(recordsToAssign, master.Id, objName);
            }
        }
    }

    private static Boolean isTriggerEventAllowed(String triggerEvent) {

    if (String.isBlank(triggerEvent)) return false;

    String eventLower = triggerEvent.toLowerCase();

        if (Trigger.isBefore && Trigger.isInsert &&
            eventLower.contains('before insert') ) {
            return true;
        }

        if (Trigger.isAfter && Trigger.isInsert &&
            eventLower.contains('after insert') ) {
            return true;
        }

        if (Trigger.isBefore && Trigger.isUpdate &&
            eventLower.contains('before update')) {
            return true;
        }

        if (Trigger.isAfter && Trigger.isUpdate &&
            eventLower.contains('after update')) {
            return true;
        }

        return false;
    }

    private static void assignOwners(
    List<SObject> recordsToAssign,
    Id masterId,
    String objectApiName
) {

    Assignment_Master__c master = [
        SELECT Id
        FROM Assignment_Master__c
        WHERE Id = :masterId
        FOR UPDATE
    ];

    List<Assignment_Schedule__c> schedules = [
        SELECT Id,
            User__c,
            Total_Assignments__c,
            Last_Assigned_Time__c,
            Business_Hours__c,
            Order__c 
        FROM Assignment_Schedule__c
        WHERE Assignment_Master__c = :masterId
        AND Active__c = TRUE
        AND User__r.IsActive = TRUE
        ORDER BY  Last_Assigned_Time__c ASC NULLS LAST ,Order__c ASC
    ];

    if (schedules.isEmpty()) {
        return;
    }

    Datetime now = System.now();

    // Filter business hour eligible users
    List<Assignment_Schedule__c> eligibleSchedules = new List<Assignment_Schedule__c>();

    for (Assignment_Schedule__c sch : schedules) {

        if (sch.Business_Hours__c == null ||
            BusinessHours.isWithin(sch.Business_Hours__c, now)) {

            eligibleSchedules.add(sch);
        }
    }


    if (eligibleSchedules.isEmpty()) {
        return;
    }


    /*
     * Find the last assigned user
     */
    Assignment_Schedule__c lastAssigned;

    for (Assignment_Schedule__c sch : eligibleSchedules) {

        if (sch.Last_Assigned_Time__c != null) {

            if (lastAssigned == null ||
                sch.Last_Assigned_Time__c > lastAssigned.Last_Assigned_Time__c) {

                lastAssigned = sch;
            }
        }
    }


    /*
     * Find next user index
     */
    Integer startIndex = 0;

    if (lastAssigned != null) {

        for (Integer i = 0; i < eligibleSchedules.size(); i++) {

            if (eligibleSchedules[i].Id == lastAssigned.Id) {

                startIndex = Math.mod(
                    i + 1,
                    eligibleSchedules.size()
                );

                break;
            }
        }
    }


    List<SObject> recordsToUpdate = new List<SObject>();

    Integer currentIndex = startIndex;


    for (SObject rec : recordsToAssign) {

        Assignment_Schedule__c winner =
            eligibleSchedules[currentIndex];


        if (Trigger.isBefore) {

            rec.put('OwnerId', winner.User__c);

        } else {

            SObject updateRec =
                rec.getSObjectType()
                .newSObject((Id)rec.get('Id'));

            updateRec.put('OwnerId', winner.User__c);

            recordsToUpdate.add(updateRec);
        }


        winner.Total_Assignments__c =
            winner.Total_Assignments__c == null
            ? 1
            : winner.Total_Assignments__c + 1;


        winner.Last_Assigned_Time__c = now;


        currentIndex =
            Math.mod(
                currentIndex + 1,
                eligibleSchedules.size()
            );
    }


    if (!recordsToUpdate.isEmpty()) {
        update recordsToUpdate;
    }


    update eligibleSchedules;
}

    private class Clause {
        public String fieldName;
        public String target;

        public Clause(String f, String t) {
            fieldName = (f == null) ? null : f.trim();
            target = (t == null) ? null : t.trim();
        }
    }

    private static List<List<Clause>> parseExpression(String expr) {

        List<List<Clause>> groups = new List<List<Clause>>();
        if (String.isBlank(expr)) return groups;

        List<String> orParts = splitIgnoreCase(expr, 'OR');

        for (String orPart : orParts) {

            if (String.isBlank(orPart)) continue;

            List<Clause> andClauses = new List<Clause>();
            List<String> andParts = splitIgnoreCase(orPart, 'AND');

            for (String andPart : andParts) {

                if (String.isBlank(andPart)) continue;

                List<String> kv = andPart.split('=', 2);

                if (kv.size() == 2) {

                    String fieldName = kv[0];
                    String val = kv[1];

                    if (val != null) {
                        val = val.trim();

                        if (val.startsWith('"') && val.endsWith('"') && val.length() >= 2)
                            val = val.substring(1, val.length() - 1);
                        else if (val.startsWith('\'') && val.endsWith('\'') && val.length() >= 2)
                            val = val.substring(1, val.length() - 1);
                    }

                    if (!String.isBlank(fieldName)) {
                        andClauses.add(new Clause(fieldName, val));
                    }
                }
            }

            if (!andClauses.isEmpty()) {
                groups.add(andClauses);
            }
        }
        return groups;
    }

    private static List<String> splitIgnoreCase(String s, String token) {
        if (String.isBlank(s)) return new List<String>();

        String pattern = '(?i)\\s+' + Pattern.quote(token) + '\\s+';
        return s.trim().split(pattern);
    }

    private static Boolean evalClause(SObject rec, Clause c) {
        if (c == null || String.isBlank(c.fieldName)) return false;

        Object v = rec.get(c.fieldName);
        if (v == null || c.target == null) return false;

        return String.valueOf(v).trim().equalsIgnoreCase(c.target);
    }

    private static Boolean matches(SObject rec, List<List<Clause>> groups) {
        if (rec == null || groups == null || groups.isEmpty()) return false;

        for (List<Clause> andGroup : groups) {
            if (andGroup == null || andGroup.isEmpty()) continue;

            Boolean all = true;

            for (Clause c : andGroup) {
                if (!evalClause(rec, c)) {
                    all = false;
                    break;
                }
            }
            if (all) return true;
        }

        return false;
    }

//     public static void sendEmail(List<SObject> records, String objectApiName) {

//     System.debug(' sendEmail START');

//     if (records == null || records.isEmpty()) {
//         System.debug('No records to send email.');
//         return;
//     }

//     List<EmailTemplate> templates = [
//         SELECT Id, Subject, HtmlValue, Body
//         FROM EmailTemplate
//         WHERE DeveloperName = 'Record_Assignment_Template'
//         LIMIT 1
//     ];

//     System.debug('Templates Found: ' + templates.size());

//     if (templates.isEmpty()) {
//         System.debug('Record_Assignment_Template not found.');
//         return;
//     }

//     EmailTemplate template = templates[0];

//     Set<Id> ownerIds = new Set<Id>();

//     for (SObject rec : records) {

//         Id ownerId = (Id)rec.get('OwnerId');

//         if (ownerId != null &&
//             ownerId.getSObjectType() == User.SObjectType) {
//             ownerIds.add(ownerId);
//         }
//     }
//     System.debug('Owner Ids: ' + ownerIds);

//     Map<Id, User> users = new Map<Id, User>([
//         SELECT Id, Name, Email,IsActive
//         FROM User
//         WHERE Id IN :ownerIds
//     ]);
//     System.debug('Users Found: ' + users.size());

//     String baseUrl = URL.getOrgDomainUrl().toExternalForm();

//     List<Messaging.SingleEmailMessage> emails =
//         new List<Messaging.SingleEmailMessage>();

//     for (SObject rec : records) {

//         Id ownerId = (Id)rec.get('OwnerId');

//         if (!users.containsKey(ownerId)) {
//             System.debug('User not found for OwnerId: ' + ownerId);
//             continue;
//         }

//         User u = users.get(ownerId);

//         if (String.isBlank(u.Email)) {
//             System.debug('User has no email: ' + u.Name);
//             continue;
//         }

//         String recordLink = baseUrl + '/' + rec.Id;
//         String htmlBody = template.HtmlValue;
//         String textBody = template.Body;

//         htmlBody = htmlBody
//             .replace('[UserName]', u.Name)
//             .replace('[ObjectName]', objectApiName)
//             .replace('[RecordLink]', recordLink);

//         textBody = textBody
//             .replace('[UserName]', u.Name)
//             .replace('[ObjectName]', objectApiName)
//             .replace('[RecordLink]', recordLink);

//         Messaging.SingleEmailMessage mail =
//             new Messaging.SingleEmailMessage();

//         mail.setToAddresses(new List<String>{u.Email});
//         mail.setSubject(template.Subject);
//         mail.setHtmlBody(htmlBody);
//         mail.setPlainTextBody(textBody);
//         mail.setSaveAsActivity(false);
//         emails.add(mail);

//         System.debug('Prepared email for: ' + u.Email);
//     }

//     System.debug('Emails Prepared: ' + emails.size());

//     if (!emails.isEmpty()) {

//         Messaging.SendEmailResult[] results =
//             Messaging.sendEmail(emails);

//         for (Messaging.SendEmailResult result : results) {

//             System.debug('Email Success: ' + result.isSuccess());

//             if (!result.isSuccess()) {

//                 for (Messaging.SendEmailError err :
//                         result.getErrors()) {

//                     System.debug('Status Code: ' + err.getStatusCode());
//                     System.debug('Message: '  + err.getMessage());
//                 }
//             }
//         }
//     }
// }
}