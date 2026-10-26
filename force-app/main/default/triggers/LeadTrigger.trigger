/**
 * @module             : Real_Estate_Module
 * @description        : Apex trigger to handle Lead operations using a trigger framework.
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : Lead Trigger
 * @last modified on   : 12-16-2025
 * @last modified by   : SREERAM.R
**/
trigger LeadTrigger on Lead (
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