/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 02-17-2026
 * @last modified by  : SREERAM.R
**/
trigger licenseTestTrigger on pflexmet__License_Test__c (after insert,after update) {
	
     if (Trigger.isAfter && Trigger.isInsert) {
        LicenseTestHandler.runValidation(Trigger.new);    
     }
   
}