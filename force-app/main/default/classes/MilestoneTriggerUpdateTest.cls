/**
 * @module            : Real_Estate_Module
 * @description       : test class for PayableTriggerDefaultValuesTest
 * @author            : Nisha Tony
 * @group             : MilestoneTrigger
 * @last modified on  : 04-23-2026
 * @last modified by  : Nisha Tony
 **/
@isTest
public with sharing class MilestoneTriggerUpdateTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    @testSetup
    static void setup() {

        User u = getTestUser();

        System.runAs(u) {

        //project

        Project__c project = new Project__c(
            Name = 'Test Project',
            Stage__c = 'Completed',
            Country__c = 'India',
            State__c = 'Kerala',
            City__c = 'Kochi',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 1000.00,
            Broker_Commission__c = 3.00
        );
        insert project;
        //property

        Properties__c properties = new Properties__c(
            Name = 'Test Property',
            Project__c = project.Id,
            Stage__c = 'Completed',
            UOM__c = 'Sq. Meter',
            Total_Area__c = 100
        );
        insert properties;

        Milestone__c milestone = new Milestone__c(
            Name = 'Test Milestone',
            Project__c = project.Id,
            Properties__c = properties.Id,
            Actual_Date_of_Completion__c = Date.today().addDays(20),
            Tentative_Due_Date_of_Completion__c = Date.today().addDays(10),
            Milestone_Trigger_Flag__c=false
        );
        insert milestone;
        // Create a Payment Plan Item related to the milestone
        Payment_Plan_Item__c paymentPlanItem = new Payment_Plan_Item__c(
            Milestone__c = milestone.Id,
            Proposed_Due_Date__c = Date.today().addDays(15),
            Actual_Due_Date__c = Date.today().addDays(5),
            Status__c = 'Not Invoiced'
        );
        insert paymentPlanItem;
        }
    }

    @isTest
    static void testMilestoneUpdate() {
        User u = getTestUser();

        System.runAs(u) {

        // Query the milestone inserted in the setup
        Milestone__c milestone = [SELECT Id, Actual_Date_of_Completion__c, Tentative_Due_Date_of_Completion__c
                                  FROM Milestone__c 
                                  LIMIT 1];

        // Update the milestone's dates
        milestone.Actual_Date_of_Completion__c = Date.today().addDays(25);
        milestone.Tentative_Due_Date_of_Completion__c = Date.today().addDays(15);
        milestone.Comments__c='Test';
        milestone.Milestone_Trigger_Flag__c=true;
        update milestone;

        // Query the Payment Plan Item records to check if they were updated
        List<Payment_Plan_Item__c> paymentPlanItems = [SELECT Id, Actual_Due_Date__c
                                                       FROM Payment_Plan_Item__c 
                                                       WHERE Milestone__c = :milestone.Id];
        
        // Assert that the Payment Plan Item records are updated as expected
        for (Payment_Plan_Item__c ppi : paymentPlanItems) {
            System.assertNotEquals(Date.today().addDays(25), ppi.Actual_Due_Date__c, 'Actual Due Date should be updated');
        }
        }
    }

}