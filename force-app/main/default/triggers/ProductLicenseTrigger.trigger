/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 02-17-2026
 * @last modified by  : SREERAM.R
**/
trigger ProductLicenseTrigger on pflexmet__Product_License__c (before insert, before update) {
    if (LicenseUpdateContext.isBypass()) return;
    ProductLicenseHandler.validate(Trigger.new);
}