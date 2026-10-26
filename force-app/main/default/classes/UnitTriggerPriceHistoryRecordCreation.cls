/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 12-15-2025
 * @last modified by  : SREERAM.R
 **/
public with sharing class UnitTriggerPriceHistoryRecordCreation implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Units__c> newUnits,
    List<Units__c> oldUnits
  ) {
    Map<Id, Units__c> oldOUnitsMap = new Map<Id, Units__c>();
    for (Units__c unit : oldUnits) {
      oldOUnitsMap.put(unit.Id, unit);
    }
    SObject oldUnit = new Units__c();
    List<Unit_Price_History__c> unitPriceHistories = new List<Unit_Price_History__c>();
    for (Units__c Unit : newUnits) {
      oldUnit = oldOUnitsMap.get(Unit.Id);
      Decimal totalArea = (Decimal) oldUnit.get('Total_Area__c');
      Decimal unitPrice = (Decimal) oldUnit.get('Unit_Price__c');
      if (Unit.Type__c != null ) {
        if (
          (Unit.Status__c !== oldUnit.get('Status__c')) ||
          (Math.round(Unit.Total_Area__c * 100) !=
          Math.round(totalArea * 100)) ||
          (Math.round(Unit.Unit_Price__c * 100) != Math.round(unitPrice * 100))
        ) {
          Unit_Price_History__c unitPriceHistorie = new Unit_Price_History__c();
          unitPriceHistorie.Changed_By__c = UserInfo.getUserId();
          if (Unit.Unit_Price__c != null) {
            unitPriceHistorie.New_Price__c = Unit.Unit_Price__c;
          }
          if ((Decimal) oldUnit.get('Unit_Price__c') != null) {
            unitPriceHistorie.Old_Price__c = (Decimal) oldUnit.get(
              'Unit_Price__c'
            );
          }
          if (Unit.Project__c != null) {
            unitPriceHistorie.Project__c = Unit.Project__c;
          }
          if (Unit.Properties__c != null) {
            unitPriceHistorie.Properties__c = Unit.Properties__c;
          }
          if (Unit.Status__c != null) {
            unitPriceHistorie.Status_New__c = Unit.Status__c;
          }
          if ((String) oldUnit.get('Status__c') != null) {
            unitPriceHistorie.Status_old__c = (String) oldUnit.get('Status__c');
          }
          if (Unit.Total_Area__c != null) {
            unitPriceHistorie.Total_Area_New__c = Unit.Total_Area__c;
          }
          if ((Decimal) oldUnit.get('Total_Area__c') != null) {
            unitPriceHistorie.Total_Area_Old__c = (Decimal) oldUnit.get(
              'Total_Area__c'
            );
          }
          if (Unit.Id != null) {
            unitPriceHistorie.Units__c = Unit.Id;
          }
          if ((Unit.Status__c != oldUnit.get('Status__c'))) {
            unitPriceHistorie.Updated__c = 'Status';
            if (Unit.Status__c == 'Blocked') {
              //unitPriceHistorie.Blocked_By__c = Unit.Unit_Blocked_For__c;
              unitPriceHistorie.Blocked_For__c =Unit.Unit_Blocked_For__c;
              unitPriceHistorie.Changed_By__c =Unit.Blocked_By__c;
              unitPriceHistorie.Comment__c =Unit.Comment__c;
            }
            if (Unit.Status__c == 'Available') {
              unitPriceHistorie.Changed_By__c =Unit.Unblocked_By__c;
              unitPriceHistorie.Comment__c =Unit.Comment__c;
            }
          }
          if ((Unit.Unit_Price__c != oldUnit.get('Unit_Price__c'))) {
            unitPriceHistorie.Updated__c = 'Unit Price';
          }
          if ((Unit.Total_Area__c != oldUnit.get('Total_Area__c'))) {
            unitPriceHistorie.Updated__c = 'Total Area';
          }
          unitPriceHistories.add(unitPriceHistorie);
        }
      }
    }
    if (unitPriceHistories.size() > 0 && unitPriceHistories != null) {
      insert unitPriceHistories;
    }
  }
}