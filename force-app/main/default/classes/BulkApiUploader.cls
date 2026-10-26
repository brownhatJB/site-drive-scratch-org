/**
* @module             : Real_Estate_Module
* @description        : 
* @namespace          : 
* @author             : SREERAM.R
* @group              : 
* @last modified on   : 05-18-2024
* @last modified by   : SREERAM.R
* @last modification  : 
**/
public class BulkApiUploader {
    private static final String API_VERSION = 'v65.0';
    // Use this to get the Salesforce instance URL
    private static String INSTANCE_URL = URL.getOrgDomainUrl().toExternalForm();
    private static final String JOB_ENDPOINT =
        '/services/data/' +
        API_VERSION +
        '/jobs/ingest';
    //This 'after insert' helper class method Create a Bulk API 2.0 job  then Upload data to the job and Close the job.
    @future(callout=true)
    public static void uploadCsvWithBulkApi(
        String contentVersionId,
        String objectApiName,
        String operation
    ) {
        system.debug('contentVersionId:'+contentVersionId);
        system.debug('objectApiName:'+objectApiName);
        system.debug('operation:'+operation);
        
        
        try {
            ContentVersion contentVersion = [
                SELECT VersionData
                FROM ContentVersion
                WHERE ContentDocumentId = :contentVersionId
                LIMIT 1
            ];
            if (contentVersion != null && contentVersion.VersionData != null) {
                String csvData = contentVersion.VersionData.toString();
                String jobEndpoint = INSTANCE_URL + JOB_ENDPOINT;
                String authorizationHeader = 'Bearer ' + UserInfo.getSessionId();
                // Step 1: Create a Bulk API 2.0 job
                Map<String, Object> jobRequestMap = new Map<String, Object>{
                    'object' => objectApiName,
                        'operation' => operation,
                        'externalIdFieldName' => 'Id',
                        'contentType' => 'CSV',
                        'lineEnding' => 'CRLF'
                        };
                            
                String jobRequestBody = JSON.serialize(jobRequestMap);
                HttpRequest jobRequest = createHttpRequest(
                    'POST',
                    jobEndpoint,
                    jobRequestBody,
                    authorizationHeader,
                    false
                );
                HttpResponse jobResponse = sendHttpRequest(jobRequest);
                System.debug(
                    'Job Creation Response - Status Code: ' + jobResponse.getStatusCode()
                );
                System.debug('Job Creation Response Body: ' + jobResponse.getBody());
                if (jobResponse.getStatusCode() == 200) {
                    String jobId = (String) ((Map<String, Object>) JSON.deserializeUntyped(
                        jobResponse.getBody()
                    ))
                        .get('id');
                    // Step 2: Upload data to the job
                    String batchEndpoint =
                        INSTANCE_URL +
                        JOB_ENDPOINT +
                        '/' +
                        jobId +
                        '/batches';
                    HttpRequest batchRequest = createHttpRequest(
                        'PUT',
                        batchEndpoint,
                        csvData,
                        authorizationHeader,
                        true
                    );
                    HttpResponse batchResponse = sendHttpRequest(batchRequest);
                    System.debug(
                        'Batch Upload Response - Status Code: ' +
                        batchResponse.getStatusCode()
                    );
                    System.debug(
                        'Batch Upload Response Body: ' + batchResponse.getBody()
                    );
                    if (batchResponse.getStatusCode() == 201) {
                        System.debug(
                            'Bulk API 2.0 job successfully created, and CSV data uploaded.'
                        );
                        // Step 3: Close the job
                        String closeJobEndpoint = INSTANCE_URL + JOB_ENDPOINT + '/' + jobId;
                        HttpRequest closeJobRequest = createHttpRequest(
                            'PATCH',
                            closeJobEndpoint,
                            '{"state": "UploadComplete"}',
                            authorizationHeader,
                            false
                        );
                        HttpResponse closeJobResponse = sendHttpRequest(closeJobRequest);
                        System.debug(
                            'Job Closing Response - Status Code: ' +
                            closeJobResponse.getStatusCode()
                        );
                        System.debug(
                            'Job Closing Response Body: ' + closeJobResponse.getBody()
                        );
                    } else {
                        System.debug(
                            'Error uploading data to Bulk API 2.0 job: ' +
                            batchResponse.getBody()
                        );
                    }
                } else {
                    System.debug(
                        'Error creating Bulk API 2.0 job: ' + jobResponse.getBody()
                    );
                }
            }
        } catch (QueryException e) {
            System.debug('Query Exception: ' + e.getMessage());
        } catch (Exception e) {
            system.debug('Exception: ' + e.getMessage());
        }
    }
    
    @TestVisible
    private static HttpRequest createHttpRequest(
        String method,
        String endpoint,
        String requestBody,
        String authorizationHeader,
        Boolean isBatch
    ) {
        system.debug('method:'+method);
        system.debug('endpoint:'+endpoint);
        system.debug('requestBody:'+requestBody);
        system.debug('authorizationHeader:'+authorizationHeader);
        system.debug('isBatch:'+isBatch);
        
        HttpRequest request = new HttpRequest();
        try {
            request.setEndpoint(endpoint);
            request.setMethod(method);
            request.setHeader('Authorization', authorizationHeader);
            if (isBatch) {
                // Set the content-type to text/csv for batch requests
                request.setHeader('Content-Type', 'text/csv');
            } else {
                // For job requests, use application/json
                request.setHeader('Content-Type', 'application/json');
            }
            request.setBody(requestBody);
        } catch (Exception e) {
            system.debug('Exception: ' + e.getMessage());
        }
        return request;
    }
    
    @TestVisible
    private static HttpResponse sendHttpRequest(HttpRequest request) {
        Http http = new Http();
        return http.send(request);
    }
}