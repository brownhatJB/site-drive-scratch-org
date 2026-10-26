/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Jouhar C
 * @group              : Project
 * @last modified on   : 30-16-2025
 * @last modified by   : Jouhar C
**/

public with sharing class UOMConversion implements TriggerAction.BeforeUpdate, TriggerAction.BeforeInsert {

    public void beforeUpdate(List<Units__c> newUnits, List<Units__c> oldUnits) {
        Map<Id, Units__c> newUnitsMap = new Map<Id, Units__c>(newUnits);
        Map<Id, Units__c> oldUnitsMap = new Map<Id, Units__c>(oldUnits);

        handleUOMConversion(newUnitsMap.values(), oldUnitsMap);
    }

    public void beforeInsert(List<Units__c> newUnits) {
        // On insert Ids are null – just process the list directly
        handleUOMConversion(newUnits, new Map<Id, Units__c>());
    }

    public void handleUOMConversion(List<Units__c> newUnits, Map<Id, Units__c> oldUnitsMap) {
        System.debug('Inside UOMConversion.handleUOMConversion');

        for (Units__c unit : newUnits) {
            Units__c oldUnit = (unit.Id != null) ? oldUnitsMap.get(unit.Id) : null;

            if (unit.UOM__c != null &&
                (oldUnit == null || hasAreaOrUomChanged(unit, oldUnit))) {

                String oldUom = (oldUnit == null) ? null : oldUnit.UOM__c;
                convertAreas(unit, oldUom, unit.UOM__c);
            }
        }
    }

    private static void convertAreas(Units__c unit, String oldUom, String newUom) {
        System.debug('Converting areas from ' + oldUom + ' to ' + newUom);

        if (newUom == 'Sq. Ft') {
            Decimal factor = 0.092903;

            if (unit.Built_Up_Area__c != null) {
                unit.Built_Up_Area_Sq_M__c  = unit.Built_Up_Area__c * factor;
                unit.Built_Up_Area_Sq_Ft__c = unit.Built_Up_Area__c;
            }
            if (unit.Common_Area__c != null) {
                unit.Common_Area_Sq_M__c  = unit.Common_Area__c * factor;
                unit.Common_Area_Sq_Ft__c = unit.Common_Area__c;
            }
            if (unit.External_Area__c != null) {
                unit.External_Area_Sq_M__c  = unit.External_Area__c * factor;
                unit.External_Area_Sq_Ft__c = unit.External_Area__c;
            }
            if (unit.Internal_Area__c != null) {
                unit.Internal_Area_Sq_M__c  = unit.Internal_Area__c * factor;
                unit.Internal_Area_Sq_Ft__c = unit.Internal_Area__c;
            }
            if (unit.Leasable_Area__c != null) {
                unit.Leasable_Area_Sq_M__c  = unit.Leasable_Area__c * factor;
                unit.Leasable_Area_Sq_Ft__c = unit.Leasable_Area__c;
            }
            if (unit.Parking_Area__c != null) {
                unit.Parking_Area_Sq_M__c  = unit.Parking_Area__c * factor;
                unit.Parking_Area_Sq_Ft__c = unit.Parking_Area__c;
            }
            if (unit.Total_Area__c != null) {
                unit.Total_Area_Sq_M__c  = unit.Total_Area__c * factor;
                unit.Total_Area_Sq_Ft__c = unit.Total_Area__c;
            }

        } else if (newUom == 'Sq. Meter') {
            Decimal factor = 10.7639;

            if (unit.Built_Up_Area__c != null) {
                unit.Built_Up_Area_Sq_M__c  = unit.Built_Up_Area__c;
                unit.Built_Up_Area_Sq_Ft__c = unit.Built_Up_Area__c * factor;
            }
            if (unit.Common_Area__c != null) {
                unit.Common_Area_Sq_M__c  = unit.Common_Area__c;
                unit.Common_Area_Sq_Ft__c = unit.Common_Area__c * factor;
            }
            if (unit.External_Area__c != null) {
                unit.External_Area_Sq_M__c  = unit.External_Area__c;
                unit.External_Area_Sq_Ft__c = unit.External_Area__c * factor;
            }
            if (unit.Internal_Area__c != null) {
                unit.Internal_Area_Sq_M__c  = unit.Internal_Area__c;
                unit.Internal_Area_Sq_Ft__c = unit.Internal_Area__c * factor;
            }
            if (unit.Leasable_Area__c != null) {
                unit.Leasable_Area_Sq_M__c  = unit.Leasable_Area__c;
                unit.Leasable_Area_Sq_Ft__c = unit.Leasable_Area__c * factor;
            }
            if (unit.Parking_Area__c != null) {
                unit.Parking_Area_Sq_M__c  = unit.Parking_Area__c;
                unit.Parking_Area_Sq_Ft__c = unit.Parking_Area__c * factor;
            }
            if (unit.Total_Area__c != null) {
                unit.Total_Area_Sq_M__c  = unit.Total_Area__c;
                unit.Total_Area_Sq_Ft__c = unit.Total_Area__c * factor;
            }
        }
    }

    private static Boolean hasAreaOrUomChanged(Units__c newUnit, Units__c oldUnit) {
        return
            newUnit.UOM__c            != oldUnit.UOM__c ||
            newUnit.Built_Up_Area__c  != oldUnit.Built_Up_Area__c ||
            newUnit.Common_Area__c    != oldUnit.Common_Area__c ||
            newUnit.External_Area__c  != oldUnit.External_Area__c ||
            newUnit.Internal_Area__c  != oldUnit.Internal_Area__c ||
            newUnit.Leasable_Area__c  != oldUnit.Leasable_Area__c ||
            newUnit.Parking_Area__c   != oldUnit.Parking_Area__c ||
            newUnit.Total_Area__c     != oldUnit.Total_Area__c;
    }
}