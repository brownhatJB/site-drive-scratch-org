/**
 * @module             : Real_Estate_Module
 * @description        :
 * @namespace          :
 * @author             : Nisha
 * @group              : UNIT SEARCH
 * @last modified on   : 05-28-2024
 * @last modified by   : SREERAM.R
 **/
public with sharing class batchApexPAU implements Database.Batchable<sObject> {
    /**
   * @description Method used declare selectedRecordIds variable
   */
  @AuraEnabled
  public List<String> selectedRecordIds { get; set; }
  public List<Units__c> UNITLIST = new List<Units__c>();
      /**
   * @description Method used declare varPAUId variable
   */
  public Id varPAUId { get; set; }

    /**
   * @description Method used declare varPAUId variable
   * @param selectedrecordids list of selected unit ids
   * @param varpauid property attribute update record id
   */
  public batchApexPAU(List<String> selectedrecordids, Id varpauid) {
    this.selectedRecordIds = selectedrecordids;
    this.varPAUId = varpauid;
  }

      /**
   * @description Method used declare varPAUId variable
   * @param selectedRecordIds list of selected unit ids
   * @param varPAUId property attribute update record id
   */
  @AuraEnabled
  public static void createPAU(List<String> selectedRecordIds, Id varPAUId) {
    Id jobId = Database.executeBatch(
      new batchApexPAU(selectedRecordIds, varPAUId)
    );
  }

  /**
   * @description batch process start method
   * @param bc Database.BatchableContext of start method
   * @return Database.getQueryLocator(query) returns queried units
   */
  public Database.QueryLocator start(Database.BatchableContext bc) {
    String query = 'SELECT ID, Name, Unit_Price__c,Project__r.Name,Type__c,View__c,Status__c,Properties__r.Name,Total_Area__c,Unit_Blocked_For__c,Blocked_For_Group__c,Blocked_By__c,Blocked_For_Contact__c,Unblocked_By__c,Unit_Released_For_Group__c,Unit_Released_For_User__c  FROM  Units__c WHERE ID  IN:selectedRecordIds';
    return Database.getQueryLocator(query);
  }


    /**
   * @description execute method inside the batch process
   * @param bc Database.BatchableContext of execute method
   * @param scope list of queried units
   */
 public void execute(Database.BatchableContext bc, List<Sobject> scope) {
    Property_Attribute_Update__c pauRecord = [
        SELECT
            Id,
            Update_Type__c,
            Update_Factor__c,
            Update_Value__c,
            Update_Field__c,
            Activity_Type__c,
            Blocked_For_User__c,
            Blocked_For_Group__c,
            Blocked_Reason__c,
            Blocked_For_Contact__c,
            Release_To_User__c,
            Sharing_Type__c,
            Unblock_Reason__c,
            Released_To_Group__c,
            Comments__c,
            PAU_Stages__c,
            Constant_Figure_Formula__c
        FROM Property_Attribute_Update__c
        WHERE Id = :varPAUId
        WITH USER_MODE
        LIMIT 1
    ];

    pauRecord.PAU_Stages__c = 'Search PAU Units';

    List<Property_Attribute_Update__c> pauToUpdate =
        new List<Property_Attribute_Update__c>();
    pauToUpdate.add(pauRecord);

    List<Property_Attribute_Update_Units__c> propertyAttributesUnitsToInsert =
        new List<Property_Attribute_Update_Units__c>();

    // Units to update
    List<Units__c> unitsToUpdate = new List<Units__c>();

    Id blockedGroupId;


    for (Units__c u : (List<Units__c>) scope) {
        // Extract relevant values from the Unit record
        Id unitId = u.Id;
        String unitName = u.Name;
        String project = u.Project__c;
        String property = u.Properties__c;
        String type = u.Type__c;
        String view = u.View__c;
        Decimal unitPrice = u.Unit_Price__c;
        Decimal totArea = u.Total_Area__c;
        String status = u.Status__c;

        // Create a new Property Attribute Update Unit record
        Property_Attribute_Update_Units__c newPropertyAttributeUpdateUnits =
            new Property_Attribute_Update_Units__c(
                Unit_Name__c = unitName,
                Unit_No__c = unitId,
                Project__c = project,
                Properties__c = property,
                Unit_Price__c = unitPrice,
                Total_Area__c = totArea,
                View__c = view,
                Unit_Status__c = status,
                Type__c = type,
                Property_Attribute_Update__c = varPAUId
            );

        String activityType = pauRecord.Activity_Type__c;

        if (activityType == 'Update') {

            // Update logic based on the Update_Field__c value
            if (pauRecord != null && pauRecord.Update_Field__c != null) {
                String updateField = pauRecord.Update_Field__c;
                Decimal updateValue = pauRecord.Update_Value__c;
                String updateType = pauRecord.Update_Type__c;
                String updateFactor = pauRecord.Update_Factor__c;
                Decimal constFigure = pauRecord.Constant_Figure_Formula__c;

                // Update Current_Value__c based on the Update_Field__c
                if (updateField == 'Unit Price') {
                    newPropertyAttributeUpdateUnits.Current_Value__c = unitPrice;
                } else if (updateField == 'Total Area') {
                    newPropertyAttributeUpdateUnits.Current_Value__c = totArea;
                }

                // Calculate New_Value__c
                if (updateField == 'Unit Price') {
                    if (updateType == 'Amount') {
                        if (updateFactor == 'Increase') {
                            newPropertyAttributeUpdateUnits.New_Value__c =
                                newPropertyAttributeUpdateUnits.Current_Value__c +
                                updateValue;
                        } else if (updateFactor == 'Decrease') {
                            newPropertyAttributeUpdateUnits.New_Value__c =
                                newPropertyAttributeUpdateUnits.Current_Value__c -
                                updateValue;
                        }
                    } else if (updateType == 'Percentage') {
                        if (updateFactor == 'Increase') {
                            newPropertyAttributeUpdateUnits.New_Value__c =
                                newPropertyAttributeUpdateUnits.Current_Value__c +
                                ((newPropertyAttributeUpdateUnits.Current_Value__c *
                                updateValue) / 100);
                        } else if (updateFactor == 'Decrease') {
                            newPropertyAttributeUpdateUnits.New_Value__c =
                                newPropertyAttributeUpdateUnits.Current_Value__c -
                                ((newPropertyAttributeUpdateUnits.Current_Value__c *
                                updateValue) / 100);
                        }
                    }

                    // Calculate unit price with constant figure
                    if (constFigure != null && constFigure != 0) {
                        Decimal unitPriceWithConstant =
                            newPropertyAttributeUpdateUnits.New_Value__c;

                        Decimal roundingValue = constFigure;

                        unitPriceWithConstant =
                            Math.ceil(unitPriceWithConstant / roundingValue) *
                            roundingValue;

                        newPropertyAttributeUpdateUnits.New_Value__c =
                            unitPriceWithConstant;
                    }

                } else if (updateField == 'Total Area') {

                    if (updateType == 'Amount') {
                        if (updateFactor == 'Increase') {
                            newPropertyAttributeUpdateUnits.New_Value__c =
                                newPropertyAttributeUpdateUnits.Total_Area__c +
                                updateValue;
                        } else if (updateFactor == 'Decrease') {
                            newPropertyAttributeUpdateUnits.New_Value__c =
                                newPropertyAttributeUpdateUnits.Total_Area__c -
                                updateValue;
                        }

                    } else if (updateType == 'Percentage') {

                        if (updateFactor == 'Increase') {
                            newPropertyAttributeUpdateUnits.New_Value__c =
                                newPropertyAttributeUpdateUnits.Current_Value__c +
                                ((newPropertyAttributeUpdateUnits.Current_Value__c *
                                updateValue) / 100);
                        } else if (updateFactor == 'Decrease') {
                            newPropertyAttributeUpdateUnits.New_Value__c =
                                newPropertyAttributeUpdateUnits.Current_Value__c -
                                ((newPropertyAttributeUpdateUnits.Current_Value__c *
                                updateValue) / 100);
                        }
                    }
                }
                // Update Difference__c
                newPropertyAttributeUpdateUnits.Difference__c = Math.abs(
                    newPropertyAttributeUpdateUnits.Current_Value__c -
                    newPropertyAttributeUpdateUnits.New_Value__c
                );
            }
            propertyAttributesUnitsToInsert.add(
                newPropertyAttributeUpdateUnits
            );

        } else if (activityType == 'Block') {

            System.debug('### PAU BLOCK USER: ' + pauRecord.Blocked_For_User__c);
            System.debug('### PAU BLOCK GROUP: ' + pauRecord.Blocked_For_Group__c);

            u.Unit_Blocked_For__c = pauRecord.Blocked_For_User__c;
            u.Blocked_For_Group__c = pauRecord.Blocked_For_Group__c;
            u.Blocked_For_Contact__c = pauRecord.Blocked_For_Contact__c;
            u.Blocked_Reason__c = pauRecord.Blocked_Reason__c;
            u.Comment__c = pauRecord.Comments__c;            
            u.Blocked_By__c = UserInfo.getUserId();

            u.Unblock_Reason__c = null;
            u.Unblocked_By__c = null;
            u.Unit_Released_For_User__c = null;
            u.Unit_Released_For_Group__c = null;
            //u.Status__c = 'Blocked';

            System.debug('### UNIT BLOCKED USER: ' + u.Unit_Blocked_For__c);
            System.debug('### UNIT BLOCKED GROUP: ' + u.Blocked_For_Group__c);

            unitsToUpdate.add(u);

            newPropertyAttributeUpdateUnits.Blocked_Unit_For__c = pauRecord.Blocked_For_User__c;

            newPropertyAttributeUpdateUnits.Unit_Status__c = 'Blocked';
            newPropertyAttributeUpdateUnits.Current_Value__c = unitPrice;
            newPropertyAttributeUpdateUnits.New_Value__c = unitPrice;
            newPropertyAttributeUpdateUnits.Difference__c = 0;

            propertyAttributesUnitsToInsert.add(newPropertyAttributeUpdateUnits );

              
        } else if (activityType == 'Unblock') {

        System.debug('### PAU UNBLOCK UNIT: ' + u.Id);
        System.debug('### PAU SHARING TYPE: ' + pauRecord.Sharing_Type__c);

        newPropertyAttributeUpdateUnits.Blocked_Unit_For__c = null;
        newPropertyAttributeUpdateUnits.Unit_Status__c = 'Available';
        newPropertyAttributeUpdateUnits.Current_Value__c = unitPrice;
        newPropertyAttributeUpdateUnits.New_Value__c = unitPrice;
        newPropertyAttributeUpdateUnits.Difference__c = 0;

        u.Unblock_Reason__c = pauRecord.Unblock_Reason__c;
        u.Unblocked_By__c = UserInfo.getUserId();
        u.Unit_Released_For_User__c = pauRecord.Release_To_User__c;
        u.Unit_Released_For_Group__c = pauRecord.Released_To_Group__c;
        u.Comment__c = pauRecord.Comments__c;

            u.Unit_Blocked_For__c = null;
            u.Blocked_For_Group__c = null;
            u.Blocked_Reason__c = null;
            u.Blocked_For_Contact__c = null;
            u.Blocked_By__c = null;
            
        
        if (pauRecord.Sharing_Type__c == 'User') {

        u.Sharing_Type__c = 'User';
        u.Unit_Released_For_User__c = pauRecord.Release_To_User__c;
        u.Unit_Blocked_For__c = null;
        u.Blocked_For_Group__c = null;
        u.Blocked_Reason__c = null;
        u.Blocked_For_Contact__c = null;
            

        } else if (pauRecord.Sharing_Type__c == 'Group') {

            u.Sharing_Type__c = 'Group';

            String groupName = pauRecord.Blocked_For_Group__c;
            System.debug('### Selected Group DeveloperName: ' + groupName);


        } else if (pauRecord.Sharing_Type__c == 'Global') {

                u.Sharing_Type__c = 'Global';
                u.Unit_Blocked_For__c = null;
                u.Blocked_For_Group__c = null;
                u.Blocked_Reason__c = null;
                u.Blocked_For_Contact__c = null;    
        }

        unitsToUpdate.add(u);
        propertyAttributesUnitsToInsert.add( newPropertyAttributeUpdateUnits );
            
        } else if (activityType == 'Release') {

            newPropertyAttributeUpdateUnits.Blocked_Unit_For__c = null;
            newPropertyAttributeUpdateUnits.Unit_Status__c = 'Available';
            newPropertyAttributeUpdateUnits.Current_Value__c = unitPrice;
            newPropertyAttributeUpdateUnits.New_Value__c = unitPrice;
            newPropertyAttributeUpdateUnits.Difference__c = 0;
            propertyAttributesUnitsToInsert.add(  newPropertyAttributeUpdateUnits );
        }
    }
    // Update Unit records
    if (!unitsToUpdate.isEmpty()) {
        update unitsToUpdate;

        System.debug( '### UNITS UPDATED WITH SHARING TYPE USER: ' + unitsToUpdate.size()  );
    }

    // Insert the Property Attribute Update Unit records
    if (!propertyAttributesUnitsToInsert.isEmpty()) {
        insert propertyAttributesUnitsToInsert;
    }

    // Update the Property Attribute Update record
    if (!pauToUpdate.isEmpty()) {
        update pauToUpdate;
    }
}
    /**
   * @description finish method
   * @param bc Database.BatchableContext in finish method
   */
  public void finish(Database.BatchableContext bc) {
  }

  @AuraEnabled
    public static Boolean isPAUJobPending() {
    List<AsyncApexJob> jobs = [
        SELECT Id, Status
        FROM AsyncApexJob
        WHERE ApexClass.Name = 'batchApexPAU'
        AND Status IN ('Queued', 'Preparing', 'Processing')
        LIMIT 1
    ];

    return !jobs.isEmpty();
}

}