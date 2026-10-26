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
public with sharing class PayableTest {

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



        //Create milestone    
Milestone__c milestone = new Milestone__c(
      Name = 'Milestone test',
      Tentative_Due_Date_of_Completion__c = Date.today()
    );
    insert milestone;
        //receivable item
    Receivable_Item__c receivableItem = new Receivable_Item__c(
      Name__c = 'Test Receivable Item',
        Amount__c = 1000,
        Amount_Excluding_tax__c = 1000
    );
    insert receivableItem;
            // Create Payment_Plan_Item__c record
        Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
            Actual_Due_Date__c = Date.today(),
            Units__c = unit.Id,
            Contact__c = testContact.Id,
            Customer_Account__c = testAccount.Id,
            Amount__c = 100.0,
            Project__c = project.Id,
            Properties__c = properties.Id,
            Tax_Amount__c = 10.0,
            Total_Amount_Excluding_Tax__c = 90.0,
            Receivable_Item__c = receivableItem.Id 
        );
        insert ppi;
            // Insert receipt


    Receipt__c receipt = new Receipt__c(
      Contact__c = testContact.Id,
      Amount__c = 1000,
      Account__c = testAccount.Id,
      Mode__c = 'Cash'
    );
    insert receipt;
        //Create payable
        Payables__c payable1 = new Payables__c(Amount__c=1,Payment_Plan_Item__c=ppi.Id,process_waiver_flag__c=False,Receipt__c=receipt.Id,Sub_Type__c='Waiver',Type__c='Receipt Refund',Waiver__c  = True,Waiver_Mode__c = 'Full');
        Insert payable1;
                Payables__c payable2 = new Payables__c(Amount__c=1,Payment_Plan_Item__c=ppi.Id,process_waiver_flag__c=False,Receipt__c=receipt.Id,Sub_Type__c='Waiver',Type__c='Credit Memo',Waiver__c  = True,Waiver_Mode__c = 'Partial');
                        Insert payable2;
                payable1.process_waiver_flag__c=True;
                Update payable1;
                                payable2.process_waiver_flag__c=True;
                                                Update payable2;
        }         
    }
@IsTest
static void testMethodName() {
        User u = getTestUser();

        System.runAs(u) {
    List<Payables__c> payables = [SELECT Id FROM Payables__c];
        }
}
}