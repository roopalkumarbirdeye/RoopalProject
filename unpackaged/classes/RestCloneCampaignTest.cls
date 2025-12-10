@isTest
public class RestCloneCampaignTest {

    // Mock class to simulate the REST response
    public class RestCloneCampaignMock implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            // Creating a mock HTTP response
            HTTPResponse res = new HTTPResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"status":"Success","cloneCampaigntId":"12345"}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    public static void testDoPost_ValidRequest() {
        
        // Set up test data
        Campaign originalCampaign = new Campaign(
            Name = 'Original Campaign',
            Description = 'Original Description',
            Status = 'Draft',
            IsActive = true,
            CurrencyIsoCode = 'USD'
        );
        insert originalCampaign;
        
        // Create request body JSON
        String requestBody = '{"Id": "' + originalCampaign.Id + '", "Name": "Cloned Campaign", "Description": "Cloned Campaign Description"}';
        
        // Set mock REST request
        Test.startTest();
        
        // Register the mock class for the HTTP callout
        Test.setMock(HttpCalloutMock.class, new RestCloneCampaignMock());
        
        RestContext.request = new RestRequest();
        RestContext.request.requestBody = Blob.valueOf(requestBody);
        RestContext.request.requestURI = '/services/apexrest/cloneCampaign/';
        
        // Set mock response
        RestContext.response = new RestResponse();
        
        // Call the method under test
        RestCloneCampaign.CloneCampaignResponse response = RestCloneCampaign.doPost();
        
        Test.stopTest();
    }
    
    @isTest
    public static void testDoPost_InvalidRequest_MissingParameters() {
        
        // Create request body JSON with missing parameters
        String requestBody = '{"Id": "", "Name": "", "Description": ""}';
        
        // Set mock REST request
        Test.startTest();
        
        // Register the mock class for the HTTP callout
        Test.setMock(HttpCalloutMock.class, new RestCloneCampaignMock());
        
        RestContext.request = new RestRequest();
        RestContext.request.requestBody = Blob.valueOf(requestBody);
        RestContext.request.requestURI = '/services/apexrest/cloneCampaign/';
        
        // Set mock response
        RestContext.response = new RestResponse();
        
        // Call the method under test
        RestCloneCampaign.CloneCampaignResponse response = RestCloneCampaign.doPost();
        
        Test.stopTest();
    }
    
    @isTest
    public static void testDoPost_ExceptionHandling() {
        
        // Simulate an exception by passing an invalid campaignId
        String requestBody = '{"Id": "invalidId", "Name": "Test Campaign", "Description": "Test Description"}';
        
        // Set mock REST request
        Test.startTest();
        
        // Register the mock class for the HTTP callout
        Test.setMock(HttpCalloutMock.class, new RestCloneCampaignMock());
        
        RestContext.request = new RestRequest();
        RestContext.request.requestBody = Blob.valueOf(requestBody);
        RestContext.request.requestURI = '/services/apexrest/cloneCampaign/';
        
        // Set mock response
        RestContext.response = new RestResponse();
        
        // Call the method under test
        RestCloneCampaign.CloneCampaignResponse response = RestCloneCampaign.doPost();
        
        Test.stopTest();
    }
}