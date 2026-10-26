/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 10-14-2026
 * @last modified by  : SREERAM.R
**/
@IsTest
private class UnitSharingTriggerActionTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    @TestSetup
    static void setupData() {

        User u = getTestUser();

        System.runAs(u) {


        List<Group> groupsToCreate = new List<Group>();

        groupsToCreate.add(new Group(
            Name = 'All Users Updated',
            DeveloperName = 'All_Users_Updated',
            Type = 'Regular'
        ));

        groupsToCreate.add(new Group(
            Name = 'Test Release Group',
            DeveloperName = 'Test_Release_Group',
            Type = 'Regular'
        ));

        insert groupsToCreate;
        }
    }

    private static Units__c createUnit() {
        // User u = getTestUser();

        // System.runAs(u) {


        Units__c unitRecord = new Units__c();
        unitRecord.Status__c = 'Available';
        unitRecord.Unit_Price__c = 70000;

        insert unitRecord;

        return [
            SELECT Id, Status__c, Sharing_Type__c,
                   Unit_Released_For_User__c,
                   Unit_Released_For_Group__c
            FROM Units__c
            WHERE Id = :unitRecord.Id
        ];
        //}
    }

    private static void runAction(
        Units__c oldUnit,
        Units__c newUnit
    ) {
        User u = getTestUser();

        System.runAs(u) {

        UnitSharingTriggerAction action =
            new UnitSharingTriggerAction();

        action.afterUpdate(
            new List<SObject>{ newUnit },
            new List<SObject>{ oldUnit }
        );
        }
    }

    // @IsTest
    // static void testGlobalSharing() {
    //     User u = getTestUser();

    //     System.runAs(u) {


    //     Units__c oldUnit = createUnit();

    //     Units__c newUnit = oldUnit.clone(true, false, false, false);
    //     newUnit.Sharing_Type__c = 'Global';

    //     Test.startTest();
    //     runAction(oldUnit, newUnit);
    //     Test.stopTest();

    //     Group allUsersGroup = [
    //         SELECT Id
    //         FROM Group
    //         WHERE DeveloperName = 'All_Users'
    //         LIMIT 1
    //     ];

    //     List<Units__Share> shares = [
    //         SELECT Id, UserOrGroupId, AccessLevel, RowCause
    //         FROM Units__Share
    //         WHERE ParentId = :newUnit.Id
    //         AND RowCause = 'Manual'
    //     ];

    //     System.assertEquals(1, shares.size());
    //     System.assertEquals(allUsersGroup.Id, shares[0].UserOrGroupId);
    //     System.assertEquals('Read', shares[0].AccessLevel);
    //     }
    // }

  
    @IsTest
    static void testGroupSharing() {
        User u = getTestUser();

        System.runAs(u) {


        Units__c oldUnit = createUnit();

        Units__c newUnit = oldUnit.clone(true, false, false, false);
        newUnit.Sharing_Type__c = 'Group';
        newUnit.Unit_Released_For_Group__c = 'Test_Release_Group';

        Test.startTest();
        runAction(oldUnit, newUnit);
        Test.stopTest();

        Group releaseGroup = [
            SELECT Id
            FROM Group
            WHERE DeveloperName = 'Test_Release_Group'
            LIMIT 1
        ];

        List<Units__Share> shares = [
            SELECT Id, UserOrGroupId, AccessLevel
            FROM Units__Share
            WHERE ParentId = :newUnit.Id
            AND RowCause = 'Manual'
        ];

        System.assertEquals(1, shares.size());
        System.assertEquals(releaseGroup.Id, shares[0].UserOrGroupId);
        System.assertEquals('Read', shares[0].AccessLevel);
        }
    }

   
    @IsTest
    static void testBlockedUnitHasNoManualShare() {
        User u = getTestUser();

        System.runAs(u) {


        Units__c oldUnit = createUnit();

        Units__c newUnit = oldUnit.clone(true, false, false, false);
        newUnit.Status__c = 'Blocked';
        newUnit.Sharing_Type__c = 'Global';

        Test.startTest();
        runAction(oldUnit, newUnit);
        Test.stopTest();

        List<Units__Share> shares = [
            SELECT Id
            FROM Units__Share
            WHERE ParentId = :newUnit.Id
            AND RowCause = 'Manual'
        ];

        System.assertEquals(
            0,
            shares.size(),
            'Blocked Units should not have manual shares.'
        );
        }
    }
}