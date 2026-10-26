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
public with sharing class ReceiptTriggerTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    @TestSetup
    static void makeData(){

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
        //Insert Payable
        Payables__c payable = new Payables__c(Amount__c=500,Customer_Account__c=testAccount.Id,Customer_Contact__c=testContact.Id);
        // Insert receipt
        Receipt__c receipt = new Receipt__c(
            Contact__c = testContact.Id,
            Amount__c = 1000,
            Distributed_Amount__c  = 0,
            Account__c = testAccount.Id,
            Mode__c = 'Cash'
        );
        insert receipt;
        
        // Insert receipt
        Receipt__c receipt2 = new Receipt__c(
            Contact__c = testContact.Id,
            Account__c = testAccount.Id,
            Mode__c = 'Payable Adjustment',
            Payables__c = payable.Id,
            Status_Reason__c ='Expected'
        );
        insert receipt2;
        receipt2.Status_Reason__c = 'Confirmed';
        update receipt2;
        // Insert receipt
        Receipt__c receipt3 = new Receipt__c(
            Contact__c = testContact.Id,
            Account__c = testAccount.Id,
            Mode__c = 'Cheque',
            Payables__c = payable.Id,
            Status_Reason__c ='Confirmed',
            Amount__c = 100,
            Distribution_Completed__c = 'No'
        );
        insert receipt3;
        // Insert cheques
        Cheque__c cheque1 = new Cheque__c(
            
            Status__c = 'Cleared',
            Receipt__c = receipt3.Id,
            Amount__c = 100.00
        );
        insert cheque1;
        
        receipt_distributions__c rd1 = new receipt_distributions__c(
            Cheque__c =  cheque1.Id,
            Payment_Plan_Item__c = ppi2.Id,
            Amount__c=100.00,
            Receipt__c = receipt3.Id,
            Status__c = 'Active'
        );
        insert rd1;
        }
    }

    @IsTest
    static void testMethodName() {
        User u = getTestUser();

        System.runAs(u) {

        Receipt__c receipt = [SELECT Id FROM Receipt__c WHERE Mode__c = 'Cash' LIMIT 1];
        receipt.Distributed_Amount__c = 1000;
        Update receipt;
        receipt.SOA_flag__c = True;
        Update receipt;
        // Retrieve the receipt with the Mode__c = 'Payable Adjustment'
        Receipt__c receiptPayable = [SELECT Id, Status_Reason__c, Payables__c FROM Receipt__c WHERE Mode__c = 'Payable Adjustment' LIMIT 1];
        receipt.Void_flag__c = True;
        Update receipt;
        // Simulate changing the Status_Reason__c from 'Expected' to 'Confirmed'
        receiptPayable.Status_Reason__c = 'Confirmed';
        
        Receipt__c receipt3 = [SELECT Id,Void_flag__c FROM Receipt__c WHERE Mode__c = 'Cheque' LIMIT 1];
        Test.startTest();
        update receiptPayable;
        receipt3.Void_flag__c = True;
        update receipt3;
        Test.stopTest();

         // Verify that the necessary updates occurred
        Receipt__c updatedReceipt = [SELECT Id, Amount__c, Status_Reason__c FROM Receipt__c WHERE Id = :receiptPayable.Id];
        System.assertEquals('Confirmed', updatedReceipt.Status_Reason__c, 'The Status_Reason__c should have been updated to "Confirmed".');
        }
    }
   
}