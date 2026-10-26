/**
 * @module            : Real_Estate_Module
 * @description       : 
 * @namespace         : 
 * @author            : SREERAM.R
 * @group             : 
 * @last modified on  : 12-15-2025
 * @last modified by  : SREERAM.R
**/
@isTest
global class BulkApiHttpMock implements HttpCalloutMock {
    public HttpResponse respond(HttpRequest req) {
        HttpResponse response = new HttpResponse();
        // Mock response for creating a Bulk API 2.0 job
        if (req.getMethod() == 'POST' && req.getEndpoint().contains('/jobs/ingest')) {
            response.setStatusCode(200);
            response.setBody('{"id": "750J7000003EO55IAG"}');  // Sample Job ID
        } 
        // Mock response for uploading CSV data to the job
        else if (req.getMethod() == 'PUT' && req.getEndpoint().contains('/batches')) {
            response.setStatusCode(201);
            response.setBody('{"status": "Success"}');  // Sample status
        } 
        // Mock response for closing the Bulk API 2.0 job
        else if (req.getMethod() == 'PATCH' && req.getEndpoint().contains('/jobs/ingest')) {
            response.setStatusCode(200);
            response.setBody('{"state": "UploadComplete"}');  // Sample job state
        } else {
            // Default mock response
            response.setStatusCode(400);  // Bad Request
            response.setBody('{"error": "Invalid Request"}');
        }

        return response;
    }
}