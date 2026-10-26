/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 02-17-2026
 * @last modified by  : SREERAM.R
**/
public with sharing class ProductLicenseHandler {

    private static ILicenseKeyUtils keyUtils = new LicenseKeyUtils();

    // Allows test injection
    @TestVisible
    public static void setKeyUtilsProvider(ILicenseKeyUtils mock) {
        keyUtils = mock;
    }

    public static void validate(List<pflexmet__Product_License__c> records) {
        if (LicenseUpdateContext.isBypass()) return;

        for (pflexmet__Product_License__c rec : records) {

            if (String.isBlank(rec.Signature__c)) {
                rec.addError('Signature__c is required and must match license fields.');
                continue;
            }

            String payload = keyUtils.buildPayload(rec.Name, rec.Max_User_Count__c, rec.Start_Date__c, rec.End_Date__c);

            try {
                String expectedSig = keyUtils.sign(payload);
                if (rec.Signature__c != expectedSig) {
                    rec.addError('License signature invalid (signature mismatch) — possible tampering detected.');
                }
            } catch (Exception e) {
                rec.addError('License config/secret not available: ' + e.getMessage());
            }
        }
    }
}