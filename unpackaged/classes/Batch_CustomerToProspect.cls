global class Batch_CustomerToProspect implements Database.Batchable<sObject>, Database.AllowsCallouts {
    public String query {get;set;}
    
    public void initQueryCreate(){
        query='Select Id, AccountNumber, Customer_Segment__c, Type, Account_Status__c, Current_Contract_End_Date__c from Account where ';
        query= batchProcessUtil.initQuery(query,'CustomerToProspect','Query');
    }
    
    global Batch_CustomerToProspect(){
        
        initQueryCreate();        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Account> accountList){
        
        try{
            List<Account> listAccounts = new List<Account>();
            AccountTriggerHandler_New.isCustomerToProspectBatch = true;
            for(Account acc : accountList){
                if(acc.AccountNumber != null){
                //    String statusCode = FieldSetComponentController.RestoreAccountApi(acc.AccountNumber);
                    
             //       if(statusCode == '200'){
                        Account prospect = new Account();
                        prospect.Id = acc.Id;
              //          prospect.Type = 'Prospect';
                        prospect.Inactive_to_Prospect_Conversion_Date__c = System.today();
           //             prospect.Account_Status__c = 'Demo';
                        prospect.Ex_Customer__c = true;
                        listAccounts.add(prospect);
            //        }
             /*       else{
                        Log.get().add('Restore API failed \n'+ 'Status code : '+statusCode+' Account number : '+acc.AccountNumber, 'Batch_CustomerToProspect.execute', acc.Id);
                    } */
               //     FieldSetComponentController.RestoreAccountApiFromBatch(acc.AccountNumber);
                }
                
            }
            if(listAccounts.size() > 0){
                BatchProcessUtil.sendEmail = false;
                Database.SaveResult[] srList = Database.update(listAccounts, false);
                         for(Database.SaveResult sr:srList){
                             if(!sr.isSuccess()){
                                for(Database.Error err : sr.getErrors()) {
                                    Log.get().add('The following error has occurred.\n' + err.getStatusCode() + ': ' + err.getMessage()+ '\n' +'Account fields that affected this error: ' + err.getFields()+ '\n', 'Batch_CustomerToProspect.execute', sr.getId());
                                }
                                 
                             }
                         }
            } 
            Log.get().publish();
            
        }
        catch(Exception ex){
            BatchProcessUtil.sendEmail = true;
            batchProcessUtil.sendErrorNotificationEmail ('Batch_CustomerToProspect.execute',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().publish(ex, 'Batch_CustomerToProspect.execute');
        } 
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
    
}