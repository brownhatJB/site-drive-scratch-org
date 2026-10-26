/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 12-15-2025
 * @last modified by  : SREERAM.R
 **/
public with sharing class ReceiptTriggerAmountDistributed implements TriggerAction.BeforeUpdate{
  public void beforeUpdate(
    List<Receipt__c> newReceipts,
    List<Receipt__c> oldReceipts
  ) {
    Map<Id,Receipt__c> oldReceiptsMap = new Map<Id,Receipt__c>();
    for(Receipt__c receipt : oldReceipts){
        oldReceiptsMap.put(receipt.Id,receipt);
    }
    SObject oldReceipt = new Receipt__c();
    List<Receipt__c> receiptsConfirmed = new List<Receipt__c>();
    for (Receipt__c receipt : newReceipts) {
      oldReceipt = oldReceiptsMap.get(receipt.Id);
      if (
        receipt.Amount__c == receipt.Distributed_Amount__c &&
        oldReceipt.get('Distributed_Amount__c') !=
        receipt.Distributed_Amount__c &&
        receipt.Distributed_Amount__c != 0 &&
        receipt.Status_Reason__c != 'Received'
      ) {
        receiptsConfirmed.add(receipt);
      }
    }
    for (Receipt__c receipt : receiptsConfirmed) {
      receipt.Distribution_Completed__c = 'Yes';
      receipt.Payment_Date__c = System.Today();
      receipt.Status_Reason__c = 'Received';
    }
  }
}