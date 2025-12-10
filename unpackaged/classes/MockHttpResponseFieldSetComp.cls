@isTest
public class MockHttpResponseFieldSetComp implements HttpCalloutMock 
{
    public HTTPResponse respond(HTTPRequest req) 
    {

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"customerId": "260203","checkinUrl": null}');
        res.setStatusCode(200);
        return res;
    }
}