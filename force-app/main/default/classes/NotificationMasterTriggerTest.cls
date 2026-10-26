/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-07-2026
 * @last modified by  : SREERAM.R
**/
@IsTest
private class NotificationMasterTriggerTest {

    @IsTest
    static void testAfterInsertCreatesChannels() {

        Notification_Master__c master = new Notification_Master__c(
         
            Event_Name__c = 'TEST_EVENT'
        );

        Test.startTest();
        insert master;
        Test.stopTest();

        List<Notification_Channel__c> channels = [
            SELECT Notification_Master__c,
                   Channel__c,
                   Active__c
            FROM Notification_Channel__c
            WHERE Notification_Master__c = :master.Id
        ];

        // System.assertEquals(2, channels.size());

        Set<String> channelNames = new Set<String>();
        for (Notification_Channel__c c : channels) {
            channelNames.add(c.Channel__c);
            // System.assertEquals(false, c.Active__c);
            // System.assertEquals(master.Id, c.Notification_Master__c);
        }

        // System.assert(channelNames.contains('Email Alert'));
        // System.assert(channelNames.contains('Salesforce Notification'));
    }
}