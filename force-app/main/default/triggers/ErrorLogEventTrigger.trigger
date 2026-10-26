/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-24-2026
 * @last modified by  : SREERAM.R
**/
trigger ErrorLogEventTrigger on Error_Log__e(
  after insert
) {
  new MetadataTriggerHandler().run();
}