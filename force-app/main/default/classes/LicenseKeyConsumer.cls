/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 02-17-2026
 * @last modified by  : SREERAM.R
**/
// LicenseKeyConsumer.cls
public with sharing class LicenseKeyConsumer {
    public class ActivationResult {
        @AuraEnabled public Boolean success;
        @AuraEnabled public String message;
        @AuraEnabled public Id licenseId;
    }

    @AuraEnabled
    public static ActivationResult activate(String activationKey) {
        ActivationResult res = new ActivationResult();
        try {
            if (String.isBlank(activationKey)) {
                res.success = false; res.message = 'Activation key required.'; return res;
            }

            Map<String,String> decoded = LicenseKeyUtils.decodeActivation(activationKey);
            System.debug('Decoded ' + decoded);
            if (!decoded.containsKey('payload') || !decoded.containsKey('signature')) {
                res.success = false; res.message = 'Invalid activation key format.'; return res;
            }

            String payload = decoded.get('payload');
            String providedSig = decoded.get('signature');

            // Recompute expected signature using the secret in this org
            String expectedSig = LicenseKeyUtils.sign(payload);
            if (providedSig != expectedSig) {
                res.success = false; res.message = 'Invalid signature – tampered or secret mismatch.'; return res;
            }

            // Parse payload -> ORGID|MAXUSERS|STARTDATE|ENDDATE
            List<String> parts = payload.split('\\|');
            if (parts.size() != 4) {
                res.success = false; res.message = 'Malformed payload.'; return res;
            }

            String orgId = parts[0];
            Integer maxUsers = Integer.valueOf(parts[1]);
            Date startDate = Date.valueOf(parts[2]);
            Date endDate = Date.valueOf(parts[3]);
			
            System.Debug('Current Org -' + UserInfo.getOrganizationId());
            // Ensure this license is for THIS org
            if (UserInfo.getOrganizationId() != orgId) {
                res.success = false; res.message = 'Org mismatch. This key was generated for a different org.'; return res;
            }

            // Upsert the license record — allow trigger bypass in this transaction
            try {
                LicenseUpdateContext.enableBypass();

                pflexmet__Product_License__c lic;
                List<pflexmet__Product_License__c> found = [SELECT Id FROM pflexmet__Product_License__c WHERE Name = :orgId LIMIT 1];
                if (!found.isEmpty()) {
                    lic = found[0];
                    lic.Max_User_Count__c = maxUsers;
                    lic.Start_Date__c = startDate;
                    lic.End_Date__c = endDate;
                    lic.Status__c = (Date.today() > endDate) ? 'Expired' : 'Active';
                    lic.Signature__c = providedSig;
                    update lic;
                } else {
                    lic = new pflexmet__Product_License__c(
                        Name = orgId,
                        Max_User_Count__c = maxUsers,
                        Start_Date__c = startDate,
                        End_Date__c = endDate,
                        Status__c = (Date.today() > endDate) ? 'Expired' : 'Active',
                        Signature__c = providedSig
                    );
                    insert lic;
                }

                res.success = true;
                res.message = 'License activated successfully in this org.';
                res.licenseId = lic.Id;
            } finally {
                LicenseUpdateContext.disableBypass();
            }

            // Optionally: run immediate usage calc
            LicenseEnforcementService.recalculateAndUpdateUsage();

            return res;
        } catch (Exception ex) {
            res.success = false; res.message = ex.getMessage(); return res;
        }
    }
}