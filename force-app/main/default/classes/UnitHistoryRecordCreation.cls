/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Jouhar C
 * @last modified on   : 30-16-2025
 * @last modified by   : Jouhar C
**/

public with sharing class UnitHistoryRecordCreation implements TriggerAction.AfterUpdate {
    
    public void afterUpdate(List<Units__c> newUnits, List<Units__c> oldUnits) {
        Map<Id, Units__c> newUnitsMap = new Map<Id, Units__c>(newUnits);
        Map<Id, Units__c> oldUnitsMap = new Map<Id, Units__c>(oldUnits);

        unitPriceHistory(newUnits, oldUnitsMap);
    }

    public void unitPriceHistory(List<Units__c> newUnits,Map<Id, SObject> oldUnitsMap) {
        System.debug('Inside unitTriggerHelper.unitPriceHistory');

        List<Unit_Price_History__c> unitPriceHistories = new List<Unit_Price_History__c>();

        for (Units__c unit : newUnits) {

            SObject oldUnit = oldUnitsMap.get(unit.Id);

            Decimal oldTotalArea = (Decimal) oldUnit.get('Total_Area__c');
            Decimal oldUnitPrice = (Decimal) oldUnit.get('Unit_Price__c');

            // CHANGE DETECTION
            Boolean unitPriceChanged = unit.Unit_Price__c != oldUnitPrice;

            Boolean totalAreaChanged =
                Math.round((unit.Total_Area__c == null ? 0 : unit.Total_Area__c) * 100) !=
                Math.round((oldTotalArea == null ? 0 : oldTotalArea) * 100);

            Boolean statusChanged = unit.Status__c != (String) oldUnit.get('Status__c');

            Boolean ownershipChanged =
                (unit.Customer_Corporate__c != (Id) oldUnit.get('Customer_Corporate__c'))
                ||
                (unit.Customer_Individual__c != (Id) oldUnit.get('Customer_Individual__c'));


            if (unit.Type__c != 'Parking') {

                if (unitPriceChanged || totalAreaChanged || statusChanged || ownershipChanged) {

                    Unit_Price_History__c history = new Unit_Price_History__c();

                    history.Changed_By__c = UserInfo.getUserId();

                    // updating OLD / NEW VALUES
                    history.New_Price__c = unit.Unit_Price__c;
                    history.Old_Price__c = oldUnitPrice;

                    history.Project__c = unit.Project__c;
                    history.Properties__c = unit.Properties__c;
                    history.Units__c = unit.Id;

                    history.Status_New__c = unit.Status__c;
                    history.Status_old__c = (String) oldUnit.get('Status__c');

                    history.Total_Area_New__c = unit.Total_Area__c;
                    history.Total_Area_Old__c = oldTotalArea;

                    // OWNERSHIP OLD / NEW VALUES
                    history.Customer_Corporate_New__c = unit.Customer_Corporate__c;
                    history.Customer_Corporate_Old__c = (Id) oldUnit.get('Customer_Corporate__c');
                    history.Customer_Individual_New__c = unit.Customer_Individual__c;
                    history.Customer_Individual_Old__c = (Id) oldUnit.get('Customer_Individual__c');


                    // BLOCKED BY
                    if (statusChanged && unit.Status__c == 'Blocked') {
                    history.Blocked_By__c = unit.Unit_Blocked_For__c;
                    }
                    
                    // UPDATED FIELD / COMBINATION
                    Integer changedCount = 0;

                    if (unitPriceChanged) {
                    changedCount++;
                    }

                    if (totalAreaChanged) {
                    changedCount++;
                    }

                    if (statusChanged) {
                    changedCount++;
                    }

                    if (ownershipChanged) {
                    changedCount++;
                    }


                    if (changedCount == 4) {

                    history.Updated__c = 'All';
                    } else if (unitPriceChanged && totalAreaChanged && ownershipChanged) {

                        history.Updated__c = 'Unit Price, Total Area & Ownership';
                    } else if (unitPriceChanged && statusChanged && ownershipChanged) {

                        history.Updated__c = 'Unit Price, Status & Ownership';
                    } else if (totalAreaChanged && statusChanged && ownershipChanged) {
                        history.Updated__c ='Total Area, Status & Ownership';
                    } else if (unitPriceChanged && totalAreaChanged && statusChanged) {

                        history.Updated__c = 'Unit Price, Total Area & Status';
                    } else if ( unitPriceChanged && totalAreaChanged) {

                        history.Updated__c ='Unit Price & Total Area';
                    } else if (unitPriceChanged && statusChanged) {

                        history.Updated__c = 'Unit Price & Status';
                    } else if (unitPriceChanged && ownershipChanged) {

                        history.Updated__c = 'Unit Price & Ownership';
                    } else if (totalAreaChanged && statusChanged) {

                        history.Updated__c = 'Total Area & Status';
                    } else if (totalAreaChanged && ownershipChanged) {

                        history.Updated__c ='Total Area & Ownership';
                    } else if (statusChanged && ownershipChanged) {

                        history.Updated__c = 'Status & Ownership';
                    } else if (unitPriceChanged) {

                        history.Updated__c = 'Unit Price';
                    } else if (totalAreaChanged) {

                        history.Updated__c = 'Total Area';
                    } else if (statusChanged) {

                        history.Updated__c = 'Status';
                    } else if (ownershipChanged) {

                        history.Updated__c = 'Ownership';
                    }
                    unitPriceHistories.add(history);
                }
            }
        }

        if (!unitPriceHistories.isEmpty()) {
            insert unitPriceHistories;
        }
    }
}