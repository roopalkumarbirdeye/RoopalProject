global class Batch_CleanupTasksOnLead implements Database.Batchable<sObject>{
    public String query {get;set;}
    public static Date thirtyDays {get;set;} 
    global Batch_CleanupTasksOnLead(){
        thirtyDays=  Datetime.now().dategmt().addDays(-30);
        initQueryCreate();
    }
 
     public void initQueryCreate(){  
        
        query='Select id,Subject,Description,WhatId,OwnerId from TASK WHERE ';
        query= batchProcessUtil.initQuery(query,'TaskDelete','Query');
        system.debug('query------->'+query);
     }
    global Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(query);
    }
        
    global void execute(Database.BatchableContext bc, List<Task> records){
        try{
            if(!records.isEmpty()){
                delete records;
            }
        }Catch(Exception ex){
           // Log.get().publish(ex, 'Batch_CleanupTasksOnLead.execute');
        }
    }    
    global void finish(Database.BatchableContext bc){
        
    }   
}