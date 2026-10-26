/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Jouhar C
 * @group              : Project
 * @last modified on   : 30-16-2025
 * @last modified by   : Jouhar C
**/

public with sharing class UOMConversionProperty implements TriggerAction.BeforeUpdate, TriggerAction.BeforeInsert {
    public void beforeUpdate(List<Properties__c> newProperties, List<Properties__c> oldProperties) {
        Map<Id, Properties__c> newPropertiesMap = new Map<Id, Properties__c>(newProperties);
        Map<Id, Properties__c> oldPropertiesMap = new Map<Id, Properties__c>(oldProperties);
        
        handleUOMConversion(newProperties, oldPropertiesMap);
    }

    public void beforeInsert(List<Properties__c> newProperties) {

        handleUOMConversion(newProperties, new Map<Id, Properties__c>());
    }

    public void handleUOMConversion(List<Properties__c> newProperties, Map<Id, Properties__c> oldPropertiesMap) {
        System.debug('Inside PropertyTrigger.handleUOMConversion');

        for (Properties__c property : newProperties) {
            Properties__c oldProperty = (property.Id != null) ? oldPropertiesMap.get(property.Id) : null;

            if (property.UOM__c != null && (oldProperty == null || hasAreaOrUomChanged(property, oldProperty))) {
                String oldUom = oldProperty == null ? null: oldProperty.UOM__c;

                convertAreas(property, oldUom, property.UOM__c);
            }
        }
    }

    private static void convertAreas(Properties__c property, String oldUom, String newUom) {
        System.debug('Converting areas from ' + oldUom + ' to ' + newUom);

        if(newUom == 'Sq. Ft') {
            Decimal factor = 0.092903;
            if(property.Built_Up_Area__c != null) {
               property.Built_Up_Area_Sq_M__c = property.Built_Up_Area__c * factor;
               property.Built_Up_Area_Sq_Ft__c = property.Built_Up_Area__c;
            }
            if(property.Common_Area__c != null) {
               property.Common_Area_Sq_M__c = property.Common_Area__c * factor;
               property.Common_Area_Sq_Ft__c = property.Common_Area__c;
            }
            if(property.External_Area__c != null) {
               property.External_Area_Sq_M__c = property.External_Area__c * factor;
               property.External_Area_Sq_Ft__c = property.External_Area__c;
            }
            if(property.Internal_Area__c != null) {
               property.Internal_Area_Sq_M__c = property.Internal_Area__c * factor;
               property.Internal_Area_Sq_Ft__c = property.Internal_Area__c;
            }
            if(property.Land_Area__c != null) {
               property.Land_Area_Sq_M__c = property.Land_Area__c * factor;
               property.Land_Area_Sq_Ft__c = property.Land_Area__c;
            }
            if(property.Leasable_Area__c != null) {
               property.Leasable_Area_Sq_M__c = property.Leasable_Area__c * factor;
               property.Leasable_Area_Sq_Ft__c = property.Leasable_Area__c;
            }
            if(property.Parking_Area__c != null) {
               property.Parking_Area_Sq_M__c = property.Parking_Area__c * factor;
               property.Parking_Area_Sq_Ft__c = property.Parking_Area__c;
            }
            if(property.Saleable_Area__c != null) {
                property.Saleable_Area_Sq_M__c = property.Saleable_Area__c * factor; 
                property.Saleable_Area_Sq_Ft__c = property.Saleable_Area__c;
            }
            if(property.Total_Area__c != null) {
               property.Total_Area_Sq_M__c = property.Total_Area__c * factor;
               property.Total_Area_Sq_Ft__c = property.Total_Area__c;
            }
        } else if(newUom == 'Sq. Meter') {
            Decimal factor = 10.7639;

            if(property.Built_Up_Area__c != null) {
                property.Built_Up_Area_Sq_M__c = property.Built_Up_Area__c; 
                property.Built_Up_Area_Sq_Ft__c = property.Built_Up_Area__c * factor;
            }
            if(property.Common_Area__c != null) {
                property.Common_Area_Sq_M__c = property.Common_Area__c; 
                property.Common_Area_Sq_Ft__c = property.Common_Area__c * factor;
            }
            if(property.External_Area__c != null) {
                property.External_Area_Sq_M__c = property.External_Area__c; 
                property.External_Area_Sq_Ft__c = property.External_Area__c * factor;
            }
            if(property.Internal_Area__c != null) {
                property.Internal_Area_Sq_M__c = property.Internal_Area__c; 
                property.Internal_Area_Sq_Ft__c = property.Internal_Area__c * factor;
            }
            if(property.Land_Area__c != null) {
               property.Land_Area_Sq_M__c = property.Land_Area__c;
               property.Land_Area_Sq_Ft__c = property.Land_Area__c * factor;
            }
            if(property.Leasable_Area__c != null) {
               property.Leasable_Area_Sq_M__c = property.Leasable_Area__c;
               property.Leasable_Area_Sq_Ft__c = property.Leasable_Area__c * factor;
            }
            if(property.Parking_Area__c != null) {
                property.Parking_Area_Sq_M__c = property.Parking_Area__c; 
                property.Parking_Area_Sq_Ft__c = property.Parking_Area__c * factor;
            }
            if(property.Saleable_Area__c != null) {
                property.Saleable_Area_Sq_M__c = property.Saleable_Area__c; 
                property.Saleable_Area_Sq_Ft__c = property.Saleable_Area__c * factor;
            }
            if(property.Total_Area__c != null) {
                property.Total_Area_Sq_M__c = property.Total_Area__c; 
                property.Total_Area_Sq_Ft__c = property.Total_Area__c * factor;
            }
        }
        
    }

    private static Boolean hasAreaOrUomChanged(SObject newProperty, SObject oldProperty) {
        return
        newProperty.get('UOM__c') != oldProperty.get('UOM__c') ||
        newProperty.get('Built_Up_Area__c') != oldProperty.get('Built_Up_Area__c') ||
        newProperty.get('Common_Area__c') != oldProperty.get('Common_Area__c') ||
        newProperty.get('External_Area__c') != oldProperty.get('External_Area__c') ||
        newProperty.get('Internal_Area__c') != oldProperty.get('Internal_Area__c') ||
        newProperty.get('Leasable_Area__c') != oldProperty.get('Leasable_Area__c') ||
        newProperty.get('Land_Area__c') != oldProperty.get('Land_Area__c') ||
        newProperty.get('Parking_Area__c') != oldProperty.get('Parking_Area__c') ||
        newProperty.get('Saleable_Area__c') != oldProperty.get('Saleable_Area__c') ||
        newProperty.get('Total_Area__c') != oldProperty.get('Total_Area__c');
    }
}