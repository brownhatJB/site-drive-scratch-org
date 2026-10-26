/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-24-2026
 * @last modified by  : SREERAM.R
**/
public with sharing class ErrorLogEventTriggerClass implements TriggerAction.AfterInsert {

    public void afterInsert(List<Error_Log__e> errorLogs) {

     Feature_Control__c config = Feature_Control__c.getOrgDefaults();

        if (config == null || config.Lock_Exception_Logging__c) {
            return;
        }

    List<Exception_Log__c> logs = new List<Exception_Log__c>();

    for (Error_Log__e event : errorLogs) {
        // Resolve the User lookup safely (user may not exist in all orgs)
        Id userId = null;
        try {
            userId = (Id) event.Running_User_Id__c;
        } catch (Exception ex) { /* invalid Id format — leave null */ }

        logs.add(new Exception_Log__c(
            Error_Message__c    = event.Error_Message__c,
            Stack_Trace__c      = event.Stack_Trace__c,
            Source__c           = event.Source__c,
            Object_Name__c      = event.Object_Name__c,
            Record_Id__c        = event.Record_Id__c,
            Severity__c         = event.Severity__c,
            Running_User__c     = userId,
            Occurred_At__c      = event.Occurred_At__c,
            Job_Id__c           = event.Job_Id__c,
            Flow_API_Name__c    = event.Flow_API_Name__c,
            Additional_Context__c = event.Additional_Context__c
        ));
    }

    if (!logs.isEmpty()) {
        // Use allOrNone=false so one bad record doesn't block the rest
        List<Database.SaveResult> results = Database.insert(logs, false);
        for (Database.SaveResult sr : results) {
            if (!sr.isSuccess()) {
                System.debug(LoggingLevel.ERROR,
                    'Failed to insert Exception_Log__c: ' + sr.getErrors());
            }
        }
    }

    }

}