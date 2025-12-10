/*
    @Name:Sushant Singh
    @Userstory:BIRD-28437
    @Created Date: 04th April 2024
    @Description : Batch Class - Batch_updateConTotalOnAcc
*/


global class Batch_updateConTotalOnAcc implements Database.Batchable<sObject>,Database.Stateful {
    
    public String query {get;set;}
    
    
    public List<String> accountIds;
    global Batch_updateConTotalOnAcc(List<String> accountId)
    {
        accountIds = accountId;
        query='Select id,Contacts_Total__c,(Select id from Contacts) FROM Account where Id IN : accountIds';
        system.debug('query inside initQueryCreate for Batch_updateContactsTotalOnAccount->'+query);      
    }
    
    global Batch_updateConTotalOnAcc ()
    {
        query='Select id,Contacts_Total__c,(Select id from Contacts) FROM Account where';
        query= batchProcessUtil.initQuery(query,'UpdateConCount','Query');
        system.debug('query inside initQueryCreate for Batch_updateContactsTotalOnAccount->'+query);      
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) 
    {
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Account> scope) 
    {
        try 
        { 
            List<Account> accountsToUpdate = new List<Account>();
            
            for(Account acc : scope) {
                Integer totalContacts = 0;
                for(Contact con : acc.Contacts){
                    totalContacts= totalContacts+1;
                }
                if(acc.Contacts_Total__c!=totalContacts) {
                    acc.Contacts_Total__c = totalContacts; 
                    //acc.Temp_Field1__c=true;
                	accountsToUpdate.add(acc);
                }
             /*   else {
                    acc.Contacts_Total__c = 0;  
                } */
            }
            if(accountsToUpdate.size() > 0){
            //    update accountsToUpdate;
            	AccountTriggerHandler_New.isRunTesClass = false;
                Database.SaveResult[] srList = Database.update(accountsToUpdate, false);
                AccountTriggerHandler_New.isRunTesClass = true;
                     for(Database.SaveResult sr:srList){
                         if(!sr.isSuccess()){
                            for(Database.Error err : sr.getErrors()) {Log.get().add('The following error has occurred.\n' + err.getStatusCode() + ': ' + err.getMessage()+ '\n' +'Account fields that affected this error: ' + err.getFields()+ '\n', 'Batch_updateConTotalOnAcc.execute', sr.getId());
                            }
                             
                         }
                     }
            }
            Log.get().publish();
        } 
        catch(Exception ex) 
        {
            batchProcessUtil.sendErrorNotificationEmail ('Batch_updateConTotalOnAcc.execute\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().publish(ex, 'Batch_updateConTotalOnAcc.execute');
        }   
    }   
    
    global void finish(Database.BatchableContext BC) {
        system.debug('The process has been completed');
    }
}