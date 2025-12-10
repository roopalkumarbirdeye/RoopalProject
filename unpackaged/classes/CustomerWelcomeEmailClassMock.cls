@isTest
global class CustomerWelcomeEmailClassMock implements HttpCalloutMock {
    private Integer statusCode;
    global CustomerWelcomeEmailClassMock(Integer statusCode){
        this.statusCode=statusCode;
    }
    
    global HTTPResponse respond(HTTPRequest request) {
        HttpResponse response = new HttpResponse();
        response.setHeader('Content-Type', 'application/json');
        response.setBody('{}');
        response.setStatusCode(this.statusCode);
        return response; 
    }
}