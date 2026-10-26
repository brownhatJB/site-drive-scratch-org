/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Properties operations using a trigger
 * @namespace          : 
 * @author             : Jouhar C
 * @last modified on   : 30-09-2026
 * @last modified by   : Jouhar C
**/

trigger PropertiesTrigger on pflexmet__Properties__c (
    before insert, 
    before update, 
    before delete, 
    after insert, 
    after update, 
    after delete, 
    after undelete
) {
    new MetadataTriggerHandler().run();
}