global class Batch_ResetAssignmentGroupMember implements Database.Batchable<sObject>,Database.Stateful  {
    private string frequency='';
    global Batch_ResetAssignmentGroupMember(String frequency){
        this.frequency = frequency;
    }
     global Database.QueryLocator start(Database.BatchableContext BC){
          String query = 'SELECT id,Name,Nos_Lead_Assigned__c FROM Assignment_Group_Member__c WHERE Cap_Frequency__c=\''+this.frequency+'\'';
          return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        
        LIST<Assignment_Group_Member__c> listAssinmentMember = (LIST<Assignment_Group_Member__c>) scope;
        for(Assignment_Group_Member__c obj : listAssinmentMember)
        {
	        obj.Nos_Lead_Assigned__c = 0;
        }
        update listAssinmentMember;
    }
    
    global void finish(Database.BatchableContext BC){
        
    }
    
}