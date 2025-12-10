/*
    @Name:Faisal Khan
    @Userstory:BIRDEYE-50191
    @Change:New
    @Created Date:- 12th July  2019
    @Description :Batch class for Lead assigment after 2 hours of MQL Datetime
*/
global class LeadReAssignmentClaimStartedBatch implements Database.Batchable<sObject>{
    
    public DateTime twoHours;
    public String query; 
    public  List<String> exception_List = new List<String>();
    public string ObjectType;    
    
    public LeadReAssignmentClaimStartedBatch(String ObjectType)
    {
        twoHours=Datetime.now().addhours(Integer.valueof(Label.Lead_Reassign_hours));
        this.objectType = objectType;
        query=' SELECT Id from lead WHERE  ';
        system.debug( query );
        query=BatchProcessUtil.initQuery(query,ObjectType,'Query');
        system.debug('Final Query -->'+query);
    }

    global Database.QueryLocator start(Database.BatchableContext BC) {
        return Database.getQueryLocator( query ); 
    }

    global void execute(Database.BatchableContext BC, List<Lead> scope) {
        System.debug('Lead in Scope size---->'+scope.size());

        try{
            Database.DMLOptions dmo = new Database.DMLOptions();
            dmo.assignmentRuleHeader.useDefaultRule= true;
            for( Lead ld : scope )
            {
                System.debug('Lead in Scope---->'+Ld);
                ld.Auto_Assignment__c=false;             
                ld.setOptions(dmo);
            }
            update scope;
        }
        
        catch(Exception ex)
        {
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());  
            Log.get().publish(ex, 'LeadReAssignmentClaimStartedBatch.execute');
        } 
    }   
    
    global void finish(Database.BatchableContext BC) {
        if(!exception_List.isempty())
        batchProcessUtil.sendErrorNotificationEmail ('LeadReAssignmentClaimStartedBatch', String.join(exception_List,'\n'));
    }
}