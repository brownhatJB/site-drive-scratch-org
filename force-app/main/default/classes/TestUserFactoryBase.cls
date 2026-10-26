/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-23-2026
 * @last modified by  : SREERAM.R
**/
// public with sharing class TestUserFactoryBase {
//     public static User createUserWithPackageAccess() {

//         // Query ANY available profile — most resilient for 2GP scratch orgs
//         List<Profile> profiles = [
//             SELECT Id FROM Profile 
//             WHERE UserLicense.Name IN ('Salesforce', 'Salesforce Platform')
//             AND Name != 'System Administrator'
//             LIMIT 1
//         ];

//         // Last resort fallback — grab absolutely any profile
//         if (profiles.isEmpty()) {
//             profiles = [SELECT Id FROM Profile LIMIT 1];
//         }

//         User u = new User(
//             Alias = 'ptest',
//             Email = 'ptest@test.com',
//             EmailEncodingKey = 'UTF-8',
//             LastName = 'Test',
//             LanguageLocaleKey = 'en_US',
//             LocaleSidKey = 'en_US',
//             TimeZoneSidKey = 'Asia/Kolkata',
//             ProfileId = profiles[0].Id,
//             Username = 'ptest' + System.currentTimeMillis() + '@test.com'
//         );
//         insert u;

//         PermissionSet ps = [
//             SELECT Id FROM PermissionSet
//             WHERE Name = 'Package_Test_Access_Base'
//             LIMIT 1
//         ];

//         insert new PermissionSetAssignment(
//             AssigneeId = u.Id,
//             PermissionSetId = ps.Id
//         );

//         return u;
//     }
// }

public with sharing class TestUserFactoryBase {
    public static User createUserWithPackageAccess() {

        // ✅ FIX: In 2GP scratch/packaging orgs, standard Profile SOQL returns 0 rows.
        // UserInfo.getProfileId() always resolves to the current running user's profile
        // and is guaranteed to be a valid, accessible ProfileId in any org context.
        Id profileId = UserInfo.getProfileId();

        User u = new User(
            Alias             = 'ptest',
            Email             = 'ptest@test.com',
            EmailEncodingKey  = 'UTF-8',
            LastName          = 'Test',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey      = 'en_US',
            TimeZoneSidKey    = 'Asia/Kolkata',
            ProfileId         = profileId,           // ✅ always a valid Id
            Username          = 'ptest' + System.currentTimeMillis() + '@test.com'
        );
        insert u;

        PermissionSet ps = [
            SELECT Id FROM PermissionSet
            WHERE Name = 'Package_Test_Access_Base'
            LIMIT 1
        ];

        insert new PermissionSetAssignment(
            AssigneeId      = u.Id,
            PermissionSetId = ps.Id
        );

        return u;
    }
}