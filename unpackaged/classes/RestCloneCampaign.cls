@RestResource(urlMapping='/cloneCampaign/*')
global with sharing class RestCloneCampaign {
    
    @HttpPost
    global static CloneCampaignResponse doPost() {
        
        String bodyStr = RestContext.request.requestBody.toString();
        system.debug('Request Body--->'+bodyStr );
        RequestWrapper request = (RequestWrapper)JSON.deserialize(bodyStr, RequestWrapper.class);
        system.debug('request'+request);
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;        
        // Extract parameters from the request body
        String campaignId = request.Id;
        String campaignName = request.Name;
        String campaignDescrption = request.Description;
        CloneCampaignResponse obj;
        
        try{
            if ( String.isEmpty(campaignId) || (!String.isEmpty(campaignId) && !campaignId.startsWith('701')) || String.isEmpty(campaignName) || String.isEmpty(campaignDescrption)) {
                res.statusCode = 400;
                obj = new CloneCampaignResponse();obj.status = 'failed';obj.errorMessage = 'Invalid input parameters';
                return obj;
            }
            
            if ( campaignId !=null){
                Campaign cm = [SELECT Id, Name, CreatedBy.Name, ParentId, Description, IsActive, Status, CurrencyIsoCode, (Select Id,CampaignId,HasResponded,IsDefault,Label From CampaignMemberStatuses ) FROM Campaign Where Id =: campaignId];
                
                Campaign newCM = cm.clone(false, true, false, false);
                newCM.Name = campaignName != '' ? campaignName : cm.Name;
                if(cm.ParentId != null) newCM.ParentId = cm.ParentId;
                newCM.Description = campaignDescrption;
                insert newCM;
                
                List<CampaignMemberStatus> campaignMemberStatusesToDelete = [Select Id,CampaignId,HasResponded,IsDefault,Label From CampaignMemberStatus Where CampaignId =: newCM.Id];
                
                //clone the related Campaign Member Statuses
                List<CampaignMemberStatus> campaignMemberStatusesToClone = new List<CampaignMemberStatus>();
                for (CampaignMemberStatus originalMember : cm.CampaignMemberStatuses) {
                    if(originalMember.Label != 'Sent' && originalMember.Label != 'Responded'){
                        CampaignMemberStatus clonedMember = originalMember.clone();
                        clonedMember.CampaignId = newCM.Id;
                        campaignMemberStatusesToClone.add(clonedMember);
                    }
                }
                
                if(campaignMemberStatusesToClone.size() > 0){
                    insert campaignMemberStatusesToClone;
                    if(campaignMemberStatusesToDelete.size() > 0){
                        delete campaignMemberStatusesToDelete;
                    }
                }                
                
                obj = new CloneCampaignResponse();
                obj.status = 'Success';
                obj.errorMessage = null;
                obj.cloneCampaigntId = newCM.Id;
            }
            
        }catch(Exception ex){ obj = new CloneCampaignResponse();obj.status = 'failed';obj.errorMessage = ex.getMessage(); Log.get().publish(ex, 'RestLeadConvertWithAccount.doGet');}
        return obj;
    }
    
    global class RequestWrapper{
        public String Id;
        public String Name;
        public String Description;
    }
    
    global class CloneCampaignResponse{
        public String status{get;set;}
        public String errorMessage{get;set;}
        public String cloneCampaigntId{get;set;}
    }
}