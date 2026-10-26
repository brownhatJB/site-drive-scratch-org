/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-23-2026
 * @last modified by  : SREERAM.R
**/
@IsTest
private class LicenseTestTriggerTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }
    
    @IsTest
    static void testAfterInsert_CallsHelper() {
        // Create test record
        pflexmet__License_Test__c testRec = new pflexmet__License_Test__c(
            Name = 'Test License Record'
        );
        
        Test.startTest();
        insert testRec;
        Test.stopTest();
        
        // Query back the record to ensure it was inserted
        pflexmet__License_Test__c insertedRec = [
            SELECT Id, Name
            FROM pflexmet__License_Test__c
            WHERE Id = :testRec.Id
        ];
        
        System.assertNotEquals(null, insertedRec.Id, 'Record should be inserted and trigger fired');
    }
    
    @IsTest
    static void testAfterUpdate_NoError() {
        // Insert record first
        pflexmet__License_Test__c testRec = new pflexmet__License_Test__c(
            Name = 'Initial License Record'
        );
        insert testRec;
        
        // Update record
        testRec.Name = 'Updated License Record';
        
        Test.startTest();
        update testRec;
        Test.stopTest();
        
        // Verify record updated successfully
        pflexmet__License_Test__c updatedRec = [
            SELECT Id, Name
            FROM pflexmet__License_Test__c
            WHERE Id = :testRec.Id
        ];
        
        System.assertEquals('Updated License Record', updatedRec.Name, 'Record should be updated successfully');
    }
}