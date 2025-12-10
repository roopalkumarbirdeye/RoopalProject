global class Batch_ResetLeadCappingOnUsers implements Database.Batchable<sObject>, Database.Stateful {
    
    public String query{get;set;}
    global List<String> exception_List = new List<String>();  
   
    public Batch_ResetLeadCappingOnUsers()
    {   
     initQuery();
    }
    
    public void initQuery()
    {
        	//query='SELECT ID,Name, Maximun_Lead_Capping__c,Current_Assigned_Leads__c,isActive FROM USER WHERE ' ;
            query='SELECT ID,Name, isActive FROM USER WHERE ' ;//Current_Assigned_Leads__c,Maximun_Lead_Capping__c
            query=  BatchProcessUtil.initQuery(query,'LeadCap','Query');
            system.debug('query inside initQueryCreate Final->'+query );
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        return Database.getQueryLocator( query ); 
    }
   
    global void execute(Database.BatchableContext BC, List<User> scope) {
         try{       
               List<User> lstUserToUpdate= new List<User>();
                     for(User usrObj:scope){
                         /*if(usrObj.Current_Assigned_Leads__c!=null){
                           usrObj.Current_Assigned_Leads__c=0;
                           lstUserToUpdate.add(usrObj);
                         }*/
                     }           
                    
                    if(lstUserToUpdate.size()>0 ){
                        update lstUserToUpdate;
                    }
                            
            }catch(Exception ex){
            	exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            	Log.get().publish(ex, 'Batch_ResetLeadCappingOnUsers.execute');
            } 
          
    }   
    
    
    global void finish(Database.BatchableContext BC) {    
       if(!exception_List.isempty())
         batchProcessUtil.sendErrorNotificationEmail ('Batch_updateUserForLeadCapping ', String.join(exception_List,'\n'));
    }
}