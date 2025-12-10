/*
    @Name:Faisal Khan
    @Userstory:BIRDEYE-61260
    @Change:New
    @Created Date:- 2nd feb 2020
    @Description :Mock class for IntegrationStatus Callout
    */
    
@isTest
public class MockIntegrationStatusResponse implements HttpCalloutMock 
{
    public HTTPResponse respond(HTTPRequest req) 
    {

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('[{"Name": "Test","businessNumber": "1234567890","status":"Yes","Id":"00123456789"}]');
        res.setStatusCode(200);
        return res;
    }
}