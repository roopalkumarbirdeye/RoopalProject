public class TAF_CampaignMember_BeforeInsert implements TriggerAction.BeforeInsert{
    
    public void beforeInsert(List<CampaignMember> newList){
        try{
            UtilityClass.updateChannel(newList,'CampaignMember');
        }catch(exception e){batchProcessUtil.sendErrorNotificationEmail ('TAF_CampaignMember_BeforeInsert.beforeInsert\n',e.getmessage()+'\n'+e.getStackTraceString() );}
    }
}