global with sharing class LeadAssignmentBatchScheduler implements Schedulable{
    public String query{get;set;}
    public LeadAssignmentBatchScheduler(){}
    
   global void execute(SchedulableContext sc) {
        
        LeadAssignmentBatch batchable = new LeadAssignmentBatch('LeadAssign');
        ID batchprocessid = Database.executeBatch( batchable, 200 );       
        
          
    }
}