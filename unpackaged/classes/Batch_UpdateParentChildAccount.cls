/**
 * @description       : Update the Parent Records
 * @author            : Piyush
 * @group             : BizzApps
 * @last modified on  : 16th Jan, 2024
 * @last modified by  : Piyush Mittal
 * @Jira              : BIRD-20334
**/
public class Batch_UpdateParentChildAccount implements Database.Batchable<sObject>, Database.Stateful, Schedulable {    
    
    public DateTime lastRecordProcessedDate = null;
    public void execute(SchedulableContext sc) {}
    public Database.QueryLocator start(Database.batchableContext info){        
        String query;
        if(test.isRunningTest()){
            query = 'SELECT ID,createdDate,Account_Status__c,Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Account_Ultimate__c,Last_Billed_On__c, Next_Invoice_On__c,Auto_Renew__c,Subscription_Plan__c FROM Account where ParentID = null AND Account_Status__c = \'Active\'  ';                
        }else{
            query = 'SELECT ID,createdDate,Account_Status__c,Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Account_Ultimate__c,Last_Billed_On__c, Next_Invoice_On__c,Auto_Renew__c,Subscription_Plan__c FROM Account where ParentID = null AND Account_Status__c = \'Active\' AND (Billing_Type__c = \'Location Level Billing\' OR Billing_Type__c = \'Hybrid Level Billing\') ';        
        }
        
        return Database.getQueryLocator( query );
   }
    
    public void execute(Database.BatchableContext BC, List<Account> accountList){
        try{
            Map<Id,List<Account>> parentAccountToChildAccounts = new Map<Id,List<Account>>();
            List<Account> accountListInMapParent;
            Map<Id,Account> parentAccountMap = new Map<Id,Account>();
            List<Account> parentAccountToUpdate = new List<Account>();
            Date currentContractStartDate;
            Date currentContractEndDate;
            Date lastInvoicedOn;
            Date nextInvoiceOn;
            Boolean autoRenew;
            String SubscriptionPlan;
            for(Account eachAccount : accountList){
                lastRecordProcessedDate = eachAccount.createdDate;
                parentAccountMap.put(eachAccount.Id,eachAccount);
            }
            for(Account eachChildAccount : [SELECT id,ParentId,Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Account_Ultimate__c,Last_Billed_On__c,Next_Invoice_On__c,Auto_Renew__c,Subscription_Plan__c from Account where ParentId IN : parentAccountMap.keySet()  AND Account_Status__c = 'Active']){
                if(parentAccountToChildAccounts.containsKey(eachChildAccount.ParentId)){
                    accountListInMapParent = parentAccountToChildAccounts.get(eachChildAccount.ParentId);
                    accountListInMapParent.add(eachChildAccount);
                    parentAccountToChildAccounts.put(eachChildAccount.ParentId,accountListInMapParent );
                }else{
                    parentAccountToChildAccounts.put(eachChildAccount.ParentId, new List<Account>{eachChildAccount});    
                }
            }
            System.debug('parentAccountToChildAccounts --> '+parentAccountToChildAccounts);
            System.debug('parentAccountMap --> '+parentAccountMap);
            for(Id eachParentId : parentAccountToChildAccounts.keyset()){
                autoRenew = true;
                currentContractEndDate = null;
                currentContractStartDate = null;            
                lastInvoicedOn = null;
                nextInvoiceOn = null;
                SubscriptionPlan = null;
                for(Account eachAccount : parentAccountToChildAccounts.get(eachParentId)){                
                    
                    System.debug('eachParentId --> '+eachParentId);
                    //currentContractEndDate
                    System.debug('eachAccount.Current_Contract_End_Date__c --> '+eachAccount.Current_Contract_End_Date__c);
                    System.debug('currentContractEndDate --> '+currentContractEndDate);
                    if(eachAccount.Current_Contract_End_Date__c != null && (currentContractEndDate == null || (eachAccount.Current_Contract_End_Date__c > currentContractEndDate && parentAccountMap.get(eachParentId).Current_Contract_End_Date__c != eachAccount.Current_Contract_End_Date__c ))){
                        currentContractEndDate = eachAccount.Current_Contract_End_Date__c;
                        currentContractStartDate = eachAccount.Current_Contract_Start_Date__c;  
                        SubscriptionPlan = eachAccount.Subscription_Plan__c;
                    }                    
                    //autoRenew
                    if(!eachAccount.Auto_Renew__c){autoRenew = false;}                
                }
                System.debug('eachParentId --> '+eachParentId);
                System.debug('currentContractEndDate --> '+currentContractEndDate);
                
                Account accountToUpdate = new Account();
                accountToUpdate.id = eachParentId;
                accountToUpdate.Auto_Renew__c = autoRenew; 
                
                if(currentContractStartDate != null){
                    accountToUpdate.Current_Contract_Start_Date__c = currentContractStartDate;
                }
                
                if(currentContractEndDate != null){
                    accountToUpdate.Current_Contract_End_Date__c = currentContractEndDate;
                }
                
                if(SubscriptionPlan != null){
                    accountToUpdate.Subscription_Plan__c = SubscriptionPlan;
                }
                
                parentAccountToUpdate.add(accountToUpdate);                
                System.debug('parentAccountToUpdate --> '+parentAccountToUpdate);
                
            }   
            if(!parentAccountToUpdate.isEmpty()){Database.update(parentAccountToUpdate);}                         
        }catch(Exception ex){                         
            batchProcessUtil.sendErrorNotificationEmail ('Batch_UpdateParentChildAccount.execute method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Batch_UpdateParentChildAccount.execute');
            System.debug('Message --> '+ex.getMessage()+'Stack_trace --> '+ex.getStackTraceString());
        }
    }
    
    public void finish(Database.BatchableContext BC) {                   
    }
    
}