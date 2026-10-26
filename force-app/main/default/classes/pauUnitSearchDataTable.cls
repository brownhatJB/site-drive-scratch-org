public with sharing class pauUnitSearchDataTable  
    implements TriggerAction.AfterInsert, TriggerAction.AfterUpdate { 
 
    // ========================================== 
    // TRIGGER ACTION INTERFACE IMPLEMENTATIONS 
    // ========================================== 
 
    /** 
     * @description Executed automatically by Trigger Framework after record insertion 
     * @param newRecords List of newly inserted SObject records 
     */ 
    public void afterInsert(List<SObject> newRecords) { 
        List<Units__c> newUnits = (List<Units__c>) newRecords; 
        handleAfterInsert(newUnits); 
    } 
 
    /** 
     * @description Executed automatically by Trigger Framework after record update 
     * @param newRecords List of updated SObject records 
     * @param oldRecords List of SObject records before update 
     */ 
    public void afterUpdate(List<SObject> newRecords, List<SObject> oldRecords) { 
        List<Units__c> newUnits = (List<Units__c>) newRecords; 
        Map<Id, Units__c> oldUnitsMap = new Map<Id, Units__c>((List<Units__c>) oldRecords); 
        handleAfterUpdate(newUnits, oldUnitsMap); 
    } 
 
    /** 
     * @description Custom logic executed after unit insertion 
     */ 
    private static void handleAfterInsert(List<Units__c> newUnits) { 
        // Place after insert trigger logic here 
    } 
 
    /** 
     * @description Custom logic executed after unit update 
     */ 
    private static void handleAfterUpdate(List<Units__c> newUnits, Map<Id, Units__c> oldUnitsMap) { 
        // Place after update trigger logic here 
    } 
 
    // ========================================== 
    // AURA ENABLED CONTROLLER METHODS 
    // ========================================== 
 
    /** 
     * @description Fetch all units matching search criteria 
     */ 
    @AuraEnabled(cacheable=true) 
    public static List<Units__c> getPAUunits( 
        String unitType, 
        Integer bedrooms, 
        Decimal minPrice, 
        Decimal maxPrice, 
        String property, 
        String view, 
        Decimal maxArea, 
        Decimal minArea, 
        Integer floorNumber, 
        String furnishStatus, 
        String unitStatus, 
        String unitName 
    ) { 
        return searchUnits( 
            unitType, bedrooms, minPrice, maxPrice, property,  
            view, maxArea, minArea, floorNumber, furnishStatus,  
            unitName, null, null 
        ); 
    } 
 
    /** 
     * @description Fetch units with status 'Available' 
     */ 
    @AuraEnabled(cacheable=true) 
    public static List<Units__c> getAvailableunits( 
        String unitType, 
        Integer bedrooms, 
        Decimal minPrice, 
        Decimal maxPrice, 
        String property, 
        String view, 
        Decimal maxArea, 
        Decimal minArea, 
        Integer floorNumber, 
        String furnishStatus, 
        String unitStatus, 
        String unitName 
    ) { 
        return searchUnits( 
            unitType, bedrooms, minPrice, maxPrice, property,  
            view, maxArea, minArea, floorNumber, furnishStatus,  
            unitName, new List<String>{ 'Available' }, null 
        ); 
    } 
 
    /** 
     * @description Fetch units with status 'Blocked' 
     */ 
    @AuraEnabled(cacheable=true)
    public static List<Units__c> getunitsforUnblock(
        String unitType,
        Integer bedrooms,
        Decimal minPrice,
        Decimal maxPrice,
        String property,
        String view,
        Decimal maxArea,
        Decimal minArea,
        Integer floorNumber,
        String furnishStatus,
        String unitStatus,
        String unitName
    ) {
        return searchUnits(
            unitType,
            bedrooms,
            minPrice,
            maxPrice,
            property,
            view,
            maxArea,
            minArea,
            floorNumber,
            furnishStatus,
            unitName,
            new List<String>{ 'Blocked' },
            null
        );
    }

    /**
     * @description Fetch Available units for Block activity
     */
    @AuraEnabled(cacheable=true)
    public static List<Units__c> getunitsforBlock(
        String unitType,
        Integer bedrooms,
        Decimal minPrice,
        Decimal maxPrice,
        String property,
        String view,
        Decimal maxArea,
        Decimal minArea,
        Integer floorNumber,
        String furnishStatus,
        String unitStatus,
        String unitName,
        Id varPAUId
    ) {
        List<Units__c> units = searchUnits(
            unitType,
            bedrooms,
            minPrice,
            maxPrice,
            property,
            view,
            maxArea,
            minArea,
            floorNumber,
            furnishStatus,
            unitName,
            new List<String>{ 'Available' },
            null
        );

        Set<Id> existingUnitIds = new Set<Id>();

        for (Property_Attribute_Update_Units__c pauUnit : [
            SELECT Unit_No__c
            FROM Property_Attribute_Update_Units__c
            WHERE Property_Attribute_Update__c = :varPAUId
        ]) {
            existingUnitIds.add(pauUnit.Unit_No__c);
        }

        for (Integer i = units.size() - 1; i >= 0; i--) {
            if (existingUnitIds.contains(units[i].Id)) {
                units.remove(i);
            }
        }

        return units;
    }
 
    // ========================================== 
    // PRIVATE HELPER METHODS 
    // ========================================== 
 
    /** 
     * @description Centralized dynamic SOQL builder and runner 
     */ 
   private static List<Units__c> searchUnits(
        String unitType,
        Integer bedrooms,
        Decimal minPrice,
        Decimal maxPrice,
        String property,
        String view,
        Decimal maxArea,
        Decimal minArea,
        Integer floorNumber,
        String furnishStatus,
        String unitName,
        List<String> statusList,
        Id blockedForUserId
    ) {
        String unitTypeFilter = String.isNotBlank(unitType) ? '%' + unitType + '%' : null;
        String viewFilter = String.isNotBlank(view) ? '%' + view + '%' : null;
        String propertyFilter = String.isNotBlank(property) ? '%' + property + '%' : null;
        String furnishStatusFilter = String.isNotBlank(furnishStatus) ? '%' + furnishStatus + '%' : null;
        String unitNameFilter = String.isNotBlank(unitName) ? '%' + unitName + '%' : null;

        String query = 'SELECT Id, Name, Type__c, Bedrooms__c, Unit_Price__c, Properties__r.Name, ' +
                    'Unit_Price_Including_Tax__c, Properties__r.Property_Image_URL__c, View__c, ' +
                    'Status__c, Total_Area__c, Floor__c, Furnishing_Status__c, Image__c, ' +
                    'PropertyName__c, propertyImage__c, Tax_Value__c ' +
                    'FROM Units__c WHERE Name != null';

        if (statusList != null && !statusList.isEmpty()) {
            query += ' AND Status__c IN :statusList';
        }

        if (String.isNotBlank(unitType)) {
            query += ' AND Type__c LIKE :unitTypeFilter';
        }

        if (bedrooms != null) {
            query += ' AND Bedrooms__c = :bedrooms';
        }

        if (minPrice != null) {
            query += ' AND Unit_Price_Including_Tax__c >= :minPrice';
        }

        if (maxPrice != null) {
            query += ' AND Unit_Price_Including_Tax__c <= :maxPrice';
        }

        if (String.isNotBlank(property)) {
            query += ' AND Properties__r.Name LIKE :propertyFilter';
        }

        if (String.isNotBlank(view)) {
            query += ' AND View__c LIKE :viewFilter';
        }

        if (maxArea != null) {
            query += ' AND Total_Area__c <= :maxArea';
        }

        if (minArea != null) {
            query += ' AND Total_Area__c >= :minArea';
        }

        if (floorNumber != null) {
            query += ' AND Floor__c = :floorNumber';
        }

        if (String.isNotBlank(furnishStatus)) {
            query += ' AND Furnishing_Status__c LIKE :furnishStatusFilter';
        }

        if (String.isNotBlank(unitName)) {
            query += ' AND Name LIKE :unitNameFilter';
        }

        return Database.query(query);
    }
}