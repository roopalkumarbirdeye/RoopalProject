/**
* @description       : Excute After Update actions
* @author            : Ravi
* @group             : Bizapps
* @last modified on  : 03-01-2023
* @last modified by  : Ravi
**/
public  class TAF_Account_AfterUpdate implements TriggerAction.AfterUpdate {

    public static boolean isAccountTriggerBypass = false;
    public static set<Id> vaCaseCreatedfor=new set<Id>();
    public static set<Id> onboardcaseCreatedfor=new set<Id>();

    public void afterUpdate(List<Account> newList, List<Account> oldList) {
        if(TAF_Account_AfterUpdate.isAccountTriggerBypass==false){
            
            AccountTransferUtility accthandler = new AccountTransferUtility();
            
            List<Account> accList = new List<Account>();
            Map<Id, Account> oldAccountsMap = new Map<Id, Account>(oldList);
            Map<Id, Account> newMap  = new Map<Id,Account>(newList);
            
            //Set AccIds to send welcome mail
            Set<Id> setAccIds = new Set<Id>(); 
            
            /*Set of Account associated with downgrade Status*/
            set<Id> setOfAcc = new set<Id>();
            
            //Freemium VA Team Case Creation accounts list  
            List<Account> lstOfAccounts = new List<Account>();
            //On board case creation Accounts list
            List<Account> lstOfAccountsOBCases = new List<Account>();
            //Update Innovationfee Account Map
            Map<Id,Account> AccMap =new Map<Id,Account>();
            
            for(Account acc : newList){
                //each record execute only once.
                if (TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(acc.Id) == 1 ) {
                    if(!AccountTriggerHandler_New.isrunAlready){
                        if(acc.account_status__c<>null && (acc.account_status__c=='Active'|| acc.account_status__c=='Demo')  && 
                           acc.Onboard_Scheduled_For__c<> null && acc.Onboard_Scheduled_For__c<>oldAccountsMap.get(acc.id).Onboard_Scheduled_For__c 
                           && acc.Onboard_Scheduled_For__c>=datetime.now().dateGMT() && acc.Onboard_Status__c<>'Implemented' 
                           && acc.Segment__c!='Channel')
                        {
                            setAccIds.add(acc.id);
                        }
                    }
                    
                    if(acc.Engagement_Status__c!=null && acc.Engagement_Status__c.startswith('Downgrade') && acc.Engagement_Status__c!=oldAccountsMap.get(acc.id).Engagement_Status__c){
                        setOfAcc.add(acc.Id);
                    } 
                    
                    if(!vaCaseCreatedfor.contains(acc.Id) && acc.Account_Status__c!=null && acc.Account_Status__c=='Freemium' 
                       && acc.Account_Status__c!=oldAccountsMap.get(acc.Id).Account_Status__c  && acc.Type!=null && acc.Type=='Customer'){
                           lstOfAccounts.add(acc);
                           vaCaseCreatedfor.add(acc.Id);
                           
                       }
                    if(!onboardcaseCreatedfor.contains(acc.Id) && acc.Account_Status__c!=null && acc.Account_Status__c=='Freemium' 
                       && acc.Type!=null && acc.Type=='Customer' && acc.Onboard_Rep__c!=null && acc.Onboard_Rep__c!=oldAccountsMap.get(acc.Id).Onboard_Rep__c 
                       && acc.Onboard_Case_Created__c==false &&  acc.Onboard_Status__c=='Scheduled' && acc.Onboard_Status__c!=oldAccountsMap.get(acc.Id).Onboard_Status__c){
                           lstOfAccountsOBCases.add(acc);
                           onboardcaseCreatedfor.add(acc.Id);
                       }
                    
                    if(oldAccountsMap!=null && (oldAccountsMap.get(acc.Id).Segment__c != acc.Segment__c || oldAccountsMap.get(acc.Id).MRR__c != acc.MRR__c)){
                        // To make the opportunity Innovation value not null
                        AccMap.put(acc.Id, acc); 
                    }
                    
                    accList.add(acc);
                }
            }
            // Method to send Welcome Email
            if(!setAccIds.isempty())   
            {
                CustomerWelcomeEmailClass.createUserAndSendEmail(setAccIds);            
            }
            AccountTriggerHandler_New.firstRun = false;
            if(!accList.isEmpty()){
                if(!System.isBatch() && !AccountTriggerHandler_New.isrunAlready)  // Added 10 Oct 2018 
                {
                    //AccountTriggerHandler_New.copyValuefromParent(accList ,oldAccountsMap); 
                    AccountTriggerHandler_New.updateChildAccounts(accList ,oldAccountsMap);
                }
                if(!setOfAcc.isEmpty()){
                    AccountTriggerHandler_New.UpdateLeadForDowngradeAccount(setOfAcc);
                }
                
                accthandler.transferOpenOpp( accList, newMap, oldAccountsMap );
                //accthandler.transferContact( accList, newMap, oldAccountsMap );
                AccountTriggerHandler_New.autoAssignCSMForSmallBusiness(accList,oldAccountsMap);
                
                //BIRDEYE-120530
                /*    if(!lstOfAccounts.isEmpty()){
AccountTriggerHandler_New.CreateVATeamCases(lstOfAccounts);
}

if(!lstOfAccountsOBCases.isEmpty()){
AccountTriggerHandler_New.CreateOnboardCases(lstOfAccountsOBCases);
}*/
                
                if(!AccMap.isEmpty() && AccMap !=null){
                    AccountTriggerHandler_New.Innovationfeeupdateonaccopp(AccMap);
                }
                
                String excludeUsers = Master_Config__c.getInstance('Exclude_ChildCalculation')?.fieldvalue__c;
                //System.Label.Integration_User <> UserInfo.getUserId()
                if((excludeUsers == null || (excludeUsers != null && !excludeUsers.ContainsIgnoreCase(UserInfo.getUserId()))) && !AccountTriggerHandler_New.hasSkipChildCalculation){
                    AccountTriggerHandler_New.ChildCalculation(accList);
                }
                
                //AccountTriggerHandler_New.updateLowQualityDealOnOpp(newList, oldAccountsMap);
                AccountTriggerHandler_New.retentionHistoryOfCustomer(newList,oldAccountsMap);
                AccountTriggerHandler_New.updateContractStatus(newList, oldAccountsMap);
                AccountTriggerHandler_New.updateAccContractToExpired(newList, oldAccountsMap);
                AccountTriggerHandler_New.updateContactOwner(newList, oldAccountsMap);
                
            }
            //AccountTriggerHandler_New.onOnboardStatuChangeToInProgressForSMBAfterUbdate(newList, oldAccountsMap);
        }
    }
}