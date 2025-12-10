/*User Story - BIRDEYE-96541
 * Created By - Om Shankar
 * Created Date- 12 October 2018
 * Last Modified - 28 March 2022
 * Last Modified By - Sushant Singh
 * Modification - Removed the references for Sub Category object and commented the refereces for Sub Industry 2 and Sub Industry3 as a part of the deprecation process.
*/

public  class  IndustrySubcategory_Helper{
    
    public static boolean notAlreadyProcessing = true;
    public static boolean updateDone= true;
    public static boolean updateFromAccount=true;
    public static boolean updateFromOpty=true;
    public static boolean isIndustryUpdated=true;
    
    // Copy Industry and Sub Industry to Opportunity from Parent Account.
    public static void copySubIndustrytoOpportunity(List<Opportunity> opportunities){
        Set<Id> parentAccountIds = new Set<Id>();
        for(Opportunity opt : opportunities){
            //if(opt.AccountId != null && opt.Industry__c == null && opt.Sub_Industry1__c == null && opt.Sub_Industry2__c == null && opt.Sub_Industry3__c == null)
            if(opt.AccountId != null && opt.Industry__c == null && opt.Sub_Industry1__c == null)
            {
                parentAccountIds.add(opt.AccountId);
            }
        }
        if(!parentAccountIds.isempty()){
            //Map<Id, Account> parentAccounts = new Map<Id, Account>([SELECT Id, Industry, Sub_Industry1__c, Sub_Industry2__c, Sub_Industry3__c FROM Account WHERE Id IN : parentAccountIds ]);
            Map<Id, Account> parentAccounts = new Map<Id, Account>([SELECT Id, Industry, Sub_Industry1__c FROM Account WHERE Id IN : parentAccountIds ]);
            for(Opportunity opt : opportunities){
                if(opt.AccountId != null && parentAccounts.containsKey(opt.AccountId)){
                    opt.Industry__c = (opt.Industry__c == null) ? parentAccounts.get(opt.AccountId).Industry : opt.Industry__c;
                    opt.Sub_Industry1__c = (opt.Sub_Industry1__c == null) ? parentAccounts.get(opt.AccountId).Sub_Industry1__c : opt.Sub_Industry1__c;
                    //opt.Sub_Industry2__c = (opt.Sub_Industry2__c == null) ? parentAccounts.get(opt.AccountId).Sub_Industry2__c : opt.Sub_Industry2__c;
                    //opt.Sub_Industry3__c = (opt.Sub_Industry3__c == null) ? parentAccounts.get(opt.AccountId).Sub_Industry3__c : opt.Sub_Industry3__c;
                }
            }
        }
    }
    
    // Lead Fallback Logic
    public static void defaultIndustryForIntegrationLead(List<Lead> newlead){
        try{                    
            Map<String, List<Lead>> blankSubIndustryLeads = new Map<String, List<Lead>>();
            
            for(Lead newLed : newlead){
                //if( (subcategoryConfig().Fallback_for_All__c || System.UserInfo.getUserId() == (Id)Label.Web_Form_User) && String.isBlank(newLed.Industry__c) && newLed.Sub_Industry1__c == null && newLed.Sub_Industry2__c == null && newLed.Sub_Industry3__c == null )
                
                if((subcategoryConfig().Fallback_for_All__c || System.UserInfo.getUserId() == (Id)Label.Web_Form_User) && String.isBlank(newLed.Industry__c) && newLed.Sub_Industry1__c == null)
                {
                    newLed.Industry__c = 'Other';            
                    if(!blankSubIndustryLeads.containsKey('Other')){
                        blankSubIndustryLeads.put('Other', new List<lead>());
                    }    
                    blankSubIndustryLeads.get('Other').add(newLed);                      
                }
                
                //else if( (subcategoryConfig().Fallback_for_All__c || System.UserInfo.getUserId() == (Id)Label.Web_Form_User) && newLed.industry__c<>null && newLed.Sub_Industry1__c == null && newLed.Sub_Industry2__c == null && newLed.Sub_Industry3__c == null )
                            
                else if ((subcategoryConfig().Fallback_for_All__c || System.UserInfo.getUserId() == (Id)Label.Web_Form_User) && newLed.industry__c<>null && newLed.Sub_Industry1__c == null)
                {
                    //newLed.putsobject('Sub_Industry1__r', new Sub_Industry__c(sub_industry_name__c=newLed.industry__c));                                 
                    
                    List<Lead> leads;
                    if(blankSubIndustryLeads.containsKey(newLed.industry__c)){
                        leads = blankSubIndustryLeads.get(newLed.industry__c);
                    }else{
                        leads = new List<Lead>();
                    }
                    leads.add(newLed);
                    blankSubIndustryLeads.put(newLed.industry__c, leads); 
                }
                
                //system.debug('Updated record > '+newLed);
            }
            if(!blankSubIndustryLeads.isempty()){
                for(Sub_Industry__c sI : [ Select Id, Name from Sub_industry__c where Name IN : blankSubIndustryLeads.keyset() ]){
                    for(Lead newLd : blankSubIndustryLeads.get(sI.Name)){
                        newLd.Sub_Industry1__c = sI.Id;
                    }
                }
            }  
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Lead Trigger > IndustrySubcategory_Helper.defaultIndustryForIntegrationLead \n', e.getMessage());
            Log.get().add(e, 'IndustrySubcategory_Helper.defaultIndustryForIntegrationLead');
        }
        
    }
    
