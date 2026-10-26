/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 02-17-2026
 * @last modified by  : SREERAM.R
**/
public with sharing class LicenseEnforcementService {
    // Add your custom object API names here:
    private static final Set<String> LICENSED_OBJECTS = new Set<String>{
        'pflexmet__Bank_Account__c',
        'pflexmet__Batch_Communication__c',
        'pflexmet__Batch_Invoices__c',
        'pflexmet__Batch_Unit_Handover__c',
		'pflexmet__Broker_Accounts__c',
		'pflexmet__Broker_Contact__c',
        'pflexmet__Broker_Payout__c',
        'pflexmet__Cheque__c',
        'pflexmet__Document__c',
        'pflexmet__Inspection__c',
        'pflexmet__Late_Payment_Fee_Batch_Generation__c',
		'pflexmet__Offer__c',
        'pflexmet__Payables__c',
		'pflexmet__Payment_Plan_Item__c',
        'pflexmet__Payment_Plan_template__c',
        'pflexmet__Project__c',
		'pflexmet__Property_Attribute_Update__c',
		'pflexmet__Receipt__c',
		'pflexmet__Sales_Proposal__c',
    	'pflexmet__Unit_Handover__c',
		'pflexmet__Unit_Sale__c',
		'pflexmet__Units__c'
        // <-- add all the custom objects that count as consuming a license
    };

    // Return set of user Ids who have any CRUD (read/create/edit/delete) on any licensed object
    public static Set<Id> getLicensedUsers() {
        Set<Id> licensedUserIds = new Set<Id>();

        // 1) Find PermissionSet entries that have ObjectPermissions on these sObjects
        List<PermissionSet> psList = [
            SELECT Id, IsOwnedByProfile, ProfileId
            FROM PermissionSet
            WHERE Id IN (
                SELECT ParentId
                FROM ObjectPermissions
                WHERE SObjectType IN :LICENSED_OBJECTS
                  AND (PermissionsRead = true OR PermissionsCreate = true OR PermissionsEdit = true OR PermissionsDelete = true)
            )
        ];

        Set<Id> profileIds = new Set<Id>();
        Set<Id> permSetIds = new Set<Id>();
        for (PermissionSet p : psList) {
            if (p.IsOwnedByProfile == true && p.ProfileId != null) profileIds.add(p.ProfileId);
            else permSetIds.add(p.Id);
        }

        // Users assigned to those profiles
        if (!profileIds.isEmpty()) {
            for (User u : [SELECT Id FROM User WHERE ProfileId IN :profileIds AND IsActive = true AND UserType = 'Standard' AND Profile.UserLicense.Name = 'Salesforce']) {
                licensedUserIds.add(u.Id);
            }
        }

        // Users who have the permission sets assigned
        if (!permSetIds.isEmpty()) {
            for (PermissionSetAssignment psa : [SELECT AssigneeId FROM PermissionSetAssignment WHERE PermissionSetId IN :permSetIds AND Assignee.IsActive = true AND Assignee.UserType = 'Standard' AND Assignee.Profile.UserLicense.Name = 'Salesforce']) {
                licensedUserIds.add(psa.AssigneeId);
            }
        }

        return licensedUserIds;
    }

    // Recalculate usage and update Product_License__c. Can be invoked by scheduler or after activation.
    public static void recalculateAndUpdateUsage() {
        pflexmet__Product_License__c lic = [SELECT Id, Name, Max_User_Count__c, Signature__c,Status__c FROM pflexmet__Product_License__c WHERE Name = :UserInfo.getOrganizationId() LIMIT 1];
        if (lic == null) return;

        Set<Id> users = getLicensedUsers();
        Integer used = users.size();
        lic.Active_Users__c = used;

        // Update status if exceed
        if (lic.Max_User_Count__c != null && used > lic.Max_User_Count__c) {
            lic.Status__c = 'Exceeded';
        } else {
            // If currently Exceeded but now ok, set back to Active (if not expired/tampered)
            if (lic.Status__c == 'Exceeded') lic.Status__c = 'Active';
        }
        update lic;
    }

    // A helper you can call at entry points to enforce license (throws on violation)
    public static void enforceLicenseOrThrow() {
        pflexmet__Product_License__c lic = [SELECT Id, Name, Status__c, Start_Date__c, End_Date__c, Max_User_Count__c, Signature__c FROM pflexmet__Product_License__c WHERE Name = :UserInfo.getOrganizationId() LIMIT 1];
        if (lic == null) throw new LicenseEnforcementException('No license found');
        // Check signature validity (trigger should guarantee this but double-check)
        String payload = LicenseKeyUtils.buildPayload(lic.Name, lic.Max_User_Count__c, lic.Start_Date__c, lic.End_Date__c);
        String expectedSig = LicenseKeyUtils.sign(payload);
        if (lic.Signature__c != expectedSig) throw new LicenseEnforcementException('License invalid (signature mismatch)');

        if (lic.Status__c != 'Active') throw new LicenseEnforcementException('License not active: ' + lic.Status__c);
        if (Date.today() < lic.Start_Date__c || Date.today() > lic.End_Date__c) throw new LicenseEnforcementException('License not within active date range');

        // Check usage
        Set<Id> users = getLicensedUsers();
        if (lic.Max_User_Count__c != null && users.size() > lic.Max_User_Count__c) {
            throw new LicenseEnforcementException('License seats exceeded: ' + users.size() + ' vs allowed ' + lic.Max_User_Count__c);
        }
        // Good
    }

    public class LicenseEnforcementException extends Exception {}
}