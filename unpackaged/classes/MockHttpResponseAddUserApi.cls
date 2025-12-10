@isTest
public class MockHttpResponseAddUserApi implements HttpCalloutMock 
{
    public integer code=201;
    public String responseFor='Default';
    public MockHttpResponseAddUserApi(Integer statusCode){
        code=statusCode;
    }
    public MockHttpResponseAddUserApi(Integer statusCode,String responseType){
        code=statusCode;
        responseFor = responseType;
    }
    public MockHttpResponseAddUserApi(){
        code=201;
    }
    public HTTPResponse respond(HTTPRequest req) 
    {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
     //   res.setBody('{"code": 1004,"message": "Session token is invalid"}');
        if(responseFor=='Default'){
            res.setBody('{"totalCount":0,"editableCount":0,"id":1224988,"totalSearches":0,"locationList":[]}');
        }
        if(responseFor=='LocationData'){
            res.setBody('[{"businessnumber":"175266201328668","isSelected":true,"name":"Hi","numLocation":2,"paymentStatus":"unpaid","remarks":""},{"businessnumber":"175266201336175","isSelected":true,"name":"Hi","numLocation":2,"paymentStatus":"Not Paid","remarks":""}]');
        }
     	
        res.setStatusCode(code);
              
        return res;
    }
}