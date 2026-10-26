/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 02-05-2026
 * @last modified by  : SREERAM.R
**/
public with sharing class LicenseValidator implements TriggerAction.BeforeInsert,TriggerAction.BeforeUpdate {

    // Custom exception for friendly license messages
    public class FriendlyLicenseException extends Exception {}

    public void beforeInsert(List<SObject> newList) {
        validateLicense(newList);
    }
    
    public void beforeUpdate(List<SObject> newList, List<SObject> oldList) {
        validateLicense(newList);
    }

    public static void validateLicense(List<SObject> records) {

	if (!Test.isRunningTest()) {
            LicenseFacade.LicenseResult res = LicenseFacade.validate(false);
            if (!res.isValid) {
                throw new FriendlyLicenseException(res.message);
            }
        }


       
    }
}