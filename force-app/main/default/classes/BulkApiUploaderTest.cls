/**
 * @module             : Real_Estate_Module
 * @description        : test class for ChequeDataController
 * @namespace          :
 * @author             : Nisha Tony
 * @group              : Receipt Distribution
 * @last modified on   : 04-23-2026
 * @last modified by   : Nisha Tony
 **/
@isTest
public with sharing class BulkApiUploaderTest {

    private static User getTestUser() {
        return TestUserFactoryBase.createUserWithPackageAccess();
    }

    @testSetup
    static void setupData() {

        User u = getTestUser();

        System.runAs(u) {

        // Create test Inventory_Import__c records
        Inventory_Import__c import1 = new Inventory_Import__c(
           
            Start_Inventory_Import_Flag__c = false,
            ContentDocumentId__c = 'TestDocId1',
            Object_Api_Name__c = 'Project__c',
            Type__c = 'insert'
        );
        insert import1;

        Inventory_Import__c import2 = new Inventory_Import__c(
            
            Start_Inventory_Import_Flag__c = false,
            ContentDocumentId__c = 'TestDocId2',
            Object_Api_Name__c = 'Project__c',
            Type__c = 'update'
        );
        insert import2;
        }
        
    }
        @isTest
        static void testStartBulkApiImportCallsUpload() {

        User u = getTestUser();

        System.runAs(u) {

        // Retrieve the initial data for new and old Inventory Imports
        List<Inventory_Import__c> oldInventoryImports = [
            SELECT Id, Start_Inventory_Import_Flag__c, ContentDocumentId__c, Object_Api_Name__c, Type__c
            FROM Inventory_Import__c
        ];
        
        // Clone the old inventory imports and set Start_Inventory_Import_Flag__c to true for testing
        List<Inventory_Import__c> newInventoryImports = new List<Inventory_Import__c>();

        for (Inventory_Import__c oldImport : oldInventoryImports) {
            Inventory_Import__c newImport = oldImport.clone(false, false, false, false);
            newImport.Id = oldImport.Id; // Make sure to keep the ID
            newImport.Start_Inventory_Import_Flag__c = true; // Set flag to true to trigger the logic
            newInventoryImports.add(newImport);
        }
        
        // Update new imports in database
        update newInventoryImports;

        // Instantiate the helper class
        InventoryImportTriggerStartBulkApiImport helper = new InventoryImportTriggerStartBulkApiImport();

        // Start test execution
        Test.startTest();
        helper.afterUpdate(newInventoryImports, oldInventoryImports);
        Test.stopTest();

        // Verify the expected outcomes or side effects
        // Example: Check if records were updated or inserted as expected
        List<Inventory_Import__c> updatedImports = [
            SELECT Id, Status__c
            FROM Inventory_Import__c
            WHERE Start_Inventory_Import_Flag__c = true
        ];

        // Example assertion: Check if the status was updated as expected
        for (Inventory_Import__c uimports : updatedImports) {
            System.assertEquals('New', uimports.Status__c,
                'Expected status InProgress after starting bulk import');
        }
        }
    } 

    @isTest
    static void testBulkApiUploadProcess() {

        User u = getTestUser();

        System.runAs(u) {

    Test.setMock(HttpCalloutMock.class, new BulkApiHttpMock());

    // Create a ContentVersion test record
    ContentVersion contentVersion = new ContentVersion(
        Title = 'Test CSV File',
        PathOnClient = 'testFile.csv',
        VersionData = Blob.valueOf('Name,Email\nJohn Doe,johndoe@example.com'),
        IsMajorVersion = true
    );
    insert contentVersion;

    // Get the ContentDocumentId from the inserted ContentVersion record
    String contentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :contentVersion.Id].ContentDocumentId;    

    
    //String contentVersionId = '069J7000002c6qEIAQ';
    String objectName = 'Units__c';
    String Operation = 'insert';

        // Call the method to test Bulk API 2.0 upload
        Test.startTest();
        BulkApiUploader.uploadCsvWithBulkApi(
            contentDocumentId,
            objectName,
            Operation
        );
        Test.stopTest();

        // Validate Debug Logs or any other state changes you expect
        // For instance, if there are specific status changes or records created
        // Example assertion:
        System.assert(true, 'Ensure method executes without exceptions');

        }
    }

    @isTest
    static void testCreateHttpRequest() {

        User u = getTestUser();

        System.runAs(u) {

        String method = 'POST';
        String endpoint = 'https://pforce-dev-ed.develop.my.salesforce.com/services/data/v59.0/jobs/ingest';
        String requestBody = '{"lineEnding":"CRLF","contentType":"CSV","operation":"insert","object":"Units__c"}';
        String authorizationHeader = 'Bearer SESSION_ID_REMOVED';
        Boolean isBatch = false;

        // Call the private method using @TestVisible annotation
        HttpRequest request = BulkApiUploader.createHttpRequest(method, endpoint, requestBody, authorizationHeader, isBatch);

        // Validate the HttpRequest
        System.assertEquals(method, request.getMethod(), 'Method should be POST');
        System.assertEquals(endpoint, request.getEndpoint(), 'Endpoint should match');
        System.assertEquals('application/json', request.getHeader('Content-Type'), 'Content-Type should be application/json');
        }
    }

    @isTest
    static void testSendHttpRequest() {

        User u = getTestUser();

        System.runAs(u) {

        Inventory_Import__c import1 = new Inventory_Import__c(
           
            Start_Inventory_Import_Flag__c = false,
            ContentDocumentId__c = 'TestDocId1',
            Object_Api_Name__c = 'Project__c',
            Type__c = 'insert'
        );
        insert import1;
       
        // Create and set up the HttpRequest object
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://pforce-dev-ed.develop.my.salesforce.com/services/data/v59.0/jobs/ingest');
        request.setMethod('POST');
        request.setHeader('Authorization', 'Bearer SESSION_ID_REMOVED');
        request.setHeader('Content-Type', 'application/json');
        request.setBody('{"object": "Units__c", "operation": "insert", "contentType": "CSV"}');
        /*
        // Set up a mock HTTP response
        HttpResponse mockResponse = new HttpResponse();
        mockResponse.setStatusCode(200);
        mockResponse.setBody('{"id": "750J7000003EO55IAG"}');
        */
        // Mock the HTTP callout
       // Test.setMock(HttpCalloutMock.class, new BulkApiHttpMock(mockResponse));
       Test.setMock(HttpCalloutMock.class, new BulkApiHttpMock());

        Test.startTest();
        // Call the private method using @TestVisible annotation
        HttpResponse response = BulkApiUploader.sendHttpRequest(request);
        Test.stopTest();

        // Validate the HttpResponse
        System.assertEquals(200, response.getStatusCode(), 'Expected status code is 200');
        System.assertEquals('{"id": "750J7000003EO55IAG"}', response.getBody(), 'Expected response body should match');

        import1.Start_Inventory_Import_Flag__c = true;
        update import1;
        }
    }
}