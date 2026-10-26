/**
 * @module            : Real_Estate_Module
 * @description       : test class for GetPropertyRecords
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Unit Search
 * @last modified on  : 06-10-2024
 * @last modified by  : SREERAM.R
 **/
@IsTest
public with sharing class GetPropertyRecordsTest {
  @TestSetup
  static void makeData() {
    // Create project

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

    // Create property

    Properties__c properties = new Properties__c(
      Name = 'Test Property',
      Project__c = project.Id,
      Stage__c = 'Completed',
      UOM__c = 'Sq. Meter',
      Total_Area__c = 100
    );
    insert properties;
  }
  @IsTest
  static void testGetProperties() {
    Test.startTest();
    List<Properties__c> properties = GetPropertyRecords.getproperties();

    System.assertEquals(
      1,
      properties.size(),
      'Only 1 property is expected to be returned'
    );
    Test.stopTest();
  }
}