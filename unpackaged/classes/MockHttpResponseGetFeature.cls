@isTest
public class MockHttpResponseGetFeature implements HttpCalloutMock 
{
    public HTTPResponse respond(HTTPRequest req) 
    {

        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setBody('{"presenceEnabled":0,"isSocialEnabled":{"enabled":1,"price":null,"unit":null,"minimumUnit":0},"isSocialCrmEnabled":{"enabled":1,"price":null,"unit":null,"minimumUnit":0},"presenceOpted":{"enabled":1,"price":null,"unit":null,"minimumUnit":0},"isSurveyEnabled":{"enabled":1,"price":null,"unit":null,"minimumUnit":0},"manageServiceEnabled":null,"messengerEnabled":1,"chatWidgetEnabled":{"enabled":1,"price":null,"unit":null,"minimumUnit":0},"websiteIntegration":1,"businessPresenceSource":null,"enableReferral":0,"googleSellerRating":{"enabled":1,"price":null,"unit":null,"minimumUnit":0},"professionalService":{"enabled":1,"price":null,"unit":null,"minimumUnit":0},"competitiveAnalysis":{"enabled":1,"price":null,"unit":null,"minimumUnit":0},"analyticsEnabled":{"enabled":1,"price":null,"unit":null,"minimumUnit":0},"basicIntegration":null,"premiumIntegration":null,"bulkCustomSms":1,"liveChat":0,"chatbot":0,"enableReceptionist":0,"isVideoEnabled":null,"isEmailViaInboxEnabled":1,"platinumIntegration":null}');
        res.setStatusCode(200);
              
        return res;
    }
}