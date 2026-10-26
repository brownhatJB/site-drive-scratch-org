/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Jouhar C
 * @last modified on   : 30-16-2025
 * @last modified by   : Jouhar C
**/

public with sharing class UOMConversionProject implements TriggerAction.BeforeUpdate, TriggerAction.BeforeInsert {
    public void beforeUpdate(List<Project__c> newProjects, List<Project__c> oldProjects) {
        Map<Id, Project__c> newProjectsMap = new Map<Id, Project__c>(newProjects);
        Map<Id, Project__c> oldProjectsMap = new Map<Id, Project__c>(oldProjects);
        
        handleUOMConversion(newProjects, oldProjectsMap);
    }

    public void beforeInsert(List<Project__c> newProjects) {

        handleUOMConversion(newProjects, new Map<Id, Project__c>());
    }

    public void handleUOMConversion(List<Project__c> newProjects, Map<Id, Project__c> oldProjectsMap) {
        System.debug('Inside projectTrigger.handleUOMConversion');

        for (Project__c project : newProjects) {
            Project__c oldProject = (project.Id != null) ? oldProjectsMap.get(project.Id) : null;

            if (project.UOM__c != null && (oldProject == null || hasAreaOrUomChanged(project, oldProject))) {
                String oldUom = oldProject == null ? null: oldProject.UOM__c;

                convertAreas(project, oldUom, project.UOM__c);
            }
        }
    }

    private static void convertAreas(Project__c project, String oldUom, String newUom) {
        System.debug('Converting areas from ' + oldUom + ' to ' + newUom);

        if(newUom == 'Sq. Ft') {
            Decimal factor = 0.092903;
            if(project.Built_Up_Area__c != null) {
               project.Built_Up_Area_Sq_M__c = project.Built_Up_Area__c * factor;
               project.Built_Up_Area_Sq_Ft__c = project.Built_Up_Area__c;
            }
            if(project.Common_Area__c != null) {
               project.Common_Area_Sq_M__c = project.Common_Area__c * factor;
               project.Common_Area_Sq_Ft__c = project.Common_Area__c;
            }
            if(project.External_Area__c != null) {
               project.External_Area_Sq_M__c = project.External_Area__c * factor;
               project.External_Area_Sq_Ft__c = project.External_Area__c;
            }
            if(project.Internal_Area__c != null) {
               project.Internal_Area_Sq_M__c = project.Internal_Area__c * factor;
               project.Internal_Area_Sq_Ft__c = project.Internal_Area__c;
            }
            if(project.Land_Area__c != null) {
               project.Land_Area_Sq_M__c = project.Land_Area__c * factor;
               project.Land_Area_Sq_Ft__c = project.Land_Area__c;
            }
            if(project.Leasable_Area__c != null) {
               project.Leasable_Area_Sq_M__c = project.Leasable_Area__c * factor;
               project.Leasable_Area_Sq_Ft__c = project.Leasable_Area__c;
            }
            if(project.Parking_Area__c != null) {
               project.Parking_Area_Sq_M__c = project.Parking_Area__c * factor;
               project.Parking_Area_Sq_Ft__c = project.Parking_Area__c;
            }
            if(project.Total_Area__c != null) {
               project.Total_Area_Sq_M__c = project.Total_Area__c * factor;
               project.Total_Area_Sq_Ft__c = project.Total_Area__c;
            }
        } else if(newUom == 'Sq. Meter') {
            Decimal factor = 10.7639;

            if(project.Built_Up_Area__c != null) {
                project.Built_Up_Area_Sq_M__c = project.Built_Up_Area__c; 
                project.Built_Up_Area_Sq_Ft__c = project.Built_Up_Area__c * factor;
            }
            if(project.Common_Area__c != null) {
                project.Common_Area_Sq_M__c = project.Common_Area__c; 
                project.Common_Area_Sq_Ft__c = project.Common_Area__c * factor;
            }
            if(project.External_Area__c != null) {
                project.External_Area_Sq_M__c = project.External_Area__c; 
                project.External_Area_Sq_Ft__c = project.External_Area__c * factor;
            }
            if(project.Internal_Area__c != null) {
                project.Internal_Area_Sq_M__c = project.Internal_Area__c; 
                project.Internal_Area_Sq_Ft__c = project.Internal_Area__c * factor;
            }
            if(project.Land_Area__c != null) {
               project.Land_Area_Sq_M__c = project.Land_Area__c;
               project.Land_Area_Sq_Ft__c = project.Land_Area__c * factor;
            }
            if(project.Leasable_Area__c != null) {
               project.Leasable_Area_Sq_M__c = project.Leasable_Area__c;
               project.Leasable_Area_Sq_Ft__c = project.Leasable_Area__c * factor;
            }
            if(project.Parking_Area__c != null) {
                project.Parking_Area_Sq_M__c = project.Parking_Area__c; 
                project.Parking_Area_Sq_Ft__c = project.Parking_Area__c * factor;
            }
            if(project.Total_Area__c != null) {
                project.Total_Area_Sq_M__c = project.Total_Area__c; 
                project.Total_Area_Sq_Ft__c = project.Total_Area__c * factor;
            }
        }
        
    }

    private static Boolean hasAreaOrUomChanged(SObject newProject, SObject oldProject) {
        return
        newProject.get('UOM__c') != oldProject.get('UOM__c') ||
        newProject.get('Built_Up_Area__c') != oldProject.get('Built_Up_Area__c') ||
        newProject.get('Common_Area__c') != oldProject.get('Common_Area__c') ||
        newProject.get('External_Area__c') != oldProject.get('External_Area__c') ||
        newProject.get('Internal_Area__c') != oldProject.get('Internal_Area__c') ||
        newProject.get('Land_Area__c') != oldProject.get('Land_Area__c') ||
        newProject.get('Leasable_Area__c') != oldProject.get('Leasable_Area__c') ||
        newProject.get('Land_Area__c') != oldProject.get('Land_Area__c') ||
        newProject.get('Parking_Area__c') != oldProject.get('Parking_Area__c') ||
        newProject.get('Total_Area__c') != oldProject.get('Total_Area__c');
    }
}