    // 
    /*
Name:Om Shankar
Date:19-12-2019
Userstory:BIRDEYE-58381
Event:Before insert
Description: Account Fallback Logic for Industry sub Industry
*/
    public static void defaultIndustryOnAccount(List<Account> newAccounts,Map<Id,Account> oldMapAccounts){
        
            Boolean isUpdate = oldMapAccounts != null ? true : false;
            try{                    
                Map<String, List<Account>> blankSubIndustryAccounts = new Map<String, List<Account>>();
                
                for(Account newAccount : newAccounts){
                    Account oldRecord = null;
                    if(isUpdate){
                        oldRecord = oldMapAccounts.get(newAccount.Id);
                    }
                    //if((subcategoryConfig().Fallback_for_All__c) &&((!isUpdate && !newAccount.Created_from_Lead__c) || ( isUpdate && oldRecord.get('Industry') != null))&& String.isBlank(newAccount.Industry) && newAccount.Sub_Industry1__c == null && newAccount.Sub_Industry2__c == null && newAccount.Sub_Industry3__c == null )
                    
                    
                    if ((subcategoryConfig().Fallback_for_All__c) &&((!isUpdate && !newAccount.Created_from_Lead__c) || ( isUpdate && oldRecord.get('Industry') != null))&& String.isBlank(newAccount.Industry) && newAccount.Sub_Industry1__c == null)
                    {
                        newAccount.Industry= 'Other';            
                        if(!blankSubIndustryAccounts.containsKey('Other')){
                            blankSubIndustryAccounts.put('Other', new List<Account>());
                        }    
                        blankSubIndustryAccounts.get('Other').add(newAccount);                      
                    }
                    
                    //else if((subcategoryConfig().Fallback_for_All__c) && newAccount.Industry<>null && ((!isUpdate && !newAccount.Created_from_Lead__c) || ( isUpdate && newAccount.Industry!=oldRecord.get('Industry'))) && newAccount.Sub_Industry1__c == null && newAccount.Sub_Industry2__c == null && newAccount.Sub_Industry3__c == null )
                    
                    else if ((subcategoryConfig().Fallback_for_All__c) && newAccount.Industry<>null && ((!isUpdate && !newAccount.Created_from_Lead__c) || ( isUpdate && newAccount.Industry!=oldRecord.get('Industry'))) && newAccount.Sub_Industry1__c == null)
                    {
                        
                        List<Account> accounts;
                        if(blankSubIndustryAccounts.containsKey(newAccount.Industry)){
                            accounts = blankSubIndustryAccounts.get(newAccount.Industry);
                        }else{
                            accounts = new List<Account>();
                        }
                        accounts.add(newAccount);
                        blankSubIndustryAccounts.put(newAccount.Industry, accounts); 
                    } 
                }
                if(!blankSubIndustryAccounts.isempty()){
                    for(Sub_Industry__c sI : [ Select Id, Name from Sub_industry__c where Name IN : blankSubIndustryAccounts.keyset() ]){
                        for(Account newAccount : blankSubIndustryAccounts.get(sI.Name)){
                            newAccount.Sub_Industry1__c = sI.Id;
                        }
                    }
                }
            }catch(Exception e){
                batchProcessUtil.sendErrorNotificationEmail ('Error: Account Trigger > IndustrySubcategory_Helper.DefaultIndustryOnAccount \n', e.getMessage());
                Log.get().add(e, 'IndustrySubcategory_Helper.defaultIndustryOnAccount');
            }  
    }
    // Get custom setting configuration    
    public static Subcategory_Configuration__c subcategoryConfig(){
        Subcategory_Configuration__c config = new Subcategory_Configuration__c();
        if(Subcategory_Configuration__c.getAll() != null && Subcategory_Configuration__c.getAll().values().size() > 0){
            system.debug( Subcategory_Configuration__c.getAll().values().get(0) ); 
            config = Subcategory_Configuration__c.getAll().values().get(0);
        }
        return config;
    }  
}