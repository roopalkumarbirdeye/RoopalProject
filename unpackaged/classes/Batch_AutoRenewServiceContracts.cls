/*
@Author:Om Shankar
@Change:New BIRDEYE-67798
@Created Date:- 28 Sep 2020
@modified by: 

@Description :Class to Auto renew service contracts 
*/

public class Batch_AutoRenewServiceContracts {
    public static string message = 'remove class';
    public static void justIncrement(){
        Integer i = 0;
    }
}

/*public class Batch_AutoRenewServiceContracts implements Database.Batchable<sObject>, Database.Stateful {
    public String query; 
    public String subQueryContract{get;set;}
    
    public List<String> exception_List = new List<String>();
    public Date firstDayOfMonth = System.today().toStartOfMonth();
    public Batch_AutoRenewServiceContracts(){
        initQueryCreate();
    }
    
    public void initQueryCreate(){
        subQueryContract=' SELECT Id,startDate,EndDate FROM ContractLineItems ';
        query='SELECT id,accountId,Auto_Renewed__c,ActivationDate,StartDate,EndDate,Type__c,Original_Start_Date__c,Original_End_Date__c,Renewed_From__c,Renewed_To__c,'+' ( '+subQueryContract+' )'  +' from SERVICECONTRACT WHERE ';
        
        query= batchProcessUtil.initQuery(query,'ARSC','Query');
        system.debug('query inside initQueryCreate Final->'+query ); 
    }
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator( query );
    }
    
    public void execute(Database.BatchableContext BC, List<ServiceContract> scope) {
        System.debug('--scope--'+scope.size());
        set<id> setAccountIds=new set<Id>();
        LIST<recurly_v2__Recurly_Subscription__c> lstSubscriptions;
        set<Id> setOfActiveSubs=new set<Id>();
        List<ServiceContract> lstServiceConToUpdate=new List<ServiceContract> ();
        List<ContractLineItem> lstContractItemsToUpdate=new List<ContractLineItem> ();
        try{ 
            
            for(ServiceContract sCon:scope){
                setAccountIds.add(sCon.accountId);
            }
            if(!setAccountIds.isempty()){
                
               lstSubscriptions=new LIST<recurly_v2__Recurly_Subscription__c>([SELECT Id,recurly_v2__Account__c,recurly_v2__Auto_Renew__c,recurly_v2__Subscription_Status__c FROM recurly_v2__Recurly_Subscription__c WHERE recurly_v2__Account__c IN:setAccountIds AND recurly_v2__Subscription_Status__c='Active']);   
               if(lstSubscriptions!=null && !lstSubscriptions.isempty()){
                   for(recurly_v2__Recurly_Subscription__c rObj:lstSubscriptions){
                       setOfActiveSubs.add(rObj.recurly_v2__Account__c);
                   }
               }
            }
            for(ServiceContract sCon :scope){
                if(setOfActiveSubs.contains(sCon.accountId)){
                    Date startDate= sCon.startDate.addMonths(12);
                    Date endDate= sCon.endDate.addMonths(12);
                    sCon.startDate=sCon.startDate.addMonths(12);
                    sCon.endDate=sCon.endDate.addMonths(12);
                    for(ContractLineItem conItem:sCon.ContractLineItems){
                        conItem.startDate=startDate;
                        conItem.endDate=endDate;
                        lstContractItemsToUpdate.add(conItem);
                    }
                    lstServiceConToUpdate.add(sCon);    
                }
            }
            if(!lstServiceConToUpdate.isEmpty()){
                update lstServiceConToUpdate;
            }
            if(!lstContractItemsToUpdate.isEmpty()){
                update lstContractItemsToUpdate;
            }
            
        }catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_AutoRenewServiceContracts.execute'); 
        }
    }
    
    public void finish(Database.BatchableContext BC) {
        
        // execute any post-processing operations
        if(!exception_List.isempty())
            batchProcessUtil.sendErrorNotificationEmail ('Batch_AutoRenewServiceContracts', String.join(exception_List,'\n'));
    }
}*/