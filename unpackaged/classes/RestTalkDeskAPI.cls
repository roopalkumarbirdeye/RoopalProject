@RestResource(urlMapping='/talkdesktosf/*') 
global without sharing class RestTalkDeskAPI {

    @HttpPost 
    global static ResponseWrapper doPost() {
        RestRequest  req = RestContext.request;
        RestResponse res = RestContext.Response;
        
        try{
            String bodyStr = RestContext.request.requestBody.toString();
            RequestWrapper request = (RequestWrapper)JSON.deserialize(bodyStr, RequestWrapper.class);
            system.debug('Request Body--->'+request.bodyStr);
            LIST<String> stringARR= request.bodyStr.split('RRRSplitRRR');
            String interactionId =stringARR[0];
            interactionId = interactionId.trim();
            system.debug('stringinteractionId--->'+stringARR[0]);
            system.debug('stringCase--->'+stringARR[1]);
            system.debug('stringRecordingURL--->'+stringARR[2]);
            
            
            LIST<CASE> listCase = new LIST<CASE>([SELECT Id,Talkdesk_Transcript__c,OwnerId FROM CASE WHERE (TD_Interaction_ID__c=:interactionId OR Id=:stringARR[1]) LIMIT 1]);
            
            if(listCase.size()>0){
                listCase[0].Talkdesk_Transcript__c = stringARR[2] +' '+ listCase[0].Talkdesk_Transcript__c;
                //listCase[0].OwnerId = stringARR[3];
                update listCase;
            }
            return new ResponseWrapper('201', '');
        }
        catch(Exception ex){
            System.debug('The Errors are  --->>> ' + ex.getMessage());
            res.statuscode=Integer.valueof('500');
            return new ResponseWrapper('500', ex.getMessage());
        }
    }
    
    //------------------------------------------------------------------------------------
    // Wrapper class for response
    //------------------------------------------------------------------------------------   
    global  class ResponseWrapper{
        public string statusCode;
        public String message;
       // public DataWrapper data;
        
        public ResponseWrapper(string statusCode, String message){
            this.statusCode= statusCode;
            this.message  = message;
            //this.data     = data;  
        }
    }
    
    public class RequestWrapper{
        public string bodystr;
    }
}