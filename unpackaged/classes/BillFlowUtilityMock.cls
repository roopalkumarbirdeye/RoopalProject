@isTest
public class BillFlowUtilityMock implements HttpCalloutMock {
    Integer statusCode = 200;

    public HTTPResponse respond(HTTPRequest request) {
        // Create a fake response
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        response.setBody('{"animals": ["majestic badger", "fluffy bunny", "scary bear", "chicken", "mighty moose"]}');
   		response.setStatusCode(this.statusCode);
        return response; 
    }
    
    public BillFlowUtilityMock(){
        this.statusCode = 200;
    }
    
    public BillFlowUtilityMock(Integer code){
        this.statusCode = code;
    }
    
    
}