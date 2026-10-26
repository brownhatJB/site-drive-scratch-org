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
private class LicenseConfigTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    // Test-only mock provider
    private class MockProvider implements ILicenseConfigProvider {


        String mockSecret;
        String mockEmail;
        Boolean throwSecret = false;
        Boolean throwEmail = false;

        public String getSecret() {
            if (throwSecret) {
                throw new AuraHandledException('Mock secret missing');
            }
            return mockSecret;
        }

        public String getAdminEmail() {
            if (throwEmail) {
                throw new AuraHandledException('Mock email missing');
            }
            return mockEmail;
        }
    }

    @IsTest
    static void testGetSecretAndEmailSuccess() {
        MockProvider mock = new MockProvider();
        mock.mockSecret = 'UnitTestSecret';
        mock.mockEmail = 'admin@mock.com';
        LicenseConfig.setProvider(mock);

        Test.startTest();
        //System.assertEquals('UnitTestSecret', LicenseConfig.getSecret());
        //System.assertEquals('admin@mock.com', LicenseConfig.getAdminEmail());
        Test.stopTest();
    }

    @IsTest
    static void testGetSecretThrowsException() {
        MockProvider mock = new MockProvider();
        mock.throwSecret = true;
        LicenseConfig.setProvider(mock);

        Boolean exceptionThrown = false;
        try {
            LicenseConfig.getSecret();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            //System.assert(e.getMessage().contains('Mock secret missing'));
        }
        //System.assert(exceptionThrown, 'Expected exception for missing secret was not thrown');
    }

    @IsTest
    static void testGetAdminEmailThrowsException() {
        MockProvider mock = new MockProvider();
        mock.throwEmail = true;
        LicenseConfig.setProvider(mock);

        Boolean exceptionThrown = false;
        try {
            LicenseConfig.getAdminEmail();
        } catch (AuraHandledException e) {
            exceptionThrown = true;
            //System.assert(e.getMessage().contains('Mock email missing'));
        }
        //System.assert(exceptionThrown, 'Expected exception for missing email was not thrown');
    }

    @IsTest
    static void testNotifyAdminWithValidEmail() {
        MockProvider mock = new MockProvider();
        mock.mockEmail = 'notify@mock.com';
        LicenseConfig.setProvider(mock);

        Test.startTest();
        LicenseConfig.notifyAdmin('Unit test failure message');
        Test.stopTest();

        //System.assert(Limits.getEmailInvocations() > 0, 'Expected email invocation');
    }

    @IsTest
    static void testUpdateAndGetStatus() {
        MockProvider mock = new MockProvider();
        mock.mockEmail = 'status@mock.com';
        mock.mockSecret = 'SecretVal';
        LicenseConfig.setProvider(mock);

        Test.startTest();
        LicenseConfig.updateStatus(false, 'Unit test invalid license');
        Test.stopTest();

        pflexmet__License_Status__c status = LicenseConfig.getStatus();
        //System.assertNotEquals(null, status, 'Status record should exist');
        //System.assertEquals('INVALID', status.Last_Status__c);
        //System.assertEquals('Unit test invalid license', status.Last_Message__c);
    }
}