/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-14-2026
 * @last modified by  : SREERAM.R
**/
@IsTest
private class pauUnitSearchDataTableTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    @TestSetup
    static void setupData() {
        User u = getTestUser();

        System.runAs(u) {


        Units__c availableUnit = new Units__c(
            Name = 'UNIT-001',
            Type__c = 'Apartment',
            Bedrooms__c = 2,
            Unit_Price__c = 100000,
            //Unit_Price_Including_Tax__c = 105000,
            View__c = 'Sea',
            Status__c = 'Available',
            Total_Area__c = 1000,
            Floor__c = 5,
            Furnishing_Status__c = 'Furnished'
        );

        Units__c blockedUnit = new Units__c(
            Name = 'UNIT-002',
            Type__c = 'Apartment',
            Bedrooms__c = 3,
            Unit_Price__c = 150000,
            //Unit_Price_Including_Tax__c = 157500,
            View__c = 'Lake',
            Status__c = 'Blocked',
            Total_Area__c = 1500,
            Floor__c = 7,
            Furnishing_Status__c = 'Unfurnished'
        );

        insert new List<Units__c>{
            availableUnit,
            blockedUnit
        };
        }
    }

    @IsTest
    static void testGetPAUunits() {
        User u = getTestUser();

        System.runAs(u) {


        Test.startTest();

        List<Units__c> units = pauUnitSearchDataTable.getPAUunits(
            'Apartment',
            2,
            100000,
            200000,
            null,
            null,
            2000,
            500,
            5,
            'Furnished',
            null,
            'UNIT-001'
        );

        Test.stopTest();

        System.assertEquals(1, units.size());
        System.assertEquals('UNIT-001', units[0].Name);
        }
    }

@IsTest
static void testGetAvailableUnits() {
        User u = getTestUser();

        System.runAs(u) {

    Test.startTest();

    List<Units__c> units = pauUnitSearchDataTable.getAvailableunits(
        null, null, null, null, null, null,
        null, null, null, null, null, null
    );

    Test.stopTest();

    System.assertEquals(1, units.size());
    System.assertEquals('Available', units[0].Status__c);
        }
}

@IsTest
static void testGetUnitsForUnblock() {
        User u = getTestUser();

        System.runAs(u) {

    Units__c unit = [
        SELECT Id, Status__c, Unit_Blocked_For__c
        FROM Units__c
        WHERE Status__c = 'Blocked'
        LIMIT 1
    ];

    unit.Unit_Blocked_For__c = UserInfo.getUserId();
    update unit;

    Test.startTest();

    List<Units__c> units = pauUnitSearchDataTable.getunitsforUnblock(
        null, null, null, null, null, null,
        null, null, null, null, null, null
    );

    Test.stopTest();

    System.assertEquals(1, units.size());
    System.assertEquals('Blocked', units[0].Status__c);
        }
}

    @IsTest
    static void testGetUnitsForBlock() {
        User u = getTestUser();

        System.runAs(u) {


        Test.startTest();

        List<Units__c> units = pauUnitSearchDataTable.getunitsforBlock(
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null,
            null
        );

        Test.stopTest();

        System.assertEquals(1, units.size());
        }
    }

    @IsTest
    static void testAfterInsertAndAfterUpdate() {
        User u = getTestUser();

        System.runAs(u) {


        Units__c unit = [
            SELECT Id, Name, Status__c
            FROM Units__c
            WHERE Name = 'UNIT-001'
            LIMIT 1
        ];

        pauUnitSearchDataTable action = new pauUnitSearchDataTable();

        List<SObject> newRecords = new List<SObject>{ unit };

        Test.startTest();

        action.afterInsert(newRecords);

        unit.Status__c = 'Blocked';
        update unit;

        Units__c updatedUnit = [
            SELECT Id, Name, Status__c
            FROM Units__c
            WHERE Id = :unit.Id
        ];

        action.afterUpdate(
            new List<SObject>{ updatedUnit },
            new List<SObject>{ unit }
        );

        Test.stopTest();

        System.assertEquals('Blocked', updatedUnit.Status__c);
        }
    }
}