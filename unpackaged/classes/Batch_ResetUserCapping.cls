global class Batch_ResetUserCapping implements Database.Batchable<sObject>,Database.Stateful  {
    private string frequency='';
    private List<String> exception_List = new List<String>();
    global Batch_ResetUserCapping(String frequency){
        exception_List = new List<String>();
        this.frequency = frequency;
    }
     global Database.QueryLocator start(Database.BatchableContext BC){
          String query ='SELECT Id,Name FROM USER LIMIT 2';
              //'SELECT Id,Name,Nos_Lead_Assigned__c FROM USER WHERE Lead_Cap_Frequency__c=\''+this.frequency+'\'';
          return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope){
        try{ 
            LIST<USER> listUser = (LIST<USER>) scope;
           /* for(USER obj : listUser)
            {
                obj.Nos_Lead_Assigned__c = 0;
            }
            update listUser;*/
        }catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_ResetUserCapping.execute');
        }
    }
    
    global void finish(Database.BatchableContext BC){
        if(exception_List.size()>0){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_ResetUserCapping ', String.join(exception_List,'\n'));
        }
            
    }
}