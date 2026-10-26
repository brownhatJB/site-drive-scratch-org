@IsTest
private class PaymentPlanTemplateEditTest {

    @testSetup
    static void setupData() {

        Payment_Plan_Template__c template = new Payment_Plan_Template__c(
                                                    Name = 'Test Template'
                                                );
        insert template;


        Payment_Item_Master__c receivable =
            new Payment_Item_Master__c(
                Name = 'Apartment Price',
                Type__c = 'Receivable Item'
            );

        Payment_Item_Master__c paymentItem =
            new Payment_Item_Master__c(
                Name = 'Installment 5',
                Type__c = 'Payment Plan Item'
            );

        insert new List<Payment_Item_Master__c>{
            receivable,
            paymentItem
        };

        Milestone__c milestone =
            new Milestone__c( Name = '50% Completion');

        insert milestone;

        Template_Item__c item =
            new Template_Item__c(
                Payment_Plan_Template__c = template.Id,
                Item_Name__c = receivable.Id,
                Payment_Item_Master__c = paymentItem.Id,
                Percentage__c = 50,
                Order__c = 1,
                Payment_Based_On__c = 'Due Days',
                Days__c = 10
            );

        insert item;
    }

    @IsTest
    static void testGetMethods(){

        Payment_Plan_Template__c template =
            [
                SELECT Id
                FROM Payment_Plan_Template__c
                LIMIT 1
            ];

        Test.startTest();

        List<Payment_Item_Master__c> receivable =
            PaymentPlanTemplateEdit.getReceivableItems();

        List<Payment_Item_Master__c> paymentItems =
            PaymentPlanTemplateEdit.getPaymentPlanItems();

        List<Template_Item__c> items =
            PaymentPlanTemplateEdit.getTemplateItems(template.Id);

        List<Milestone__c> milestones =
    PaymentPlanTemplateEdit.getMilestones(template.Id);

        Test.stopTest();

        System.assertEquals(1,receivable.size());
        System.assertEquals(1,paymentItems.size());
        System.assertEquals(1,items.size());
        System.assertEquals(1,milestones.size());
    }


    @IsTest
    static void testSaveTemplateItemInsert(){

       Payment_Plan_Template__c template =
            [
                SELECT Id
                FROM Payment_Plan_Template__c
                LIMIT 1
            ];

        Payment_Item_Master__c receivable =
            [
                SELECT Id
                FROM Payment_Item_Master__c
                WHERE Type__c='Receivable Item'
                LIMIT 1
            ];

        Payment_Item_Master__c paymentItem =
            [
                SELECT Id
                FROM Payment_Item_Master__c
                WHERE Type__c='Payment Plan Item'
                LIMIT 1
            ];

        Template_Item__c item =
            new Template_Item__c(
                Payment_Plan_Template__c = template.Id,
                Item_Name__c = receivable.Id,
                Payment_Item_Master__c = paymentItem.Id,
                Percentage__c = 50,
                Order__c = 2,
                Payment_Based_On__c='Due Days',
                Days__c=20
            );

        Test.startTest();

        Id id =
            PaymentPlanTemplateEdit.saveTemplateItem(item);

        Test.stopTest();
        System.assertNotEquals(null,id);

        Template_Item__c saved =
            [
                SELECT Id
                FROM Template_Item__c
                WHERE Id=:id
            ];
        System.assertNotEquals(null,saved);
    }


    @IsTest
    static void testUpdateTriggerAction(){

        Template_Item__c item =
            [
                SELECT Id, Days__c
                FROM Template_Item__c
                LIMIT 1
            ];

        item.Days__c = 20;

        Test.startTest();
        update item;
        Test.stopTest();

        Template_Item__c updated =
            [
                SELECT Days__c
                FROM Template_Item__c
                WHERE Id=:item.Id
            ];

        System.assertEquals( 20, updated.Days__c );
    }


    @IsTest
    static void testDeleteTemplateItem(){

        Template_Item__c item =
            [
                SELECT Id
                FROM Template_Item__c
                LIMIT 1
            ];

        Test.startTest();

        PaymentPlanTemplateEdit.deleteTemplateItem(
            item.Id
        );

        Test.stopTest();

        System.assertEquals(
            0,
            [
                SELECT COUNT()
                FROM Template_Item__c
                WHERE Id=:item.Id
            ]
        );
    }

    @IsTest
    static void testSaveTemplateItemsInlineEdit(){


        Template_Item__c item =
            [
                SELECT Id, Days__c
                FROM Template_Item__c
                LIMIT 1
            ];

        Template_Item__c draft =
            new Template_Item__c(
                Id=item.Id,
                Days__c=30
            );

        Test.startTest();

        PaymentPlanTemplateEdit.saveTemplateItems(
            new List<Template_Item__c>{
                draft
            }
        );

        Test.stopTest();

        Template_Item__c result =
            [
                SELECT Days__c
                FROM Template_Item__c
                WHERE Id=:item.Id
            ];

        System.assertEquals(30, result.Days__c);
    }

  @IsTest
static void testValidationPercentageFailure(){

    Payment_Plan_Template__c template =
        [
            SELECT Id
            FROM Payment_Plan_Template__c
            LIMIT 1
        ];

    Payment_Item_Master__c paymentItem =
        [
            SELECT Id
            FROM Payment_Item_Master__c
            WHERE Type__c='Payment Plan Item'
            LIMIT 1
        ];

    Template_Item__c existing =
        [
            SELECT Id,
                   Item_Name__c
            FROM Template_Item__c
            LIMIT 1
        ];


    Template_Item__c item = new Template_Item__c(
        Payment_Plan_Template__c = template.Id,
        Item_Name__c = existing.Item_Name__c,
        Payment_Item_Master__c = paymentItem.Id,
        Percentage__c = 101,
        Order__c = 10,
        Payment_Based_On__c = 'Due Days',
        Days__c = 100
    );

    Boolean caught = false;

    Test.startTest();
    try {
        PaymentPlanTemplateEdit.saveTemplateItem(item);
    } catch (AuraHandledException e) {
        caught = true;
    }
    Test.stopTest();

    System.assert(caught, 'Expected AuraHandledException for percentage validation failure');
}


    @IsTest
    static void testMissingPaymentBasedOn(){

        Payment_Plan_Template__c template =
            [
                SELECT Id
                FROM Payment_Plan_Template__c
                LIMIT 1
            ];

        Payment_Item_Master__c receivable =
            [
                SELECT Id
                FROM Payment_Item_Master__c
                WHERE Type__c='Receivable Item'
                LIMIT 1
            ];

        Payment_Item_Master__c paymentItem =
            [
                SELECT Id
                FROM Payment_Item_Master__c
                WHERE Type__c='Payment Plan Item'
                LIMIT 1
            ];

        Template_Item__c item =
            new Template_Item__c(
                Payment_Plan_Template__c=template.Id,
                Item_Name__c=receivable.Id,
                Payment_Item_Master__c=paymentItem.Id,
                Percentage__c=10,
                Order__c=5
            );

        Boolean caught = false;

        Test.startTest();
        try {
            PaymentPlanTemplateEdit.saveTemplateItem(item);
        } catch (AuraHandledException e) {
            caught = true;
        }
        Test.stopTest();

        System.assert(caught, 'Expected AuraHandledException to be thrown');
    }
}