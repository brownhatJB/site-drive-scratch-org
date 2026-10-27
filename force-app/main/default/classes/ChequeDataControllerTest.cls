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
public class ChequeDataControllerTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

  @TestSetup
  static void makeData() {

        User u = getTestUser();

        System.runAs(u) {

// Create account
    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;
    // Create contact

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id,
      MobilePhone = '987000000000'
    );
    insert testContact;
    // Create country

    Country__c testCountry = new Country__c(Name = 'Test Country');
    insert testCountry;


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
    // Create property

    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
    // Create units

    Units__c unit = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Sold',
      //Country__c = testCountry.Id,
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

    // Create a test Receipt record

    Receipt__c receipt = new Receipt__c(
      Account__c = testAccount.Id,
      Contact__c = testContact.Id,
      Mode__c = 'Cheque',
      Units__c = unit.Id
    );
    insert receipt;
    // Create test Cheque records associated with the Receipt

    Cheque__c cheque1 = new Cheque__c(
      Cheque_Number__c = '12345678',
      Receipt__c = receipt.Id,
      Amount__c = 2500,
      Status__c = 'PDC'
    );
    Cheque__c cheque2 = new Cheque__c(
      Cheque_Number__c = '12345678',
      Receipt__c = receipt.Id,
      Amount__c = 2500,
      Status__c = 'CDC'
    );
    Cheque__c cheque3 = new Cheque__c(
      Cheque_Number__c = '12345678',
      Receipt__c = receipt.Id,
      Status__c = 'Canceled'
    );
    Cheque__c cheque4 = new Cheque__c(
      Cheque_Number__c = '12345678',
      Receipt__c = receipt.Id,
      Status__c = 'Bounced'
    );

    List<Cheque__c> chequeList = new List<Cheque__c>{
      cheque1,
      cheque2,
      cheque3,
      cheque4
    };
    insert chequeList;
        }
  }


  
    @isTest
    static void testChequeBouncedHelper() {

        User u = getTestUser();

        System.runAs(u) {

    // Create account
    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;
    // Create contact

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id,
      MobilePhone = '987000000000'
    );
    insert testContact;
    // Create country

    Country__c testCountry = new Country__c(Name = 'Test Country');
    insert testCountry;
    // Create enquiry


    // Create offer

    // Offer__c testOffer = new Offer__c(
    //   Account__c = testAccount.Id,
    //   Contact__c = testContact.Id
    // );
    // insert testOffer;
    // Create project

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
    // Create property

    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
    // Create units

    Units__c unit = new Units__c(
      Name = 'Unit 1',
      Status__c = 'Sold',
      //Country__c = testCountry.Id,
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


    Payment_Item_Master__c PIM = new Payment_Item_Master__c(
            //Name__c = 'Apartment Price' ,
            Type__c ='Receivable Item'
        );
        insert PIM;

    Receivable_Item__c rcvItem = new Receivable_Item__c(
      Amount__c = 1800001.00,
      Amount_Excluding_tax__c = 1800001.00,
      Tax_Amount__c = 0.00,
      Status__c = 'Active',
      Item__c = PIM.Id
    );
    insert rcvItem;
        
    Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
      Payment_Plan_Item_Name__c = 'Installment 1',
      Actual_Due_Date__c = Date.today()-90,
      Contact__c = testContact.Id,
      Customer_Account__c = testAccount.Id,
      //  Offer__c = ofr.Id,
      Amount__c = 180000.10,
      //  Milestone__c = testMilestone.Id,
      Project__c = project.Id,
      Properties__c = properties.Id,
      Tax_Percentage__c = 0,
      Tax_Amount__c = 0.00,
      Total_Amount_Excluding_Tax__c = 450000.25,
      Status__c = 'Partially Received',
      Payment_Received__c = 'No',
      Receivable_Item__c = rcvItem.Id
      );
      insert ppi;
    // Create a test Receipt record

    Receipt__c receipt = new Receipt__c(
      Account__c = testAccount.Id,
      Contact__c = testContact.Id,
      Mode__c = 'Cheque',
      Amount__c = 2500.00,
      Distributed_Amount__c = 2500.00,
      Status_Reason__c = 'Received',
      Distribution_Completed__c = 'Yes',
      // Offer__c = testOffer.Id,
      Units__c = unit.Id
    );
    insert receipt;

    

   

    Cheque__c chequeA = new Cheque__c(
      Cheque_Number__c = '12345678',
      Receipt__c = receipt.Id,
      Cheque_Amount_Distributed__c = 2500.00,
      Amount__c = 2500.00,
      Status__c = 'Cleared',
      Cheque_Bounced_Flag__c=false
    );
     insert chequeA ;

     receipt_distributions__c rct1 = new receipt_distributions__c (
      Amount__c = 2500.00,
      Payment_Plan_Item__c = ppi.Id,
      Cheque__c = chequeA.Id,
      Receipt__c = receipt.Id,
      Status__c = 'Active',
      Pending_Amount_Before_Distribution__c = 450000.25,
      Pending_Amount_After_Distribution__c = 449000.25,
      Created_Date__c = Date.today()

  );
  insert rct1; 

  // Update the record to trigger afterUpdate logic
  chequeA.Status__c = 'Bounced';
  chequeA.Cheque_Bounced_Flag__c = true;

  update chequeA; // To ensure trigger logic is executed

     
    
    
  // Call the helper method
  ChequeTriggerBouncedCheque helper = new ChequeTriggerBouncedCheque();
  Test.startTest();
  helper.afterUpdate(new List<Cheque__c>{chequeA}, new List<Cheque__c>{chequeA});
  Test.stopTest();

  // Verify the results
  List<Receipt__c> updatedReceipts = [SELECT Id, Amount__c, Distributed_Amount__c, Distribution_Completed__c, Status_Reason__c FROM Receipt__c WHERE Id = :chequeA.Receipt__c];
  System.assertEquals(1, updatedReceipts.size(), 'There should be 1 updated receipt.');
         
  Receipt__c updatedReceipt = updatedReceipts[0];
  System.assertEquals('No', updatedReceipt.Distribution_Completed__c, 'The Distribution Completed flag should be "Yes".');
  System.assertEquals('Expected', updatedReceipt.Status_Reason__c, 'The Status Reason should be "Expected".');
         
  List<Payment_Plan_Item__c> updatedPPI = [SELECT Id, Received_Amount__c, Payment_Completed__c, Status__c, Payment_Received__c FROM Payment_Plan_Item__c WHERE Id IN (SELECT Payment_Plan_Item__c FROM receipt_distributions__c WHERE Cheque__c = :chequeA.Id)];
  System.assertNotEquals(0, updatedPPI.size(), 'There should be updated Payment Plan Items.');
         
    for (Payment_Plan_Item__c ppis : updatedPPI) {
      System.assertEquals('No', ppis.Payment_Completed__c, 'The Payment Completed flag should be "No".');
      System.assertEquals('Partially Received', ppis.Status__c, 'The Status should be "Partially Received".');
      System.assertEquals('No', ppis.Payment_Received__c, 'The Payment Received flag should be "No".');
    }
        }
        
  }
    
      @isTest
      static void testChequeWithdrawHelper() {

        User u = getTestUser();

        System.runAs(u) {

      // Create account
      Account testAccount = new Account(Name = 'Test Account');
      insert testAccount;
      // Create contact

      Contact testContact = new Contact(
        LastName = 'Test Contact',
        AccountId = testAccount.Id,
        MobilePhone = '987000000000'
      );
      insert testContact;
      // Create country

      Country__c testCountry = new Country__c(Name = 'Test Country');
      insert testCountry;
      // Create enquiry


      // Create offer

      // Offer__c testOffer = new Offer__c(
      //   Account__c = testAccount.Id,
      //   Contact__c = testContact.Id
      // );
      // insert testOffer;
      // Create project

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
      // Create property

      Properties__c properties = new Properties__c(
        Name = 'Test Property',
        Project__c = project.Id,
        Stage__c = 'Completed',
        UOM__c = 'Sq. Meter',
        Total_Area__c = 100
      );
      insert properties;
      // Create units

      Units__c unit = new Units__c(
        Name = 'Unit 1',
        Status__c = 'Sold',
        //Country__c = testCountry.Id,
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
      Payment_Item_Master__c PIM = new Payment_Item_Master__c(
        // Name__c = 'Apartment Price' ,
        Type__c ='Receivable Item'
      );
      insert PIM;

      Receivable_Item__c rcvItem = new Receivable_Item__c(
        Amount__c = 1800001.00,
        Amount_Excluding_tax__c = 1800001.00,
        Tax_Amount__c = 0.00,
        Status__c = 'Active',
        Item__c = PIM.Id
      );
      insert rcvItem;
        
      Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
        Payment_Plan_Item_Name__c = 'Installment 1',
        Actual_Due_Date__c = Date.today()-90,
        Contact__c = testContact.Id,
        Customer_Account__c = testAccount.Id,
        Amount__c = 180000.10,
        Project__c = project.Id,
        Properties__c = properties.Id,
        Tax_Percentage__c = 0,
        Tax_Amount__c = 0.00,
        Total_Amount_Excluding_Tax__c = 450000.25,
        Status__c = 'Partially Received',
        Payment_Received__c = 'No',
        Receivable_Item__c = rcvItem.Id
      );
      insert ppi;
      // Create a test Receipt record

      Receipt__c receipt = new Receipt__c(
        Account__c = testAccount.Id,
        Contact__c = testContact.Id,
        Mode__c = 'Cheque',
        Amount__c = 2500.00,
        Distributed_Amount__c = 2500.00,
        Status_Reason__c = 'Received',
        Distribution_Completed__c = 'Yes',
        Units__c = unit.Id
      );
      insert receipt;
    

      Cheque__c chequeA = new Cheque__c(
        Cheque_Number__c = '12345678',
        Receipt__c = receipt.Id,
        Cheque_Amount_Distributed__c = 2500.00,
        Amount__c = 2500.00,
        Status__c = 'Cleared',
        chequeWithdrawnFlag__c=false
      );
      insert chequeA ;

      receipt_distributions__c rct1 = new receipt_distributions__c (
        Amount__c = 2500.00,
        Payment_Plan_Item__c = ppi.Id,
        Cheque__c = chequeA.Id,
        Receipt__c = receipt.Id,
        Status__c = 'Active',
        Pending_Amount_Before_Distribution__c = 450000.25,
        Pending_Amount_After_Distribution__c = 449000.25,
        Created_Date__c = Date.today()

        );
      insert rct1;

      // Update the record to trigger afterUpdate logic
      chequeA.Status__c = 'Request for Withdrawal';
      chequeA.chequeWithdrawnFlag__c = true;

      update chequeA; // To ensure trigger logic is executed
      
      

        
          
      
      // Call the helper method
      ChequeTriggerWithdrawnCheque helper = new ChequeTriggerWithdrawnCheque();
      Test.startTest();
      helper.afterUpdate(new List<Cheque__c>{chequeA}, new List<Cheque__c>{chequeA});
      Test.stopTest();

      // Verify the results
      
      List<Receipt__c> updatedReceipts = [SELECT Id, Amount__c, Distributed_Amount__c, Distribution_Completed__c, Status_Reason__c FROM Receipt__c WHERE Id = :chequeA.Receipt__c];
      System.assertEquals(1, updatedReceipts.size(), 'There should be 1 updated receipt.');
      System.assertEquals('Expected', updatedReceipts[0].Status_Reason__c, 'Satus will be voided.');

      // Verify Payment Plan Items Update
      List<Payment_Plan_Item__c> updatedPPIs = [SELECT Id, Received_Amount__c, Payment_Completed__c, Status__c FROM Payment_Plan_Item__c WHERE Id = :ppi.Id];
      //System.assertNotEquals(updatedPPIs[0].Received_Amount__c, 0, 'Received Amount should be updated after withdrawal');
      System.assertEquals(updatedPPIs[0].Payment_Completed__c, 'No', 'Payment Completed should be No');
      System.assertEquals(updatedPPIs[0].Status__c, 'Invoiced', 'Status should be Invoiced');

      // Verify Receipt Distributions Update
      List<receipt_distributions__c> updatedDistributions = [SELECT Id, Status__c FROM receipt_distributions__c WHERE Id = :rct1.Id];
      //System.assertEquals(updatedDistributions[0].Status__c, 'Cancelled', 'Receipt Distribution should be Cancelled after withdrawal');

        }
  }

}