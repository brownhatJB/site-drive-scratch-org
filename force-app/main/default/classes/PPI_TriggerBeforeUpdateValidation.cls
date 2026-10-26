/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 12-15-2025
 * @last modified by  : SREERAM.R
**/
public with sharing class PPI_TriggerBeforeUpdateValidation implements TriggerAction.BeforeUpdate{
  public void beforeUpdate(
    List<Payment_Plan_Item__c> newPaymentPlanItems,
    List<Payment_Plan_Item__c> oldPaymentPlanItems
  ) {
    try {
      Map<Payment_Plan_Item__c, Id> ppiReceivableItemMap = new Map<Payment_Plan_Item__c, Id>();
      Set<Id> receivableItemIds = new Set<Id>();
      for (Payment_Plan_Item__c ppi : newPaymentPlanItems) {
        ppiReceivableItemMap.put(ppi, ppi.Receivable_Item__c);
        receivableItemIds.add(ppi.Receivable_Item__c);
      }
      List<Payment_Plan_Item__c> allPaymentPlanItems = [
        SELECT Id, Proposed__c, Receivable_Item__c
        FROM Payment_Plan_Item__c
        WHERE Receivable_Item__c IN :receivableItemIds
      ];
      Map<Id, Set<Payment_Plan_Item__c>> receivableItemPPIsMap = new Map<Id, Set<Payment_Plan_Item__c>>();
      for (
        Payment_Plan_Item__c paymentPlanItem : ppiReceivableItemMap.KeySet()
      ) {
        Id keyValue = ppiReceivableItemMap.get(paymentPlanItem);
        if (!receivableItemPPIsMap.containsKey(keyValue)) {
          Payment_Plan_Item__c newPPI = paymentPlanItem;
          Set<Payment_Plan_Item__c> relatedPaymentPlanItems = new Set<Payment_Plan_Item__c>();
          for (Payment_Plan_Item__c PPI : allPaymentPlanItems) {
            if (paymentPlanItem.Receivable_Item__c == PPI.Receivable_Item__c) {
              if (newPPI.Id != PPI.Id) {
                relatedPaymentPlanItems.add(PPI);
              } else {
                relatedPaymentPlanItems.add(newPPI);
              }
            }
          }
          receivableItemPPIsMap.put(keyValue, relatedPaymentPlanItems);
        }
      }
      percentageValidation(receivableItemPPIsMap);
    } catch (QueryException e) {
      System.debug('Query Exception: ' + e.getMessage());
    } catch (Exception e) {
      System.debug('An exception occurred: ' + e.getMessage());
    }
  }

  private static void percentageValidation(
    Map<Id, Set<Payment_Plan_Item__c>> receivableItemPPIsMap
  ) {
    try {
      for (Id receivableItemId : receivableItemPPIsMap.KeySet()) {
        Set<Payment_Plan_Item__c> ppiItems = new Set<Payment_Plan_Item__c>();
        ppiItems = receivableItemPPIsMap.get(receivableItemId);
        Decimal totalPercentage = 0;
        for (Payment_Plan_Item__c ppiItem : ppiItems) {
          totalPercentage += ppiItem.Proposed__c;
          system.debug(totalPercentage);
          if (totalPercentage > 100) {
            ApexPages.addMessage(
              new ApexPages.Message(
                ApexPages.Severity.ERROR,
                'Custom error message'
              )
            );
            ppiItem.Id.addError('Total percentage exceeds 100%');
          }
        }
      }
    } catch (Exception e) {
      System.debug('An exception occurred: ' + e.getMessage());
    }
  }
}