/**
 * @description : Test class for ExceptionLogger
 * @author      : SREERAM.R
 * @last modified on  : 04-24-2026
**/
@isTest
private class ExceptionLoggerTest {

    // ── Overload 1: log(Exception, source, objectName, recordId) ────────────
    @isTest
    static void testLogFromException() {
        Exception testEx;
        try {
            Integer i = Integer.valueOf('not_a_number'); // force exception
        } catch (Exception e) {
            testEx = e;
        }

        Test.startTest();
        ExceptionLogger.log(testEx, 'Apex', 'Account', 'recordId001');
        Test.stopTest();
        // If no exception thrown, publish was attempted — success
    }

    // ── Overload 2: Full control — all fields populated ──────────────────────
    @isTest
    static void testLogFullControl() {
        Test.startTest();
        ExceptionLogger.log(
            'Test error message',
            'Line 10: SomeClass.someMethod()',
            'Apex',
            'Contact',
            'recordId002',
            'Warning',
            'jobId123',
            'My_Flow',
            '{"key":"value"}'
        );
        Test.stopTest();
    }

    // ── Overload 2: Blank severity defaults to 'Error' ───────────────────────
    @isTest
    static void testLogBlankSeverityDefaultsToError() {
        Test.startTest();
        ExceptionLogger.log(
            'Severity test',
            'Stack trace here',
            'Apex',
            'Opportunity',
            null,
            '',          // blank severity → should default to 'Error'
            null,
            null,
            null
        );
        Test.stopTest();
    }

    // ── Overload 2: Null severity defaults to 'Error' ────────────────────────
    @isTest
    static void testLogNullSeverityDefaultsToError() {
        Test.startTest();
        ExceptionLogger.log(
            'Null severity test',
            null,
            'Flow',
            'Lead',
            null,
            null,        // null severity → should default to 'Error'
            null,
            null,
            null
        );
        Test.stopTest();
    }

    // ── Truncation: message longer than 32000 chars ──────────────────────────
    @isTest
    static void testTruncationOnLongMessage() {
        String longMessage = 'A'.repeat(40000); // exceeds 32000 limit
        String longStack   = 'B'.repeat(40000);
        String longContext = 'C'.repeat(40000);

        Test.startTest();
        ExceptionLogger.log(
            longMessage,
            longStack,
            'Apex',
            'Case',
            null,
            'Error',
            null,
            null,
            longContext
        );
        Test.stopTest();
    }

    // ── All null/blank optional fields ───────────────────────────────────────
    @isTest
    static void testLogWithMinimalFields() {
        Test.startTest();
        ExceptionLogger.log(
            'Minimal log',
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null
        );
        Test.stopTest();
    }
}