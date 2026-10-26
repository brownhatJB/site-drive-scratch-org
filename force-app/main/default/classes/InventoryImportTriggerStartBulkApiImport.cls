/**
 * @module            : Real_Estate_Module
 * @description       :
 * @namespace         :
 * @author            : SREERAM.R
 * @group             :
 * @last modified on  : 12-15-2025
 * @last modified by  : SREERAM.R
 **/
public with sharing class InventoryImportTriggerStartBulkApiImport implements TriggerAction.AfterUpdate {
  public void afterUpdate(
    List<Inventory_Import__c> newInventoryImports,
    List<Inventory_Import__c> oldInventoryImports
  ) {
    Map<ID, Inventory_Import__c> oldInventoryImportsMap = new Map<ID, Inventory_Import__c>();
    for (Inventory_Import__c inventoryImport : oldInventoryImports) {
      oldInventoryImportsMap.put(inventoryImport.Id, inventoryImport);
    }
    List<Inventory_Import__c> bulkApiImports = new List<Inventory_Import__c>();
    for (Inventory_Import__c inventoryImport : newInventoryImports) {
      SObject OldInventoryImportVar = new Inventory_Import__c();
      OldInventoryImportVar = oldInventoryImportsMap.get(inventoryImport.Id);
      if (
        inventoryImport.Start_Inventory_Import_Flag__c == true &&
        OldInventoryImportVar.get('Start_Inventory_Import_Flag__c') != true
      ) {
        bulkApiImports.add(inventoryImport);
      }
    }
    for (Inventory_Import__c inventoryImport : bulkApiImports) {
      BulkApiUploader.uploadCsvWithBulkApi(
        inventoryImport.ContentDocumentId__c,
        inventoryImport.Object_Api_Name__c,
        inventoryImport.Type__c
      );
    }
  }
}