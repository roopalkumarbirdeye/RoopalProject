global class LeadAssignmentBatch implements Database.Batchable<sObject> {
    
    public String query; 
    public  List<String> exception_List = new List<String>();
    public string ObjectType;    
    
    public LeadAssignmentBatch(String ObjectType)
    {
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
        Database.DMLOptions dmo = new Database.DMLOptions();
        dmo.assignmentRuleHeader.useDefaultRule= true;      
        for( Lead ld : scope ){
            ld.setOptions(dmo);
        }
        update scope;
    }   
    
    global void finish(Database.BatchableContext BC) {
    }
}