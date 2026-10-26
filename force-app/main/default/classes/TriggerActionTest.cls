/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 12-15-2025
 * @last modified by  : SREERAM.R
**/
@isTest
public class TriggerActionTest {
    
    // Mock implementation of BeforeInsert interface
    private class TestBeforeInsert implements TriggerAction.BeforeInsert {
        public void beforeInsert(List<SObject> newList) {
            for (SObject record : newList) {
                // Sample logic: Set a field value before insert
                if (record instanceof Account) {
                    ((Account) record).Description = 'Before Insert Trigger Action';
                }
            }
        }
    }
    
    // Mock implementation of AfterInsert interface
    private class TestAfterInsert implements TriggerAction.AfterInsert {
        public void afterInsert(List<SObject> newList) {
            for (SObject record : newList) {
                // Sample logic: Ensure records are inserted
                System.assertNotEquals(null, record.Id, 'Record should have an Id after insert');
            }
        }
    }
    
    // Mock implementation of BeforeUpdate interface
    private class TestBeforeUpdate implements TriggerAction.BeforeUpdate {
        public void beforeUpdate(List<SObject> newList, List<SObject> oldList) {
            for (Integer i = 0; i < newList.size(); i++) {
                SObject newRecord = newList[i];
                SObject oldRecord = oldList[i];
                
                // Sample logic: Compare old and new values before update
                if (newRecord instanceof Account) {
                    System.assertNotEquals(((Account) oldRecord).Name, ((Account) newRecord).Name, 'Name should be different');
                }
            }
        }
    }
    
    // Test case to validate BeforeInsert implementation
    @isTest
    static void testBeforeInsert() {
        // Create new accounts to insert
        List<Account> accountList = new List<Account>{
            new Account(Name = 'Test Account 1'),
            new Account(Name = 'Test Account 2')
        };
        
        // Create an instance of the BeforeInsert interface implementation
        TriggerAction.BeforeInsert beforeInsertAction = new TestBeforeInsert();
        
        // Call the beforeInsert method
        beforeInsertAction.beforeInsert(accountList);
        
        // Verify the before insert action
        for (Account acc : accountList) {
            System.assertEquals('Before Insert Trigger Action', acc.Description, 'Description should be set before insert');
        }
    }

    // Test case to validate AfterInsert implementation
    @isTest
    static void testAfterInsert() {
        // Insert accounts
        List<Account> accountList = new List<Account>{
            new Account(Name = 'Test Account 1'),
            new Account(Name = 'Test Account 2')
        };
        insert accountList;
        
        // Create an instance of the AfterInsert interface implementation
        TriggerAction.AfterInsert afterInsertAction = new TestAfterInsert();
        
        // Call the afterInsert method
        afterInsertAction.afterInsert(accountList);
        
        // Verify that records were inserted with valid Ids
        for (Account acc : accountList) {
            System.assertNotEquals(null, acc.Id, 'Account should have an Id after insert');
        }
    }
    
    // Test case to validate BeforeUpdate implementation
    @isTest
    static void testBeforeUpdate() {
        // Create and insert accounts
        Account acc1 = new Account(Name = 'Old Account 1');
        Account acc2 = new Account(Name = 'Old Account 2');
        insert new List<Account>{ acc1, acc2 };
        
        // Update accounts
        acc1.Name = 'New Account 1';
        acc2.Name = 'New Account 2';
        
        List<Account> updatedAccountList = new List<Account>{ acc1, acc2 };
        List<Account> oldAccountList = [SELECT Id, Name FROM Account WHERE Id IN :updatedAccountList];
        
        // Create an instance of the BeforeUpdate interface implementation
        TriggerAction.BeforeUpdate beforeUpdateAction = new TestBeforeUpdate();
        
        // Call the beforeUpdate method
        beforeUpdateAction.beforeUpdate(updatedAccountList, oldAccountList);
        
        // Verify that old and new values are different
        for (Integer i = 0; i < updatedAccountList.size(); i++) {
            System.assertNotEquals(oldAccountList[i].Name, updatedAccountList[i].Name, 'Account name should have been updated');
        }
    }
}