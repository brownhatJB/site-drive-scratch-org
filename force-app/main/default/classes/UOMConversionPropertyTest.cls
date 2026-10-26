@IsTest
private class UOMConversionPropertyTest {

    private static Integer idCounter = 1;

    // Generates a valid-looking Salesforce Id for Properties__c (for map keys only)
    private static Id generateFakeId() {
        String keyPrefix = Properties__c.SObjectType.getDescribe().getKeyPrefix();
        String suffix = String.valueOf(idCounter++).leftPad(12, '0');
        return (Id)(keyPrefix + suffix);
    }

    // Helper to create a Properties__c record with areas (does not insert)
    private static Properties__c createProperty(String uom, Decimal areaValue) {
        return new Properties__c(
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
        Properties__c property = createProperty('Sq. Ft', 100);

        Test.startTest();
        new UOMConversionProperty().beforeInsert(new List<Properties__c>{ property });
        Test.stopTest();

        Decimal factor = 0.092903;
        System.assertEquals(100 * factor, property.Built_Up_Area_Sq_M__c, 'Built_Up_Area_Sq_M should be converted');
        System.assertEquals(100, property.Built_Up_Area_Sq_Ft__c, 'Built_Up_Area_Sq_Ft should equal input');
        System.assertEquals(100 * factor, property.Common_Area_Sq_M__c);
        System.assertEquals(100, property.Common_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, property.External_Area_Sq_M__c);
        System.assertEquals(100, property.External_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, property.Internal_Area_Sq_M__c);
        System.assertEquals(100, property.Internal_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, property.Land_Area_Sq_M__c);
        System.assertEquals(100, property.Land_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, property.Leasable_Area_Sq_M__c);
        System.assertEquals(100, property.Leasable_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, property.Parking_Area_Sq_M__c);
        System.assertEquals(100, property.Parking_Area_Sq_Ft__c);
        System.assertEquals(100 * factor, property.Total_Area_Sq_M__c);
        System.assertEquals(100, property.Total_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeInsert_SqMeter() {
        Properties__c property = createProperty('Sq. Meter', 100);

        Test.startTest();
        new UOMConversionProperty().beforeInsert(new List<Properties__c>{ property });
        Test.stopTest();

        Decimal factor = 10.7639;
        System.assertEquals(100, property.Built_Up_Area_Sq_M__c, 'Built_Up_Area_Sq_M should equal input');
        System.assertEquals(100 * factor, property.Built_Up_Area_Sq_Ft__c, 'Built_Up_Area_Sq_Ft should be converted');
        System.assertEquals(100, property.Common_Area_Sq_M__c);
        System.assertEquals(100 * factor, property.Common_Area_Sq_Ft__c);
        System.assertEquals(100, property.External_Area_Sq_M__c);
        System.assertEquals(100 * factor, property.External_Area_Sq_Ft__c);
        System.assertEquals(100, property.Internal_Area_Sq_M__c);
        System.assertEquals(100 * factor, property.Internal_Area_Sq_Ft__c);
        System.assertEquals(100, property.Land_Area_Sq_M__c);
        System.assertEquals(100 * factor, property.Land_Area_Sq_Ft__c);
        System.assertEquals(100, property.Leasable_Area_Sq_M__c);
        System.assertEquals(100 * factor, property.Leasable_Area_Sq_Ft__c);
        System.assertEquals(100, property.Parking_Area_Sq_M__c);
        System.assertEquals(100 * factor, property.Parking_Area_Sq_Ft__c);
        System.assertEquals(100, property.Total_Area_Sq_M__c);
        System.assertEquals(100 * factor, property.Total_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeInsert_NullUom_NoConversion() {
        Properties__c property = createProperty(null, 100);

        Test.startTest();
        new UOMConversionProperty().beforeInsert(new List<Properties__c>{ property });
        Test.stopTest();

        System.assertEquals(null, property.Built_Up_Area_Sq_M__c, 'No conversion when UOM is null');
        System.assertEquals(null, property.Built_Up_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeInsert_NullAreas() {
        Properties__c property = new Properties__c(UOM__c = 'Sq. Ft');
        // All area fields left null

        Test.startTest();
        new UOMConversionProperty().beforeInsert(new List<Properties__c>{ property });
        Test.stopTest();

        System.assertEquals(null, property.Built_Up_Area_Sq_M__c);
        System.assertEquals(null, property.Built_Up_Area_Sq_Ft__c);
        System.assertEquals(null, property.Land_Area_Sq_M__c);
        System.assertEquals(null, property.Land_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_UomChanged_ToSqFt() {
        Properties__c oldProperty = createProperty('Sq. Meter', 50);
        oldProperty.Id = generateFakeId();

        Properties__c newProperty = createProperty('Sq. Ft', 50);
        newProperty.Id = oldProperty.Id;

        Test.startTest();
        new UOMConversionProperty().beforeUpdate(
            new List<Properties__c>{ newProperty },
            new List<Properties__c>{ oldProperty }
        );
        Test.stopTest();

        Decimal factor = 0.092903;
        System.assertEquals(50 * factor, newProperty.Built_Up_Area_Sq_M__c);
        System.assertEquals(50, newProperty.Built_Up_Area_Sq_Ft__c);
        System.assertEquals(50 * factor, newProperty.Land_Area_Sq_M__c);
        System.assertEquals(50, newProperty.Land_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_UomChanged_ToSqMeter() {
        Properties__c oldProperty = createProperty('Sq. Ft', 50);
        oldProperty.Id = generateFakeId();

        Properties__c newProperty = createProperty('Sq. Meter', 50);
        newProperty.Id = oldProperty.Id;

        Test.startTest();
        new UOMConversionProperty().beforeUpdate(
            new List<Properties__c>{ newProperty },
            new List<Properties__c>{ oldProperty }
        );
        Test.stopTest();

        Decimal factor = 10.7639;
        System.assertEquals(50, newProperty.Built_Up_Area_Sq_M__c);
        System.assertEquals(50 * factor, newProperty.Built_Up_Area_Sq_Ft__c);
        System.assertEquals(50, newProperty.Land_Area_Sq_M__c);
        System.assertEquals(50 * factor, newProperty.Land_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_AreaChanged_SameUom() {
        Properties__c oldProperty = createProperty('Sq. Ft', 100);
        oldProperty.Id = generateFakeId();

        Properties__c newProperty = createProperty('Sq. Ft', 200); // area changed
        newProperty.Id = oldProperty.Id;

        Test.startTest();
        new UOMConversionProperty().beforeUpdate(
            new List<Properties__c>{ newProperty },
            new List<Properties__c>{ oldProperty }
        );
        Test.stopTest();

        Decimal factor = 0.092903;
        System.assertEquals(200 * factor, newProperty.Built_Up_Area_Sq_M__c);
        System.assertEquals(200, newProperty.Built_Up_Area_Sq_Ft__c);
        System.assertEquals(200 * factor, newProperty.Land_Area_Sq_M__c);
        System.assertEquals(200, newProperty.Land_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBeforeUpdate_NoRelevantChange_NoConversion() {
        Properties__c oldProperty = createProperty('Sq. Ft', 100);
        oldProperty.Id = generateFakeId();
        oldProperty.Built_Up_Area_Sq_M__c = 9.2903;
        oldProperty.Built_Up_Area_Sq_Ft__c = 100;

        Properties__c newProperty = createProperty('Sq. Ft', 100);
        newProperty.Id = oldProperty.Id;
        // No UOM or area change → hasAreaOrUomChanged returns false → conversion skipped

        Test.startTest();
        new UOMConversionProperty().beforeUpdate(
            new List<Properties__c>{ newProperty },
            new List<Properties__c>{ oldProperty }
        );
        Test.stopTest();

        // Converted fields remain null because conversion was skipped
        System.assertEquals(null, newProperty.Built_Up_Area_Sq_M__c);
        System.assertEquals(null, newProperty.Built_Up_Area_Sq_Ft__c);
    }

    @IsTest
    static void testBulkInsert() {
        List<Properties__c> properties = new List<Properties__c>();
        for (Integer i = 0; i < 200; i++) {
            properties.add(createProperty(Math.mod(i, 2) == 0 ? 'Sq. Ft' : 'Sq. Meter', 10 + i));
        }

        Test.startTest();
        new UOMConversionProperty().beforeInsert(properties);
        Test.stopTest();

        for (Properties__c p : properties) {
            System.assertNotEquals(null, p.Built_Up_Area_Sq_M__c, 'Conversion should run for every record');
            System.assertNotEquals(null, p.Built_Up_Area_Sq_Ft__c);
            System.assertNotEquals(null, p.Land_Area_Sq_M__c);
            System.assertNotEquals(null, p.Land_Area_Sq_Ft__c);
        }
    }

    @IsTest
    static void testBulkUpdate() {
        List<Properties__c> oldProperties = new List<Properties__c>();
        List<Properties__c> newProperties = new List<Properties__c>();

        for (Integer i = 0; i < 200; i++) {
            Id fakeId = generateFakeId();
            Properties__c oldP = createProperty('Sq. Meter', 50);
            oldP.Id = fakeId;
            oldProperties.add(oldP);

            Properties__c newP = createProperty('Sq. Ft', 50);
            newP.Id = fakeId;
            newProperties.add(newP);
        }

        Test.startTest();
        new UOMConversionProperty().beforeUpdate(newProperties, oldProperties);
        Test.stopTest();

        Decimal factor = 0.092903;
        for (Properties__c p : newProperties) {
            System.assertEquals(50 * factor, p.Built_Up_Area_Sq_M__c);
            System.assertEquals(50, p.Built_Up_Area_Sq_Ft__c);
            System.assertEquals(50 * factor, p.Land_Area_Sq_M__c);
            System.assertEquals(50, p.Land_Area_Sq_Ft__c);
        }
    }
}