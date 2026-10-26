/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-14-2026
 * @last modified by  : SREERAM.R
**/
public class UnitSharingTriggerAction implements TriggerAction.AfterUpdate,TriggerAction.BeforeUpdate {

    public void beforeUpdate(List<SObject> newList, List<SObject> oldList) {

    List<Units__c> newUnits = (List<Units__c>) newList;
    List<Units__c> oldUnits = (List<Units__c>) oldList;

    for (Integer i = 0; i < newUnits.size(); i++) {

        Units__c u = newUnits[i];
        Units__c oldUnit = oldUnits[i];
       
        if (
            u.Sharing_Type__c == 'Global' &&
            oldUnit.Sharing_Type__c != 'Global'
        ) {
            u.Unit_Released_For_User__c = null;
            u.Unit_Released_For_Group__c = null;
        }

        if (u.Status__c == 'Blocked') {
            u.Unit_Released_For_User__c = null;
            u.Unit_Released_For_Group__c = null;
            u.Sharing_Type__c = null;
            u.Unblocked_By__c = null;
            u.Unblock_Reason__c = null;
            u.Blocked_By__c = UserInfo.getUserId();
        }
        else {
            u.Unit_Blocked_For__c = null;
            u.Blocked_For_Group__c = null;
            u.Blocked_Reason__c = null;
            u.Blocked_By__c = null;
          //  u.Unblocked_By__c = UserInfo.getUserId();
        }
    }
}

    public void afterUpdate(List<SObject> newList, List<SObject> oldList) {

        List<Units__c> newUnits = (List<Units__c>) newList;
        List<Units__c> oldUnits = (List<Units__c>) oldList;

        Map<Id, Units__c> oldMap = new Map<Id, Units__c>();

        for (Units__c oldUnit : oldUnits) {
            oldMap.put(oldUnit.Id, oldUnit);
        }

        Set<Id> unitIds = new Set<Id>();

        for (Units__c u : newUnits) {
            Units__c oldUnit = oldMap.get(u.Id);

            if (
                u.Status__c != oldUnit.Status__c ||
                u.Sharing_Type__c != oldUnit.Sharing_Type__c ||
                u.Unit_Released_For_User__c != oldUnit.Unit_Released_For_User__c ||
                u.Unit_Released_For_Group__c != oldUnit.Unit_Released_For_Group__c
            ) {
                unitIds.add(u.Id);
            }

        }

        if (unitIds.isEmpty()) {
            return;
        }

        // Get existing manual shares
        List<Units__Share> existingShares = [
            SELECT Id
            FROM Units__Share
            WHERE ParentId IN :unitIds
            AND RowCause = 'Manual'
        ];

        if (!existingShares.isEmpty()) {
            delete existingShares;
        }

        // Collect Group DeveloperNames
        Set<String> groupNames = new Set<String>();

        for (Units__c u : newUnits) {
            if (
                unitIds.contains(u.Id) &&
                u.Status__c != 'Blocked' &&
                u.Sharing_Type__c == 'Group' &&
                String.isNotBlank(u.Unit_Released_For_Group__c)
            ) {
                groupNames.add(u.Unit_Released_For_Group__c);
            }
        }

        Map<String, Id> groupIdsByName = new Map<String, Id>();

        if (!groupNames.isEmpty()) {
            for (Group grp : [
                SELECT Id, DeveloperName
                FROM Group
                WHERE DeveloperName IN :groupNames
            ]) {
                groupIdsByName.put(grp.DeveloperName, grp.Id);
            }
        }

        // Create shares
        List<Units__Share> sharesToCreate = new List<Units__Share>();

        for (Units__c u : newUnits) {

            if (!unitIds.contains(u.Id) || u.Status__c == 'Blocked') {
                continue;
            }

            if (u.Sharing_Type__c == 'User') {

                if (u.Unit_Released_For_User__c != null) {
                    Units__Share shareRecord = new Units__Share();
                    shareRecord.ParentId = u.Id;
                    shareRecord.UserOrGroupId = u.Unit_Released_For_User__c;
                    shareRecord.AccessLevel = 'Read';
                    shareRecord.RowCause = Schema.Units__Share.RowCause.Manual;

                    sharesToCreate.add(shareRecord);
                }

            } else if (u.Sharing_Type__c == 'Group') {

                String groupName = u.Unit_Released_For_Group__c;

                if (groupIdsByName.containsKey(groupName)) {
                    Units__Share shareRecord = new Units__Share();
                    shareRecord.ParentId = u.Id;
                    shareRecord.UserOrGroupId = groupIdsByName.get(groupName);
                    shareRecord.AccessLevel = 'Read';
                    shareRecord.RowCause = Schema.Units__Share.RowCause.Manual;

                    sharesToCreate.add(shareRecord);
                } else {
                    System.debug(  LoggingLevel.ERROR, '### Group not found: ' + groupName );
                }
            }else if (u.Sharing_Type__c == 'Global') {
                  continue;
               
            }
        }
        // Insert new shares
        if (!sharesToCreate.isEmpty()) {
            Database.SaveResult[] results = Database.insert(sharesToCreate, false);

            for (Integer i = 0; i < results.size(); i++) {
                if (results[i].isSuccess()) {
                    System.debug(
                        '### Unit Share Created: ' + results[i].getId()
                    );
                } else {
                    for (Database.Error err : results[i].getErrors()) {
                        System.debug( LoggingLevel.ERROR,  '### Share Creation Failed: ' +
                            err.getStatusCode() + ' - ' +  err.getMessage()
                        );
                    }
                }
            }
        }
    }
}