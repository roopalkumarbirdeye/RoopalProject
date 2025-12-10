public class Queueable_Case implements Queueable {
    LIST<Case> listCase = new LIST<Case>(); 
    
    public Queueable_Case(LIST<Case> listCase) { 
        this.listCase = listCase; 
    } 
    public void execute(QueueableContext context) { 
        try{
            for(case cas : listCase ){
                cas.ownerId = system.label.Case_Owner_VA_Team_India;
            }
            update listCase;
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('Queueable_Case\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().publish(ex, 'Queueable_Case.execute');

        }
    }
}