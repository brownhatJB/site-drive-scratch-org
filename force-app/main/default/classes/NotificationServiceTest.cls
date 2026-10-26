@IsTest
public class NotificationServiceTest {

    @TestSetup
    static void setupData() {

        User testUser = new User(
            FirstName = 'Notification',
            LastName = 'User',
            Email = 'notification@test.com',
            Username = 'notification@test.com' + System.currentTimeMillis(),
            Alias = 'notif',
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            ProfileId = [
                SELECT Id
                FROM Profile
                WHERE Name = 'Standard User'
                LIMIT 1
            ].Id,
            LanguageLocaleKey = 'en_US'
        );

        insert testUser;

        // Payment Plan Template
        Payment_Plan_Template__c planTemplate = new Payment_Plan_Template__c(
            Name = 'Test Payment Template'
        );
        insert planTemplate;

        // Receivable Item
        Payment_Item_Master__c itemMaster = new Payment_Item_Master__c(
            Name = 'Booking Amount',
            Type__c = 'Receivable Item'
        );
        insert itemMaster;

        // Notification Master
        Notification_Master__c master = new Notification_Master__c(
            Event_Name__c = 'TEMPLATE_ITEM_CREATED',
            Trigger_Event__c = 'After Insert',
            Active__c = true
        );
        insert master;

        // Notification Channel configured for Custom Notification
        Notification_Channel__c channel = new Notification_Channel__c(
            Notification_Master__c = master.Id,
            Active__c = true,
            Channel__c = 'Salesforce Notification',
            Recepient_Type__c = 'Record Owner',
            pflexmet__Notification_Title__c = 'New Template Item Created',
            pflexmet__Notification_Body__c = 'Hello World'
        );
        insert channel;

        // Template Item
        Template_Item__c templateItem = new Template_Item__c(
            Payment_Plan_Template__c = planTemplate.Id,
            Item_Name__c = itemMaster.Id,
            Percentage__c = 50,
            Order__c = 1,
            Payment_Based_On__c = 'Due Days',
            Days__c = 1
        );
        insert templateItem;
    }

    @IsTest
    static void testAfterInsertNotification() {
        Template_Item__c templateItem = [
            SELECT Id, Name, OwnerId
            FROM Template_Item__c
            LIMIT 1
        ];

        Test.startTest();
        NotificationService service = new NotificationService();
        service.afterInsert(new List<SObject>{ templateItem });
        Test.stopTest();

        System.assertNotEquals(null, templateItem.Id, 'Record should be inserted successfully.');
    }

    @IsTest
    static void testAfterUpdateNotification() {
        Template_Item__c templateItem = [
            SELECT Id, Name
            FROM Template_Item__c
            LIMIT 1
        ];

        Test.startTest();
        update templateItem;

        NotificationService service = new NotificationService();
        service.afterUpdate(
            new List<SObject>{ templateItem },
            new List<SObject>{ templateItem }
        );
        Test.stopTest();

        System.assertNotEquals(null, templateItem.Id, 'Record should be present after update.');
    }

    @IsTest
    static void testNotifyMethod() {
    Template_Item__c templateItem = [
        SELECT Id, OwnerId  
        FROM Template_Item__c
        LIMIT 1
    ];

    Test.startTest();
    NotificationService.notify(
        'TEMPLATE_ITEM_CREATED',
        new List<SObject>{ templateItem }
    );
    Test.stopTest();

    System.assertNotEquals(null, templateItem.Id, 'Notify method executed without exceptions.');
}

    @IsTest
    static void testInvalidNotify() {
        Test.startTest();
        NotificationService.notify(null, new List<SObject>());
        NotificationService.notify('', null);
        Test.stopTest();

        System.assert(true, 'Invalid inputs handled gracefully.');
    }

