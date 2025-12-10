global class Batch_UpdateContractDate implements Database.Batchable<sObject> {
	public String query {get;set;}
    
    public void initQueryCreate(){   
        
        query='SELECT Id, Contract_Start_Date__c, Contract_End_Date__c, AccountId, Account.Current_Contract_Start_Date__c, Account.Current_Contract_End_Date__c FROM Opportunity where ';
        
        query= batchProcessUtil.initQuery(query,'UpdateContractDate','Query');
    	
    }
    global Batch_UpdateContractDate(){
        initQueryCreate();        
    }
    global Database.QueryLocator start(Database.BatchableContext BC){
        System.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Opportunity> records){
         try{
             Set<String> accountIds = new Set<String>();
             List<Account> accountsToUpdate = new List<Account>();
             if(records != null && records.size() > 0){
                 for(Opportunity opp : records){
                     if(!accountIds.contains(opp.AccountId) && 
                        (opp.Contract_Start_Date__c != opp.Account.Current_Contract_Start_Date__c || opp.Contract_End_Date__c != opp.Account.Current_Contract_End_Date__c)){
                         Account parentAcc = new Account();
                         parentAcc.Id = opp.AccountId;
                         parentAcc.Current_Contract_Start_Date__c = opp.Contract_Start_Date__c;
                         parentAcc.Current_Contract_End_Date__c=opp.Contract_End_Date__c;
                         accountIds.add(opp.AccountId);
                         accountsToUpdate.add(parentAcc);
                     }
                     
                 }
                 if(accountsToUpdate.size() > 0){
                     
                     Database.SaveResult[] srList = Database.update(accountsToUpdate, false);
                     for(Database.SaveResult sr:srList){
                         if(!sr.isSuccess()){
                            for(Database.Error err : sr.getErrors()) {
                                Log.get().add('The following error has occurred.\n' + err.getStatusCode() + ': ' + err.getMessage()+ '\n' +'Account fields that affected this error: ' + err.getFields()+ '\n', 'Batch_UpdateContractDate.execute', sr.getId());
                            }
                             
                         }
                     }
                 }
                 
             }  
             Log.get().publish();
        }
        catch(Exception ex){Log.get().publish(ex, 'Batch_UpdateContractDate.execute');}
    }
    
    global void finish(Database.BatchableContext BC) {
        
    }
}