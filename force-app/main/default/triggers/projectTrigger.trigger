/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Project operations using a trigger
 * @namespace          : 
 * @author             : Jouhar C
 * @last modified on   : 30-09-2026
 * @last modified by   : Jouhar C
**/

trigger projectTrigger on Project__c (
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