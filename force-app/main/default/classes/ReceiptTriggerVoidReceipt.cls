/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 12-15-2025
 * @last modified by  : SREERAM.R
**/
public with sharing class ReceiptTriggerVoidReceipt implements TriggerAction.AfterUpdate{
  public void afterUpdate(
    List<Receipt__c> newReceipts,
    List<Receipt__c> oldReceipts
  ) {
      
    Map<Id, Receipt__c> oldReceiptsMap = new Map<Id, Receipt__c>();
    for (Receipt__c receipt : oldReceipts) {
      oldReceiptsMap.put(receipt.Id, receipt);
    }
    SObject oldReceipt = new Receipt__c();
    List<Receipt__c> voidReceipt = new List<Receipt__c>();
    List<Id> receiptIds = new List<Id>();
    for (Receipt__c receipt : newReceipts) {
      oldReceipt = oldReceiptsMap.get(receipt.Id);
      if (
        receipt.Void_flag__c == true &&
        oldReceipt.get('Void_flag__c') != true
      ) {
        voidReceipt.add(receipt);
        receiptIds.add(receipt.Id);
      }
    }
    system.debug('voidReceipt : ' + voidReceipt);
    system.debug('receiptIds : ' + receiptIds);
    List<Cheque__c> cheques = [
      SELECT Id, Receipt__c
      FROM Cheque__c
      WHERE
        Receipt__c IN :receiptIds
        AND (Status__c = 'PDC'
        OR Status__c = 'CDC'
        OR Status__c = 'Cleared')
    ];
    List<Cheque__c> voidCheques = new List<Cheque__c>();
    for (Cheque__c cheque : cheques) {
      Cheque__c voidCheque = new Cheque__c();
      voidCheque.Id = cheque.Id;
      voidCheque.Status__c = 'Void';
      voidCheques.add(voidCheque);
    }
    system.debug('cheques : ' + cheques);
    system.debug('voidCheques : ' + voidCheques);
    List<receipt_distributions__c> receiptDistributions = [
      SELECT Id, Amount__c, Payment_Plan_Item__c, Receipt__c
      FROM receipt_distributions__c
      WHERE Receipt__c IN :receiptIds AND Status__c = 'Active'
    ];
    List<receipt_distributions__c> voidReceiptDistributions = new List<receipt_distributions__c>();
    map<Id, Decimal> ppiAmountMap = new Map<Id, Decimal>();
    Set<Id> ppiIds = new Set<Id>();
    for (receipt_distributions__c receiptDistribution : receiptDistributions) {
      receipt_distributions__c voidreceiptDistribution = new receipt_distributions__c();
      voidreceiptDistribution.Id = receiptDistribution.Id;
      voidreceiptDistribution.Status__c = 'Void';
      voidReceiptDistributions.add(voidreceiptDistribution);
      ppiIds.add(receiptDistribution.Payment_Plan_Item__c);
      if (!ppiAmountMap.containsKey(receiptDistribution.Payment_Plan_Item__c)) {
        ppiAmountMap.put(
          receiptDistribution.Payment_Plan_Item__c,
          receiptDistribution.Amount__c
        );
      } else {
        decimal amount =
          ppiAmountMap.get(receiptDistribution.Payment_Plan_Item__c) +
          receiptDistribution.Amount__c;
        ppiAmountMap.put(receiptDistribution.Payment_Plan_Item__c, amount);
      }
    }
    system.debug('receiptDistributions : ' + receiptDistributions);
    system.debug('voidReceiptDistributions : ' + voidReceiptDistributions);
    system.debug('ppiAmountMap : ' + ppiAmountMap);
    List<Payment_Plan_Item__c> paymentPlanItems = [
      SELECT Id, Received_Amount__c
      FROM Payment_Plan_Item__c
      WHERE Id IN :ppiIds
    ];
    List<Payment_Plan_Item__c> updatePaymentPlanItems = new List<Payment_Plan_Item__c>();
    for (Payment_Plan_Item__c ppi : paymentPlanItems) {
      Payment_Plan_Item__c paymentPlanItem = new Payment_Plan_Item__c();
      if(ppiAmountMap.containsKey(ppi.Id)){
        ppi.Received_Amount__c = ppi.Received_Amount__c - ppiAmountMap.get(ppi.Id);}
      paymentPlanItem.Id = ppi.Id;
      paymentPlanItem.Payment_Completed__c = 'No';
      paymentPlanItem.Status__c = 'Partially Received';
      paymentPlanItem.Payment_Received__c = 'No';
      updatePaymentPlanItems.add(paymentPlanItem);
    }
    SavePoint sp = Database.setSavePoint();
    try {
      if (voidCheques != null && voidCheques.size() > 0) {
        update voidCheques;
      }
      if (
        voidReceiptDistributions != null &&
        voidReceiptDistributions.size() > 0
      ) {
        update voidReceiptDistributions;
      }
      if (updatePaymentPlanItems != null && updatePaymentPlanItems.size() > 0) {
        update updatePaymentPlanItems;
      }
    } catch (DMLException e) {
      Database.rollback(sp);
      throw e;
    }
  }
}