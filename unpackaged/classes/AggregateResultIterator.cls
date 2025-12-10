global class AggregateResultIterator implements Iterator<AggregateResult> {
   AggregateResult [] results {get;set;}
   // tracks which result item is returned
   Integer index {get; set;} 
         
   global AggregateResultIterator() {
      index = 0;
      // Fire query here to load the results
      String query = 'select Jira_Assignee__c from case where  status=\'In Development\' and Jira_Assignee__c<>null and Jira_ticket_id__c<>null and type=\'Bug\' group by Jira_Assignee__c';
      results = Database.query(query);            
   } 
   
   global boolean hasNext(){ 
      return results != null && !results.isEmpty() && index < results.size(); 
   }    
   
   global AggregateResult next(){        
      return results[index++];            
   }       
}