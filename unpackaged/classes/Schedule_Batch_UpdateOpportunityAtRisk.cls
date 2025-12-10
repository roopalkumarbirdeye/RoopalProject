public class Schedule_Batch_UpdateOpportunityAtRisk implements Schedulable{
    
    public void execute(SchedulableContext sc){
        Batch_UpdateOpportunityAtRisk oppBatch = new Batch_UpdateOpportunityAtRisk();
        Database.executeBatch(oppBatch, 10);
    }

}