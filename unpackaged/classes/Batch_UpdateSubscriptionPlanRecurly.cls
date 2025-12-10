public class Batch_UpdateSubscriptionPlanRecurly implements Database.Batchable<sObject>, Database.Stateful, Schedulable {
    public void execute(SchedulableContext sc) {
        Batch_UpdateSubscriptionPlanRecurly batchJob = new Batch_UpdateSubscriptionPlanRecurly();
        
        Id batchJobId = Database.executeBatch(batchJob, 100);
    }
    public Database.QueryLocator start(Database.batchableContext info){        
        String query;
        
        query = 'Select id,recurly_v2__Status__c, recurly_v2__Account__c, recurly_v2__Account__r.Birdeye_entity__c,(Select id,recurly_v2__Plan_Name__c from recurly_v2__Recurly_Subscriptions__r where recurly_v2__Subscription_Status__c =\'Active\' order by createddate asc )  from recurly_v2__Recurly_Account__c where recurly_v2__Status__c =\'Active\'  and recurly_v2__Account__r.Birdeye_entity__c =\'Birdeye AU\' ';
        
        
        return Database.getQueryLocator( query );
    }
    public void execute(Database.BatchableContext BC, List<recurly_v2__Recurly_Account__c> RecurlyList){
        try{
            Map<id, String> accountsubsplan  = new Map <id ,String> ();
            Map<id, List<recurly_v2__Recurly_Subscription__c>> SubsaccountMap = New Map <id ,List<recurly_v2__Recurly_Subscription__c>>();
            List<recurly_v2__Recurly_Account__c> RecrulyListnew =New List <recurly_v2__Recurly_Account__c>();
            List<recurly_v2__Recurly_Subscription__c> subsrecurlylist =new List<recurly_v2__Recurly_Subscription__c>();
      //      List<servicecontract> ServicecontractUpdateList =new List<servicecontract>();
            List<Account> accountUpdateList =new List<Account>();
            Set <Id> subsaddons = new Set<id> ();
            // Map<id, List<recurly_v2__Recurly_Subscription__c>> SubsaccountMap = New Map <id ,List<recurly_v2__Recurly_Subscription__c>>();
            for(recurly_v2__Recurly_Account__c eachrecurly : RecurlyList){  
                if (eachrecurly.recurly_v2__Recurly_Subscriptions__r !=null && eachrecurly.recurly_v2__Recurly_Subscriptions__r.size()>1){
                    RecrulyListnew.add(eachrecurly);
                    for (recurly_v2__Recurly_Subscription__c eachsubs :eachrecurly.recurly_v2__Recurly_Subscriptions__r) { 
                        subsaddons.add(eachsubs.id);
                        if(SubsaccountMap.containsKey(eachrecurly.recurly_v2__Account__c)){
                            subsrecurlylist = SubsaccountMap.get(eachrecurly.recurly_v2__Account__c);
                            subsrecurlylist.add(eachsubs);
                            SubsaccountMap.put(eachrecurly.recurly_v2__Account__c,subsrecurlylist);
                        }else{
                            SubsaccountMap.put(eachrecurly.recurly_v2__Account__c, new List<recurly_v2__Recurly_Subscription__c>{eachsubs});    
                        }
                    }
                }
                
            }
            Set<id> subsaddonsList = new set<id>();
            if ( subsaddons !=null && subsaddons.size()>0){
                for (recurly_v2__Subscription_Add_On__c eachsubaddons : [Select id,recurly_v2__Plan_Add_On__r.Name,recurly_v2__Subscription__c  from recurly_v2__Subscription_Add_On__c where recurly_v2__Subscription__c in :subsaddons and recurly_v2__Plan_Add_On__r.Name ='Managed services for cube'  ] ){
                    subsaddonsList.add(eachsubaddons.recurly_v2__Subscription__c);
                }
            }
            if (SubsaccountMap !=null && SubsaccountMap.size()>0){
                for ( id  eachAccount : SubsaccountMap.keyset()){
                    for (recurly_v2__Recurly_Subscription__c eachsubs : SubsaccountMap.get(eachAccount) ){
                        if ( !subsaddonsList.contains(eachsubs.id)){
                            accountsubsplan.put(eachAccount, eachsubs.recurly_v2__Plan_Name__c) ;
                        }
                    }  
                    
                }
                
            }
            
            if (accountsubsplan !=null && accountsubsplan.size()>0){
                
                for (account acc : [ Select id ,Subscription_Plan__c /*,(select id,Plan_name__c from ServiceContracts where Status ='Active' order by createddate desc limit 1  ) */ from account where id in :accountsubsplan.keyset()]){
                    if (accountsubsplan.get(Acc.id) !=null){
                        if(acc.Subscription_Plan__c ==null  || (acc.Subscription_Plan__c != null &&  acc.Subscription_Plan__c != accountsubsplan.get(Acc.id)) ){
                            acc.Subscription_Plan__c =accountsubsplan.get(Acc.id);
                            accountUpdateList.add(acc);
                        }
                    }
               /*     for (servicecontract servicecon : acc.ServiceContracts ){
                        if (accountsubsplan.get(Acc.id) !=null){
                            if(servicecon.Plan_name__c ==null  || (servicecon.Plan_name__c != null &&  servicecon.Plan_name__c != accountsubsplan.get(Acc.id)) ){
                                servicecon.Plan_name__c =accountsubsplan.get(Acc.id);
                                
                                ServicecontractUpdateList.add(servicecon);
                            }
                        }
                    } */
                    
                }
            }
        /*    if (ServicecontractUpdateList !=null && ServicecontractUpdateList.size()>0){
                
                update ServicecontractUpdateList;                
            } */
            
            if (accountUpdateList !=null && accountUpdateList.size()>0){
                update accountUpdateList;  
                
            }
            
        }catch(Exception ex){                         
            batchProcessUtil.sendErrorNotificationEmail ('Batch_UpdateSubscriptionPlanRecurly.execute method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Batch_UpdateSubscriptionPlanRecurly.execute');
            System.debug('Message --> '+ex.getMessage()+'Stack_trace --> '+ex.getStackTraceString());
        }
        
    }
    
    public void finish(Database.BatchableContext BC) {                   
    }
    
    
}