@isTest
public Class RestTalkDeskAPITest
{
  
    @testsetup
    public static Void testsetup(){
        
    }
    
    public Static testmethod  Void checkDuplicates(){
        
        RestTalkDeskAPI.RequestWrapper request = new RestTalkDeskAPI.RequestWrapper();
        
        
        //request.opportunityId=opp1.Id;
        //request.contactsToValidates=lstcontactsWrap;
        
        String jsonMsg = JSON.serialize(request); 
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();            
        req.requestURI = '/services/apexrest/talkdesktosf';
        
        system.debug(req.requestURI);
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.response = res;
        RestContext.request  = req;
        
        RestTalkDeskAPI.ResponseWrapper response = RestTalkDeskAPI.doPost();
    }
    
    public Static testmethod  Void checkSuccess(){
        
        RestTalkDeskAPI.RequestWrapper request = new RestTalkDeskAPI.RequestWrapper();
        
        
        request.bodystr='11111111111RRRSplitRRR500O900000HSfXwIALRRRSplitRRRTestRRRSplitRRRaaaa';
        
        
        String jsonMsg = JSON.serialize(request); 
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();            
        req.requestURI = '/services/apexrest/talkdesktosf';
        
        system.debug(req.requestURI);
        req.httpMethod = 'Post';
        req.requestBody = Blob.valueof(jsonMsg);
        RestContext.response = res;
        RestContext.request  = req;
        
        RestTalkDeskAPI.ResponseWrapper response = RestTalkDeskAPI.doPost();
    }
}