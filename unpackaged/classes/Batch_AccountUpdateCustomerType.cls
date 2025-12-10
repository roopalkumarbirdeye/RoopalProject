/*
* @Created Date:- 7th Mar 2024
* @Description : This batch will call ZoomInfoRestCalloutCtrl to make callout from batch.
* @Company : BirdEye
* @Name : Batch_AccountUpdateCustomerType
*/
global class Batch_AccountUpdateCustomerType implements Database.Batchable<sObject>,Database.Stateful {
    public String query;
    public List<String> exception_List = new List<String>();
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        query='SELECT ID,Customer_Type__c,Months_On_Platform__c FROM ACCOUNT WHERE Customer_Type__c = \'Short Term\' AND Months_On_Platform__c > 12 And parentid = null';
        system.debug('query inside initQueryCreate Final->'+query );
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext BC, List<Account> scope){
        List<Account> lstacctoUpdate = new List<Account>();
        try{
            for(Account acc:scope){
                Account tempAcc = new Account(id= acc.Id, Customer_Type__c = 'Tenured Short Term');
                lstacctoUpdate.add(tempAcc);
            }
            if(lstacctoUpdate.size() > 0)
                update lstacctoUpdate;
        }catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString()); Log.get().publish(ex, 'Batch_DeleteDowngradedAccount.execute');
        }
    }
    
    global void finish(Database.BatchableContext BC){
        if(!exception_List.isempty())
            batchProcessUtil.sendErrorNotificationEmail ('Batch_AccountUpdateCustomerType  Batch', String.join(exception_List,'\n'));
    }
}