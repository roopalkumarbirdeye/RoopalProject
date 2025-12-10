/*
    @Name:Faisal Khan
    @Userstory:BIRDEYE-49075
    @Change:New
    @Created Date:- 12th July  2019
    @Description :Batch class for Delete All Lead with Downgraded Bad Data Test Value whose expired date is greater than 30 days
*/
global class Batch_DeleteDowngradedLead  implements Database.Batchable<sObject>,Database.Stateful{

    public String query{get;set;}
    public Date thirtyDays;

    public List<String> exception_List = new List<String>();
    
    public Batch_DeleteDowngradedLead(){
        Integer days=Integer.valueof(Label.Lead_Downgrade_Days);
        thirtyDays=Date.today().addDays(days);
        initQuery();
    }
    
    public void initQuery(){
        
        query='SELECT ID,Expired_Date__c FROM Lead WHERE' ;
        query=  BatchProcessUtil.initQuery(query,'LeadBadData','Query');
        system.debug('query inside initQueryCreate Final->'+query );
    } 
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        
        return Database.getQueryLocator(query);
    }    
    
    global void execute(Database.BatchableContext BC, List<Lead> scope)
    {
        
        try
        {
            
            Database.Delete(scope,false);
            
        }
        
        catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_DeleteDowngradedLead.execute');
        }   
    }
    
    
    global void finish(Database.BatchableContext BC){
        if(!exception_List.isempty())
        batchProcessUtil.sendErrorNotificationEmail ('Batch_DeleteDowngradedLead Batch', String.join(exception_List,'\n'));
    }
}