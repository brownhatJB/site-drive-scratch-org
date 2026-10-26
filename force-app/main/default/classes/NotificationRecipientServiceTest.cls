@IsTest
public class NotificationRecipientServiceTest {

    private static User createUser(String unique) {
        Profile p = [
            SELECT Id
            FROM Profile
            WHERE Name = 'Standard User'
            LIMIT 1
        ];

        User u = new User(
            FirstName = 'Test',
            LastName = unique,
            Alias = unique.substring(0,4),
            Email = unique + '@test.com',
            Username = unique + Datetime.now().getTime() + '@test.com',
            ProfileId = p.Id,
            TimeZoneSidKey = 'America/Los_Angeles',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US'
        );
        insert u;
        return u;
    }

    @IsTest
    static void testLoadUsers_RecordOwner() {

        User u = createUser('owner1');

        Account acc = new Account(
            Name='Test Account',
            OwnerId=u.Id
        );
        insert acc;

        Notification_Channel__c channel = new Notification_Channel__c(
            Recepient_Type__c='Record Owner'
        );

        Map<Id,User> users =
            NotificationRecipientService.loadUsers(
                new List<SObject>{acc},
                new List<Notification_Channel__c>{channel}
            );

        System.assertEquals(1, users.size());
        System.assert(users.containsKey(u.Id));
    }

    @IsTest
    static void testLoadUsers_NoUsers() {

        Account acc = new Account(Name='Test');
        insert acc;

        Notification_Channel__c channel = new Notification_Channel__c(
            Recepient_Type__c='Static Email'
        );

        Map<Id,User> users =
            NotificationRecipientService.loadUsers(
                new List<SObject>{acc},
                new List<Notification_Channel__c>{channel}
            );

        System.assertEquals(0, users.size());
    }

    @IsTest
    static void testResolveRecipients_RecordOwner_Email() {

        User u = createUser('owner2');

        Account acc = new Account(
            Name='Acc',
            OwnerId=u.Id
        );
        insert acc;

        Map<Id,User> users = new Map<Id,User>{
            u.Id => u
        };

        Notification_Channel__c channel =
            new Notification_Channel__c(
                Recepient_Type__c='Record Owner',
                Channel__c='Email'
            );

        List<String> result =
            NotificationRecipientService.resolveRecipients(
                acc,
                channel,
                users
            );

        System.assertEquals(1, result.size());
        System.assertEquals(u.Email, result[0]);
    }

    @IsTest
    static void testResolveRecipients_RecordOwner_SalesforceNotification() {

        User u = createUser('owner3');

        Account acc = new Account(
            Name='Acc',
            OwnerId=u.Id
        );
        insert acc;

        Map<Id,User> users = new Map<Id,User>{
            u.Id => u
        };

        Notification_Channel__c channel =
            new Notification_Channel__c(
                Recepient_Type__c='Record Owner',
                Channel__c='Salesforce Notification'
            );

        List<String> result =
            NotificationRecipientService.resolveRecipients(
                acc,
                channel,
                users
            );

        System.assertEquals(1, result.size());
        System.assertEquals(String.valueOf(u.Id), result[0]);
    }

    @IsTest
    static void testResolveRecipients_EmailField() {

        Contact c = new Contact(
            LastName='Test',
            Email='contact@test.com'
        );
        insert c;

        Notification_Channel__c channel =
            new Notification_Channel__c(
                Recepient_Type__c='Email Field',
                Recipient_Field__c='Email'
            );

        List<String> result =
            NotificationRecipientService.resolveRecipients(
                c,
                channel,
                new Map<Id,User>()
            );

        System.assertEquals(1, result.size());
        System.assertEquals('contact@test.com', result[0]);
    }

    @IsTest
    static void testResolveRecipients_StaticEmail() {

        Account acc = new Account(Name='Test');
        insert acc;

        Notification_Channel__c channel =
            new Notification_Channel__c(
                Recepient_Type__c='Static Email',
                Static_Email__c='static@test.com'
            );

        List<String> result =
            NotificationRecipientService.resolveRecipients(
                acc,
                channel,
                new Map<Id,User>()
            );

        System.assertEquals(1, result.size());
        System.assertEquals('static@test.com', result[0]);
    }

   
    @IsTest
    static void testResolveRecipients_UnsupportedType() {

        Account acc = new Account(Name='Test');
        insert acc;

        Notification_Channel__c channel =
            new Notification_Channel__c(
                Recepient_Type__c='Unknown'
            );

        List<String> result =
            NotificationRecipientService.resolveRecipients(
                acc,
                channel,
                new Map<Id,User>()
            );

        System.assertEquals(0, result.size());
    }

    @IsTest
    static void testResolveRecipients_RecordOwner_UserNotLoaded() {

        User u = createUser('owner4');

        Account acc = new Account(
            Name='Acc',
            OwnerId=u.Id
        );
        insert acc;

        Notification_Channel__c channel =
            new Notification_Channel__c(
                Recepient_Type__c='Record Owner',
                Channel__c='Email'
            );

        List<String> result =
            NotificationRecipientService.resolveRecipients(
                acc,
                channel,
                new Map<Id,User>()
            );

        System.assertEquals(0, result.size());
    }

@IsTest
static void testResolveRecipients_Group() {

    Profile adminProfile = [
        SELECT Id
        FROM Profile
        WHERE Name = 'System Administrator'
        LIMIT 1
    ];

    User adminUser = new User(
        FirstName = 'Admin',
        LastName = 'User',
        Alias = 'admusr',
        Email = 'admin@test.com',
        Username = 'admin' + System.currentTimeMillis() + '@test.com',
        ProfileId = adminProfile.Id,
        TimeZoneSidKey = 'Asia/Kolkata',
        LocaleSidKey = 'en_US',
        EmailEncodingKey = 'UTF-8',
        LanguageLocaleKey = 'en_US'
    );

    insert adminUser;


    User groupUser = createUser('groupuser');


    Group publicGroup;

    System.runAs(adminUser) {

        publicGroup = new Group(
            Name = 'Test Notification Group',
            DeveloperName = 'Test_Notification_Group',
            Type = 'Regular'
        );

        insert publicGroup;


        GroupMember gm = new GroupMember(
            GroupId = publicGroup.Id,
            UserOrGroupId = groupUser.Id
        );

        insert gm;
    }


    Account acc = new Account(
        Name = 'Group Test Account'
    );

    insert acc;


    Notification_Channel__c channel =
        new Notification_Channel__c(
            Recepient_Type__c = 'Group',
            Channel__c = 'Email',
            Public_Group_API_Name__c = 'Test_Notification_Group'
        );


    List<String> result =
        NotificationRecipientService.resolveRecipients(
            acc,
            channel,
            new Map<Id,User>()
        );


    System.assertEquals(
        1,
        result.size(),
        'Group member email should be returned'
    );

    System.assertEquals(
        groupUser.Email,
        result[0]
    );
}
}