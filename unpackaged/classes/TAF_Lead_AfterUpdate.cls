public class TAF_Lead_AfterUpdate implements TriggerAction.AfterUpdate{
    public void AfterUpdate(List<Lead> newList, List<Lead> oldList){
        try{
            List<Lead> leadList = new List<Lead>();
            Map<Id,Lead> oldMap = new Map<Id,Lead>(oldList);
            Map<Id,Lead> newMap = new Map<Id,Lead>(newList);
            boolean runCodeOneTime = false;
            for(Lead newLead: newList){
                if(TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(newLead.Id) == 1 ){
                    leadList.add(newLead);
                }
            }
            LeadSync.updateAccountOppfromLead( newList, newMap, oldList, oldMap);
            LeadSync.updateContactfromLead( newList, newMap, oldList, oldMap);
            //BIRDEYE-122942
            if(!LeadTriggerHandler_New.skipContactsUpdate){
                LeadTriggerHandler_New.updateConvertedContacts(newList,oldMap);
            }
                        
            if(Leadadduser.getleadSignupConfig()<>null && Leadadduser.getleadSignupConfig().enabled__c==true){
                LeadTriggerHandler_New.addUserFreeTrial(newList, oldMap);
            }
            LeadTriggerHandler_New.addToCampaignMember(newList, oldMap);
            LeadTriggerHandler_New.leadToContactConversion(newList, oldMap);
         /*   if(!leadList.isEmpty()){
               LeadTriggerHandler_New.addToCampaignMember(newList, oldMap); 
            } */
        }catch(exception e){
            batchProcessUtil.sendErrorNotificationEmail ('LeadTriggerBeforeInsert.AfterUpdate\n',e.getmessage()+'\n'+e.getStackTraceString() );
        }
    }
}