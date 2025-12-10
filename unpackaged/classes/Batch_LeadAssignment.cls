/*
    @Name:Faisal Khan
    @Userstory:BIRDEYE-49075
    @Change:New
    @Created Date:- 11th July  2019
    @Description :Batch class for Assigning All unassigned leads and Lead with 'Downgrade - Unable to Contact' whose expired date is greater than 60 days
*/
global class Batch_LeadAssignment implements Database.Batchable<sObject>{
    
    public Date sixtyDays;
    public String query; 
    public  List<String> exception_List = new List<String>();
    public string ObjectType;    
    
    public Batch_LeadAssignment(String ObjectType)
    {    
        Integer days=Integer.valueof(Label.Lead_Assignment_Days);
        sixtyDays=Date.today().addDays(days);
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
        
        try{
            Database.DMLOptions dmo = new Database.DMLOptions();
            dmo.assignmentRuleHeader.useDefaultRule= true;
            for( Lead ld : scope ){
            system.debug(ObjectType);
                If(ObjectType=='LeadDowngradeAssign')
                {
                    //ld.status='New';
                    //ld.Auto_Assignment__c=false;
                    ld.ownerId=Label.Lead_Owner_Assignment;
                }
                ld.setOptions(dmo);
            }

            update scope;
        }
        catch(Exception ex){ 
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_LeadAssignment.execute');
        }
    }   
    
    global void finish(Database.BatchableContext BC) {
        if(!exception_List.isempty())
        batchProcessUtil.sendErrorNotificationEmail ('Batch_LeadAssignment Batch', String.join(exception_List,'\n'));
    }
}