public class TAF_Lead_AfterInsert implements TriggerAction.AfterInsert{
    public void AfterInsert(List<Lead> newList){
        try{
            LeadTriggerHandler_New.addToCampaignMember(newList, null);
            Lead_Counter__c lc = Lead_Counter__c.getorgdefaults();
            Integer month = date.today().month();  
            if(lc.month__c<>month){
                lc.Dental_SMB_Group_Count__c=0;
                lc.Legal_SMB_Group_Count__c=0;
                lc.month__c=month;
                update lc;
            }
        }catch(exception e){
            batchProcessUtil.sendErrorNotificationEmail ('LeadTriggerBeforeInsert.AfterInsert\n',e.getmessage()+'\n'+e.getStackTraceString() );
        }
    }
}