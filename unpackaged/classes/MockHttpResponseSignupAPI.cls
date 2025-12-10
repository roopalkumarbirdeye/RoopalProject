@isTest
public class MockHttpResponseSignupAPI implements HttpCalloutMock 
{
    public HTTPResponse respond(HTTPRequest req) 
    {

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"businessId": 100032180,"userId": 0,"name": "teststst12345","sessionToken": null,"templateid": 0,"isAggregationRequired": 1,"type": "Business","businessNumber": 158321719617586,"competitorAccId": null,"businessAlreadyPresent": true,"sfdcAccountId": null,"sfdcOpportunityId": null}');
        res.setStatusCode(200);
              
        return res;
    }
}