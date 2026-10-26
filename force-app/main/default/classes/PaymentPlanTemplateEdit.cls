public with sharing class PaymentPlanTemplateEdit   implements TriggerAction.BeforeInsert,TriggerAction.BeforeUpdate, TriggerAction.AfterInsert  {

    public void beforeInsert(List<SObject> newRecords) {

    List<Template_Item__c> records = (List<Template_Item__c>)newRecords;

    validateTemplateItems(records,true);
    clearFields(records);

    }
    
     public void afterInsert(List<SObject> newRecords) {

        // NotificationService.notify(
        //     'TEMPLATE_ITEM_CREATED',
        //     newRecords
        // );
   }

    public void beforeUpdate(  List<SObject> newRecords, List<SObject> oldRecords) {

        List<Template_Item__c> newItems = (List<Template_Item__c>) newRecords;

        List<Template_Item__c> oldItems = (List<Template_Item__c>) oldRecords;

        Map<Id, Template_Item__c> oldMap =  new Map<Id, Template_Item__c>(oldItems);

        for (Template_Item__c item : newItems) {

            Template_Item__c oldItem = oldMap.get(item.Id);

            if (oldItem != null) {
                // Lookup fields
                if (item.Payment_Plan_Template__c == null) {
                    item.Payment_Plan_Template__c = oldItem.Payment_Plan_Template__c;
                }
                if (item.Item_Name__c == null) {
                    item.Item_Name__c = oldItem.Item_Name__c;
                }
                if (item.Payment_Item_Master__c == null) {
                    item.Payment_Item_Master__c = oldItem.Payment_Item_Master__c;
                }
                // Normal fields
                if (item.Percentage__c == null) {
                    item.Percentage__c = oldItem.Percentage__c;
                }

                if (item.Order__c == null) {
                    item.Order__c = oldItem.Order__c;
                }
                // Payment Based On
                if (String.isBlank(item.Payment_Based_On__c)) {
                    item.Payment_Based_On__c = oldItem.Payment_Based_On__c;
                }
                // Conditional fields
                if (item.Days__c == null) {
                    item.Days__c =   oldItem.Days__c;
                }
                if (item.Tentative_Due_Date__c == null) {
                    item.Tentative_Due_Date__c =  oldItem.Tentative_Due_Date__c;
                }
                if (item.Milestone__c == null) {
                    item.Milestone__c = oldItem.Milestone__c;
                }
            }
        }
        validateTemplateItems(newItems,true);
        clearFields(newItems);
    }

    private static void clearFields(
    List<Template_Item__c> templateItems
) {

    for(Template_Item__c item : templateItems){

        if(item.Payment_Based_On__c == 'Due Days'){

            item.Tentative_Due_Date__c = null;
            item.Milestone__c = null;
        }
        else if(item.Payment_Based_On__c == 'Due Date'){

            item.Days__c = null;
            item.Milestone__c = null;
        }
        else if(item.Payment_Based_On__c == 'Milestone'){

            item.Days__c = null;
            item.Tentative_Due_Date__c = null;
        }
    }
}
   
    @AuraEnabled(cacheable=true)
    public static List<Payment_Item_Master__c> getReceivableItems() {

        return [
            SELECT
                Id,Name
            FROM Payment_Item_Master__c
            WHERE Type__c = 'Receivable Item'
            ORDER BY Name
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Payment_Item_Master__c> getPaymentPlanItems() {

        return [
            SELECT
                Id, Name
            FROM Payment_Item_Master__c
            WHERE Type__c = 'Payment Plan Item'
            ORDER BY Name
        ];
    }

    @AuraEnabled(cacheable=true)
    public static List<Template_Item__c> getTemplateItems(Id templateId) {

        return [
            SELECT
            Id, Name, Payment_Plan_Template__c,Item_Name__c,Item_Name__r.Name, Payment_Item_Master__c,
            Payment_Item_Master__r.Name,Percentage__c, Order__c, Payment_Based_On__c, Days__c,
            Tentative_Due_Date__c, Milestone__c, Milestone__r.Name
            FROM Template_Item__c
            WHERE Payment_Plan_Template__c = :templateId
            ORDER BY Order__c
        ];
    }

   @AuraEnabled(cacheable=true)
   public static List<Milestone__c> getMilestones(Id templateId) {

    Payment_Plan_Template__c template = [
        SELECT Project__c, Properties__c
        FROM Payment_Plan_Template__c
        WHERE Id = :templateId
        LIMIT 1
    ];

    return [
        SELECT Id, Name
        FROM Milestone__c
        WHERE Project__c = :template.Project__c
        AND Properties__c = :template.Properties__c
        ORDER BY Name
    ];
 }

    @AuraEnabled
    public static Id saveTemplateItem(Template_Item__c templateItem ) {

        validateTemplateItems ( new List<Template_Item__c>{templateItem} ,false );
        
        clearFields( new List<Template_Item__c>{templateItem} );

        upsert templateItem;
        updateDistributionStatus(templateItem.Payment_Plan_Template__c);
        return templateItem.Id;

   }
 

   @AuraEnabled
    public static void deleteTemplateItem(Id templateItemId) {

    Template_Item__c item = [
        SELECT Id, Payment_Plan_Template__c
        FROM Template_Item__c
        WHERE Id = :templateItemId
        LIMIT 1
    ];

    delete item;

    updateDistributionStatus(item.Payment_Plan_Template__c);
  }

    private static void validateTemplateItems(List<Template_Item__c> templateItems, Boolean isTrigger) {

    if (templateItems == null || templateItems.isEmpty()) {
        return;
    }

    Set<Id> templateIds = new Set<Id>();
    Set<Id> recordIds = new Set<Id>();

    for (Template_Item__c item : templateItems) {

        if (item.Payment_Plan_Template__c != null) {
            templateIds.add(item.Payment_Plan_Template__c);
        }

        if (item.Id != null) {
            recordIds.add(item.Id);
        }
    }

    // Fetch existing records for inline edit merge
    Map<Id, Template_Item__c> existingRecordMap =  new Map<Id, Template_Item__c>();

    if (!recordIds.isEmpty()) {

        existingRecordMap = new Map<Id, Template_Item__c>([
            SELECT Id, Payment_Plan_Template__c, Item_Name__c, Payment_Item_Master__c,
                   Percentage__c, Order__c, Payment_Based_On__c, Days__c,
                   Tentative_Due_Date__c, Milestone__c
            FROM Template_Item__c
            WHERE Id IN :recordIds
        ]);

        for (Template_Item__c oldItem : existingRecordMap.values()) {

            if (oldItem.Payment_Plan_Template__c != null) {
                templateIds.add(oldItem.Payment_Plan_Template__c);
            }
        }
    }

    Map<Id,List<Template_Item__c>> existingByTemplate =
        new Map<Id,List<Template_Item__c>>();

    for (Template_Item__c existing : [

        SELECT Id,
               Payment_Plan_Template__c, Item_Name__c,Percentage__c, Order__c, Payment_Based_On__c,
                Days__c,Tentative_Due_Date__c,Milestone__c
        FROM Template_Item__c
        WHERE Payment_Plan_Template__c IN :templateIds

    ]) {

        if(!existingByTemplate.containsKey(existing.Payment_Plan_Template__c)){

        existingByTemplate.put(
                existing.Payment_Plan_Template__c,
                new List<Template_Item__c>()
            );
        }
        existingByTemplate
            .get(existing.Payment_Plan_Template__c)
            .add(existing);
    }

    Map<Id,Set<Decimal>> orderMap = new Map<Id,Set<Decimal>>();

    Map<Id,Set<Id>> milestoneMap =  new Map<Id,Set<Id>>();


    for(Template_Item__c current : templateItems){

        Template_Item__c oldRecord = existingRecordMap.get(current.Id);

        if(oldRecord != null){

            if(current.Payment_Plan_Template__c == null)
                current.Payment_Plan_Template__c = oldRecord.Payment_Plan_Template__c;

            if(current.Item_Name__c == null)
                current.Item_Name__c =  oldRecord.Item_Name__c;

            if(current.Payment_Item_Master__c == null)
                current.Payment_Item_Master__c = oldRecord.Payment_Item_Master__c;

            if(String.isBlank(current.Payment_Based_On__c))
                current.Payment_Based_On__c = oldRecord.Payment_Based_On__c;

            if(current.Order__c == null)
                current.Order__c = oldRecord.Order__c;

            if(current.Days__c == null)
                current.Days__c =   oldRecord.Days__c;

            if(current.Tentative_Due_Date__c == null)
                current.Tentative_Due_Date__c =  oldRecord.Tentative_Due_Date__c;

            if(current.Milestone__c == null)
                current.Milestone__c =  oldRecord.Milestone__c;
        }

        if(!orderMap.containsKey(current.Payment_Plan_Template__c)){

            orderMap.put(
                current.Payment_Plan_Template__c,
                new Set<Decimal>()
            );
        }
        if(!milestoneMap.containsKey(current.Payment_Plan_Template__c)){

            milestoneMap.put(
                current.Payment_Plan_Template__c,
                new Set<Id>()
            );
        }
        // Duplicate Order
        if(current.Order__c != null){

            if(orderMap
                .get(current.Payment_Plan_Template__c)
                .contains(current.Order__c)){

                    if (isTrigger) {
                        current.addError('Order already exists.');
                    } else {
                        throw new AuraHandledException('Order already exists.');
                    }
            }
            orderMap
                .get(current.Payment_Plan_Template__c)
                .add(current.Order__c);
        }

        // Duplicate milestone in same batch
        if(current.Payment_Based_On__c == 'Milestone'
           && current.Milestone__c != null){

            if(milestoneMap
                .get(current.Payment_Plan_Template__c)
                .contains(current.Milestone__c)){

                      if (isTrigger) {
                     current.addError('Selected Milestone already exists.' );
                    } else {
                        throw new AuraHandledException( 'Selected Milestone already exists.' );
                
                    }
                
            }
            milestoneMap
                .get(current.Payment_Plan_Template__c)
                .add(current.Milestone__c);
        }

        List<Template_Item__c> existingItems =
            existingByTemplate.containsKey(current.Payment_Plan_Template__c)
            ?
            existingByTemplate.get(current.Payment_Plan_Template__c)
            :
            new List<Template_Item__c>();

        Decimal usedPercentage = 0;
        Integer previousDays;
        Date previousDate;

        for(Template_Item__c existing : existingItems){

            if(existing.Id == current.Id){
                continue;
            }
            if(existing.Item_Name__c == current.Item_Name__c && existing.Percentage__c != null){

                usedPercentage += existing.Percentage__c;
            }
            if(existing.Order__c == current.Order__c){               

                  if (isTrigger) {
                      current.addError( 'Order already exists.' );
                    } else {
                        throw new AuraHandledException( 'Order already exists.' );
                
                    }

                 
            }
            if(current.Payment_Based_On__c == 'Milestone'  && existing.Milestone__c == current.Milestone__c){
                
                 if (isTrigger) {
                     current.addError('Selected Milestone already exists.' );
                    } else {
                       throw new AuraHandledException('Selected Milestone already exists.' );                
                    }
            }
            if(existing.Payment_Based_On__c == 'Due Days' && existing.Order__c < current.Order__c){

                if(previousDays == null ||  existing.Days__c > previousDays){

                    previousDays =  Integer.valueOf(existing.Days__c);
                }
            }
            // if(existing.Payment_Based_On__c == 'Due Days' && existing.Order__c > current.Order__c && 
            //                                     current.Payment_Based_On__c == 'Due Days' && current.Days__c >= existing.Days__c){
                 
            //        if (isTrigger) {
            //           current.addError( 'Due Days should be less than next template item.');
            //         } else {
            //             throw new AuraHandledException( 'Due Days should be less than next template item.');             
            //         }
            //  }

            if(existing.Payment_Based_On__c == 'Due Date'  && existing.Order__c < current.Order__c){

                if(previousDate == null || existing.Tentative_Due_Date__c > previousDate){

                    previousDate = existing.Tentative_Due_Date__c;
                }
            }
        }

        Decimal newPercentage =
            current.Percentage__c == null
            ?
            0
            :
            current.Percentage__c;


        if(usedPercentage + newPercentage > 100){
             
             if (isTrigger) {
                      current.addError(  'Receivable Item percentage cannot exceed 100%.' );
                    } else {
                        throw new AuraHandledException(  'Receivable Item percentage cannot exceed 100%.' );            
                    }
        }

        if(String.isBlank(current.Payment_Based_On__c)){
            
             if (isTrigger) {
                      current.addError( 'Payment Based On is required.' );

                    } else {
                      throw new AuraHandledException(  'Payment Based On is required.' );      
                    }
        }

        if(current.Payment_Based_On__c == 'Due Days'){

            if(current.Days__c == null ||  current.Days__c < 0){
               
                    if (isTrigger) {
                       current.addError( 'Please enter valid Due Days.' );

                    } else {
                      throw new AuraHandledException( 'Please enter valid Due Days.' );  
                    }
            }

            // if(previousDays != null && current.Days__c <= previousDays){
  
            //        if (isTrigger) {
            //          current.addError( 'Due Days should be greater than previous template item.' );

            //         } else {
            //            throw new AuraHandledException( 'Due Days should be greater than previous template item.' );
            //         }
            // }

            if (current.Tentative_Due_Date__c != null || current.Milestone__c != null ) {
      
              if (isTrigger) {
                     current.addError( 'Only  Due Days input allowed when Payment Based On is Due Days.');

                    } else {
                         throw new AuraHandledException( 'Only  Due Days input allowed when Payment Based On is Due Days.');
                    }
            }

        }
        else if(current.Payment_Based_On__c == 'Due Date'){

            if(current.Tentative_Due_Date__c == null){
     
                   if (isTrigger) {
                     current.addError( 'Please select Tentative Due Date.' );

                    } else {
                        throw new AuraHandledException( 'Please select Tentative Due Date.' );
                    }
            }

            if(previousDate != null && current.Tentative_Due_Date__c <= previousDate){
             
                 if (isTrigger) {
                       current.addError( 'Tentative Due Date should be after previous template item.'  );

                    } else {
                        throw new AuraHandledException( 'Tentative Due Date should be after previous template item.'  );
                    }
            }
             if (current.Days__c != null || current.Milestone__c != null ) {
  
              if (isTrigger) {
                       current.addError( 'Only Due Date input allowed when Payment Based On is Due Date.');
                    } else {
                        throw new AuraHandledException( 'Only Due Date input allowed when Payment Based On is Due Date.');
                    }
            }


        }
        else if(current.Payment_Based_On__c == 'Milestone'){

            if(current.Milestone__c == null){

              if (isTrigger) {
                      current.addError( 'Please select a Milestone.' );
                    } else {
                        throw new AuraHandledException( 'Please select a Milestone.' );
                    }
            }    
             if (current.Days__c != null || current.Tentative_Due_Date__c != null ) {
 
              if (isTrigger) {
                         current.addError( 'Only Milestone input allowed when Payment Based On is Milestone.');
                    } else {
                        throw new AuraHandledException( 'Only Milestone input allowed when Payment Based On is Milestone.');
                    }
            }
       
        }
        else if(current.Payment_Based_On__c == 'Post Date Handover') {

            if (current.Days__c == null ||  current.Tentative_Due_Date__c != null ||  current.Milestone__c != null) {

                if (isTrigger) {
                    current.addError(
                        'Only Due Days input is allowed when Payment Based On is Post Date Handover.'
                    );
                } else {
                    throw new AuraHandledException(
                        'Only Due Days input is allowed when Payment Based On is Post Date Handover.'
                    );
                }            
        }

        }
        else {

              if (isTrigger) {
                        current.addError( 'Invalid Payment Based On value.');
                    } else {
                       throw new AuraHandledException( 'Invalid Payment Based On value.');
                    }
        }
        }
    }

    @AuraEnabled
    public static void saveTemplateItems(
        List<Template_Item__c> templateItems
    ) {
        try {
            for (Template_Item__c draft : templateItems) {

                Template_Item__c existing = [
                    SELECT Id, Payment_Plan_Template__c,  Item_Name__c, Payment_Item_Master__c,
                        Percentage__c, Order__c,  Payment_Based_On__c, Days__c,
                        Tentative_Due_Date__c,  Milestone__c
                    FROM Template_Item__c
                    WHERE Id = :draft.Id
                ];

                Map<String,Object> values =
                    draft.getPopulatedFieldsAsMap();

                for(String fieldName : values.keySet()) {

                    if(fieldName != 'Id') {
                        existing.put( fieldName, values.get(fieldName) );
                    }
                }
                saveTemplateItem(existing);
            }

    }
    catch (AuraHandledException e) {
        throw e;
    }
    catch (Exception e) {
        throw new AuraHandledException(  e.getMessage() );
    }
}

   private static void updateDistributionStatus(Id templateId) {

    Map<Id, Decimal> totals = new Map<Id, Decimal>();

    for (Template_Item__c item : [
        SELECT Item_Name__c, Percentage__c
        FROM Template_Item__c
        WHERE Payment_Plan_Template__c = :templateId
        AND Payment_Item_Master__c != null
    ]) {

        Decimal total = totals.containsKey(item.Item_Name__c)
            ? totals.get(item.Item_Name__c)
            : 0;

        totals.put(
            item.Item_Name__c,
            total + (item.Percentage__c == null ? 0 : item.Percentage__c)
        );
    }

    List<Payment_Item_Master__c> updates = new List<Payment_Item_Master__c>();

    Boolean allDistributed = true;

    for (Decimal total : totals.values()) {
        if (total != 100) {
            allDistributed = false;
            break;
        }
    }

    update new Payment_Plan_Template__c(
        Id = templateId,
        All_Receivable_Items_Distributed__c = allDistributed
    );
}
}