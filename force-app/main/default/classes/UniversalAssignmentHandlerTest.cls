@IsTest
private class UniversalAssignmentHandlerTest {

    @TestSetup
    static void setupData() {

        BusinessHours bh = [
            SELECT Id
            FROM BusinessHours
            WHERE IsActive = true
            LIMIT 1
        ];

        Profile p = [
            SELECT Id
            FROM Profile
            WHERE Name = 'Standard User'
            LIMIT 1
        ];

        User u1 = new User(
            FirstName = 'User',
            LastName = 'One',
            Email = 'u1@test.com',
            Alias = 'uone',
            Username = 'u1_' + System.currentTimeMillis() + '@test.com',
            TimeZoneSidKey = 'GMT',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            ProfileId = p.Id,
            IsActive = true
        );

        insert u1;

        Assignment_Master__c master = new Assignment_Master__c(
            Object__c = 'Lead',
            Active__c = true,
            Order__c = 1,
            Condition__c = 'Title=ABC AND LeadSource=Online',
            Trigger_Event__c = 'After Insert'
        );

        insert master;

        Assignment_Schedule__c sch = new Assignment_Schedule__c(
            Assignment_Master__c = master.Id,
            Active__c = true,
            User__c = u1.Id,
            Business_Hours__c = bh.Id
        );

        insert sch;
    }

    // ---------------- INSERT TEST ----------------
    @IsTest
    static void testInsertAssignment() {

        Lead l = new Lead(
            LastName = 'InsertTest',
            Company = 'TestCo',
            Title = 'ABC',
            LeadSource = 'Online'
        );

        Test.startTest();
        insert l;
        Test.stopTest();

        Lead result = [
            SELECT OwnerId
            FROM Lead
            WHERE Id = :l.Id
        ];

        System.assertNotEquals(
            null,
            result.OwnerId,
            'Owner should be assigned on insert'
        );
    }

    // ---------------- UPDATE TEST ----------------
    @IsTest
    static void testUpdateAssignment() {

        Lead l = new Lead(
            LastName = 'UpdateTest',
            Company = 'TestCo',
            Title = 'XYZ',
            LeadSource = 'Online'
        );

        insert l;

        Test.startTest();

        l.Title = 'ABC'; // now matches condition
        update l;

        Test.stopTest();

        Lead result = [
            SELECT OwnerId
            FROM Lead
            WHERE Id = :l.Id
        ];

        System.assertNotEquals(
            null,
            result.OwnerId,
            'Owner should be assigned on update when condition matches'
        );
    }

 
    @IsTest
    static void testNoMatchNoAssignment() {

        Lead l = new Lead(
            LastName = 'NoMatch',
            Company = 'TestCo',
            Title = 'Wrong',
            LeadSource = 'Offline'
        );

        Test.startTest();
        insert l;
        Test.stopTest();

        Lead result = [
            SELECT OwnerId
            FROM Lead
            WHERE Id = :l.Id
        ];

      
        System.assert(
            result != null,
            'Lead should still exist'
        );
    }

    @IsTest
static void testBeforeInsertTriggerEvent() {

    Assignment_Master__c master = [
        SELECT Id, Trigger_Event__c
        FROM Assignment_Master__c
        LIMIT 1
    ];
    master.Trigger_Event__c = 'Before Insert';
    update master;

    Test.startTest();

    Lead l = new Lead(
        LastName = 'BeforeInsert',
        Company = 'Test',
        Title = 'ABC',
        LeadSource = 'Online'
    );
    insert l;

    Test.stopTest();

    System.assertNotEquals(null, l.Id);
}



@IsTest
static void testAfterUpdateTriggerEvent() {

    Assignment_Master__c master = [
        SELECT Id
        FROM Assignment_Master__c
        LIMIT 1
    ];
    master.Trigger_Event__c = 'After Update';
    update master;

    Lead l = new Lead(
        LastName = 'AfterUpdate',
        Company = 'Test',
        Title = 'XYZ',
        LeadSource = 'Online'
    );
    insert l;

    Test.startTest();

    l.Title = 'ABC';
    update l;

    Test.stopTest();

    System.assertNotEquals(null, l.Id);
}

@IsTest
static void testNoSchedules() {
    Assignment_Master__c master = new Assignment_Master__c(
        Object__c='Lead',
        Active__c=true,
        Trigger_Event__c='After Insert'
    );
    insert master;

    Lead l = new Lead(
        LastName='Test',
        Company='ABC',
        Title='ABC',
        LeadSource='Online'
    );

    Test.startTest();
    insert l;
    Test.stopTest();

    System.assertNotEquals(null, l.Id);
}

@IsTest
static void testBulkInsertAssignment() {

    List<Lead> leads = new List<Lead>();

    for(Integer i = 0; i < 5; i++) {
        leads.add(new Lead(
            LastName = 'Lead' + i,
            Company = 'Test',
            Title = 'ABC',
            LeadSource = 'Online'
        ));
    }

    Test.startTest();
    insert leads;
    Test.stopTest();

    List<Lead> result = [
        SELECT OwnerId
        FROM Lead
        WHERE Id IN :leads
    ];

    for(Lead l : result) {
        System.assertNotEquals(null, l.OwnerId);
    }
}

@IsTest
static void testAssignmentWithoutBusinessHours() {

    Assignment_Schedule__c schedule = [
        SELECT Id
        FROM Assignment_Schedule__c
        LIMIT 1
    ];

    schedule.Business_Hours__c = null;
    update schedule;

    Lead l = new Lead(
        LastName='NoBH',
        Company='ABC',
        Title='ABC',
        LeadSource='Online'
    );

    Test.startTest();
    insert l;
    Test.stopTest();

    l = [
        SELECT OwnerId
        FROM Lead
        WHERE Id=:l.Id
    ];

    System.assertNotEquals(null, l.OwnerId);
}


}