@isTest
public class MockHttpResponseCRMSync implements HttpCalloutMock {
    public HTTPResponse respond(HTTPRequest req){
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        //BIRDEYE-123091 -Appointments & Appointments Pro - Bizapps
        res.setBody('[{"name":"123","version":"","type":["3rd Party - BusinessMind","3rd Party - Salesforce","3rd Party - Sikka"],"integrationTier":"Platinum","availability":["Resellers","Direct"],"countries":["CA","NZ","US"],"products":[{"label":"Appointments Pro","is2Way":false},{"label":"Google Seller Ratings ","is2Way":true},{"label":"Benchmarking ","is2Way":true},{"label":"Pages","is2Way":false}],"enabled":false}]');
        res.setStatusCode(200);
              
        return res;
    }
}