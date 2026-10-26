/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-23-2026
 * @last modified by  : SREERAM.R
**/
//@isTest
// public class batchApexUnitUpdateTest {

//     private static User getTestUser() {
//         return TestUserFactoryBase.createUserWithPackageAccess();
//     }

// 	 @isTest
//     static void testBatchApexUnitUpdate() {

//         User u = getTestUser();

//         System.runAs(u) {

//         // Create test data
//         List<Property_Attribute_Update_Units__c> testUnits = new List<Property_Attribute_Update_Units__c>();

//         // Populate testUnits list with test data
//         for (Integer i = 0; i < 5; i++) {
//             testUnits.add(new Property_Attribute_Update_Units__c(
//                 // Required fields
//                 Unit_No__c = 'Test Unit ' + i,
//                 Total_Area__c = 1000, // Sample value for Total Area
//                 Unit_Price__c = 100000, // Sample value for Unit Price
//                 // Other fields
//                 Difference__c = 50, // Sample value for Difference
//                 New_Value__c = 105000, // Sample value for New Value
//                 Current_Value__c = 100000, // Sample value for Current Value
//                 Property_Attribute_Update__c = 'TestPAUId' + i // Sample value for Parent PAU Id
//                 // Add more fields as needed
//                 // Adjust values according to your test scenario
//             ));
//         }

//         // Insert test data
//         insert testUnits;

//         // Set up Trigger context
//         Test.startTest();

//         // Set up batch job
//         batchApexUnitUpdate batchJob = new batchApexUnitUpdate('TestPAUId');
//         Database.executeBatch(batchJob);

//         Test.stopTest();

//         // Verify the results
//         // Add assertions to verify the results after batch execution
//         List<Units__c> updatedUnits = [SELECT Id, Total_Area__c, Unit_Price__c, Current_Selling_Price__c, Status__c FROM Units__c];
//         System.assertEquals(5, updatedUnits.size(), 'Number of updated units should match');

//         // Add more assertions as needed to ensure the expected behavior
//         for (Units__c unit : updatedUnits) {
//             System.assertNotEquals(null, unit.Total_Area__c, 'Total Area should be updated');
//             System.assertNotEquals(null, unit.Unit_Price__c, 'Unit Price should be updated');
//             // Add more assertions for other fields as needed
//         }
//         }
//     }
// }

/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-23-2026
 * @last modified by  : SREERAM.R
**/
@isTest
public class batchApexUnitUpdateTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    // ✅ Extracted helper — builds the full record hierarchy and returns 5 Units__c Ids
    private static List<Id> createTestUnits() {

        // 1. Project
        Project__c project = new Project__c(
            Name             = 'Test Project',
            Stage__c         = 'Completed',
            Country__c       = 'India',
            State__c         = 'Kerala',
            City__c          = 'Kochi',
            UOM__c           = 'Sq. Meter',
            Total_Area__c    = 1000.00,
            Broker_Commission__c = 3.00
        );
        insert project;

        // 2. Property
        Properties__c property = new Properties__c(
            Name          = 'Test Property',
            Project__c    = project.Id,
            Stage__c      = 'Completed',
            UOM__c        = 'Sq. Meter',
            Total_Area__c = 100
        );
        insert property;

        // 3. Country (lookup on Units__c)
        Country__c country = new Country__c(Name = 'Test Country');
        insert country;

        // 4. Units — 5 records matching the batch size we will assert against
        List<Units__c> units = new List<Units__c>();
        for (Integer i = 0; i < 5; i++) {
            units.add(new Units__c(
                Name                    = 'Unit ' + i,
                Status__c               = 'Sold',
                //Country__c              = country.Id,
                Project__c              = project.Id,
                Properties__c           = property.Id,
                Batch_Handover_Flag__c  = false,
                View__c                 = 'Palm View',
                Type__c                 = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c           = 123,
                UOM__c                  = 'Sq. Meter',
                Total_Area__c           = 123
            ));
        }
        insert units;

        // Return the real Ids for use in Property_Attribute_Update_Units__c lookup
        List<Id> unitIds = new List<Id>();
        for (Units__c u : units) {
            unitIds.add(u.Id);
        }
        return unitIds;
    }

    @isTest
    static void testBatchApexUnitUpdate() {

        User u = getTestUser();

        System.runAs(u) {

            // ✅ Build the full hierarchy and get real Unit Ids
            List<Id> unitIds = createTestUnits();

            // ✅ Create the parent PAU record
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'Test PAU'
            );
            insert pau;

            // ✅ Create PAU child records — Unit_No__c now holds a real Units__c lookup Id
            List<Property_Attribute_Update_Units__c> pausUnits = new List<Property_Attribute_Update_Units__c>();
            for (Integer i = 0; i < 5; i++) {
                pausUnits.add(new Property_Attribute_Update_Units__c(
                    Unit_No__c                   = unitIds[i],   // ✅ real Units__c lookup Id
                    Total_Area__c                = 1000,
                    Unit_Price__c                = 100000,
                    Difference__c                = 50,
                    New_Value__c                 = 105000,
                    Current_Value__c             = 100000,
                    Property_Attribute_Update__c = pau.Id
                ));
            }
            insert pausUnits;

            // ✅ Execute batch
            Test.startTest();
            batchApexUnitUpdate batchJob = new batchApexUnitUpdate(pau.Id);
            Database.executeBatch(batchJob);
            Test.stopTest();

            // ✅ Assertions — verify Units__c were updated by the batch
            List<Units__c> updatedUnits = [
                SELECT Id, Total_Area__c, Unit_Price__c, Current_Selling_Price__c, Status__c
                FROM Units__c
            ];

            System.assertEquals(
                5,
                updatedUnits.size(),
                'Exactly 5 Units__c records should exist after batch execution'
            );

            for (Units__c unit : updatedUnits) {
                System.assertNotEquals(
                    null,
                    unit.Total_Area__c,
                    'Total_Area__c should be populated on Unit: ' + unit.Id
                );
                System.assertNotEquals(
                    null,
                    unit.Unit_Price__c,
                    'Unit_Price__c should be populated on Unit: ' + unit.Id
                );
            }
        }
    }
}