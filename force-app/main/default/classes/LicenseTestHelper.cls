/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-23-2026
 * @last modified by  : SREERAM.R
**/
public  with sharing class LicenseTestHelper {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    private class FriendlyLicenseException extends Exception {}
    
	 public static void LicenseTestHelperMethod(List<License_Test__c> licenseTestList) {
    
     LicenseFacade.LicenseResult res = LicenseFacade.validate(false); 
      if(!res.isValid){
          //ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, res.message));
           throw new FriendlyLicenseException(res.message);
          //throw new LicenseException(res.message);     
          }    
    
     }
}