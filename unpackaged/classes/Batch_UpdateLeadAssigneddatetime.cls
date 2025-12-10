global class Batch_UpdateLeadAssigneddatetime implements Database.Batchable<sObject>,Database.Stateful{

    public List<String> exception_List = new List<String>();
    public string ownerfield='owner';
    public string statusdowngrad='%down%';
    public string ownerbirdeye='%bird%';
    
     global Database.QueryLocator start(Database.BatchableContext BC){
      string  query='SELECT ID,MQL_DateTime__c,(select id,oldvalue,newvalue,createddate from Histories where field=:ownerfield order by createddate desc limit 1) FROM Lead where isconverted=false and Assigned_Date_Time__c=null AND ((status like :statusdowngrad and (Not owner.name  like :ownerbirdeye)) OR  (NOt status like :statusdowngrad)) Order By MQL_DateTime__c desc';
        System.debug('finalquery'+query);
        return Database.getQueryLocator(query);
    }   

    global void execute(Database.BatchableContext BC, List<Lead> scope)
    {
               
        try
        {
         for(Lead ld:scope){
         
           if(ld.Histories.size()>0){
             ld.Assigned_Date_Time__c=ld.Histories[0].createddate;
           
           }
           else{
              ld.Assigned_Date_Time__c=ld.MQL_DateTime__c;
           }
         
         }
        
           update scope;
        }
        
        catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());  
            Log.get().publish(ex, 'Batch_UpdateLeadAssigneddatetime.execute');
        }   
    }
    
    
    global void finish(Database.BatchableContext BC){
        if(!exception_List.isempty())
        batchProcessUtil.sendErrorNotificationEmail ('Batch_UpdateLeadAssigneddatetime Batch', String.join(exception_List,'\n'));
    }
}