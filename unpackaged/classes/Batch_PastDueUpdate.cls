global class Batch_PastDueUpdate implements Database.Batchable<sObject>, Schedulable{
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT id, name,Total_Past_Due__c from account where';
        query= batchProcessUtil.initQuery(query,'Pastdueupdate','Query');
        system.debug('query inside initQueryCreate Final->'+query ); 
        return Database.getQueryLocator(query);
    }
    global void execute(Database.BatchableContext bc, List<Account> AccList){
        Set<id> accountset =New Set<id> ();
        Set<id> accountset2 =New Set<id> ();
        Map<Id, account> AccMap2 =New  Map<Id, account>();
        Map<id, Account> RecaccMapToUpdate2 = new Map<id, Account >();
        try 
        {
            for (Account acc :AccList){
                accountset.add(acc.id);
                AccMap2.put(acc.id, acc);
                
            }
            List<AggregateResult> reslist2= [SELECT sum(total_due__c) con,  recurly_v2__account__c from  recurly_v2__Recurly_Invoice__c WHERE isDeleted = false AND recurly_v2__status__c = 'Past Due' AND recurly_v2__due_at__c <= TODAY AND recurly_account_status__c = 'Active'  and recurly_v2__Account__c in :accountset  GROUP BY recurly_v2__account__c ];
            if(reslist2 != null && reslist2.size() > 0){ 
                for(AggregateResult res : reslist2) {  
                    accountset2.add((Id)res.get('recurly_v2__Account__c'));
                    if(AccMap2.get((Id)res.get('recurly_v2__Account__c')).Total_Past_Due__c !=(Decimal)res.get('con')){
                        RecaccMapToUpdate2.put((Id)res.get('recurly_v2__Account__c'),new Account(Id=(Id)res.get('recurly_v2__Account__c'),Total_Past_Due__c=(Decimal)res.get('con'))); 
                    }
                }
            }
          //  if(accountset2 !=null && accountset2.size()>0){
                Boolean result=  accountset.removeAll(accountset2);
                if(accountset !=null && accountset.size()>0 ){ 
                    for(id idSet:accountset){ 
                        if(AccMap2.get((Id)idSet).Total_Past_Due__c != 0){
                            
                            RecaccMapToUpdate2.put((Id)idSet,new Account(Id=(Id)idSet,Total_Past_Due__c=0)); 
                        }
                    }
                }
          //  }
            
            if(RecaccMapToUpdate2 !=null && RecaccMapToUpdate2.size()>0){
                update RecaccMapToUpdate2.values();
            }
        } 
        catch(Exception ex) 
        {
            batchProcessUtil.sendErrorNotificationEmail ('Batch_PastDueUpdate.Updatepastdue\n',ex.getmessage()+'\n'+ex.getStackTraceString() );  
            Log.get().publish(ex, 'Batch_PastDueUpdate.execute');
        }  
    }
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
        system.debug('The process has been completed and the past due is updated');
    }
    global void execute(SchedulableContext sc)

     {

     Batch_PastDueUpdate b = new Batch_PastDueUpdate(); 

       database.executeBatch(b);

     }
}