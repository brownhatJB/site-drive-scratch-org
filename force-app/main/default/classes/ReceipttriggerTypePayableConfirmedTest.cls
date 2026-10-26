/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-23-2026
 * @last modified by  : SREERAM.R
**/
@isTest
public class ReceipttriggerTypePayableConfirmedTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

@testSetup
    static void testSetupmethod(){

        User u = getTestUser();

        System.runAs(u) {

                // Create Account
    Account testAccount = new Account(Name = 'Test Account 1', Industry = 'Technology', Type = 'Prospect');
    insert testAccount;
    // Create Contacts
    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;
        // Create Projects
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
        //Create property


    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
         //Create country


     Country__c country = new Country__c(Name = 'Test Country');
Insert country;
    //Create unit
    Units__c unit = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Sold',
      //Country__c = country.Id,
      Project__c = project.Id,
      Properties__c = properties.Id,
      Batch_Handover_Flag__c = false,
      View__c = 'Palm View',
      Type__c = '',
      Current_Selling_Price__c = 123,
      Unit_Price__c = 123,
      UOM__c = 'Sq. Meter',
      Total_Area__c = 123
    );
    insert unit;
        //Create unit sale



        //receivable item
    Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item'
    );
    insert receivableItem;
        //Create payment plan item
    Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
      Receivable_Item__c = receivableItem.Id,
      Amount__c = 1000,
      Received_Amount__c = 0,
        Status__c = 'Invoiced'
    );
    insert ppi;
            Payment_Plan_Item__c ppi2 = new Payment_Plan_Item__c(
      Receivable_Item__c = receivableItem.Id,
      Amount__c = 1000,
      Received_Amount__c = 0,
                Status__c = 'Invoiced'
    );
    insert ppi2;
       Payables__c payable = new Payables__c(Amount__c=500,Customer_Account__c=testAccount.Id,Customer_Contact__c=testContact.Id,Available_for_payable_adjustement__c ='Yes');
                Insert payable;
    Receipt__c receipt1 = new Receipt__c(
      Contact__c = testContact.Id,
      Account__c = testAccount.Id,
        Units__c = unit.Id,
      Mode__c = 'Payable Adjustment',
        Status_Reason__c ='Expected'
    );
            insert receipt1;
        receipt1.Payables__c = payable.Id;
        update receipt1;
        }

    }
    @isTest
    public static void testreceipt(){
        User u = getTestUser();

        System.runAs(u) {
        Receipt__c receipt1 = [SELECT Id FROM Receipt__c LIMIT 1];
                receipt1.Status_Reason__c = 'Confirmed';
        update receipt1;
        }    
}    
    
}