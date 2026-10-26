/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-23-2026
 * @last modified by  : SREERAM.R
**/
@IsTest
private class LicenseFacadeTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    @TestSetup
    static void setup() {
        // Inject mocks into LicenseFacade
        LicenseFacade.setKeyUtilsProvider(new MockLicenseKeyUtils());
        LicenseFacade.setEnforcementServiceProvider(new MockEnforcementService());
        
        // Prepare license record using mock
        MockLicenseKeyUtils mockKey = new MockLicenseKeyUtils();
        String payload = mockKey.buildPayload(
            UserInfo.getOrganizationId(),
            5,
            Date.today().addDays(-1),
            Date.today().addDays(30)
        );
        String signature = mockKey.sign(payload);
        
        pflexmet__Product_License__c lic = new pflexmet__Product_License__c(
            Name = UserInfo.getOrganizationId(),
            Max_User_Count__c = 5,
            Start_Date__c = Date.today().addDays(-1),
            End_Date__c = Date.today().addDays(30),
            Signature__c = signature,
            Active_Users__c = 1
        );

/*
        // Insert a Product License record for tests
        Product_License_c lic = new Product_License_c(
            Name = UserInfo.getOrganizationId(),
            Max_User_Count__c = 5,
            Start_Date__c = Date.today().addDays(-1),
            End_Date__c = Date.today().addDays(30)
        );

        // Generate valid signature using MockLicenseKeyUtils
        String payload = new MockKeyUtils().buildPayload(
            lic.Name,
            lic.Max_User_Count__c,
            lic.Start_Date__c,
            lic.End_Date__c
        );
        lic.Signature__c = new MockKeyUtils().sign(payload);
        lic.Active_Users__c = 1;
*/
        LicenseUpdateContext.enableBypass();
        try { insert lic; } finally { LicenseUpdateContext.disableBypass(); }
    }

    @IsTest
    static void testValidateSuccess() {
       
        LicenseFacade.LicenseResult res = LicenseFacade.validate(true);
        System.assert(res.isValid, 'License should be valid');
        System.assertEquals('Valid', res.message);
    }

    @IsTest
    static void testNoLicenseRecord() {
        LicenseUpdateContext.enableBypass();
        try { delete [SELECT Id FROM pflexmet__Product_License__c]; } finally { LicenseUpdateContext.disableBypass(); }

        LicenseFacade.LicenseResult res = LicenseFacade.validate(true);
        System.assert(!res.isValid);
        System.assert(res.message.contains('No license installed'));
    }

    @IsTest
    static void testSignatureMismatch() {
        pflexmet__Product_License__c lic = [SELECT Id FROM pflexmet__Product_License__c LIMIT 1];
        lic.Signature__c = 'WRONG_SIGNATURE';

        LicenseUpdateContext.enableBypass();
        try { update lic; } finally { LicenseUpdateContext.disableBypass(); }

        LicenseFacade.LicenseResult res = LicenseFacade.validate(true);
        System.assert(!res.isValid);
        System.assert(res.message.contains('signature mismatch'));
    }

    @IsTest
    static void testDateRangeInvalid() {
        pflexmet__Product_License__c lic = [SELECT Id,Name, Max_User_Count__c,Start_Date__c,End_Date__c FROM pflexmet__Product_License__c LIMIT 1];
        lic.Start_Date__c = Date.today().addDays(-10);
        lic.End_Date__c = Date.today().addDays(-5);

        // Recompute signature
        String payload = new MockLicenseKeyUtils().buildPayload(
            lic.Name,
            lic.Max_User_Count__c,
            lic.Start_Date__c,
            lic.End_Date__c
        );
        lic.Signature__c = new MockLicenseKeyUtils().sign(payload);

        LicenseUpdateContext.enableBypass();
        try { update lic; } finally { LicenseUpdateContext.disableBypass(); }

        LicenseFacade.LicenseResult res = LicenseFacade.validate(true);
        System.assert(!res.isValid);
        System.assert(res.message.contains('not in active date range'));
    }

    @IsTest
    static void testSeatsExceeded() {
        pflexmet__Product_License__c lic = [SELECT Id,Name, Max_User_Count__c,Start_Date__c,End_Date__c FROM pflexmet__Product_License__c LIMIT 1];
        lic.Max_User_Count__c = 0; // MockEnforcementService returns 1 user

        // Recompute signature
        String payload = new MockLicenseKeyUtils().buildPayload(
            lic.Name,
            lic.Max_User_Count__c,
            lic.Start_Date__c,
            lic.End_Date__c
        );
        lic.Signature__c = new MockLicenseKeyUtils().sign(payload);

        LicenseUpdateContext.enableBypass();
        try { update lic; } finally { LicenseUpdateContext.disableBypass(); }

        LicenseFacade.LicenseResult res = LicenseFacade.validate(true);
        System.assert(!res.isValid);
        System.assert(res.message.contains('seats exceeded'));
    }
}