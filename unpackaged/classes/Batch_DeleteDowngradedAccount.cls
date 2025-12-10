/*
    @Name:Faisal Khan
    @Userstory:BIRDEYE-49075
    @Change:New
    @Created Date:- 11th July  2019
    @Description :Batch class for Delete All Lead with Downgraded Bad Data Test Value whose expired date is greater than 30 days
*/

global class Batch_DeleteDowngradedAccount implements Database.Batchable<sObject>,Database.Stateful{
    
    public String query{get;set;} 
    public Date thirtyDays;
    public List<String> exception_List = new List<String>();
    
    public Batch_DeleteDowngradedAccount(){
        Integer days=Integer.valueof(Label.Account_Downgrade_Days);
        thirtyDays=Date.today().addDays(days);
        system.debug('------->>>------>>---thirtyDays->'+thirtyDays);
        initQuery();
    }

    public void initQuery(){         
        query='SELECT ID,(select id from Cases) FROM ACCOUNT WHERE' ;
        query=  BatchProcessUtil.initQuery(query,'AccBadData','Query');
        system.debug('query inside initQueryCreate Final->'+query );
    } 
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        
        return Database.getQueryLocator(query);
    }   

    global void execute(Database.BatchableContext BC, List<Account> scope)
    {
        system.debug('scope scope scope scope->'+scope);
        system.debug('scope scope scope scope-size-->>>'+scope.size());
        List<Case> lstcase=new List<Case>();

        for(Account acc:scope){
            lstcase.addall(acc.Cases);
        }

        try
        {
            AccountTriggerHandler_New.doNotDeleteActiveRecurly = false;
            delete lstcase;
            delete scope;
        }
        
        catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_DeleteDowngradedAccount.execute');
        }   
    }
    
    
    global void finish(Database.BatchableContext BC){
        if(!exception_List.isempty())
        batchProcessUtil.sendErrorNotificationEmail ('Batch_DeleteDowngradedAccount  Batch', String.join(exception_List,'\n'));
    }
}