global with sharing class Schedule_LeadAssignment implements Schedulable{
    
   global void execute(SchedulableContext sc) {
        
        Batch_LeadAssignment bc= new Batch_LeadAssignment('LeadAssign');
        Database.executeBatch( bc, 200 );                
          
    }
}