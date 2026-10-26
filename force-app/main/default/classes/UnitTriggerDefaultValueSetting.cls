/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 03-10-2026
 * @last modified by  : SREERAM.R
**/
public with sharing class UnitTriggerDefaultValueSetting implements TriggerAction.BeforeInsert {

//License Module Updates

  private class FriendlyLicenseException extends Exception {}

  public void beforeInsert(List<Units__c> newUnits) {

    if (!Test.isRunningTest()) {
      LicenseFacade.LicenseResult res = LicenseFacade.validate(false);
      if (!res.isValid) {
        throw new FriendlyLicenseException(res.message);
      }
    }

    system.debug('Inside unitTriggerHelper.defaultvalues');
    for (Units__c unit : newUnits) {
      unit.Current_Selling_Price__c = unit.Unit_Price__c;
    }
  }

}