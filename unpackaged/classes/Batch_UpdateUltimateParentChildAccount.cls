/**
 * @description       : Update the Ultimate Parent Records
 * @author            : Piyush
 * @group             : BizzApps
 * @last modified on  : 08th Jan, 2024
 * @last modified by  : Piyush Mittal
 * @Jira              : BIRD-19093
**/
public class Batch_UpdateUltimateParentChildAccount implements Database.Batchable<sObject>, Database.Stateful, Schedulable {    
    public Map<Id,List<Account>> ultimateAccountToChildAccounts = new Map<Id,List<Account>>();
    public Map<Id,List<Account>> parentAccountToChildAccounts = new Map<Id,List<Account>>();
    
    public void execute(SchedulableContext sc) {}
    
    public Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'SELECT id,ParentId,Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Account_Ultimate__c,Last_Billed_On__c, Next_Invoice_On__c,Auto_Renew__c, Subscription_Plan__c from Account where  (Account_Ultimate__c != null OR ParentId != null )  AND Account_Status__c = \'Active\' ';        system.debug( 'query-->'+query );        
        return Database.getQueryLocator( query );
    }
    
    public void execute(Database.BatchableContext BC, List<Account> accountList) {
        List<Account> accountListInMap;
        List<Account> accountListInMapParent;
        try{ 
            for(Account eachAccount : accountList){
                if(ultimateAccountToChildAccounts.containsKey(eachAccount.Account_Ultimate__c)){
                    accountListInMap = ultimateAccountToChildAccounts.get(eachAccount.Account_Ultimate__c);
                    accountListInMap.add(eachAccount);
                    ultimateAccountToChildAccounts.put(eachAccount.Account_Ultimate__c,accountListInMap );
                }else{
                    ultimateAccountToChildAccounts.put(eachAccount.Account_Ultimate__c, new List<Account>{eachAccount});    
                }                
                
            }                     
        }catch(Exception ex){                         
            batchProcessUtil.sendErrorNotificationEmail ('Batch_UpdateUltimateParentChildAccount.execute method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Batch_UpdateUltimateParentChildAccount.execute');
        }
    }
    
    public void finish(Database.BatchableContext BC) {        
        System.debug('ultimateAccountToChildAccounts --> '+ultimateAccountToChildAccounts);
        Date currentContractStartDate;
        Date currentContractEndDate;  
        Boolean autoRenew;
        String subscriptionPlan;
        List<Account> ultimateParentAccountToUpdate = new List<Account>();
        List<Account> parentAccountToUpdate = new List<Account>();
        Set<Id> allAccountIds = new Set<Id>();
        allAccountIds.addAll(ultimateAccountToChildAccounts.keyset());
        allAccountIds.addAll(parentAccountToChildAccounts.keyset());
        Map<Id,Account> parentAccountMap = new Map<Id,Account>([SELECT id,Auto_Renew__c,Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Last_Billed_On__c,Next_Invoice_On__c, Subscription_Plan__c FROM Account WHERE ID IN : allAccountIds]);
        try{
            for(Id eachParentId : ultimateAccountToChildAccounts.keyset()){
                autoRenew = true;
                currentContractEndDate = null;
                currentContractStartDate = null;    
                subscriptionPlan = null;                        
                for(Account eachAccount : ultimateAccountToChildAccounts.get(eachParentId)){                
                    
                    System.debug('eachParentId --> '+eachParentId);
                    //currentContractEndDate
                    System.debug('eachAccount.Current_Contract_End_Date__c --> '+eachAccount.Current_Contract_End_Date__c);
                    System.debug('currentContractEndDate --> '+currentContractEndDate);
                    if(eachAccount.Current_Contract_End_Date__c != null && (currentContractEndDate == null || (eachAccount.Current_Contract_End_Date__c > currentContractEndDate && parentAccountMap.get(eachParentId).Current_Contract_End_Date__c != eachAccount.Current_Contract_End_Date__c) )){
                        currentContractEndDate = eachAccount.Current_Contract_End_Date__c;
                        currentContractStartDate = eachAccount.Current_Contract_Start_Date__c; 
                        subscriptionPlan = eachAccount.Subscription_Plan__c; 
                    }                    
                    //autoRenew
                    if(!eachAccount.Auto_Renew__c){autoRenew = false;}                
                }
                System.debug('eachParentId --> '+eachParentId);
                System.debug('currentContractEndDate --> '+currentContractEndDate);
                
                Account eachAccount = new Account();                
                eachAccount.id = eachParentId;
                eachAccount.Auto_Renew__c = autoRenew;
                
                if(currentContractStartDate != null){
                    eachAccount.Current_Contract_Start_Date__c = currentContractStartDate;
                }
                
                if(currentContractEndDate != null){
                    eachAccount.Current_Contract_End_Date__c = currentContractStartDate;
                }
                
                if(subscriptionPlan != null){
                    eachAccount.Subscription_Plan__c = subscriptionPlan;
                }
                
                ultimateParentAccountToUpdate.add(eachAccount);               
                System.debug('ultimateParentAccountToUpdate --> '+ultimateParentAccountToUpdate);
                
            }
            if(!ultimateParentAccountToUpdate.isEmpty()){Database.update(ultimateParentAccountToUpdate);}
            
        }catch(exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_UpdateUltimateParentChildAccount.finish method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Batch_UpdateUltimateParentChildAccount.finish');
        }    
    }
    
}