Public Class Trigger_RecurlyAccountHandler
{
    //update total past due and latest subscription expiration date on account
    public void updateExpiredAtAccount(List<recurly_v2__Recurly_Account__c> triggerNew, Map<Id,recurly_v2__Recurly_Account__c> oldMap)
    {
        List<recurly_v2__Recurly_Account__c> lstObjRacc = new List<recurly_v2__Recurly_Account__c>();
        Set<id> setaccIds = new Set<Id>();
        List<aggregateresult> lstDue;
        Map<Id,Decimal> mapAccSum = new Map<Id,Decimal>();
        Map<Id,Account> mapAcc;
        
        for(recurly_v2__Recurly_Account__c objRacc : triggerNew)
        {
            if(objRacc.recurly_v2__Deleted_At__c<>null && objRacc.recurly_v2__Deleted_At__c<>oldMap.get(objRacc.id).recurly_v2__Deleted_At__c && oldMap.get(objRacc.id).recurly_v2__Deleted_At__c==null)
            {
                lstObjRacc.add(objRacc);
                setaccIds.add(objRacc.recurly_v2__Account__c);
            }
        }
        
        if(!setaccIds.isempty())
        {
            
            lstDue = [select recurly_v2__Account__c,sum(Total_Due__c) due from recurly_v2__Recurly_Invoice__c where recurly_v2__Account__c in:setAccIds and Total_Due__c>0 and recurly_v2__Status__c='Past Due' group by recurly_v2__Account__c] ;  
            mapAcc = new Map<Id,Account>([select id,last_billed_on__c,Subscription_Expiration_Date__c,Total_past_due__c,(Select id,recurly_v2__Account__c,recurly_v2__Expired_At__c from recurly_v2__Recurly_Subscriptions__r where recurly_v2__Expired_At__c<> null and recurly_v2__Account__c<>null order by recurly_v2__Expired_At__c desc limit 1 ) from account where id in: setAccIds]);
            List<Account> lstAcctoUpdate = new List<Account>();
            
            
            for(aggregateresult agr : lstDue)
            {
                mapAccSum.put((Id)agr.get('recurly_v2__Account__c'),(Decimal)agr.get('due'));                
            } 
            
            for(recurly_v2__Recurly_Account__c objRacc: lstObjRacc )
            {
                
                Account objAcc = mapAcc.get(objRacc.recurly_v2__Account__c);
                
                if(objAcc<>null)
                {
                    //update total past due                 
                    objAcc.Total_past_due__c=mapAccSum.get(objAcc.id);
                    
                    //Update Latest subscription expiration date
                    if(objAcc.recurly_v2__Recurly_Subscriptions__r<>null && objAcc.recurly_v2__Recurly_Subscriptions__r.size()>0)  
                    {
                        Date expDt = (objAcc.recurly_v2__Recurly_Subscriptions__r[0].recurly_v2__Expired_At__c).date();
                        if(objacc.Subscription_Expiration_Date__c == null)
                            objacc.Subscription_Expiration_Date__c = expDt;
                        else if(expDt>objacc.Subscription_Expiration_Date__c)
                            objacc.Subscription_Expiration_Date__c = expDt;
                        
                    }                    
                    
                }                
                
            }
            
            update mapAcc.values();            
        }
        
        
    }
    public void Childcal(List<recurly_v2__Recurly_Account__c> triggerNew){
        Set<Id> recaccIdSet = new Set<id>();
        if(triggerNew != null && triggerNew.size() >0){
            for(recurly_v2__Recurly_Account__c objRecacc : triggerNew){
                if(objRecacc.recurly_v2__Account__c != null){
                    recaccIdSet.add(objRecacc.recurly_v2__Account__c);
                }	
            }
        } 
        
        List<Date> Acclist= new List<Date>();
        Map<id, Account> RecaccMapToUpdate = new Map<id, Account >();
        List<AggregateResult> reslist = [SELECT Count(id) con , recurly_v2__account__c FROM recurly_v2__Recurly_Account__c WHERE recurly_v2__account__c in:recaccIdSet and recurly_v2__account__c!=null AND  isDeleted = false AND recurly_v2__status__c = 'Active' AND recurly_v2__account__r.accountnumber != NULL GROUP BY recurly_v2__account__c ];
        
        if(reslist != null && reslist.size() > 0){ 
            for(AggregateResult res : reslist){
                RecaccMapToUpdate.put((Id)res.get('recurly_v2__account__c'),new Account(Id=(Id)res.get('recurly_v2__account__c'),of_Active_Recurly_Accounts__c=(Integer)res.get('con')));
                
            }
        }
        
        else { 
            for(id idSet:recaccIdSet){ 
                
                RecaccMapToUpdate.put((Id)idSet,new Account(Id=(Id)idSet,of_Active_Recurly_Accounts__c=0)); 
                
            }
        }
            try{
                if(RecaccMapToUpdate !=null && RecaccMapToUpdate.size()>0){
                    update RecaccMapToUpdate.values();
                }
            }catch(DmlException de){
                System.debug(de);
            }
            
        }
    
    public static void resetCloseLostAPIFlag(List<recurly_v2__Recurly_Account__c> newVersions, List<recurly_v2__Recurly_Account__c> oldVersions){
        Integer i;
        for(i = 0 ; i < newVersions.size(); i++){
            if(newVersions[i].recurly_v2__Status__c == 'Active' && oldVersions[i].recurly_v2__Status__c == 'Inactive'){
                newVersions[i].Past_Due_Email_Sent_10Days__c = false; 
                newVersions[i].Past_Due_Email_Sent_30Days__c = false;
                newVersions[i].Recurly_Past_Due_45_Days__c = false;
                newVersions[i].Suspension_Email_Sent_60_Days__c = false;
                newVersions[i].Cancellation_Case_Created_90_Days__c = false;
                newVersions[i].Suspension_Status__c = null;
                newVersions[i].Process_Flag__c = false;
                newVersions[i].Call_CloseLost_Case_API__c = false;   
            }
        }
    }

    public void updateRecurlyDeletedOnAccount(List<recurly_v2__Recurly_Account__c> recurlyAccounts, Map<Id,recurly_v2__Recurly_Account__c> oldMap){
        Set<Id> accIds = new Set<Id>();
        for(recurly_v2__Recurly_Account__c ca:recurlyAccounts){
            if(ca.recurly_v2__Account__c != null && ca.recurly_v2__Deleted_At__c != null && (oldMap == null || oldMap != null && ( oldMap.get(ca.Id).recurly_v2__Deleted_At__c != ca.recurly_v2__Deleted_At__c ))){
                accIds.add(ca.recurly_v2__Account__c);
            }
        }
        List<Account> accToUpdate = new List<Account>();
        Map<Id,Account> idToAccountMap = new Map<Id,Account>([SELECT Id,Recurly_Deleted_At__c FROM Account WHERE Id IN:accIds]);
        if(!idToAccountMap.isEmpty()){
            for(recurly_v2__Recurly_Account__c ca:recurlyAccounts){
                if(idToAccountMap.containsKey(ca.recurly_v2__Account__c) && idToAccountMap.get(ca.recurly_v2__Account__c) != null){
                    Account acc = idToAccountMap.get(ca.recurly_v2__Account__c);
                    acc.Recurly_Deleted_At__c = ca.recurly_v2__Deleted_At__c;
                    accToUpdate.add(acc);
                }
            }
        }
        if(!accToUpdate.isEmpty()){
            update accToUpdate;
        } 
    }
    
    }