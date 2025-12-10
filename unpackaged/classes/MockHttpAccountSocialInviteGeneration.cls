@isTest
global class MockHttpAccountSocialInviteGeneration implements HttpCalloutMock {
    // Implement this interface method
    global HTTPResponse respond(HTTPRequest req){
        
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type','application/json');
            if(req.getEndPoint().contains('gmb')){
                res.setBody('{"channel":"gmb","url":"https://qa.social-integration.com/connect/gmb?token=e7bca1c7-c26e-48eb-81c0-33930beeae69"}');
            }
            else if(req.getEndPoint().contains('facebook')){
                 res.setBody('{"channel":"facebook","url":"https://qa.social-integration.com/connect/channel?token=e7bca1c7-c26e-48eb-81c0-33930beeae69"}');
            }
            else if(req.getEndPoint().contains('twitter')){
                 res.setBody('{"channel":"twitter","url":"https://qa.social-integration.com/connect/twitter?token=e7bca1c7-c26e-48eb-81c0-33930beeae69"}');
            }
            else if(req.getEndPoint().contains('linkedin')){
                 res.setBody('{"channel":"linkedin","url":"https://qa.social-integration.com/connect/linkedin?token=e7bca1c7-c26e-48eb-81c0-33930beeae69"}');
            }
            else if(req.getEndPoint().contains('instagram')){
                 res.setBody('{"channel":"instagram","url":"https://qa.social-integration.com/connect/instagram?token=e7bca1c7-c26e-48eb-81c0-33930beeae69"}');
            }
            system.debug('res-->'+res);
            
            res.setStatusCode(200);
            return res;
    }
        
}