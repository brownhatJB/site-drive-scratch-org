/**
* @module            : Real_Estate_Module
* @description       : 
* @namespace         : 
* @author            : SREERAM.R
* @group             : 
* @last modified on  : 12-15-2025
* @last modified by  : SREERAM.R
**/
public with sharing class ReceiptTriggerTypePayableConfirmed implements TriggerAction.BeforeUpdate{
    public void beforeUpdate(
        List<Receipt__c> newReceipts,
        List<Receipt__c> oldReceipts
    ) {/*
        Map<Id,Receipt__c> oldReceiptsMap = new Map<Id,Receipt__c>();
        for(Receipt__c receipt : oldReceipts){
            oldReceiptsMap.put(receipt.Id,receipt);
        }
        SObject oldReceipt = new Receipt__c();
        List<Receipt__c> receiptsConfirmedPayable = new List<Receipt__c>();
        List<Id> payableIds = new List<Id>();
        for (Receipt__c receipt : newReceipts) {
            oldReceipt = oldReceiptsMap.get(receipt.Id);
            if (
                receipt.Payables__c != null &&
                receipt.Status_Reason__c == 'Confirmed' &&
                oldReceipt.get('Status_Reason__c') != 'Confirmed'
            ) {
                receiptsConfirmedPayable.add(receipt);
                payableIds.add(receipt.Payables__c);
            }
        }
        List<Payables__c> payables = [
            SELECT Id, Amount__c, Paid__c
            FROM Payables__c
            WHERE Id IN :payableIds
        ];
        map<Id, Payables__c> payableMap = new Map<Id, Payables__c>();
        for (Payables__c payable : payables) {
            if (!payableMap.containsKey(payable.Id)) {
                payableMap.put(payable.Id, payable);
            }
        }
        for (Receipt__c receipt : receiptsConfirmedPayable) {
            Payables__c payable = new Payables__c();
            payable = payableMap.get(receipt.Payables__c);
            receipt.Amount__c = (payable.Amount__c - payable.Paid__c);
        }*/
    }
}