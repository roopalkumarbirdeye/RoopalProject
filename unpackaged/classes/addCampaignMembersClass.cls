// BIRD-12277, BIRD-12348 Convert the Query in Sobject reference as will Call this Method from Lead and Contact Trigger.
public class addCampaignMembersClass implements Queueable{
    Set<Id> setOfObjectId = new Set<Id>();
    String objectType;
    public addCampaignMembersClass(Set<Id> setOfObjectId, String objectType){
        this.setOfObjectId = setOfObjectId;
        this.objectType = objectType;
    }
    public void execute(QueueableContext context){
    	//Map<Id,campaignmember> mapCampM = new Map<Id,campaignmember>();
    	List<CampaignMember> lstCampMember = new List<CampaignMember>();
    	//Map<String,List<String>> mapLeadToCampaign = new Map<String,List<String>>();
    	Map<String,Set<String>> mapSObjectToCampaign = new Map<String,Set<String>>();
    	//Map<String,List<String>> mapNewLeadToCampaign = new Map<String,List<String>>();
        Map<String,Set<String>> mapNewLeadToCampaign = new Map<String,Set<String>>();
        Map<String,Campaign> mapCampaign;
    	//Set<Id> lstOfId;
    	//List<Id> listofId=new List<Id>();
    	//Set<Id> campaignIds = new Set<Id>();
        Set<String> campaignIds = new Set<String>();
        Map<String, Map<String, String>> mapLeadToExistingCampaignMemberId = new Map<String, Map<String, String>>();
        Map<Id,sObject> mapIdSObject = new Map<Id,sObject>();
        try{
            if(!setOfObjectId.isEmpty()){
                String query;
                if(objectType == 'Lead'){
                    query = 'SELECT Id, Campaign_id__c, LT_Lead_Campaign__c, LT_Lead_Medium__c, LT_Lead_Sub_Campaign__c, Marketing_Channel__c, LT_Lead_Content__c, LT_Lead_Campaign_KW__c, LT_MQL_Date_Time__c, LT_Lead_URL__c,LT_Click_URL__c, LeanData_Reporting_Matched_Contact__c FROM ' + objectType + ' WHERE Id IN :setOfObjectId';
                }else{
                    query = 'SELECT Id,Campaign_id__c,LT_Lead_Campaign__c,LT_Lead_Medium__c,LT_Lead_Sub_Campaign__c,Marketing_Channel__c,LT_Lead_Content__c,LT_Lead_Campaign_KW__c,LT_MQL_Date_Time__c,LT_Lead_URL__c,LT_Click_URL__c FROM ' + objectType + ' WHERE Id IN :setOfObjectId';
                }
                List<sObject> records = Database.query(query);
                //List<Lead> leadList=[Select Id,Campaign_id__c from lead where Id IN:setOfObjectId];
                //System.debug('leadList:'+leadList);
                for(sObject objRec:records){
               		Set<String> listofId=new Set<String>();
                    Id recId = (Id)objRec.get('Id');
                    String campaignId = (String)objRec.get('Campaign_id__c');
                    if(campaignId != null){
                        if(campaignId.contains(';')){
                            listofId.addall(campaignId.split(';'));
                        }
                        else{
                            listofId.add(campaignId);
                        }
                        mapSObjectToCampaign.put(recId,listofId);
                        campaignIds.addall(listofId);
                    }
                    
                    mapIdSObject.put(recId, objRec);
                }
                
                if(campaignIds.size() > 0){
                    mapCampaign = new Map<String,Campaign>([SELECT Id from Campaign WHERE id IN:campaignIds]);
                    
                    for(CampaignMember cm : [Select Id, CampaignId, LeadId, Status from CampaignMember where LeadId in:mapSObjectToCampaign.keyset() and CampaignId in:campaignIds]) {
                        if(mapSObjectToCampaign.containsKey(cm.LeadId) && mapSObjectToCampaign.get(cm.LeadId).contains(cm.CampaignId)){
                            if(mapLeadToExistingCampaignMemberId.containsKey(cm.LeadId)){
                                mapLeadToExistingCampaignMemberId.get(cm.LeadId).put(cm.CampaignId, cm.Id);
                            }
                            else{
                                mapLeadToExistingCampaignMemberId.put(cm.LeadId, new Map<String, String>{cm.CampaignId => cm.Id});
                            }
                        }
                    }
                    for(String leadId : mapSObjectToCampaign.keySet()) {
                        if(mapLeadToExistingCampaignMemberId.containsKey(leadId)){
                            for(String campId : mapSObjectToCampaign.get(leadId)){
                                if(mapLeadToExistingCampaignMemberId.get(leadId).containsKey(campId)){
                                    CampaignMember exCM = new CampaignMember();
                                    exCM.Id = mapLeadToExistingCampaignMemberId.get(leadId).get(campId);
                                    exCM.status = 'Responded'; 
                                    lstCampMember.add(exCM);
                                    
                                }
                                else{
                                    if(mapNewLeadToCampaign.containsKey(leadId)){
                                        mapNewLeadToCampaign.get(leadId).add(campId);
                                    }
                                    else{
                                        mapNewLeadToCampaign.put(leadId, new Set<String>{campId});
                                    }
                                }
                            }
                        }
                        else{
                            if(mapSObjectToCampaign.get(leadId) != null && mapSObjectToCampaign.get(leadId).size() > 0){
                                mapNewLeadToCampaign.put(leadId, mapSObjectToCampaign.get(leadId));
                            }
                        }
                    }
                }
               
                if(!mapNewLeadToCampaign.isEmpty()){
                    lstCampMember = addNewCampaignMember(lstCampMember, mapNewLeadToCampaign, mapCampaign, objectType,mapIdSObject);
                }
           //     System.debug('lstCampMember : '+lstCampMember);
                if(lstCampMember.size() > 0){
                    Database.UpsertResult[] results = Database.upsert(lstCampMember,false);
                    for(Integer i = 0 ; i < results.size(); i++){
                        if(!results[i].isSuccess()) {
                            Log.get().add('Error occured while upserting campaign member'+'\n' + results[i].getErrors(), 'addCampaignMembersClass.execute', results[i].getId());
                        }
                        
                    }
                 
                    //isMemberCopied=true;
                }
                
                Log.get().publish();
            }
            
            
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: LeadTriggerHandler_New > addCampaignMembersClass.execute \n',+e.getLineNumber()+'\n'+e.getMessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'addCampaignMembersClass.execute'); 
        }
    }
    
