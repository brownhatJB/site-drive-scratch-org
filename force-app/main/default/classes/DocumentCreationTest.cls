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
public with sharing class DocumentCreationTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    @TestSetup
    static void makeData(){

        User u = getTestUser();

        System.runAs(u) {

        Document_Master__c documentMaster1 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
        Insert documentMaster1;
        Event_Master__c eventMaster1 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Type = Broker;Industry = Insurance',Document_Master__c = documentMaster1.Id,Name='Identity Proof',Object__c='Account',Required__c =True);
        Insert eventMaster1;
        // Create test data
        List<Account> testAccounts = new List<Account>();
        for (Integer i = 0; i < 5; i++) {
            testAccounts.add(
                new Account(
                    Name = 'Test Account ' + i,
                    BillingStreet = 'Test Street ' + i,
                    BillingCountry = 'Test Country ' + i,
                    BillingState = 'Test State ' + i,
                    BillingCity = 'Test City ' + i,
                    BillingPostalCode = 'Test Postal Code ' + i,
                    Type = 'Broker',
                    Industry = 'Insurance'     
                )
            );
        }
        insert testAccounts;
        
        
        Document_Master__c documentMaster2 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
        Insert documentMaster2;
        Event_Master__c eventMaster2 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Level__c = Primary',Document_Master__c = documentMaster2.Id,Name='Identity Proof',Object__c='Contact',Required__c =True);
        Insert eventMaster2;
        // Create Contacts
        Contact testContact = new Contact(
            LastName = 'Test Contact',
            Level__c = 'Primary'
        );
        insert testContact;
        Contact testContact2 = new Contact(
            LastName = 'Test Contact',
            Level__c = 'Primary'
        );
        insert testContact2;
        Contact testContact3 = new Contact(
            LastName = 'Test Contact',
            Level__c = 'Primary'
        );
        insert testContact3;
        
        
        Document_Master__c documentMaster3 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
        Insert documentMaster3;
        Document_Master__c documentMaster10 = new Document_Master__c(Document_Type__c = 'ID',Name='Signed Reservation Agreement',Status__c='Active');
        Insert documentMaster10;
        Document_Master__c documentMaster11 = new Document_Master__c(Document_Type__c = 'ID',Name='Trade License',Status__c='Active');
        Insert documentMaster11;
        Event_Master__c eventMaster3 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Sale_through__c = Direct;Stages__c = New',Document_Master__c = documentMaster3.Id,Name='Identity Proof',Required__c =True);
        Insert eventMaster3;
        // Insert offer
        

        
        
        Document_Master__c documentMaster4 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
        Insert documentMaster4;
        Event_Master__c eventMaster4 = new Event_Master__c(Attachment_Required__c = True,Condition__c='Type__c = Variation Agreement;Status__c = New',Document_Master__c = documentMaster4.Id,Name='Identity Proof',Required__c =True);
        Insert eventMaster4;
        //Insert post sale transaction
        
        

        
        
        Document_Master__c documentMaster5 = new Document_Master__c(Document_Type__c = 'ID',Name='Identity Proof',Status__c='Active');
        Insert documentMaster5;
        Event_Master__c eventMaster5 = new Event_Master__c(Attachment_Required__c = True,Condition__c='ContentDocumentId__c = TestDocId1;Object_Api_Name__c = Project__c',Document_Master__c = documentMaster5.Id,Name='Identity Proof',Object__c='Inventory_Import__c',Required__c =True);
        Insert eventMaster5;
        // Insert Inventory_Import__c records
        Inventory_Import__c import1 = new Inventory_Import__c(
            
            Start_Inventory_Import_Flag__c = false,
            ContentDocumentId__c = 'TestDocId1',
            Object_Api_Name__c = 'Project__c',
            Type__c = 'insert'
        );
        insert import1;
        
        Document_Master__c documentMaster6 = new Document_Master__c(
            Document_Type__c = 'ID', 
            Name='Identity Proof', 
            Status__c='Active'
        );
        insert documentMaster6;
        
        Event_Master__c eventMaster6 = new Event_Master__c(
            Attachment_Required__c = true,
            Condition__c='Status__c = Active',
            Document_Master__c = documentMaster6.Id,
            Name='Identity Proof',
            Object__c='Invoice__c',
            Required__c = true
        );
        insert eventMaster6;
        
        List<Invoice__c> invoices = new List<Invoice__c>();
        invoices.add(new Invoice__c(
            Account__c=testAccounts[0].id,
           Actual_Due_Date__c=Date.Today(),
         Contact__c=testContact3.id,
      Invoice_Amount__c=112345,
           Invoice_Date__c=system.Today(),
            Status__c = 'Active'
            
        ));
        insert invoices;
        }
    }
    
    @IsTest
    static void testMethodName() {
        User u = getTestUser();

        System.runAs(u) {
        List<Document__c> documents = [SELECT Id FROM Document__c];
        }
    }
}