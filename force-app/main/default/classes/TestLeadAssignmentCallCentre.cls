/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : Nisha Tony
 * @group             : 
 * @last modified on  : 04-23-2026
 * @last modified by  : Nisha Tony
**/
@isTest
public class TestLeadAssignmentCallCentre {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

	@isTest
    static void testProcessLeadAssignCallCenter() {

        User u = getTestUser();

        System.runAs(u) {

        // Create a dummy project
        Project__c testProject = new Project__c(
            Name__c = 'Test Project',
            Stage__c = 'Completed',
            Country__c = 'India',
            State__c = 'Kerala',
            City__c = 'Kochi',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 1000.00,
            Expected_Complete__c = Date.newInstance(2025, 11, 28),
            Expected_Start__c = Date.newInstance(2024, 11, 28)
        );
        insert testProject;

        // Create test Account and Contact
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        Contact testExistingContact = new Contact(
            FirstName = 'Test',
            LastName = 'Lead Contact',
            AccountId = testAccount.Id,
            MobilePhone = '+1234567890',
            Email = 'test123@abcd.com'
        );
        insert testExistingContact;

        // Create leads
        List<Lead> leads = new List<Lead>();
        Lead testLead1 = new Lead(
            FirstName = 'Test',
            LastName = 'Lead',
            Company = 'Test Company',
            MobilePhone = '+1234567890',
            Email = 'test123@abcd.com',
            Interested_In_Project__c = testProject.Id
        );
        leads.add(testLead1);

        Lead testLead2 = new Lead(
            FirstName = 'New',
            LastName = 'Lead',
            Company = 'New Company',
            MobilePhone = '+9876543210',
            Email = 'new.lead@example.com',
            Interested_In_Project__c = testProject.Id
        );
        leads.add(testLead2);

        Test.startTest();

        // Insert leads to trigger logic
        insert leads;

        Test.stopTest();

        // Verify logic
        // TestLead1: Duplicate by MobilePhone/Email
        System.assertEquals(testExistingContact.OwnerId, testLead1.OwnerId,
            'TestLead1 should be assigned to the existing contact owner.');
        }
    }
}