    public static List<CampaignMember> addNewCampaignMember(List<CampaignMember> lstCampMember, Map<String,Set<String>> mapNewLeadToCampaign, Map<String,Campaign> mapCampaign, String objectType, Map<Id,sObject> mapIdSObject){
        
        for(String leadId : mapNewLeadToCampaign.keySet()){
            Set<String> campaignList = mapNewLeadToCampaign.get(leadId);
            sObject objRec;
            if(mapIdSObject.get(leadId) != null)
                objRec = mapIdSObject.get(leadId);
            for(String campId : campaignList){
                if(mapCampaign.containsKey(campId)){
                    CampaignMember newCM = new CampaignMember();
                    newCM.CampaignId = campId;
                    if(objectType == 'Lead'){
                        newCM.LeadId = leadId;
                        if(objRec.get('LeanData_Reporting_Matched_Contact__c') != null){
                            newCM.ContactId =  (String)objRec.get('LeanData_Reporting_Matched_Contact__c');
                        }
                    }else{
                        newCM.ContactId = leadId;
                    }
                    newCM.status = 'Responded';
                    if(objRec != null){
                        newCM.Lead_Campaign__c =objRec.get('LT_Lead_Campaign__c') != null ? (String)objRec.get('LT_Lead_Campaign__c'):'';
                        newCM.Lead_Medium__c = objRec.get('LT_Lead_Medium__c') != null ? (String)objRec.get('LT_Lead_Medium__c') : '';
                        newCM.Lead_Sub_Campaign__c = objRec.get('LT_Lead_Sub_Campaign__c') != null ? (String)objRec.get('LT_Lead_Sub_Campaign__c') : '';
                        //newCM.Marketing_Channel__c = objRec.get('Marketing_Channel__c') != null ? (String)objRec.get('Marketing_Channel__c') : '';
                        newCM.Lead_Content__c = objRec.get('LT_Lead_Content__c') != null ? (String)objRec.get('LT_Lead_Content__c') : '';
                        newCM.Lead_Campaign_KW__c = objRec.get('LT_Lead_Campaign_KW__c') != null ? (String)objRec.get('LT_Lead_Campaign_KW__c') : '';
                        newCM.MQL_DateTime__c = (datetime)objRec.get('LT_MQL_Date_Time__c');
                        newCM.Lead_URL__c = objRec.get('LT_Lead_URL__c') != null ? (String)objRec.get('LT_Lead_URL__c') : '';
                        newCM.Click_URL__c = objRec.get('LT_Click_URL__c') != null ? (String)objRec.get('LT_Click_URL__c') : '';
                    }
                    lstCampMember.add(newCM);
                }
            }
            
        }
        
        return lstCampMember;
    }

}