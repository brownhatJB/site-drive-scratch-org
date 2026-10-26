/**
 * @module            : Real_Estate_Module
 * @description       : get properties
 * @namespace         :
 * @author            : SREERAM.R
 * @group             : Unit Search
 * @last modified on  : 06-10-2024
 * @last modified by  : SREERAM.R
 **/
public with sharing class GetPropertyRecords {
  /**
   * @description get properties
   * @return properties return all properties
   */
  @AuraEnabled(cacheable=true)
  public static List<Properties__c> getproperties() {
    List<Properties__c> properties = new List<Properties__c>();
      properties = [
        SELECT Name
        FROM Properties__c 
        WITH USER_MODE
      ];
    return properties;
  }
}