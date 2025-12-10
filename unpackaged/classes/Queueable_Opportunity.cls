public class Queueable_Opportunity implements Queueable {
    
    List<Opportunity> listOpp = new List<Opportunity>();
    
    public Queueable_Opportunity(List<Opportunity> listOpp){
        this.listOpp = listOpp;
    }
    
    public void execute(QueueableContext context){
        try{
            update listOpp;
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('Queueable_Opportunity\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().publish(ex, 'Queueable_Opportunity.execute');
        }
    }
}