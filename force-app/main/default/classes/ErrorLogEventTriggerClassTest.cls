/**
 * @description : Test class for ErrorLogEventTriggerClass
 * @author      : SREERAM.R
 * @last modified on  : 04-24-2026
**/
@isTest
private class ErrorLogEventTriggerClassTest {

    // ── Helper: build a mock Error_Log__e list ───────────────────────────────
    private static List<Error_Log__e> buildEvents(Integer count) {
        List<Error_Log__e> events = new List<Error_Log__e>();
        for (Integer i = 0; i < count; i++) {
            events.add(new Error_Log__e(
                Error_Message__c      = 'Test error ' + i,
                Stack_Trace__c        = 'Line ' + i + ': TestClass.method()',
                Source__c             = 'Apex',
                Object_Name__c        = 'Account',
                Record_Id__c          = null,
                Severity__c           = 'Error',
                Running_User_Id__c    = UserInfo.getUserId(),
                Occurred_At__c        = System.now(),
                Job_Id__c             = null,
                Flow_API_Name__c      = null,
                Additional_Context__c = '{"test":"data"}'
            ));
        }
        return events;
    }

    // ── Single event → one Exception_Log__c inserted ────────────────────────
    @isTest
    static void testAfterInsertSingleEvent() {
        List<Error_Log__e> events = buildEvents(1);

        Test.startTest();
        ErrorLogEventTriggerClass handler = new ErrorLogEventTriggerClass();
        handler.afterInsert(events);
        Test.stopTest();

        List<Exception_Log__c> logs = [
            SELECT Error_Message__c, Severity__c, Source__c
            FROM Exception_Log__c
        ];
        Assert.areEqual(1, logs.size(), 'Expected 1 log record');
        Assert.areEqual('Test error 0', logs[0].Error_Message__c);
        Assert.areEqual('Error',        logs[0].Severity__c);
        Assert.areEqual('Apex',         logs[0].Source__c);
    }

    // ── Bulk: 5 events → 5 Exception_Log__c records ─────────────────────────
    @isTest
    static void testAfterInsertBulkEvents() {
        List<Error_Log__e> events = buildEvents(5);

        Test.startTest();
        ErrorLogEventTriggerClass handler = new ErrorLogEventTriggerClass();
        handler.afterInsert(events);
        Test.stopTest();

        Integer count = [SELECT COUNT() FROM Exception_Log__c];
        Assert.areEqual(5, count, 'Expected 5 log records');
    }

    // ── Invalid Running_User_Id__c → userId stays null, record still inserts ─
    @isTest
    static void testInvalidUserIdHandledGracefully() {
        List<Error_Log__e> events = new List<Error_Log__e>{
            new Error_Log__e(
                Error_Message__c      = 'Invalid user test',
                Stack_Trace__c        = 'SomeClass.method()',
                Source__c             = 'Flow',
                Object_Name__c        = 'Contact',
                Record_Id__c          = null,
                Severity__c           = 'Warning',
                Running_User_Id__c    = 'INVALID_ID_FORMAT', // ← triggers catch block
                Occurred_At__c        = System.now(),
                Job_Id__c             = null,
                Flow_API_Name__c      = 'My_Flow',
                Additional_Context__c = null
            )
        };

        Test.startTest();
        ErrorLogEventTriggerClass handler = new ErrorLogEventTriggerClass();
        handler.afterInsert(events);
        Test.stopTest();

        List<Exception_Log__c> logs = [
            SELECT Error_Message__c, Running_User__c
            FROM Exception_Log__c
        ];
        Assert.areEqual(1, logs.size(), 'Record should still be inserted');
        Assert.isNull(logs[0].Running_User__c, 'Running_User__c should be null for invalid Id');
    }

    // ── Empty list → no DML executed, no records inserted ───────────────────
    @isTest
    static void testEmptyListNoInsert() {
        Test.startTest();
        ErrorLogEventTriggerClass handler = new ErrorLogEventTriggerClass();
        handler.afterInsert(new List<Error_Log__e>());
        Test.stopTest();

        Integer count = [SELECT COUNT() FROM Exception_Log__c];
        Assert.areEqual(0, count, 'No records should be inserted for empty input');
    }

    // ── All optional fields null → inserts cleanly ───────────────────────────
    @isTest
    static void testAllOptionalFieldsNull() {
        List<Error_Log__e> events = new List<Error_Log__e>{
            new Error_Log__e(
                Error_Message__c      = 'Minimal event',
                Stack_Trace__c        = null,
                Source__c             = null,
                Object_Name__c        = null,
                Record_Id__c          = null,
                Severity__c           = 'Error',
                Running_User_Id__c    = UserInfo.getUserId(),
                Occurred_At__c        = System.now(),
                Job_Id__c             = null,
                Flow_API_Name__c      = null,
                Additional_Context__c = null
            )
        };

        Test.startTest();
        ErrorLogEventTriggerClass handler = new ErrorLogEventTriggerClass();
        handler.afterInsert(events);
        Test.stopTest();

        Integer count = [SELECT COUNT() FROM Exception_Log__c];
        Assert.areEqual(1, count, 'Minimal event should insert successfully');
    }
}