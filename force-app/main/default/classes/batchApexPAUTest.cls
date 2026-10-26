/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Nisha Tony
 * @group              : 
 * @last modified on   : 10-14-2026
 * @last modified by   : Nisha Tony
 * @last modification  : 
**/
@isTest
public class batchApexPAUTest {
    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

   @isTest
        static void testBatchApexPAUUpdateIncrease() {
        User u = getTestUser();

        System.runAs(u) {

            // Create test data
            Project__c project = new Project__c(
                Name = 'Test Project',
                Stage__c = 'Completed',
                Country__c = 'India',
                State__c = 'Kerala',
                City__c = 'Kochi',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 1000.00,
                Broker_Commission__c = 3.00
            );
            insert project;
    
            Properties__c properties = new Properties__c(
                Name = 'Test Property',
                Project__c = project.Id,
                Stage__c = 'Completed',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 100
            );
            insert properties;
    
            Country__c testCountry = new Country__c(Name = 'Test Country');
            insert testCountry;
    
            Units__c unit = new Units__c(
                Name = 'Unit 1',
                Status__c = 'Sold',
                //Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 123,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 123
            );
            insert unit;
    
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'PAU 1',
                Project__c = project.Id,
                Properties__c = properties.Id,
                Activity_Type__c = 'Update',
                Update_Field__c = 'Unit Price', 
                Update_Type__c = 'Amount',
                Update_Factor__c = 'Increase',
                Update_Value__c = 10000.00,
                Constant_Figure_picklist__c = 'Custom Constant Figure',
                Constant_Figure_Number__c = 999
            );
            insert pau;
    
            // Start test context
            Test.startTest();
    
            // Execute the batch
            batchApexPAU batchJob = new batchApexPAU(new List<String>{unit.Id}, pau.Id);
            Database.executeBatch(batchJob);
    
            Test.stopTest();
    
            // Verify the results
            List<Property_Attribute_Update_Units__c> updatedUnits = [
                SELECT Unit_No__c, Unit_Price__c, New_Value__c, Difference__c, Unit_Status__c
                FROM Property_Attribute_Update_Units__c
                WHERE Property_Attribute_Update__c = :pau.Id
            ];
    
            // Check that one unit was processed
            System.assertEquals(1, updatedUnits.size(), 'One unit should have been processed');
    
            // Verify the values have been updated correctly
            Property_Attribute_Update_Units__c updatedUnit = updatedUnits[0];
            System.assertEquals(123, updatedUnit.Unit_Price__c, 'Original Unit Price should match');
            System.assertEquals(10123.00, updatedUnit.New_Value__c, 'New Unit Price should reflect the update');
            System.assertEquals(10000, updatedUnit.Difference__c, 'Difference should be calculated correctly');
            System.assertEquals('Sold', updatedUnit.Unit_Status__c, 'Status should remain unchanged');
        }
        }

        @isTest
        static void testBatchApexPAUUpdateDecrease() {
        User u = getTestUser();

        System.runAs(u) {

            // Create test data
            Project__c project = new Project__c(
                Name = 'Test Project',
                Stage__c = 'Completed',
                Country__c = 'India',
                State__c = 'Kerala',
                City__c = 'Kochi',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 1000.00,
                Broker_Commission__c = 3.00
            );
            insert project;
    
            Properties__c properties = new Properties__c(
                Name = 'Test Property',
                Project__c = project.Id,
                Stage__c = 'Completed',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 100
            );
            insert properties;
    
            Country__c testCountry = new Country__c(Name = 'Test Country');
            insert testCountry;
    
            Units__c unit = new Units__c(
                Name = 'Unit 1',
                Status__c = 'Sold',
                //Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 123,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 123
            );
            insert unit;
    
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'PAU 1',
                Project__c = project.Id,
                Properties__c = properties.Id,
                Activity_Type__c = 'Update',
                Update_Field__c = 'Unit Price', 
                Update_Type__c = 'Amount',
                Update_Factor__c = 'Decrease',
                Update_Value__c = 10000.00,
                Constant_Figure_picklist__c = 'Custom Constant Figure',
                Constant_Figure_Number__c = 999
            );
            insert pau;
    
            // Start test context
            Test.startTest();
    
            // Execute the batch
            batchApexPAU batchJob = new batchApexPAU(new List<String>{unit.Id}, pau.Id);
            Database.executeBatch(batchJob);
    
            Test.stopTest();
    
            // Verify the results
            List<Property_Attribute_Update_Units__c> updatedUnits = [
                SELECT Unit_No__c, Unit_Price__c, New_Value__c, Difference__c, Unit_Status__c
                FROM Property_Attribute_Update_Units__c
                WHERE Property_Attribute_Update__c = :pau.Id
            ];
    
            // Check that one unit was processed
            System.assertEquals(1, updatedUnits.size(), 'One unit should have been processed');
    
            // Verify the values have been updated correctly
            Property_Attribute_Update_Units__c updatedUnit = updatedUnits[0];
            System.assertEquals(123, updatedUnit.Unit_Price__c, 'Original Unit Price should match');
            System.assertEquals(-9877.00 , updatedUnit.New_Value__c, 'New Unit Price should reflect the update');
            System.assertEquals(10000, updatedUnit.Difference__c, 'Difference should be calculated correctly');
            System.assertEquals('Sold', updatedUnit.Unit_Status__c, 'Status should remain unchanged');
        }
        }

        @isTest
        static void testBatchApexPAUUpdatePercentIncrease() {
        User u = getTestUser();

        System.runAs(u) {

            // Create test data
            Project__c project = new Project__c(
                Name = 'Test Project',
                Stage__c = 'Completed',
                Country__c = 'India',
                State__c = 'Kerala',
                City__c = 'Kochi',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 1000.00,
                Broker_Commission__c = 3.00
            );
            insert project;
    
            Properties__c properties = new Properties__c(
                Name = 'Test Property',
                Project__c = project.Id,
                Stage__c = 'Completed',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 100
            );
            insert properties;
    
            Country__c testCountry = new Country__c(Name = 'Test Country');
            insert testCountry;
    
            Units__c unit = new Units__c(
                Name = 'Unit 1',
                Status__c = 'Sold',
                //Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 123,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 123
            );
            insert unit;
    
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'PAU 1',
                Project__c = project.Id,
                Properties__c = properties.Id,
                Activity_Type__c = 'Update',
                Update_Field__c = 'Unit Price', 
                Update_Type__c = 'Percentage',
                Update_Factor__c = 'Increase',
                Update_Value__c = 10.00,
                Constant_Figure_picklist__c = 'Custom Constant Figure',
                Constant_Figure_Number__c = 999
            );
            insert pau;
    
            // Start test context
            Test.startTest();
    
            // Execute the batch
            batchApexPAU batchJob = new batchApexPAU(new List<String>{unit.Id}, pau.Id);
            Database.executeBatch(batchJob);
    
            Test.stopTest();
    
            // Verify the results
            List<Property_Attribute_Update_Units__c> updatedUnits = [
                SELECT Unit_No__c, Unit_Price__c, New_Value__c, Difference__c, Unit_Status__c
                FROM Property_Attribute_Update_Units__c
                WHERE Property_Attribute_Update__c = :pau.Id
            ];
    
            // Check that one unit was processed
            System.assertEquals(1, updatedUnits.size(), 'One unit should have been processed');
    
            // Verify the values have been updated correctly
            Property_Attribute_Update_Units__c updatedUnit = updatedUnits[0];
            System.assertEquals(123, updatedUnit.Unit_Price__c, 'Original Unit Price should match');
            System.assertEquals(135.30, updatedUnit.New_Value__c, 'New Unit Price should reflect the update');
            System.assertEquals(12.30 , updatedUnit.Difference__c, 'Difference should be calculated correctly');
            System.assertEquals('Sold', updatedUnit.Unit_Status__c, 'Status should remain unchanged');
        }
        }

        @isTest
        static void testBatchApexPAUUpdatePercentDecrease() {
        User u = getTestUser();

        System.runAs(u) {

            // Create test data
            Project__c project = new Project__c(
                Name = 'Test Project',
                Stage__c = 'Completed',
                Country__c = 'India',
                State__c = 'Kerala',
                City__c = 'Kochi',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 1000.00,
                Broker_Commission__c = 3.00
            );
            insert project;
    
            Properties__c properties = new Properties__c(
                Name = 'Test Property',
                Project__c = project.Id,
                Stage__c = 'Completed',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 100
            );
            insert properties;
    
            Country__c testCountry = new Country__c(Name = 'Test Country');
            insert testCountry;
    
            Units__c unit = new Units__c(
                Name = 'Unit 1',
                Status__c = 'Sold',
                //Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 123,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 123
            );
            insert unit;
    
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'PAU 1',
                Project__c = project.Id,
                Properties__c = properties.Id,
                Activity_Type__c = 'Update',
                Update_Field__c = 'Unit Price', 
                Update_Type__c = 'Percentage',
                Update_Factor__c = 'Decrease',
                Update_Value__c = 10.00,
                Constant_Figure_picklist__c = 'Custom Constant Figure',
                Constant_Figure_Number__c = 999
            );
            insert pau;
    
            // Start test context
            Test.startTest();
    
            // Execute the batch
            batchApexPAU batchJob = new batchApexPAU(new List<String>{unit.Id}, pau.Id);
            Database.executeBatch(batchJob);
    
            Test.stopTest();
    
            // Verify the results
            List<Property_Attribute_Update_Units__c> updatedUnits = [
                SELECT Unit_No__c, Unit_Price__c, New_Value__c, Difference__c, Unit_Status__c
                FROM Property_Attribute_Update_Units__c
                WHERE Property_Attribute_Update__c = :pau.Id
            ];
    
            // Check that one unit was processed
            System.assertEquals(1, updatedUnits.size(), 'One unit should have been processed');
    
            // Verify the values have been updated correctly
            Property_Attribute_Update_Units__c updatedUnit = updatedUnits[0];
            System.assertEquals(123, updatedUnit.Unit_Price__c, 'Original Unit Price should match');
            System.assertEquals(110.70, updatedUnit.New_Value__c, 'New Unit Price should reflect the update');
            System.assertEquals(12.30 , updatedUnit.Difference__c, 'Difference should be calculated correctly');
            System.assertEquals('Sold', updatedUnit.Unit_Status__c, 'Status should remain unchanged');
        }
        }

        @isTest
        static void testBatchApexPAUTotAreaIncrease() {
        User u = getTestUser();

        System.runAs(u) {

            // Create test data
            Project__c project = new Project__c(
                Name = 'Test Project',
                Stage__c = 'Completed',
                Country__c = 'India',
                State__c = 'Kerala',
                City__c = 'Kochi',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 1000.00,
                Broker_Commission__c = 3.00
            );
            insert project;
    
            Properties__c properties = new Properties__c(
                Name = 'Test Property',
                Project__c = project.Id,
                Stage__c = 'Completed',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 100
            );
            insert properties;
    
            Country__c testCountry = new Country__c(Name = 'Test Country');
            insert testCountry;
    
            Units__c unit = new Units__c(
                Name = 'Unit 1',
                Status__c = 'Sold',
                //Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 1000,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 5000
            );
            insert unit;
    
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'PAU 1',
                Project__c = project.Id,
                Properties__c = properties.Id,
                Activity_Type__c = 'Update',
                Update_Field__c = 'Total Area', 
                Update_Type__c = 'Amount',
                Update_Factor__c = 'Increase',
                Update_Value__c = 500.00,
                Constant_Figure_picklist__c = 'Custom Constant Figure',
                Constant_Figure_Number__c = 999
            );
            insert pau;
    
            // Start test context
            Test.startTest();
    
            // Execute the batch
            batchApexPAU batchJob = new batchApexPAU(new List<String>{unit.Id}, pau.Id);
            Database.executeBatch(batchJob);
    
            Test.stopTest();
    
            // Verify the results
            List<Property_Attribute_Update_Units__c> updatedUnits = [
                SELECT Unit_No__c, Unit_Price__c, New_Value__c, Difference__c, Unit_Status__c
                FROM Property_Attribute_Update_Units__c
                WHERE Property_Attribute_Update__c = :pau.Id
            ];
    
            // Check that one unit was processed
            System.assertEquals(1, updatedUnits.size(), 'One unit should have been processed');
    
            // Verify the values have been updated correctly
            Property_Attribute_Update_Units__c updatedUnit = updatedUnits[0];
            System.assertEquals(1000, updatedUnit.Unit_Price__c, 'Original Unit Price should match');
            System.assertEquals(5500.00, updatedUnit.New_Value__c, 'New Unit Price should reflect the update');
            System.assertEquals(500.00 , updatedUnit.Difference__c, 'Difference should be calculated correctly');
            System.assertEquals('Sold', updatedUnit.Unit_Status__c, 'Status should remain unchanged');
        }
        }

        @isTest
        static void testBatchApexPAUTotAreaDecrease() {
        User u = getTestUser();

        System.runAs(u) {

            // Create test data
            Project__c project = new Project__c(
                Name = 'Test Project',
                Stage__c = 'Completed',
                Country__c = 'India',
                State__c = 'Kerala',
                City__c = 'Kochi',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 1000.00,
                Broker_Commission__c = 3.00
            );
            insert project;
    
            Properties__c properties = new Properties__c(
                Name = 'Test Property',
                Project__c = project.Id,
                Stage__c = 'Completed',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 100
            );
            insert properties;
    
            Country__c testCountry = new Country__c(Name = 'Test Country');
            insert testCountry;
    
            Units__c unit = new Units__c(
                Name = 'Unit 1',
                Status__c = 'Sold',
                //Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 1000,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 5000
            );
            insert unit;
    
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'PAU 1',
                Project__c = project.Id,
                Properties__c = properties.Id,
                Activity_Type__c = 'Update',
                Update_Field__c = 'Total Area', 
                Update_Type__c = 'Amount',
                Update_Factor__c = 'Decrease',
                Update_Value__c = 500.00,
                Constant_Figure_picklist__c = 'Custom Constant Figure',
                Constant_Figure_Number__c = 999
            );
            insert pau;
    
            // Start test context
            Test.startTest();
    
            // Execute the batch
            batchApexPAU batchJob = new batchApexPAU(new List<String>{unit.Id}, pau.Id);
            Database.executeBatch(batchJob);
    
            Test.stopTest();
    
            // Verify the results
            List<Property_Attribute_Update_Units__c> updatedUnits = [
                SELECT Unit_No__c, Unit_Price__c, New_Value__c, Difference__c, Unit_Status__c
                FROM Property_Attribute_Update_Units__c
                WHERE Property_Attribute_Update__c = :pau.Id
            ];
    
            // Check that one unit was processed
            System.assertEquals(1, updatedUnits.size(), 'One unit should have been processed');
    
            // Verify the values have been updated correctly
            Property_Attribute_Update_Units__c updatedUnit = updatedUnits[0];
            System.assertEquals(1000, updatedUnit.Unit_Price__c, 'Original Unit Price should match');
            System.assertEquals(4500.00, updatedUnit.New_Value__c, 'New Unit Price should reflect the update');
            System.assertEquals(500.00 , updatedUnit.Difference__c, 'Difference should be calculated correctly');
            System.assertEquals('Sold', updatedUnit.Unit_Status__c, 'Status should remain unchanged');
        }
        }

        @isTest
        static void testBatchApexPAUTotAreaPercentIncrease() {
        User u = getTestUser();

        System.runAs(u) {

            // Create test data
            Project__c project = new Project__c(
                Name = 'Test Project',
                Stage__c = 'Completed',
                Country__c = 'India',
                State__c = 'Kerala',
                City__c = 'Kochi',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 1000.00,
                Broker_Commission__c = 3.00
            );
            insert project;
    
            Properties__c properties = new Properties__c(
                Name = 'Test Property',
                Project__c = project.Id,
                Stage__c = 'Completed',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 100
            );
            insert properties;
    
            Country__c testCountry = new Country__c(Name = 'Test Country');
            insert testCountry;
    
            Units__c unit = new Units__c(
                Name = 'Unit 1',
                Status__c = 'Sold',
                //Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 1000,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 5000
            );
            insert unit;
    
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'PAU 1',
                Project__c = project.Id,
                Properties__c = properties.Id,
                Activity_Type__c = 'Update',
                Update_Field__c = 'Total Area', 
                Update_Type__c = 'Percentage',
                Update_Factor__c = 'Increase',
                Update_Value__c = 5.00,
                Constant_Figure_picklist__c = 'Custom Constant Figure',
                Constant_Figure_Number__c = 999
            );
            insert pau;
    
            // Start test context
            Test.startTest();
    
            // Execute the batch
            batchApexPAU batchJob = new batchApexPAU(new List<String>{unit.Id}, pau.Id);
            Database.executeBatch(batchJob);
    
            Test.stopTest();
    
            // Verify the results
            List<Property_Attribute_Update_Units__c> updatedUnits = [
                SELECT Unit_No__c, Unit_Price__c, New_Value__c, Difference__c, Unit_Status__c
                FROM Property_Attribute_Update_Units__c
                WHERE Property_Attribute_Update__c = :pau.Id
            ];
    
            // Check that one unit was processed
            System.assertEquals(1, updatedUnits.size(), 'One unit should have been processed');
    
            // Verify the values have been updated correctly
            Property_Attribute_Update_Units__c updatedUnit = updatedUnits[0];
            System.assertEquals(1000, updatedUnit.Unit_Price__c, 'Original Unit Price should match');
            System.assertEquals(5250.00, updatedUnit.New_Value__c, 'New Unit Price should reflect the update');
            System.assertEquals(250.00 , updatedUnit.Difference__c, 'Difference should be calculated correctly');
            System.assertEquals('Sold', updatedUnit.Unit_Status__c, 'Status should remain unchanged');
        }
        }

        @isTest
        static void testBatchApexPAUTotAreaPercentDecrease() {
        User u = getTestUser();

        System.runAs(u) {

            // Create test data
            Project__c project = new Project__c(
                Name = 'Test Project',
                Stage__c = 'Completed',
                Country__c = 'India',
                State__c = 'Kerala',
                City__c = 'Kochi',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 1000.00,
                Broker_Commission__c = 3.00
            );
            insert project;
    
            Properties__c properties = new Properties__c(
                Name = 'Test Property',
                Project__c = project.Id,
                Stage__c = 'Completed',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 100
            );
            insert properties;
    
            Country__c testCountry = new Country__c(Name = 'Test Country');
            insert testCountry;
    
            Units__c unit = new Units__c(
                Name = 'Unit 1',
                Status__c = 'Sold',
                //Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 1000,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 5000
            );
            insert unit;
    
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'PAU 1',
                Project__c = project.Id,
                Properties__c = properties.Id,
                Activity_Type__c = 'Update',
                Update_Field__c = 'Total Area', 
                Update_Type__c = 'Percentage',
                Update_Factor__c = 'Decrease',
                Update_Value__c = 5.00,
                Constant_Figure_picklist__c = 'Custom Constant Figure',
                Constant_Figure_Number__c = 999
            );
            insert pau;
    
            // Start test context
            Test.startTest();
    
            // Execute the batch
            batchApexPAU batchJob = new batchApexPAU(new List<String>{unit.Id}, pau.Id);
            Database.executeBatch(batchJob);
    
            Test.stopTest();
    
            // Verify the results
            List<Property_Attribute_Update_Units__c> updatedUnits = [
                SELECT Unit_No__c, Unit_Price__c, New_Value__c, Difference__c, Unit_Status__c
                FROM Property_Attribute_Update_Units__c
                WHERE Property_Attribute_Update__c = :pau.Id
            ];
    
            // Check that one unit was processed
            System.assertEquals(1, updatedUnits.size(), 'One unit should have been processed');
    
            // Verify the values have been updated correctly
            Property_Attribute_Update_Units__c updatedUnit = updatedUnits[0];
            System.assertEquals(1000, updatedUnit.Unit_Price__c, 'Original Unit Price should match');
            System.assertEquals(4750.00, updatedUnit.New_Value__c, 'New Unit Price should reflect the update');
            System.assertEquals(250.00 , updatedUnit.Difference__c, 'Difference should be calculated correctly');
            System.assertEquals('Sold', updatedUnit.Unit_Status__c, 'Status should remain unchanged');
        }
        }
       
        @isTest
        static void testBatchApexPAUBlock() {
        User u = getTestUser();

        System.runAs(u) {

            // Create test data
            Project__c project = new Project__c(
                Name = 'Test Project',
                Stage__c = 'Completed',
                Country__c = 'India',
                State__c = 'Kerala',
                City__c = 'Kochi',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 1000.00,
                Broker_Commission__c = 3.00
            );
            insert project;
    
            Properties__c properties = new Properties__c(
                Name = 'Test Property',
                Project__c = project.Id,
                Stage__c = 'Completed',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 100
            );
            insert properties;
    
            Country__c testCountry = new Country__c(Name = 'Test Country');
            insert testCountry;
    
            Units__c unit = new Units__c(
                Name = 'Unit 1',
                Status__c = 'Available',
                //Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 1000,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 5000
            );
            insert unit;
    
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'PAU 1',
                Project__c = project.Id,
                Properties__c = properties.Id,
                Activity_Type__c = 'Block',
                Blocked_Reason__c = 'Test Blocked Reason'
            );
            insert pau;
    
            // Start test context
            Test.startTest();
    
            // Execute the batch
            batchApexPAU batchJob = new batchApexPAU(new List<String>{unit.Id}, pau.Id);
            Database.executeBatch(batchJob);
    
            Test.stopTest();
    
            // Verify the results
            List<Property_Attribute_Update_Units__c> updatedUnits = [
                SELECT Unit_No__c, Unit_Price__c, New_Value__c, Difference__c, Unit_Status__c
                FROM Property_Attribute_Update_Units__c
                WHERE Property_Attribute_Update__c = :pau.Id
            ];
    
            // Check that one unit was processed
            System.assertEquals(1, updatedUnits.size(), 'One unit should have been processed');
    
            // Verify the values have been updated correctly
            // Property_Attribute_Update_Units__c updatedUnit = updatedUnits[0];
            // System.assertEquals(1000, updatedUnit.Unit_Price__c, 'Original Unit Price should match');
            // System.assertEquals(4750.00, updatedUnit.New_Value__c, 'New Unit Price should reflect the update');
            // System.assertEquals(250.00 , updatedUnit.Difference__c, 'Difference should be calculated correctly');
            // System.assertEquals('Sold', updatedUnit.Unit_Status__c, 'Status should remain unchanged');
        }
        }
                @isTest
        static void testBatchApexPAUUnblock() {
        User u = getTestUser();

        System.runAs(u) {

            // Create test data
            Project__c project = new Project__c(
                Name = 'Test Project',
                Stage__c = 'Completed',
                Country__c = 'India',
                State__c = 'Kerala',
                City__c = 'Kochi',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 1000.00,
                Broker_Commission__c = 3.00
            );
            insert project;
    
            Properties__c properties = new Properties__c(
                Name = 'Test Property',
                Project__c = project.Id,
                Stage__c = 'Completed',
                UOM__c = 'Sq. Meter',
                Total_Area__c = 100
            );
            insert properties;
    
            Country__c testCountry = new Country__c(Name = 'Test Country');
            insert testCountry;
    
            Units__c unit = new Units__c(
                Name = 'Unit 1',
                Status__c = 'Blocked',
                //Country__c = testCountry.Id,
                Project__c = project.Id,
                Properties__c = properties.Id,
                Batch_Handover_Flag__c = false,
                View__c = 'Palm View',
                Type__c = '',
                Current_Selling_Price__c = 123,
                Unit_Price__c = 1000,
                UOM__c = 'Sq. Meter',
                Total_Area__c = 5000
            );
            insert unit;
    
            Property_Attribute_Update__c pau = new Property_Attribute_Update__c(
                Name = 'PAU 1',
                Project__c = project.Id,
                Properties__c = properties.Id,
                Activity_Type__c = 'Unblock',
                Unblock_Reason__c = 'Test Unblock Reason'
            );
            insert pau;
    
            // Start test context
            Test.startTest();
    
            // Execute the batch
            batchApexPAU batchJob = new batchApexPAU(new List<String>{unit.Id}, pau.Id);
            Database.executeBatch(batchJob);
    
            Test.stopTest();
    
            // Verify the results
            List<Property_Attribute_Update_Units__c> updatedUnits = [
                SELECT Unit_No__c, Unit_Price__c, New_Value__c, Difference__c, Unit_Status__c
                FROM Property_Attribute_Update_Units__c
                WHERE Property_Attribute_Update__c = :pau.Id
            ];
    
            // Check that one unit was processed
            System.assertEquals(1, updatedUnits.size(), 'One unit should have been processed');
    
            // Verify the values have been updated correctly
            // Property_Attribute_Update_Units__c updatedUnit = updatedUnits[0];
            // System.assertEquals(1000, updatedUnit.Unit_Price__c, 'Original Unit Price should match');
            // System.assertEquals(4750.00, updatedUnit.New_Value__c, 'New Unit Price should reflect the update');
            // System.assertEquals(250.00 , updatedUnit.Difference__c, 'Difference should be calculated correctly');
            // System.assertEquals('Sold', updatedUnit.Unit_Status__c, 'Status should remain unchanged');
        }
        }
}