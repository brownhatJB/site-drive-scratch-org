/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 02-17-2026
 * @last modified by  : SREERAM.R
**/
public with sharing class LicenseFacade {

    private static LicenseResult cachedResult;

    // Providers are now retrieved dynamically to avoid type conflicts
    private static ILicenseKeyUtils keyUtilsInstance;
    private static ILicenseEnforcementService enforcementServiceInstance;

    @TestVisible
    static void setKeyUtilsProvider(ILicenseKeyUtils mock) {
        keyUtilsInstance = mock;
    }

    @TestVisible
    static void setEnforcementServiceProvider(ILicenseEnforcementService mock) {
        enforcementServiceInstance = mock;
    }
    
    private static ILicenseKeyUtils getKeyUtils() {
    if (keyUtilsInstance == null) {
        if (Test.isRunningTest()) {
            keyUtilsInstance = new MockLicenseKeyUtils();
        } else {
            keyUtilsInstance = new LicenseKeyUtilsProvider();
        }
    }
    return keyUtilsInstance;
    }

    private static ILicenseEnforcementService getEnforcementService() {
    if (enforcementServiceInstance == null) {
        if (Test.isRunningTest()) {
            enforcementServiceInstance = new MockEnforcementService();
        } else {
            enforcementServiceInstance = new LicenseEnforcementServiceProvider();
        }
    }
    return enforcementServiceInstance;
    }

    public class LicenseResult {
        public Boolean isValid { get; set; }
        public String message { get; set; }
        public LicenseResult(Boolean v, String m) { isValid = v; message = m; }
    }

    @AuraEnabled(cacheable=true)
    public static Boolean isLicensed() {
        try { ensureValidLicenseOrThrow(); return true; } 
        catch (Exception e) { return false; }
    }

    @AuraEnabled(cacheable=true)
    public static Integer getUsedSeats() {
        pflexmet__Product_License__c lic = getLicenseRecord();
        return lic == null ? 0 : (lic.Active_Users__c == null ? 0 : lic.Active_Users__c.intValue());
    }

    @AuraEnabled(cacheable=true)
    public static Integer getRemainingSeats() {
        pflexmet__Product_License__c lic = getLicenseRecord();
        if (lic == null) return 0;
        Integer max = lic.Max_User_Count__c == null ? 0 : lic.Max_User_Count__c.intValue();
        Integer used = lic.Active_Users__c == null ? 0 : lic.Active_Users__c.intValue();
        return Math.max(0, max - used);
    }

    public static LicenseResult validate(Boolean forceCheck) {
        LicenseValidationScheduler.ensureJobScheduled();
        if (!forceCheck && cachedResult != null) return cachedResult;

        pflexmet__License_Status__c status = LicenseConfig.getStatus();
        if (status != null && status.Last_Validated__c != null &&
            status.Last_Validated__c.date() == Date.today() &&
            status.Last_Status__c == 'VALID' && !forceCheck) {

            cachedResult = new LicenseResult(true, status.Last_Message__c);
            return cachedResult;
        }

        LicenseResult updatedLic = runValidation();
        cachedResult = updatedLic;
        LicenseConfig.updateStatus(updatedLic.isValid, updatedLic.message);
        return updatedLic;
    }

    private static LicenseResult runValidation() {
        try {
            LicenseResult lRS = ensureValidLicenseOrThrow();
            return lRS.isValid ? new LicenseResult(true, 'Valid') : new LicenseResult(false, lRS.message);
        } catch (LicenseException lex) {
            throw lex;
        } catch (Exception e) {
            System.debug('Error in License Validation - ' + e.getMessage());
            throw new LicenseException('An unexpected error occurred. Contact support.');
        }
    }

    private static pflexmet__Product_License__c getLicenseRecord() {
        List<pflexmet__Product_License__c> lic = [
            SELECT Id, Name, Max_User_Count__c, Start_Date__c, End_Date__c, Signature__c, Active_Users__c
            FROM pflexmet__Product_License__c
            WHERE Name = :UserInfo.getOrganizationId()
            LIMIT 1
        ];
        return lic.isEmpty() ? null : lic[0];
    }

    private static LicenseResult ensureValidLicenseOrThrow() {
        pflexmet__Product_License__c lic = getLicenseRecord();
        if (lic == null) return new LicenseResult(false, 'No license installed.');

        String payload = getKeyUtils().buildPayload(lic.Name, lic.Max_User_Count__c, lic.Start_Date__c, lic.End_Date__c);
        String expectedSig = getKeyUtils().sign(payload);
        System.debug('DEBUG-FACADE: payload=' + payload + ' | expected=' + expectedSig + ' | actual=' + lic.Signature__c);

        if (lic.Signature__c == null || lic.Signature__c != expectedSig)
            return new LicenseResult(false,'License invalid (signature mismatch).');

        if (Date.today() < lic.Start_Date__c || Date.today() > lic.End_Date__c)
            return new LicenseResult(false,'License not in active date range.');

        Set<Id> users = getEnforcementService().getLicensedUsers();
        Integer used = users.size();

        if (lic.Max_User_Count__c == null || lic.Max_User_Count__c != used) {
            lic.Active_Users__c = used;
            try { LicenseUpdateContext.enableBypass(); update lic; } finally { LicenseUpdateContext.disableBypass(); }
        }

        if (lic.Max_User_Count__c != null && used > lic.Max_User_Count__c)
            return new LicenseResult(false, 'License seats exceeded (' + used + ' > ' + lic.Max_User_Count__c + ').');

        return new LicenseResult(true, 'Valid');
    }
}