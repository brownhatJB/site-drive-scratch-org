/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 04-23-2026
 * @last modified by  : SREERAM.R
**/
@IsTest
public class TestUserFactoryBaseTest {
    @isTest
    static void testCreateUserWithPackageAccess() {

        Test.startTest();
        User u = TestUserFactoryBase.createUserWithPackageAccess();
        Test.stopTest();

        // 1. User should be created
        System.assertNotEquals(
            null,
            u.Id,
            'User Id should not be null'
        );

        // 2. User should exist in database
        User dbUser = [
            SELECT Id, ProfileId
            FROM User
            WHERE Id = :u.Id
        ];

        System.assertNotEquals(
            null,
            dbUser.ProfileId,
            'User should have a profile assigned'
        );

        // 3. Permission set should be assigned
        List<PermissionSetAssignment> psa = [
            SELECT PermissionSet.Name
            FROM PermissionSetAssignment
            WHERE AssigneeId = :u.Id
        ];

        Boolean hasAccess = false;
        for (PermissionSetAssignment p : psa) {
            if (p.PermissionSet.Name == 'Package_Test_Access_Base') {
                hasAccess = true;
                break;
            }
        }

        System.assertEquals(
            true,
            hasAccess,
            'Package_Test_Access_Base permission set should be assigned'
        );
    }
}