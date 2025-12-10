global with sharing class Schedule_LeadAssignmentDowngrade implements Schedulable{
    
   global void execute(SchedulableContext sc) {
        
        Batch_LeadAssignment bc= new Batch_LeadAssignment('LeadDowngradeAssign');
        Database.executeBatch(bc, 200 );                
          
    }
}