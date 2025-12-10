global class Batch_DeleteLog implements Database.Batchable<sObject>{
    public String query {get;set;}
    
    public void initQueryCreate(){   
        
        query='SELECT Id FROM Log__c where ';
        
        query= batchProcessUtil.initQuery(query,'DeleteLogs','Query');
    	
    }
    global Batch_DeleteLog(){
        initQueryCreate();        
    }
    global Database.QueryLocator start(Database.BatchableContext BC){
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Log__c> logs){
        delete logs;
        Database.emptyRecycleBin(logs);
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }

}