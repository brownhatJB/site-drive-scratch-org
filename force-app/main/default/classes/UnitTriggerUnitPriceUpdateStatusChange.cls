/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 12-15-2025
 * @last modified by  : SREERAM.R
 **/
public with sharing class UnitTriggerUnitPriceUpdateStatusChange implements TriggerAction.BeforeUpdate {
  public void beforeUpdate(List<Units__c> newUnits, List<Units__c> oldUnits) {
    Map<Id, Units__c> oldOUnitsMap = new Map<Id, Units__c>();
    for (Units__c unit : oldUnits) {
      oldOUnitsMap.put(unit.Id, unit);
    }
    SObject oldUnit = new Units__c();
    for (Units__c unit : newUnits) {
      oldUnit = oldOUnitsMap.get(unit.Id);
      if (
        (unit.Status__c == 'Available' || unit.Status__c == 'Blocked') &&
        (oldUnit.get('Status__c') == 'Reserved' ||
        oldUnit.get('Status__c') == 'Sold')
      ) {
        if (unit.Current_Selling_Price__c != null) {
          unit.Unit_Price__c = unit.Current_Selling_Price__c;
        }
      }
    }
  }
}