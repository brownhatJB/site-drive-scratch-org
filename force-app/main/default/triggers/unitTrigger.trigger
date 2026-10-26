/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Units operations using a trigger
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Units
 * @last modified on   : 12-16-2025
 * @last modified by   : SREERAM.R
**/
trigger unitTrigger on Units__c(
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