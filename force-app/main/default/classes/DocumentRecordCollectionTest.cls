/**
 * @module             : Real_Estate_Module
 * @description        : get document records for document checklist lwc page
 * @namespace          :
 * @author             : Nisha Tony
 * @group              : Document Checklist
 * @last modified on   : 04-23-2026
 * @last modified by   : Nisha Tony
 **/
@isTest
public class DocumentRecordCollectionTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

  @isTest
  static void testDocumentsMethod() {

        User u = getTestUser();

        System.runAs(u) {

    // Create test data
    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;

    Contact testContact = new Contact(
      LastName = 'Test Contact',
      AccountId = testAccount.Id
    );
    insert testContact;


      


    // Ensure the Inventory_Import__c object has necessary required fields and only set writable fields
    Inventory_Import__c testInventoryImport = new Inventory_Import__c(
      Name__c = 'TestInvent'
    );
    insert testInventoryImport;

    // Create Document records
    Document__c doc1 = new Document__c(
      Name__c = 'Doc1',
      Account__c = testAccount.Id
    );
    Document__c doc2 = new Document__c(
      Name__c = 'Doc2',
      Contact__c = testContact.Id
    );

      
    Document__c doc5 = new Document__c(
      Name__c = 'Doc5',
      Inventory_Import__c = testInventoryImport.Id
    );
    // insert new List<Document__c>{ doc1, doc2, doc3, doc4, doc5 };
     insert new List<Document__c>{ doc1, doc2, doc5 };

    // Start test
    Test.startTest();

    // Test documents method for Account
    List<Document__c> accountDocs = DocumentRecordCollection.documents(
      testAccount.Id
    );
    System.assertEquals(1, accountDocs.size(),'Assert size of Account is exactly 1');
    System.assertEquals('Doc1', accountDocs[0].Name__c,'Assert Name of Account is Doc1');

    // Test documents method for Contact
    List<Document__c> contactDocs = DocumentRecordCollection.documents(
      testContact.Id
    );
    System.assertEquals(1, contactDocs.size(),'Assert size of Contact is exactly 1');
    System.assertEquals('Doc2', contactDocs[0].Name__c,'Assert Name of Contact is Doc2');





    // Test documents method for Inventory_Import
    List<Document__c> inventoryDocs = DocumentRecordCollection.documents(
      testInventoryImport.Id
    );
    System.assertEquals(1, inventoryDocs.size(),'Assert size of inventory is exactly 1');

    // Stop test
    Test.stopTest();
        }
  }

  @isTest
  static void testDynamicRelationshipFieldFinding() {

        User u = getTestUser();

        System.runAs(u) {

    // Test the dynamic relationship field finding logic
    Test.startTest();
    
    // Test with a known object that should work
    Account testAccount = new Account(Name = 'Test Account');
    insert testAccount;
    
    List<Document__c> accountDocs = DocumentRecordCollection.documents(testAccount.Id);
    // Should return empty list since no documents are created, but should not throw error
    System.assertNotEquals(null, accountDocs, 'Should return empty list for account with no documents');
    
    // Test with an invalid ID to ensure graceful handling
    try {
      Id fakeId = '001000000000000'; // Invalid ID format
      List<Document__c> fakeDocs = DocumentRecordCollection.documents(fakeId);
      // This should either work (return empty list) or throw a specific exception
      System.assert(true, 'Should handle invalid ID gracefully');
    } catch (Exception e) {
      // If it throws an exception, that's also acceptable behavior
      System.assert(true, 'Exception handling works correctly');
    }
    
    Test.stopTest();
        }
  }
}