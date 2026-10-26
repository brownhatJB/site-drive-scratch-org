/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Jouhar C
 * @group              : Project
 * @last modified on   : 30-16-2025
 * @last modified by   : Jouhar C
**/

@IsTest
private class UOMConversionProjectTest {

    private static Integer idCounter = 1;

    // Generates a valid-looking Salesforce Id for Project__c (for map keys only)
    private static Id generateFakeId() {
        String keyPrefix = Project__c.SObjectType.getDescribe().getKeyPrefix();
        String suffix = String.valueOf(idCounter++).leftPad(12, '0');
        return (Id)(keyPrefix + suffix);
    }

    // Helper to create a Project__c record with areas (does not insert)
    private static Project__c createProject(String uom, Decimal areaValue) {
        return new Project__c(
            UOM__c = uom,
            Built_Up_Area__c = areaValue,
            Common_Area__c = areaValue,
            External_Area__c = areaValue,
            Internal_Area__c = areaValue,
            Land_Area__c = areaValue,
            Leasable_Area__c = areaValue,
            Parking_Area__c = areaValue,
            Total_Area__c = areaValue
        );
    }

    @IsTest
    static void testBeforeInsert_SqFt() {
        Project__c project = createProject('Sq. Ft', 100);

        Test.startTest();
        new UOMConversionProject().beforeInsert(new List<Project__c>{ project });
        Test.stopTest();

        Decimal factor = 0.092903;
        System.assertEquals(100 * factor, project.Built_Up_Area_Sq_M__c, 'Built_Up_Area_Sq_M should be converted');
        System.assertEquals(100, project.Built_Up_Area_Sq_Ft__c, 'Built_Up_Area_Sq_Ft should equal input');
        System.assertEquals(100 * factor, project.Common_Area_Sq_M__c);
        System.assertEquals(100, project.Common_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, project.External_Area_Sq_M__c);
        System.assertEquals(100, project.External_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, project.Internal_Area_Sq_M__c);
        System.assertEquals(100, project.Internal_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, project.Land_Area_Sq_M__c);
        System.assertEquals(100, project.Land_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, project.Leasable_Area_Sq_M__c);
        System.assertEquals(100, project.Leasable_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, project.Parking_Area_Sq_M__c);
        System.assertEquals(100, project.Parking_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, project.Total_Area_Sq_M__c);
        System.assertEquals(100, project.Total_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeInsert_SqMeter() {
        Project__c project = createProject('Sq. Meter', 100);

        Test.startTest();
        new UOMConversionProject().beforeInsert(new List<Project__c>{ project });
        Test.stopTest();

        Decimal factor = 10.7639;
        System.assertEquals(100, project.Built_Up_Area_Sq_M__c, 'Built_Up_Area_Sq_M should equal input');
        System.assertEquals(100 * factor, project.Built_Up_Area_Sq_Ft__c, 'Built_Up_Area_Sq_Ft should be converted');
        System.assertEquals(100, project.Common_Area_Sq_M__c);
        System.assertEquals(100 * factor, project.Common_Area_Sq_Ft__c);
        System.assertEquals(100, project.External_Area_Sq_M__c);
        System.assertEquals(100 * factor, project.External_Area_Sq_Ft__c);
        System.assertEquals(100, project.Internal_Area_Sq_M__c);
        System.assertEquals(100 * factor, project.Internal_Area_Sq_Ft__c);
        System.assertEquals(100, project.Land_Area_Sq_M__c);
        System.assertEquals(100 * factor, project.Land_Area_Sq_Ft__c);
        System.assertEquals(100, project.Leasable_Area_Sq_M__c);
        System.assertEquals(100 * factor, project.Leasable_Area_Sq_Ft__c);
        System.assertEquals(100, project.Parking_Area_Sq_M__c);
        System.assertEquals(100 * factor, project.Parking_Area_Sq_Ft__c);
        System.assertEquals(100, project.Total_Area_Sq_M__c);
        System.assertEquals(100 * factor, project.Total_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeInsert_NullUom_NoConversion() {
        Project__c project = createProject(null, 100);

        Test.startTest();
        new UOMConversionProject().beforeInsert(new List<Project__c>{ project });
        Test.stopTest();

        System.assertEquals(null, project.Built_Up_Area_Sq_M__c, 'No conversion when UOM is null');
        System.assertEquals(null, project.Built_Up_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeInsert_NullAreas() {
        Project__c project = new Project__c(UOM__c = 'Sq. Ft');
        // All area fields left null

        Test.startTest();
        new UOMConversionProject().beforeInsert(new List<Project__c>{ project });
        Test.stopTest();

        System.assertEquals(null, project.Built_Up_Area_Sq_M__c);
        System.assertEquals(null, project.Built_Up_Area_Sq_Ft__c);
        System.assertEquals(null, project.Land_Area_Sq_M__c);
        System.assertEquals(null, project.Land_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_UomChanged_ToSqFt() {
        Project__c oldProject = createProject('Sq. Meter', 50);
        oldProject.Id = generateFakeId();

        Project__c newProject = createProject('Sq. Ft', 50);
        newProject.Id = oldProject.Id;

        Test.startTest();
        new UOMConversionProject().beforeUpdate(
            new List<Project__c>{ newProject },
            new List<Project__c>{ oldProject }
        );
        Test.stopTest();

        Decimal factor = 0.092903;
        System.assertEquals(50 * factor, newProject.Built_Up_Area_Sq_M__c);
        System.assertEquals(50, newProject.Built_Up_Area_Sq_Ft__c);
        System.assertEquals(50 * factor, newProject.Land_Area_Sq_M__c);
        System.assertEquals(50, newProject.Land_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_UomChanged_ToSqMeter() {
        Project__c oldProject = createProject('Sq. Ft', 50);
        oldProject.Id = generateFakeId();

        Project__c newProject = createProject('Sq. Meter', 50);
        newProject.Id = oldProject.Id;

        Test.startTest();
        new UOMConversionProject().beforeUpdate(
            new List<Project__c>{ newProject },
            new List<Project__c>{ oldProject }
        );
        Test.stopTest();

        Decimal factor = 10.7639;
        System.assertEquals(50, newProject.Built_Up_Area_Sq_M__c);
        System.assertEquals(50 * factor, newProject.Built_Up_Area_Sq_Ft__c);
        System.assertEquals(50, newProject.Land_Area_Sq_M__c);
        System.assertEquals(50 * factor, newProject.Land_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_AreaChanged_SameUom() {
        Project__c oldProject = createProject('Sq. Ft', 100);
        oldProject.Id = generateFakeId();

        Project__c newProject = createProject('Sq. Ft', 200); // area changed
        newProject.Id = oldProject.Id;

        Test.startTest();
        new UOMConversionProject().beforeUpdate(
            new List<Project__c>{ newProject },
            new List<Project__c>{ oldProject }
        );
        Test.stopTest();

        Decimal factor = 0.092903;
        System.assertEquals(200 * factor, newProject.Built_Up_Area_Sq_M__c);
        System.assertEquals(200, newProject.Built_Up_Area_Sq_Ft__c);
        System.assertEquals(200 * factor, newProject.Land_Area_Sq_M__c);
        System.assertEquals(200, newProject.Land_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_NoRelevantChange_NoConversion() {
        Project__c oldProject = createProject('Sq. Ft', 100);
        oldProject.Id = generateFakeId();
        oldProject.Built_Up_Area_Sq_M__c = 9.2903;
        oldProject.Built_Up_Area_Sq_Ft__c = 100;

        Project__c newProject = createProject('Sq. Ft', 100);
        newProject.Id = oldProject.Id;
        // No UOM or area change → hasAreaOrUomChanged returns false → conversion skipped

        Test.startTest();
        new UOMConversionProject().beforeUpdate(
            new List<Project__c>{ newProject },
            new List<Project__c>{ oldProject }
        );
        Test.stopTest();

        // Converted fields remain null because conversion was skipped
        System.assertEquals(null, newProject.Built_Up_Area_Sq_M__c);
        System.assertEquals(null, newProject.Built_Up_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBulkInsert() {
        List<Project__c> projects = new List<Project__c>();
        for (Integer i = 0; i < 200; i++) {
            projects.add(createProject(Math.mod(i, 2) == 0 ? 'Sq. Ft' : 'Sq. Meter', 10 + i));
        }

        Test.startTest();
        new UOMConversionProject().beforeInsert(projects);
        Test.stopTest();

        for (Project__c p : projects) {
            System.assertNotEquals(null, p.Built_Up_Area_Sq_M__c, 'Conversion should run for every record');
            System.assertNotEquals(null, p.Built_Up_Area_Sq_Ft__c);
            System.assertNotEquals(null, p.Land_Area_Sq_M__c);
            System.assertNotEquals(null, p.Land_Area_Sq_Ft__c);
        }
    }

    @IsTest
    static void testBulkUpdate() {
        List<Project__c> oldProjects = new List<Project__c>();
        List<Project__c> newProjects = new List<Project__c>();

        for (Integer i = 0; i < 200; i++) {
            Id fakeId = generateFakeId();
            Project__c oldP = createProject('Sq. Meter', 50);
            oldP.Id = fakeId;
            oldProjects.add(oldP);

            Project__c newP = createProject('Sq. Ft', 50);
            newP.Id = fakeId;
            newProjects.add(newP);
        }

        Test.startTest();
        new UOMConversionProject().beforeUpdate(newProjects, oldProjects);
        Test.stopTest();

        Decimal factor = 0.092903;
        for (Project__c p : newProjects) {
            System.assertEquals(50 * factor, p.Built_Up_Area_Sq_M__c);
            System.assertEquals(50, p.Built_Up_Area_Sq_Ft__c);
            System.assertEquals(50 * factor, p.Land_Area_Sq_M__c);
            System.assertEquals(50, p.Land_Area_Sq_Ft__c);
        }
    }
}