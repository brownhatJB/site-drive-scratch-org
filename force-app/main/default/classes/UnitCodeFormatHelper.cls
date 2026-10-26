public with sharing class UnitCodeFormatHelper implements TriggerAction.AfterUpdate {

    public void afterUpdate(List<Properties__c> newProperties, List<Properties__c> oldProperties) {
        Map<Id, Properties__c> oldPropertiesMap = new Map<Id, Properties__c>(oldProperties);

        updateUnitCode(newProperties, oldPropertiesMap);
    }


    public void updateUnitCode(List<Properties__c> newProperties, Map<Id, Properties__c> oldPropertiesMap) {
        Feature_Control__c setting = Feature_Control__c.getOrgDefaults();

        if(setting != null && !setting.Enable_Unit_Code_Configuration__c) {
            return;
        }

        List<Properties__c> propertiesToUpdate = new List<Properties__c>();

        for(Properties__c prop : newProperties) {
            Properties__c oldProp = oldPropertiesMap.get(prop.Id);
            if(prop.Unit_Code_Format__c != null && oldProp.get('Unit_Code_Format__c') != prop.Unit_Code_Format__c) {
                propertiesToUpdate.add(prop);
            }
        }

        List<Units__c> units = [ SELECT Id, Name, Unit_Code__c, Properties__c, Project_Name__c, PropertyName__c FROM Units__c WHERE Properties__c IN :propertiesToUpdate ];
        
        Map<Id, Properties__c> propMap = new Map<Id, Properties__c>(propertiesToUpdate);
        
        List<Units__c> unitsToUpdate = new List<Units__c>();
        for(Units__c unit : units) {
            Properties__c unitProp = propMap.get(unit.Properties__c);
            Units__c updatedUnit = new Units__c(Id = unit.Id);

            String propName = unit.PropertyName__c;
            String projName = unit.Project_Name__c;

            String unitNumber = unit.Name;

            if(unitProp.Unit_Code_Format__c == 'PropertyName-{UnitNumber}') {
                updatedUnit.Unit_Code__c = propName + '-' + unitNumber;
            } else {
                updatedUnit.Unit_Code__c =projName + '-' + propName + '-' + unitNumber;
            }

            unitsToUpdate.add(updatedUnit);
        }

        if(!unitsToUpdate.isEmpty()) {
            update unitsToUpdate;
        }
    }
}