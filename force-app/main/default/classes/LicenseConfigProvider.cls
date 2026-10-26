public with sharing class LicenseConfigProvider implements ILicenseConfigProvider {
    @TestVisible private static String testSecret;
    public String getSecret() {
        if (Test.isRunningTest() && testSecret != null) return testSecret;
        List<License_Config__mdt> cfg = [SELECT Secret_Key__c FROM License_Config__mdt LIMIT 1];
        if (cfg.isEmpty() || String.isBlank(cfg[0].Secret_Key__c)) {
            throw new AuraHandledException('License secret not configured in License_Config__mdt');
        }
        return cfg[0].Secret_Key__c;
    }

    public String getAdminEmail() {
        List<License_Config__mdt> cfg = [SELECT Admin_Email__c FROM License_Config__mdt LIMIT 1];
        if (cfg.isEmpty() || String.isBlank(cfg[0].Admin_Email__c)) {
            throw new AuraHandledException('Admin Email not configured in License_Config__mdt');
        }
        return cfg[0].Admin_Email__c;
    }
}