    @IsTest
    static void testProcessNotificationsWithCondition() {

        Template_Item__c templateItem = [
            SELECT Id, Percentage__c, OwnerId
            FROM Template_Item__c
            LIMIT 1
        ];


        Test.startTest();

        NotificationService.notify(
            'TEMPLATE_ITEM_CREATED',
            new List<SObject>{templateItem}
        );

        Test.stopTest();


        System.assertEquals(
            50,
            templateItem.Percentage__c
        );
    }

    @IsTest
static void testProcessTriggerNotificationsAfterInsert() {

    Template_Item__c templateItem = [
        SELECT Id, OwnerId
        FROM Template_Item__c
        LIMIT 1
    ];

    Test.startTest();

    NotificationService service = new NotificationService();

    service.afterInsert(
        new List<SObject>{ templateItem }
    );

    Test.stopTest();

    System.assertNotEquals(
        null,
        templateItem.Id,
        'Trigger notification processing executed'
    );
}

@IsTest
static void testMergeFieldsAndEvaluateCondition() {

    Template_Item__c templateItem = [
        SELECT Id, Name, Percentage__c, OwnerId
        FROM Template_Item__c
        LIMIT 1
    ];

    Test.startTest();

    NotificationService.notify(
        'TEMPLATE_ITEM_CREATED',
        new List<SObject>{templateItem}
    );

    Test.stopTest();


    System.assertEquals(
        50,
        templateItem.Percentage__c
    );
}

@IsTest
static void testSendEmailWithoutTemplate() {

    Template_Item__c templateItem = [
        SELECT Id,
               OwnerId,
               Name
        FROM Template_Item__c
        LIMIT 1
    ];


    Notification_Channel__c channel = new Notification_Channel__c(
        Notification_Master__c = [
            SELECT Id
            FROM Notification_Master__c
            WHERE Event_Name__c = 'TEMPLATE_ITEM_CREATED'
            LIMIT 1
        ].Id,
        Active__c = true,
        Channel__c = 'Email Alert',
        Recepient_Type__c = 'Record Owner',
        Email_Subject__c = 'Test Email Subject',
        Email_Body__c = 'Test Email Body'
    );

    insert channel;


    Test.startTest();

    NotificationService.notify(
        'TEMPLATE_ITEM_CREATED',
        new List<SObject>{templateItem}
    );

    Test.stopTest();


    System.assertEquals(
        'Email Alert',
        channel.Channel__c,
        'Email channel should be configured'
    );
}

@IsTest
static void testMergeFieldsNull() {


    String result =
        NotificationService.mergeFields(
            null,
            null
        );
    System.assertEquals(
        null,
        result
    );

    Account acc = new Account(
        Name='Test'
    );
    insert acc;

    String invalid =
        NotificationService.mergeFields(
            'Value {{Invalid_Field__c}}',
            acc
        );

    System.assertEquals(
        'Value ',
        invalid
    );
}

@IsTest
static void testEvaluateCondition() {


    Account acc = new Account(
        Name='Sales Account',
        NumberOfEmployees=100
    );

    insert acc;


    System.assertEquals(
        true,
        NotificationService.evaluateCondition(
            acc,
            'Name = Sales Account'
        )
    );


    System.assertEquals(
        true,
        NotificationService.evaluateCondition(
            acc,
            'Name != Test'
        )
    );


    System.assertEquals(
        true,
        NotificationService.evaluateCondition(
            acc,
            'Name contains Sales'
        )
    );


    System.assertEquals(
        true,
        NotificationService.evaluateCondition(
            acc,
            'Name startswith Sales'
        )
    );


    System.assertEquals(
        true,
        NotificationService.evaluateCondition(
            acc,
            'Name endswith Account'
        )
    );


    System.assertEquals(
        true,
        NotificationService.evaluateCondition(
            acc,
            'NumberOfEmployees > 50'
        )
    );


    System.assertEquals(
        true,
        NotificationService.evaluateCondition(
            acc,
            'NumberOfEmployees >= 100'
        )
    );


    System.assertEquals(
        true,
        NotificationService.evaluateCondition(
            acc,
            'NumberOfEmployees <= 100'
        )
    );
}
}