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
private class UOMConversionTest {

    private static Integer idCounter = 1;

    // Generates a valid-looking Salesforce Id for Units__c (for map keys only)
    private static Id generateFakeId() {
        String keyPrefix = Units__c.SObjectType.getDescribe().getKeyPrefix();
        String suffix = String.valueOf(idCounter++).leftPad(12, '0');
        return (Id)(keyPrefix + suffix);
    }

    // Helper to create a Units__c record with areas (does not insert)
    private static Units__c createUnit(String uom, Decimal areaValue) {
        return new Units__c(
            UOM__c = uom,
            Built_Up_Area__c = areaValue,
            Common_Area__c = areaValue,
            External_Area__c = areaValue,
            Internal_Area__c = areaValue,
            Leasable_Area__c = areaValue,
            Parking_Area__c = areaValue,
            Total_Area__c = areaValue
        );
    }

    @IsTest
    static void testBeforeInsert_SqFt() {
        Units__c unit = createUnit('Sq. Ft', 100);

        Test.startTest();
        new UOMConversion().beforeInsert(new List<Units__c>{ unit });
        Test.stopTest();

        Decimal factor = 0.092903;
        System.assertEquals(100 * factor, unit.Built_Up_Area_Sq_M__c, 'Built_Up_Area_Sq_M should be converted');
        System.assertEquals(100, unit.Built_Up_Area_Sq_Ft__c, 'Built_Up_Area_Sq_Ft should equal input');
        System.assertEquals(100 * factor, unit.Common_Area_Sq_M__c);
        System.assertEquals(100, unit.Common_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, unit.External_Area_Sq_M__c);
        System.assertEquals(100, unit.External_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, unit.Internal_Area_Sq_M__c);
        System.assertEquals(100, unit.Internal_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, unit.Leasable_Area_Sq_M__c);
        System.assertEquals(100, unit.Leasable_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, unit.Parking_Area_Sq_M__c);
        System.assertEquals(100, unit.Parking_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, unit.Total_Area_Sq_M__c);
        System.assertEquals(100, unit.Total_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeInsert_SqMeter() {
        Units__c unit = createUnit('Sq. Meter', 100);

        Test.startTest();
        new UOMConversion().beforeInsert(new List<Units__c>{ unit });
        Test.stopTest();

        Decimal factor = 10.7639;
        System.assertEquals(100, unit.Built_Up_Area_Sq_M__c, 'Built_Up_Area_Sq_M should equal input');
        System.assertEquals(100 * factor, unit.Built_Up_Area_Sq_Ft__c, 'Built_Up_Area_Sq_Ft should be converted');
        System.assertEquals(100, unit.Common_Area_Sq_M__c);
        System.assertEquals(100 * factor, unit.Common_Area_Sq_Ft__c);
        System.assertEquals(100, unit.External_Area_Sq_M__c);
        System.assertEquals(100 * factor, unit.External_Area_Sq_Ft__c);
        System.assertEquals(100, unit.Internal_Area_Sq_M__c);
        System.assertEquals(100 * factor, unit.Internal_Area_Sq_Ft__c);
        System.assertEquals(100, unit.Leasable_Area_Sq_M__c);
        System.assertEquals(100 * factor, unit.Leasable_Area_Sq_Ft__c);
        System.assertEquals(100, unit.Parking_Area_Sq_M__c);
        System.assertEquals(100 * factor, unit.Parking_Area_Sq_Ft__c);
        System.assertEquals(100, unit.Total_Area_Sq_M__c);
        System.assertEquals(100 * factor, unit.Total_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeInsert_NullUom_NoConversion() {
        Units__c unit = createUnit(null, 100);

        Test.startTest();
        new UOMConversion().beforeInsert(new List<Units__c>{ unit });
        Test.stopTest();

        System.assertEquals(null, unit.Built_Up_Area_Sq_M__c, 'No conversion when UOM is null');
        System.assertEquals(null, unit.Built_Up_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeInsert_NullAreas() {
        Units__c unit = new Units__c(UOM__c = 'Sq. Ft');
        // All area fields left null

        Test.startTest();
        new UOMConversion().beforeInsert(new List<Units__c>{ unit });
        Test.stopTest();

        System.assertEquals(null, unit.Built_Up_Area_Sq_M__c);
        System.assertEquals(null, unit.Built_Up_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_UomChanged_ToSqFt() {
        Units__c oldUnit = createUnit('Sq. Meter', 50);
        oldUnit.Id = generateFakeId();

        Units__c newUnit = createUnit('Sq. Ft', 50);
        newUnit.Id = oldUnit.Id;

        Test.startTest();
        new UOMConversion().beforeUpdate(
            new List<Units__c>{ newUnit },
            new List<Units__c>{ oldUnit }
        );
        Test.stopTest();

        Decimal factor = 0.092903;
        System.assertEquals(50 * factor, newUnit.Built_Up_Area_Sq_M__c);
        System.assertEquals(50, newUnit.Built_Up_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_UomChanged_ToSqMeter() {
        Units__c oldUnit = createUnit('Sq. Ft', 50);
        oldUnit.Id = generateFakeId();

        Units__c newUnit = createUnit('Sq. Meter', 50);
        newUnit.Id = oldUnit.Id;

        Test.startTest();
        new UOMConversion().beforeUpdate(
            new List<Units__c>{ newUnit },
            new List<Units__c>{ oldUnit }
        );
        Test.stopTest();

        Decimal factor = 10.7639;
        System.assertEquals(50, newUnit.Built_Up_Area_Sq_M__c);
        System.assertEquals(50 * factor, newUnit.Built_Up_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_AreaChanged_SameUom() {
        Units__c oldUnit = createUnit('Sq. Ft', 100);
        oldUnit.Id = generateFakeId();

        Units__c newUnit = createUnit('Sq. Ft', 200); // area changed
        newUnit.Id = oldUnit.Id;

        Test.startTest();
        new UOMConversion().beforeUpdate(
            new List<Units__c>{ newUnit },
            new List<Units__c>{ oldUnit }
        );
        Test.stopTest();

        Decimal factor = 0.092903;
        System.assertEquals(200 * factor, newUnit.Built_Up_Area_Sq_M__c);
        System.assertEquals(200, newUnit.Built_Up_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_NoRelevantChange_NoConversion() {
        Units__c oldUnit = createUnit('Sq. Ft', 100);
        oldUnit.Id = generateFakeId();
        oldUnit.Built_Up_Area_Sq_M__c = 9.2903;
        oldUnit.Built_Up_Area_Sq_Ft__c = 100;

        Units__c newUnit = createUnit('Sq. Ft', 100);
        newUnit.Id = oldUnit.Id;
        // No UOM or area change → hasAreaOrUomChanged returns false → conversion skipped

        Test.startTest();
        new UOMConversion().beforeUpdate(
            new List<Units__c>{ newUnit },
            new List<Units__c>{ oldUnit }
        );
        Test.stopTest();

        // Converted fields remain null because conversion was skipped
        System.assertEquals(null, newUnit.Built_Up_Area_Sq_M__c);
        System.assertEquals(null, newUnit.Built_Up_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBulkInsert() {
        List<Units__c> units = new List<Units__c>();
        for (Integer i = 0; i < 200; i++) {
            units.add(createUnit(Math.mod(i, 2) == 0 ? 'Sq. Ft' : 'Sq. Meter', 10 + i));
        }

        Test.startTest();
        new UOMConversion().beforeInsert(units);
        Test.stopTest();

        for (Units__c u : units) {
            System.assertNotEquals(null, u.Built_Up_Area_Sq_M__c, 'Conversion should run for every record');
            System.assertNotEquals(null, u.Built_Up_Area_Sq_Ft__c);
        }
    }

    @IsTest
    static void testBulkUpdate() {
        List<Units__c> oldUnits = new List<Units__c>();
        List<Units__c> newUnits = new List<Units__c>();

        for (Integer i = 0; i < 200; i++) {
            Id fakeId = generateFakeId();
            Units__c oldU = createUnit('Sq. Meter', 50);
            oldU.Id = fakeId;
            oldUnits.add(oldU);

            Units__c newU = createUnit('Sq. Ft', 50);
            newU.Id = fakeId;
            newUnits.add(newU);
        }

        Test.startTest();
        new UOMConversion().beforeUpdate(newUnits, oldUnits);
        Test.stopTest();

        Decimal factor = 0.092903;
        for (Units__c u : newUnits) {
            System.assertEquals(50 * factor, u.Built_Up_Area_Sq_M__c);
            System.assertEquals(50, u.Built_Up_Area_Sq_Ft__c);
        }
    }
}