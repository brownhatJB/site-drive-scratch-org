/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : Nisha Tony
 * @group              : 
 * @last modified on   : 12-15-2025
 * @last modified by   : Nisha Tony
 * @last modification  : 
**/
public with sharing class PayableProcessWaiverHelper {
  // Static flag to prevent recursion
  private static Boolean isProcessing = false;

  public payableProcessWaiverHelper() {
    system.debug('Inside payableProcessWaiverHelper constructor');
  }

  public static void payableWaiverMethod(
    List<Payables__c> payableWaiverRecords
  ) {
    // Check if already processing to prevent recursion
    if (isProcessing) {
      return;
    }

    try {
      // Set flag to true to indicate processing
      isProcessing = true;

      system.debug('Inside payableProcessWaiverHelper.payableWaiverMethod');
      List<Id> payableIds = new List<Id>();

      //Create lists for ppi and receipt to store the updated values
      List<Payment_Plan_Item__c> ppiToUpdate = new List<Payment_Plan_Item__c>();
      List<Receipt__c> rctToUpdate = new List<Receipt__c>();
      List<Payables__c> PayablesToUpdate = new List<Payables__c>();

      // Declare maps to store fields of the current Payment_Plan_Item__c and Receipt__c records outside the loop
      Map<Id, Payment_Plan_Item__c> currentppiMap = new Map<Id, Payment_Plan_Item__c>();
      Map<Id, Receipt__c> currentreceiptMap = new Map<Id, Receipt__c>();

      //Pass through payable record to get current ppi and current receipt
      for (Payables__c payable : payableWaiverRecords) {
        //Pass the current PPI Id and Receipt Id to the currentppiMap and currentreceiptMap respectively

        currentppiMap.put(payable.Payment_Plan_Item__c, null);
        currentreceiptMap.put(payable.Receipt__c, null);
      }
      //  Query the current Payment_Plan_Item__c field values which are required and store it into th map
      currentppiMap.putAll(
        [
          SELECT
            Id,
            Amount_before_discount__c,
            Discount__c,
            Tax_Amount__c,
            Total_Amount_Excluding_Tax__c,
            Tax_Percentage__c,
            Amount__c,
            Received_Amount__c
            
          FROM Payment_Plan_Item__c
          WHERE Id IN :currentppiMap.keySet()
        ]
      );

      //  Query the current Receipt__c field values which are required and store it into the map
      currentreceiptMap.putAll(
        [
          SELECT Id, Amount__c,Distributed_Amount__c,Refunded_Amount__c,Status_Reason__c
          FROM Receipt__c
          WHERE Id IN :currentreceiptMap.keySet()
        ]
      );

      //Loop trough the payable record
      for (Payables__c payable : payableWaiverRecords) {
        //Store the IDs of current ppi record and Receipt record in currentppi and currentreceipt vaiables
        Payment_Plan_Item__c currentppi = currentppiMap.get(
          payable.Payment_Plan_Item__c
        );
        Receipt__c currentreceipt = currentreceiptMap.get(payable.Receipt__c);
        Payables__c currentpayable = new Payables__c(Id = payable.Id);

        //Check if currentppi is not null and payable type is Credit Memo
        if (currentppi != null && payable.Type__c == 'Credit Memo') {
          Payment_Plan_Item__c ppi = new Payment_Plan_Item__c(
            Id = payable.Payment_Plan_Item__c
          );

          if (payable.Waiver_Mode__c == 'Full') {
            //Assign the values to update payment plan item
            ppi.Discount__c = currentppi.Amount__c;
            ppi.Received_Amount__c = currentppi.Amount__c;
   
            // update current payable record
            currentpayable.Amount__c = currentppi.Amount__c;
            currentpayable.Status__c = 'Applied';
            PayablesToUpdate.add(currentpayable);
          } else if (payable.Waiver_Mode__c == 'Partial') {
            //Assign the values to update payment plan item
      
            ppi.Discount__c = payable.Amount__c;
            ppi.Received_Amount__c = payable.Amount__c;
           
            // update current payable record values

            currentpayable.Paid__c = payable.Amount__c;
            currentpayable.Status__c = 'Applied';
            PayablesToUpdate.add(currentpayable);
          }
          ppiToUpdate.add(ppi);
        } else if (
          currentreceipt != null &&
          payable.Type__c == 'Receipt Refund'
        ) {
          Receipt__c rct = new Receipt__c(Id = payable.Receipt__c);

          if (payable.Waiver_Mode__c == 'Full') {
            //Assign the values to update receipt
            
            rct.Refunded_Amount__c = currentreceipt.Amount__c;
            rct.Status_Reason__c= 'Refunded';
            // update current payable record values
            currentpayable.Paid__c = currentreceipt.Amount__c;
            currentpayable.Amount__c = currentreceipt.Amount__c;
            currentpayable.Status__c = 'Applied';
            PayablesToUpdate.add(currentpayable);
          } else if (payable.Waiver_Mode__c == 'Partial') {
            //Assign the values to update receipt
          
            rct.Refunded_Amount__c = payable.Amount__c;
            rct.Status_Reason__c= 'Refunded';
            // update current payable record values
            currentpayable.Paid__c = payable.Amount__c;
            currentpayable.Status__c = 'Applied';
            PayablesToUpdate.add(currentpayable);
          }
          rctToUpdate.add(rct);
        }
      }

      if (!ppiToUpdate.isEmpty()) {
        update ppiToUpdate;
      }
      if (!rctToUpdate.isEmpty()) {
        update rctToUpdate;
      }

      if (!PayablesToUpdate.isEmpty()) {
        update PayablesToUpdate;
      }
    } finally {
      // Reset flag to false after processing
      isProcessing = false;
    }
  }
}