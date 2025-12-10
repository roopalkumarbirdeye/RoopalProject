@isTest
public class MockHttpResponseNPS implements HttpCalloutMock 
{
    public integer code=200;
    public MockHttpResponseNPS(Integer statusCode){
        code=statusCode;
    }
    public MockHttpResponseNPS(){
        code=200;
    }
    public HTTPResponse respond(HTTPRequest req) 
    {

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"customerId": "260203","checkinUrl": null}');
        res.setStatusCode(code);
        return res;
    }
}