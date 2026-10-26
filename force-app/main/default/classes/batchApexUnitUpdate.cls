/**
 * @module             : Real_Estate_Module
 * @description        : 
 * @namespace          : 
 * @author             : SREERAM.R
 * @group              : 
 * @last modified on   : 05-18-2024
 * @last modified by   : SREERAM.R
 * @last modification  : 
**/
public with sharing class batchApexUnitUpdate implements Database.Batchable<sObject> {
  public Id varPAUId { get; set; }
  public List<Units__c> unitsToUpdate { get; set; }

  public batchApexUnitUpdate(Id varpauid) {
    this.varPAUId = varpauid;
    this.unitsToUpdate = new List<Units__c>();
  }

  // Define the Flow input class outside the batch class
  public class Flowinputs {
    @InvocableVariable(label='varPAUId' required=true)
    public Id varPAUId;
  }

  // Invocable method to accept Flow inputs
  @InvocableMethod(label='Update Units in PAU record')
  public static void UpdatePAU(List<Flowinputs> requests) {
    Id varPAUId = null;
    if (!requests.isEmpty()) {
      Flowinputs req = requests[0];
      varPAUId = req.varPAUId;
    }
    // Create and execute the batch job
    Id jobId = Database.executeBatch(new batchApexUnitUpdate(varPAUId));
  }

  public Database.QueryLocator start(Database.BatchableContext bc) {
    String query =
      'SELECT ID, Name, Unit_Price__c, Unit_No__c, Difference__c, Unit_No__r.Name, Project__r.Name, Unit_Status__c, Blocked_Unit_For__c, Properties__r.Name, Total_Area__c, Current_Value__c, New_Value__c, Property_Attribute_Update__c ' +
      'FROM Property_Attribute_Update_Units__c ' +
      'WHERE Property_Attribute_Update__c = :varPAUId';
    return Database.getQueryLocator(query);
  }

  public void execute(
    Database.BatchableContext bc,
    List<Property_Attribute_Update_Units__c> scope
  ) {
    List<SObject> recordsToUpdate = new List<SObject>();
    // Fetch the related Property_Attribute_Update__c record to get the update details
    Property_Attribute_Update__c pauRecord = [
      SELECT
        Id,
        Update_Type__c,
        Update_Factor__c,
        Blocked_For_User__c,
        Update_Value__c,
        Activity_Type__c,
        Update_Field__c,
        Constant_Figure_Formula__c
      FROM Property_Attribute_Update__c
      WHERE Id = :varPAUId
      LIMIT 1
    ];
    String activityType = pauRecord.Activity_Type__c;
    System.debug('Activity is' + activityType);
    if (activityType == 'Update') {
      // Check if the Update_Field__c value is valid
      if (pauRecord != null && pauRecord.Update_Field__c != null) {
        String updateField = pauRecord.Update_Field__c;
        Decimal updateValue = pauRecord.Update_Value__c;
        String updateType = pauRecord.Update_Type__c;
        String updateFactor = pauRecord.Update_Factor__c;
        Decimal constFigure = PAUrecord.Constant_Figure_Formula__c;
        System.debug(
          'updateField: ' +
            updateField +
            ' updateValue: ' +
            updateValue +
            ' updateType: ' +
            updateType +
            ' updateFactor: ' +
            updateFactor
        );
        for (Property_Attribute_Update_Units__c relatedUnit : scope) {
          Decimal unitPriceBefore, unitPriceAfter;
          // Check if Unit_No__c is not null (it's a lookup to Units__c)
          if (relatedUnit.Unit_No__c != null) {
            System.debug(
              'Unit_No__c is not null. relatedUnit.Unit_No__c: ' +
              relatedUnit.Unit_No__c
            );
            Id unitId = relatedUnit.Unit_No__c;
            unitPriceBefore = relatedUnit.Current_Value__c;
            unitPriceAfter = relatedUnit.New_Value__c;
            System.debug('unit price before ' + unitPriceBefore);
            System.debug('unit price after ' + unitPriceAfter);

            if (unitId != null) {
              Units__c updateUnit = [
                SELECT
                  Id,
                  Total_Area__c,
                  Unit_Price__c,
                  Current_Selling_Price__c,
                  Status__c
                FROM Units__c
                WHERE Id = :unitId
              ];
              System.debug('Selected Units__c object with Id: ' + updateUnit);
              if (updateField == 'Unit Price') {
                if (updateType == 'Amount') {
                  if (updateFactor == 'Increase') {
                    updateUnit.Unit_Price__c =
                      updateUnit.Unit_Price__c + updateValue;
                  } else if (updateFactor == 'Decrease') {
                    updateUnit.Unit_Price__c =
                      updateUnit.Unit_Price__c - updateValue;
                  }
                } else if (updateType == 'Percentage') {
                  // Check for null Unit_Price__c and handle accordingly
                  if (updateUnit.Unit_Price__c != null) {
                    if (updateFactor == 'Increase') {
                      updateUnit.Unit_Price__c =
                        updateUnit.Unit_Price__c +
                        ((updateUnit.Unit_Price__c * updateValue) / 100);
                    } else if (updateFactor == 'Decrease') {
                      updateUnit.Unit_Price__c =
                        updateUnit.Unit_Price__c -
                        ((updateUnit.Unit_Price__c * updateValue) / 100);
                    }
                  }
                }
                // Calculate unitPrice with constant figure
                // Include rounding based on the constant figure (888 or 1000)
                if (constFigure != null && constFigure != 0) {
                  Decimal unitPriceWithConstant = updateUnit.Unit_Price__c;
                  Decimal roundingValue = constFigure;
                  unitPriceWithConstant =
                    Math.ceil(unitPriceWithConstant / roundingValue) *
                    roundingValue;
                  updateUnit.Unit_Price__c = unitPriceWithConstant;

                  // Check if the status field
                  if (
                    updateUnit.Status__c != 'Reserved' &&
                    updateUnit.Status__c != 'Sold'
                  ) {
                    updateUnit.Current_Selling_Price__c = unitPriceWithConstant;
                    //updateUnit.Unit_Price__c = unitPriceWithConstant;
                    System.debug(
                      'inside status change not reseved and sold is ' +
                      updateUnit.Current_Selling_Price__c
                    );
                    System.debug(
                      'inside status change is not reserved and sold ' +
                      updateUnit.Unit_Price__c
                    );
                  } else {
                    // For "Reserved" and "Sold" statuses, update "Current Selling Price" with the new unit price
                    updateUnit.Current_Selling_Price__c = unitPriceWithConstant;
                    //updateUnit.Unit_Price__c = unitPriceBefore;
                    System.debug(
                      'inside status change reserved and sold is ' +
                      updateUnit.Current_Selling_Price__c
                    );
                    System.debug(
                      'inside status change is reserved and sold ' +
                      updateUnit.Unit_Price__c
                    );
                  }
                } else {
                  // Check if the status field
                  if (
                    updateUnit.Status__c != 'Reserved' &&
                    updateUnit.Status__c != 'Sold'
                  ) {
                    updateUnit.Current_Selling_Price__c = unitPriceAfter;
                    //updateUnit.Unit_Price__c = unitPriceAfter;
                    System.debug(
                      'inside status change not reseved and sold is ' +
                      updateUnit.Current_Selling_Price__c
                    );
                    System.debug(
                      'inside status change is not reserved and sold ' +
                      updateUnit.Unit_Price__c
                    );
                  } else {
                    // For "Reserved" and "Sold" statuses, update "Current Selling Price" with the new unit price
                    updateUnit.Current_Selling_Price__c = unitPriceAfter;
                    //updateUnit.Unit_Price__c = unitPriceBefore;
                    System.debug(
                      'inside status change reserved and sold is ' +
                      updateUnit.Current_Selling_Price__c
                    );
                    System.debug(
                      'inside status change is reserved and sold ' +
                      updateUnit.Unit_Price__c
                    );
                  }
                }

                unitsToUpdate.add(updateUnit);
                relatedUnit.Difference__c = Math.abs(
                  relatedUnit.Unit_Price__c - updateUnit.Unit_Price__c
                );
                relatedUnit.New_Value__c = updateUnit.Unit_Price__c;
                relatedUnit.Current_Value__c = relatedUnit.Unit_Price__c;
              } else if (updateField == 'Total Area') {
                if (updateType == 'Amount') {
                  if (updateFactor == 'Increase') {
                    updateUnit.Total_Area__c =
                      updateUnit.Total_Area__c + updateValue;
                  } else if (updateFactor == 'Decrease') {
                    updateUnit.Total_Area__c =
                      updateUnit.Total_Area__c - updateValue;
                  }
                } else if (updateType == 'Percentage') {
                  if (updateUnit.Total_Area__c != null) {
                    if (updateFactor == 'Increase') {
                      updateUnit.Total_Area__c =
                        updateUnit.Total_Area__c +
                        ((updateUnit.Total_Area__c * updateValue) / 100);
                    } else if (updateFactor == 'Decrease') {
                      updateUnit.Total_Area__c =
                        updateUnit.Total_Area__c -
                        ((updateUnit.Total_Area__c * updateValue) / 100);
                    }
                  }
                }
                unitsToUpdate.add(updateUnit);
                relatedUnit.Current_Value__c = relatedUnit.Total_Area__c;
                relatedUnit.New_Value__c = updateUnit.Total_Area__c;
                relatedUnit.Difference__c = Math.abs(
                  relatedUnit.Total_Area__c - updateUnit.Total_Area__c
                );
              }
            }
          } else {
            System.debug(
              'relatedUnit.Unit_No__c is null for relatedUnit with Id: ' +
              relatedUnit.Id
            );
          }
        }
        // Update the Unit__c records in the execute method
        recordsToUpdate.addAll(unitsToUpdate);
        recordsToUpdate.addAll(scope);
      }
    } else if (activityType == 'Block') {
      for (Property_Attribute_Update_Units__c relatedUnit : scope) {
        Id unitId = relatedUnit.Unit_No__c;
        Units__c BlockUnit = [
          SELECT
            Id,
            Total_Area__c,
            Unit_Blocked_For__c,
            Unit_Price__c,
            Current_Selling_Price__c,
            Status__c
          FROM Units__c
          WHERE Id = :unitId
        ];
        BlockUnit.Status__c = 'Blocked';
        BlockUnit.Unit_Blocked_For__c = pauRecord.Blocked_For_User__c;
        unitsToUpdate.add(BlockUnit);
      }
      // Update the Unit__c records in the execute method
      recordsToUpdate.addAll(unitsToUpdate);
      recordsToUpdate.addAll(scope);
    } else if (activityType == 'Unblock') {
      for (Property_Attribute_Update_Units__c relatedUnit : scope) {
        Id unitId = relatedUnit.Unit_No__c;
        Units__c UnBlockUnit = [
          SELECT
            Id,
            Total_Area__c,
            Unit_Blocked_For__c,
            Unit_Price__c,
            Current_Selling_Price__c,
            Status__c
          FROM Units__c
          WHERE Id = :unitId
        ];
        UnBlockUnit.Status__c = 'Available';
        UnBlockUnit.Unit_Blocked_For__c = null;
        unitsToUpdate.add(UnBlockUnit);
      }
      // Update the Unit__c records in the execute method
      recordsToUpdate.addAll(unitsToUpdate);
      recordsToUpdate.addAll(scope);
    } else if (activityType == 'Release') {
      for (Property_Attribute_Update_Units__c relatedUnit : scope) {
        Id unitId = relatedUnit.Unit_No__c;
        Units__c releaseUnit = [
          SELECT
            Id,
            Total_Area__c,
            Unit_Blocked_For__c,
            Unit_Price__c,
            Current_Selling_Price__c,
            Status__c
          FROM Units__c
          WHERE Id = :unitId
        ];
        releaseUnit.Status__c = 'Available';
        releaseUnit.Unit_Blocked_For__c = null;
        unitsToUpdate.add(releaseUnit);
      }
      // Update the Unit__c records in the execute method
      recordsToUpdate.addAll(unitsToUpdate);
      recordsToUpdate.addAll(scope);
    }
    if (!recordsToUpdate.isEmpty()) {
      try {
        update recordsToUpdate;
        System.debug('Updated ' + recordsToUpdate.size() + ' records.');
      } catch (DmlException e) {
        // Handle DML exceptions and log the error messages
        for (Integer i = 0; i < e.getNumDml(); i++) {
          System.debug('Error updating record: ' + e.getDmlMessage(i));
        }
      } catch (Exception ex) {
        // Handle other exceptions and log the error message
        System.debug('Error updating records: ' + ex.getMessage());
      }
    }
  }

  public void finish(Database.BatchableContext bc) {
    //  leave this method empty or perform additional actions if needed
  }
}