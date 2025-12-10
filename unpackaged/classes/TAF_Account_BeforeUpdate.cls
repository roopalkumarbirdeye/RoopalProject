/**
* @description       : Execute Before Update actions.
* @author            : Ravi
* @group             : Bizapps
* @last modified on  : 03-01-2023
* @last modified by  : Ravi
**/
public class TAF_Account_BeforeUpdate implements TriggerAction.BeforeUpdate {
    public static boolean isAccountTriggerBypass = false;
    public void beforeUpdate(List<Account> newList, List<Account> oldList){
	if(TAF_Account_BeforeUpdate.isAccountTriggerBypass==false){
        
        Map<Id, Account> oldMap = new Map<Id, Account>(oldList);
        Map<Id, Account> newMap  = new Map<Id,Account>(newList);
        
        List<Account> accList = new List<Account>();//stored first time executed records
        Map<id,List<account>> mapOwner = new Map<id,List<account>>();//Add Owner with associated Account for update SDR
        
        List<Account> updateDomainNameList = new List<Account>();
        
        Id defaultOwner = Account_SDR_Assignment__c.getInstance('DefaultOwner')?.Value__c; 
        Id recTypeId = Account_SDR_Assignment__c.getInstance('RecordType')?.Value__c;    
        
        for(Account acc : newList){
            Account oldAcc = oldMap.get(acc.Id);
            String includeUsers = Master_Config__c.getInstance('Exclude_ChildCalculation')?.fieldvalue__c;
            //System.Label.Integration_User == UserInfo.getUserId()
            if(includeUsers != null && includeUsers.ContainsIgnoreCase(UserInfo.getUserId()) && (oldAcc.of_Child_Integration_Not_Working__c <> acc.of_Child_Integration_Not_Working__c
                                                                        || oldAcc.Quantity__c <> acc.Quantity__c || oldAcc.RecordTypeId <> acc.RecordTypeId
                                                                        || oldAcc.account_status__c <> acc.account_status__c || oldAcc.billing_type__c <> acc.billing_type__c
                                                                        || oldAcc.original_contract_start_date__c <> acc.original_contract_start_date__c
                                                                        || oldAcc.integration_status__c <> acc.integration_status__c || oldAcc.active_subscription__c <> acc.active_subscription__c
                                                                        || oldAcc.of_active_recurly_accounts__c <> acc.of_active_recurly_accounts__c)
              															|| oldAcc.Min_Original_Contract_Start_from_Child__c <> acc.Min_Original_Contract_Start_from_Child__c){
               
               																acc.Is_need_child_calculation__c = true;

                                                                        }
            if(TriggerBase.idToNumberOfTimesSeenBeforeUpdate.get(acc.Id) == 1){
                accList.add(acc);                
                if(acc.ownerid<>oldMap.get(acc.id)?.ownerid){
                    // mapOwner.put(acc.ownerid, acc);
                    if(mapOwner.containsKey(acc.ownerid)){
                        mapOwner.get(acc.ownerid).add(acc);
                    } else {
                        mapOwner.put(acc.ownerid, new List<Account>{acc});
                    }      
                }                
              if(acc.Website != oldMap.get(acc.id)?.Website){
                   // BIRDEYE-105946
                    updateDomainNameList.add(acc);
             }
            }
           // updateDomainNameList.add(acc);
            AccountTriggerHandler_New.updateCurrencyISO(acc, oldMap.get(acc.id));
        }
        AccountTriggerHandler_New.updateRecordType(accList, oldMap);
        if(!accList.isEmpty()){
            AccountTriggerHandler_New.ABNnumbercondition(accList, oldMap);
            //AccountTriggerHandler_New.nextQBRUpdate(accList, oldMap);
            //Added as part of BIRDEYE-112037
            //AccountTriggerHandler_New.updateHealthScoreOnUpdate(accList, oldMap);
            AccountTriggerHandler_New.updateWelComeEmailFlag(accList, oldMap);
            //AccountTriggerHandler_New.updateCalConnectCounter(accList, oldMap);
            //AccountTriggerHandler_New.updateRecordType(accList, oldMap);
            if(IndustrySubcategory_Helper.isIndustryUpdated){ 
                IndustrySubcategory_Helper.isIndustryUpdated= false;
                if(IndustrySubcategory_Helper.subcategoryConfig().Active__c){
                    IndustrySubcategory_Helper.defaultIndustryOnAccount(accList,oldMap);
                }
            }
            AccountTriggerHandler_New.AccountActivityReports( accList, oldMap); 
            //AccountTriggerHandler_New.LeadAttribution(accList, oldMap);
            if(!mapOwner.isEmpty() && mapOwner != null)
            { 
                AccountTriggerHandler_New.updateSDR(mapOwner);
            }
            if(AccountTriggerHandler_New.firstRun){
                AccountTriggerHandler_New.setWelcomeEmailFlag(accList, newMap, oldMap); 
            }           
            
      //      AccountTriggerHandler_New.updateActivityFields(accList, oldMap);
            if(!updateDomainNameList.isEmpty()){
                AccountTriggerHandler_New.updateDomainName(updateDomainNameList);  
            }
            // AccountTriggerHandler_New.updateOwnerForDowngrade(accList, oldMap);
            // BIRDEYE-111014
            AccountTriggerHandler_New.updatePreviousMRRAndDate(accList, oldMap);
            // BIRDEYE-111596
            AccountTriggerHandler_New.updateAreaCode(accList, oldMap);
            
            AccountTriggerHandler_New.copyValueFromParentToChild(accList, oldMap);
            AccountTriggerHandler_New.updateBirdeyeEntity(newList, oldMap);
            AccountTriggerHandler_New.updateCustomerType(newList, oldMap);
        }
        AccountTriggerHandler_New.updateAccountType(accList, oldMap);
        AccountTriggerHandler_New.updateHealthScoreOnUpdate(accList, oldMap);
        AccountTriggerHandler_New.updateSalesSegment(newList, oldMap);
        AccountTriggerHandler_New.updateSegmentChangeJustification(newList, oldMap);
        //BIRDEYE-119905 && BIRDEYE-119507
        AccountTriggerHandler_New.updateDowngradedAccounts(newList, oldMap);
        AccountTriggerHandler_New.updateRetentionScore(newList, oldMap);
        AccountTriggerHandler_New.updateAccountTierForChannelProspect(newList, oldMap);
        AccountTriggerHandler_New.updateIntegratedFlag(newList, oldMap);
        AccountTriggerHandler_New.onOnboardStatuChange(newList, oldMap);
        AccountTriggerHandler_New.updateAccCustomerTypeOnSMB(newList, oldMap);
    }
    }
}