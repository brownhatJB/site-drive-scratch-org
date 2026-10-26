public with sharing class NotificationMasterTrigger  implements TriggerAction.AfterInsert {
       public void afterInsert(List<SObject> newRecords) {

        List<Notification_Master__c> masters =
            (List<Notification_Master__c>)newRecords;

        List<Notification_Channel__c> channels =
            new List<Notification_Channel__c>();

        for (Notification_Master__c master : masters) {

            channels.add(new Notification_Channel__c(
                Notification_Master__c = master.Id,
                Channel__c = 'Email Alert',
                Active__c = false
            ));

            channels.add(new Notification_Channel__c(
                Notification_Master__c = master.Id,
                Channel__c = 'Salesforce Notification',
                Active__c = false
            ));
        }

        if (!channels.isEmpty()) {
            insert channels;
        }
    }
}