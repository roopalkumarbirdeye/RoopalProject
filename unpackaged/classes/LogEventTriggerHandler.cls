public without sharing class LogEventTriggerHandler {
    
    public static void insertLog(List<Log_Event__e> listLogEvent){
        
        List<Log__c> logs = new List<Log__c>(); 
        for(Log_Event__e event : listLogEvent ){
            Log__c log = new Log__c();
            log.Name = event.Source__c	;
            log.Log_Type__c = event.Log_Type__c;
            log.Message__c = event.Message__c; 
            log.Quiddity__c = event.Quiddity__c;
            log.Request_Id__c = event.Request_Id__c;
            log.Parent_Id__c = event.Parent_Id__c;
            log.User_Id__c = event.User_Id__c;
            logs.add(log); 
        } 
        insert logs; 
        
    }
    
    

}