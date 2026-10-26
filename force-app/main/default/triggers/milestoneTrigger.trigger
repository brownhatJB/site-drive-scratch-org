/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Milestone operations using a trigger framework.
 * @namespace          :
 * @author             : SREERAM.R
 * @group              : Milestone
 * @last modified on   : 12-16-2025
 * @last modified by   : SREERAM.R
 **/
trigger milestoneTrigger on Milestone__c(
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