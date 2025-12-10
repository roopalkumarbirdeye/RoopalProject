public class CampaignCalloutClass {
    
    @future(callout=true)
    public static void invokeCampaign(Map<Id, String> camIdToValueMap){
        
        for (Id CamId : camIdToValueMap.keySet()){
            string endPointUrl;
            API_Config__c apiConfig = API_Config__c.getInstance('SfdcWebhook_Campaign');
            endPointUrl = apiConfig!=null ?apiConfig.API_URL__c:'';
            //endPointUrl = 'https://preprod-marketing-leadgen.birdeye.com/leadgen/sfdcWebhook/campaign';
            String camFieldValues = camIdToValueMap.get(CamId);
            List<String> camFieldValueList = camFieldValues.split(';');
            CampaignWrapper wrapObj = new CampaignWrapper();
            wrapObj.campaignId = CamId;
            if(camFieldValueList[0] == 'true' ){
                wrapObj.active = true;
            }else{
                wrapObj.active = false;
            }        
            if(camFieldValueList[1] == 'true' ){
                wrapObj.deleted = true;
            }else{
                wrapObj.deleted = false;
            }        
            wrapObj.name = camFieldValueList[2];
            wrapObj.status = camFieldValueList[3];
            wrapObj.type = camFieldValueList[4];
            if(camFieldValueList[5] != 'null'){
                wrapObj.parentCampaignId = camFieldValueList[5];
            }else{
                wrapObj.parentCampaignId = null;
            }
            
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endPointUrl);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');
            request.setTimeout(20000);
            request.setBody(JSON.serializepretty(wrapObj));
            
            HttpResponse response = http.send(request);
            // Parse the JSON response
            if (response.getStatusCode() == 200){
                system.debug('Successfull Campaign Request Sent');
            }
            else{
                batchProcessUtil.sendErrorNotificationEmail ('CampaignCalloutClass.invokeCampaign-->Http callout', request+'\n');
            }
            Log.get().add('Request : '+request+'\n'+'Request body: '+'\n'+'Status code : '+response.getStatusCode(), 'CampaignCalloutClass.invokeCampaign', CamId);
        }
    }
    
    public class CampaignWrapper {
        public Id campaignId;
        public boolean active;
        public boolean deleted;
        public string name;
        public string status;
        public string type;
        public Id parentCampaignId;
    }
}