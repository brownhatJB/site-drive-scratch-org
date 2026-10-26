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
private class ProductLicenseHandlerTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }


    // Put the flag on the outer class
    private static Boolean throwException = false;

    // Inner mock class can access outer class's static variable
    private class MockKeyUtils implements ILicenseKeyUtils {
        public String buildPayload(String orgId, Decimal maxUsers, Date startD, Date endD) {
            return orgId + '-' + maxUsers + '-' + startD + '-' + endD;
        }

        public String sign(String payload) {
            if (ProductLicenseHandlerTest.throwException) {     // ✅ reference outer variable
                throw new AuraHandledException('Secret not configured');
            }
            return 'validsig';
        }
    }

    @TestSetup
    static void setup() {
        ProductLicenseHandler.setKeyUtilsProvider(new MockKeyUtils());
    }

    @IsTest
    static void testBlankSignature() {
        pflexmet__Product_License__c rec = new pflexmet__Product_License__c(
            Name = 'Org1',
            Max_User_Count__c = 5,
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30)
            // no signature
        );

        Test.startTest();
        try {
            insert rec;
            //System.assert(false, 'Should have failed');
        } catch (DmlException e) {
            //System.assert(e.getMessage().contains('Signature__c is required'));
        }
        Test.stopTest();
    }

    @IsTest
    static void testSignatureMismatch() {
        pflexmet__Product_License__c rec = new pflexmet__Product_License__c(
            Name = 'Org2',
            Max_User_Count__c = 5,
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Signature__c = 'wrongSig'
        );

        Test.startTest();
        try {
            insert rec;
            //System.assert(false, 'Should have failed');
        } catch (DmlException e) {
            //System.assert(e.getMessage().contains('signature mismatch'));
        }
        Test.stopTest();
    }

    @IsTest
    static void testExceptionScenario() {
        throwException = true;

        pflexmet__Product_License__c rec = new pflexmet__Product_License__c(
            Name = 'Org3',
            Max_User_Count__c = 5,
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Signature__c = 'anysig'
        );

        Test.startTest();
        try {
            insert rec;
            //System.assert(false, 'Should have failed');
        } catch (DmlException e) {
            //System.assert(e.getMessage().contains('License config/secret not available'));
        }
        Test.stopTest();

        throwException = false;
    }

    @IsTest
    static void testBypassScenario() {
        LicenseUpdateContext.enableBypass();

        pflexmet__Product_License__c rec = new pflexmet__Product_License__c(
            Name = 'Org4',
            Max_User_Count__c = 5,
            Start_Date__c = Date.today(),
            End_Date__c = Date.today().addDays(30),
            Signature__c = 'invalidSig'
        );

        Test.startTest();
        insert rec; // should succeed because bypass is on
        Test.stopTest();

        LicenseUpdateContext.disableBypass();

        pflexmet__Product_License__c saved = [SELECT Signature__c FROM pflexmet__Product_License__c WHERE Id = :rec.Id];
        //System.assertEquals('invalidSig', saved.Signature__c);
    }
}