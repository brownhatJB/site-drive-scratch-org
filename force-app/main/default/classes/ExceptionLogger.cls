/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-24-2026
 * @last modified by  : SREERAM.R
**/
public with sharing class ExceptionLogger {

    // ── Overload 1: From a caught Exception object ──────────────────────────
    public static void log(Exception e, String source, String objectName, String recordId) {
        log(e.getMessage(), e.getStackTraceString(), source, objectName, recordId, 'Error', null, null, null);
    }

    // ── Overload 2: Full control ─────────────────────────────────────────────
    public static void log(
            String message,
            String stackTrace,
            String source,
            String objectName,
            String recordId,
            String severity,
            String jobId,
            String flowApiName,
            String additionalContext) {

        Error_Log__e event = new Error_Log__e(
            Error_Message__c    = truncate(message, 32000),
            Stack_Trace__c      = truncate(stackTrace, 32000),
            Source__c           = source,
            Object_Name__c      = objectName,
            Record_Id__c        = recordId,
            Severity__c         = String.isBlank(severity) ? 'Error' : severity,
            Running_User_Id__c     = UserInfo.getUserId(),
            Occurred_At__c      = System.now(),
            Job_Id__c           = jobId,
            Flow_API_Name__c    = flowApiName,
            Additional_Context__c = truncate(additionalContext, 32000)
        );

        Database.SaveResult result = EventBus.publish(event);

        // Fallback: if event publish itself fails, write to debug log
        if (!result.isSuccess()) {
            System.debug(LoggingLevel.ERROR,
                'ExceptionLogger publish failed: ' + result.getErrors());
        }
    }

    // ── Helper: safe truncation to avoid field length overflow ───────────────
    private static String truncate(String val, Integer maxLen) {
        if (String.isBlank(val)) return val;
        return val.length() > maxLen ? val.substring(0, maxLen) : val;
    }
}