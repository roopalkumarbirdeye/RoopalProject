/*
@Author:Om Shankar
@Change:New BIRDEYE-96152
@Created Date:- 25 Mar 2022
@modified by: 

@Description :Class to update lead picklist fields on Yea/No
*/
public class Batch_UpdateMobileTextableOnLead implements Database.Batchable<sObject>, Database.Stateful {
    
    public String objectName='Lead';
    public String query;
    public List<String> exception_List = new List<String>();
   
    public Batch_UpdateMobileTextableOnLead(){
        initQueryCreate();
        
    }
    
    
    public void initQueryCreate(){
        query='SELECT id, WhoId, Description,SalesLoft1__SalesLoft_Type__c FROM Task where ' ;
        query= BatchProcessUtil.initQuery(query,'MOBTEX','Query');
        system.debug('query inside initQueryCreate Final->'+query );
    }
    
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator( query );
    }
    
    public void execute(Database.BatchableContext BC, List<sObject> scope) {
        System.debug('--scope--'+scope.size());
        
        Map<id,lead>mapofLeads=new Map<id,lead>();
        try{
            
            if(objectName!=null && objectName=='Lead'){
                set<Id> leadIds=new set<Id>();
                
                Lead leadObj;
                for(sobject sObj : scope)
                {
                    Task t=(Task)sObj;
                    if(t.whoid<>null&& t.Description!=null &&  t.Description.containsIgnoreCase('status: undelivered') ) 
                    {
                        leadObj=new Lead();
                        leadObj.Id=t.whoId;
                        leadObj.Mobile_Textable__c='No';
                        mapofLeads.put(t.whoId,leadObj);
                    }else{
                        leadObj=new Lead();
                        leadObj.Id=t.whoId;
                        leadObj.Mobile_Textable__c='Yes';
                        mapofLeads.put(t.whoId,leadObj);
                    }
                }
                
            }
           
            
            if(!mapofLeads.isempty()){
                update mapofLeads.values();
            }
            
        }catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            batchProcessUtil.sendErrorNotificationEmail ('Batch_UpdateMobileTextable ', String.join(exception_List,'\n'));
            Log.get().publish(ex, 'Batch_UpdateMobileTextableOnLead.execute');
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        if(!exception_List.isempty()){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_UpdateMobileTextable ', String.join(exception_List,'\n'));
        }
        
    }
}