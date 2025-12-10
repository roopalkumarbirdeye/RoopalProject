@isTest
public class MockHttpResponseGenerator implements HttpCalloutMock 
{
    public HTTPResponse respond(HTTPRequest req) 
    {

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"needsUpdate":true,"lastRefreshRelativeTime":"Today at 5:28 AM","lastRefreshTime":"As of 10/29/2017 5:28 AM"}');
        res.setStatusCode(200);
              
        return res;
    }
}