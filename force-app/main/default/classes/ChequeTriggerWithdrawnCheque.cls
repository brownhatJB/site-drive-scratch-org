/**
* @module            : Real_Estate_Module
* @description       : 
* @namespace         : 
* @author            : SREERAM.R
* @group             : 
* @last modified on  : 12-15-2025
* @last modified by  : SREERAM.R
**/
public with sharing class ChequeTriggerWithdrawnCheque implements TriggerAction.AfterUpdate {
    public void afterUpdate(
        List<Cheque__c> newCheques,
        List<Cheque__c> oldCheques
    ) {
        system.debug ('inside ChequeTriggerWithdrawnCheque');
        system.debug ('new cheque passed: '+newCheques);
        system.debug ('old cheque passed: '+oldCheques);
        
        Map<ID, Cheque__c> oldChequesMap = new Map<ID, Cheque__c>();
        for (Cheque__c cheque : oldCheques) {
            oldChequesMap.put(cheque.Id, cheque);
        }
        SObject oldCheque = new Cheque__c();
        List<Cheque__c> bouncedCheques = new List<Cheque__c>();
        List<Id> bouncedChequeIds = new List<Id>();
        List<Id> receiptIds = new List<Id>();
        for (Cheque__c newCheque : newCheques) {
            oldCheque = oldChequesMap.get(newCheque.Id);
            if (
                newCheque.chequeWithdrawnFlag__c == true &&
                oldCheque.get('chequeWithdrawnFlag__c') != true
            ) {
                bouncedCheques.add(newCheque);
                bouncedChequeIds.add(newCheque.Id);
                receiptIds.add(newCheque.Receipt__c);
            }
        }
        if (bouncedCheques != null && bouncedCheques.size() > 0) {
            withdrawnCheques(bouncedCheques, bouncedChequeIds, receiptIds);
        }
    }
    
    private void withdrawnCheques(
        List<Cheque__c> bouncedCheques,
        List<Id> bouncedChequeIds,
        List<Id> receiptIds
    ) {
        system.debug('Inside chequeTriggerHelper.bouncedCheques');
        map<Id, List<decimal>> receiptChequeAmountMap = new Map<Id, List<decimal>>();
        for (Cheque__c bouncedCheque : bouncedCheques) {
            if (!receiptChequeAmountMap.containsKey(bouncedCheque.Receipt__c)) {
                receiptChequeAmountMap.put(
                    bouncedCheque.Receipt__c,
                    new List<decimal>()
                );
            }
            receiptChequeAmountMap.get(bouncedCheque.Receipt__c)
                .add(bouncedCheque.Amount__c);
        }
        system.debug('Inside chequeTriggerHelper.bouncedCheques');
        List<Receipt__c> receipts = [
            SELECT Id, Amount__c, Distributed_Amount__c
            FROM Receipt__c
            WHERE Id IN :receiptIds
        ];
        system.debug('Receipts : ' + receipts);
        List<receipt_distributions__c> receiptDistributions = [
            SELECT Id, Amount__c, Cheque__c, Payment_Plan_Item__c, Receipt__c
            FROM receipt_distributions__c
            WHERE Cheque__c IN :bouncedChequeIds AND Status__c != 'Void'
        ];
        system.debug('Receipt Distributions : ' + receiptDistributions);
        List<receipt_distributions__c> voidReceiptDistributions = new List<receipt_distributions__c>();
        Set<Id> ppiIds = new Set<Id>();
        map<Id, List<Decimal>> ppiIdDistributedAmountsMap = new Map<Id, List<Decimal>>();
        map<Id, List<Decimal>> receiptIdDistributedAmountsMap = new Map<Id, List<Decimal>>();
        if (receiptDistributions != null && receiptDistributions.size() > 0) {
            for (
                receipt_distributions__c receiptDistribution : receiptDistributions
            ) {
                receipt_distributions__c voidReceiptDistribution = new receipt_distributions__c();
                voidReceiptDistribution.Id = receiptDistribution.Id;
                voidReceiptDistribution.Status__c = 'Cancelled';
                voidReceiptDistributions.add(voidReceiptDistribution);
                ppiIds.add(receiptDistribution.Payment_Plan_Item__c);
                if (
                    !ppiIdDistributedAmountsMap.containsKey(
                        receiptDistribution.Payment_Plan_Item__c
                    )
                ) {
                    ppiIdDistributedAmountsMap.put(
                        receiptDistribution.Payment_Plan_Item__c,
                        new List<Decimal>()
                    );
                }
                ppiIdDistributedAmountsMap.get(receiptDistribution.Payment_Plan_Item__c)
                    .add(receiptDistribution.Amount__c);
                if (
                    !receiptIdDistributedAmountsMap.containsKey(
                        receiptDistribution.Receipt__c
                    )
                ) {
                    receiptIdDistributedAmountsMap.put(
                        receiptDistribution.Receipt__c,
                        new List<Decimal>()
                    );
                }
                receiptIdDistributedAmountsMap.get(receiptDistribution.Receipt__c)
                    .add(receiptDistribution.Amount__c);
            }
            system.debug('PPI id ' + ppiIds);
            system.debug(
                'PPI and distributed amount map ' + ppiIdDistributedAmountsMap
            );
            system.debug(
                'Receipt and distributed amount map ' + receiptIdDistributedAmountsMap
            );
        }
        map<Id, Decimal> receiptAmountMap = new Map<Id, Decimal>();
        if (receiptChequeAmountMap != null && receiptChequeAmountMap.size() > 0) {
            for (Id receiptId : receiptChequeAmountMap.keySet()) {
                List<Decimal> distributedAmounts = new List<Decimal>();
                distributedAmounts = receiptChequeAmountMap.get(receiptId);
                decimal totalDistributedAmount = 0;
                for (decimal distributedAmount : distributedAmounts) {
                    totalDistributedAmount += distributedAmount;
                }
                receiptAmountMap.put(receiptId, totalDistributedAmount);
            }
            system.debug('receiptAmountMap : ' + receiptAmountMap);
        }
        map<Id, Decimal> ppiIdDistributedAmountMap = new Map<Id, Decimal>();
        if (
            ppiIdDistributedAmountsMap != null &&
            ppiIdDistributedAmountsMap.size() > 0
        ) {
            system.debug(
                'ppiIdDistributedAmountsMap : ' + ppiIdDistributedAmountsMap
            );
            for (Id ppiId : ppiIdDistributedAmountsMap.keySet()) {
                List<Decimal> distributedAmounts = new List<Decimal>();
                distributedAmounts = ppiIdDistributedAmountsMap.get(ppiId);
                decimal totalDistributedAmount = 0;
                for (decimal distributedAmount : distributedAmounts) {
                    totalDistributedAmount += distributedAmount;
                }
                ppiIdDistributedAmountMap.put(ppiId, totalDistributedAmount);
            }
            system.debug('ppiIdDistributedAmountMap : ' + ppiIdDistributedAmountMap);
        }
        map<Id, Decimal> receiptIdDistributedAmountMap = new Map<Id, Decimal>();
        if (
            receiptIdDistributedAmountsMap != null &&
            receiptIdDistributedAmountsMap.size() > 0
        ) {
            for (Id receiptId : receiptIdDistributedAmountsMap.keySet()) {
                List<Decimal> distributedAmounts = new List<Decimal>();
                distributedAmounts = receiptIdDistributedAmountsMap.get(receiptId);
                decimal totalDistributedAmount = 0;
                for (decimal distributedAmount : distributedAmounts) {
                    totalDistributedAmount += distributedAmount;
                }
                receiptIdDistributedAmountMap.put(receiptId, totalDistributedAmount);
            }
            system.debug(
                'receiptIdDistributedAmountMap : ' + receiptIdDistributedAmountMap
            );
        }
        List<Receipt__c> receiptsForUpdate = new List<Receipt__c>();
        if (receipts != null && receipts.size() > 0) {
            for (Receipt__c receipt : receipts) {
                Receipt__c receiptForUpdate = new Receipt__c();
                receiptForUpdate.Id = receipt.Id;
                if (receiptIdDistributedAmountMap.containsKey(receipt.Id)) {
                    decimal totalDistributedAmount = receiptIdDistributedAmountMap.get(
                        receipt.Id
                    );
                    receiptForUpdate.Distribution_Completed__c = 'No';
                    receiptForUpdate.Status_Reason__c = 'Expected';
                    receiptForUpdate.Distributed_Amount__c =
                        receipt.Distributed_Amount__c - totalDistributedAmount;
                }
                if (receiptAmountMap.get(receipt.Id) != null) {
                    decimal totalChequeAmount = receiptAmountMap.get(receipt.Id);
                    receiptForUpdate.Amount__c = receipt.Amount__c - totalChequeAmount;
                    receiptsForUpdate.add(receiptForUpdate);
                }
            }
        }
        List<Payment_Plan_Item__c> paymentPlanItems = [
            SELECT Id, Received_Amount__c
            FROM Payment_Plan_Item__c
            WHERE ID IN :ppiIds
        ];
        List<Payment_Plan_Item__c> paymentPlanItemsForUpdate = new List<Payment_Plan_Item__c>();
        if (paymentPlanItems != null && paymentPlanItems.size() > 0) {
            for (Payment_Plan_Item__c paymentPlanItem : paymentPlanItems) {
                if (ppiIdDistributedAmountMap.get(paymentPlanItem.Id) != null) {
                    decimal totalDistributedAmount = ppiIdDistributedAmountMap.get(
                        paymentPlanItem.Id
                    );
                    Payment_Plan_Item__c paymentPlanItemForUpdate = new Payment_Plan_Item__c();
                    paymentPlanItemForUpdate.Id = paymentPlanItem.Id;
                    paymentPlanItemForUpdate.Received_Amount__c =
                        paymentPlanItem.Received_Amount__c - totalDistributedAmount;
                    paymentPlanItemForUpdate.Payment_Completed__c = 'No';
                    
                    //Changed the logic for Status change 
                    //paymentPlanItemForUpdate.Status__c = 'Partially Received';
                    paymentPlanItemForUpdate.Status__c = paymentPlanItemForUpdate.Received_Amount__c > 0
                        ? 'Partially Received'
                        : 'Invoiced';
                    paymentPlanItemForUpdate.Payment_Received__c = 'No';
                    paymentPlanItemsForUpdate.add(paymentPlanItemForUpdate);
                }
            }
        }
        SavePoint sp = Database.setSavePoint();
        try {
            update voidReceiptDistributions;
            update receiptsForUpdate;
            update paymentPlanItemsForUpdate;
        } catch (Exception e) {
            Database.rollback(sp);
            throw e;
        }
    }
}