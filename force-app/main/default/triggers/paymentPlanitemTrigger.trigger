/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Payment Plan Item operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Payment Plan Item
 * @last modified on   : 12-16-2025
 * @last modified by   : SREERAM.R
**/
trigger paymentPlanitemTrigger on Payment_Plan_Item__c(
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