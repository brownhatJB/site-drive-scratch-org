/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 12-15-2025
 * @last modified by  : SREERAM.R
 **/
public with sharing class PayableTriggerProcessWaiver implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Payables__c> newPayables,
    List<Payables__c> oldPayables
  ) {
    Map<Id, Payables__c> oldPayablesMap = new Map<Id, Payables__c>(oldPayables);
    for (Payables__c payable : oldPayables) {
      oldPayablesMap.put(payable.Id, payable);
    }
    SObject oldPayable = new Payables__c();
    List<Payables__c> payableWaiverRecords = new List<Payables__c>();
    for (Payables__c varPayable : newPayables) {
      oldPayable = oldPayablesMap.get(varPayable.Id);
      if (varPayable.process_waiver_flag__c == true) {
        payableWaiverRecords.add(varPayable);
      }
    }
    if (payableWaiverRecords != null && payableWaiverRecords.size() > 0) {
      payableProcessWaiverHelper.payableWaiverMethod(payableWaiverRecords);
    }
  }
}