global class chooseContactForPaymentmock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest request) {
     HttpResponse response = new HttpResponse();
     response.setHeader('Content-Type', 'application/json');
       response.setBody('{"Status":2, "Error Message":"Test"}}');
     response.setStatusCode(200);
    return response;
    }
}