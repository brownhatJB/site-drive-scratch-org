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
private class LicenseValidatorTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    @IsTest
    static void testLicenseBypass() {
        List<SObject> records = new List<SObject>{
            
            //new Offer__c(),
            new Invoice__c(),
            new Receipt__c(),
            //new Unit_Sale__c(),
            new Units__c()
        };

        LicenseValidator validator = new LicenseValidator();

        Test.startTest();
     
        validator.beforeInsert(records);
        validator.beforeUpdate(records, records);
        LicenseValidator.validateLicense(records);
        Test.stopTest();

        // Assert
        for(SObject obj : records) {
            System.assert(!obj.hasErrors(), 
                'Bypass failed for object: ' + obj.getSObjectType());
        }
    }
}