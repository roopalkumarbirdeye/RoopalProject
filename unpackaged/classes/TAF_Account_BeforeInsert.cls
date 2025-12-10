/**
* @description       : Execute the before insert trigger action.
* @author            : Ravi
* @group             : BizApps
* @last modified on  : 03-01-2023
* @last modified by  : Ravi
**/
public class TAF_Account_BeforeInsert implements TriggerAction.BeforeInsert {
    
    public void beforeInsert(List<Account> newList){       
        
        try
        {
            Map<id,List<account>> mapOwner = new Map<id,List<account>>();
            List<Account> updateDomainNameAccList = new List<Account>();
            for(Account newAcc: newList){
                if(mapOwner.containsKey(newAcc.ownerid)){
                    mapOwner.get(newAcc.ownerid).add(newAcc);
                } else {
                    mapOwner.put(newAcc.ownerid, new List<Account>{newAcc});
                }            
                //mapOwner.put(newAcc.ownerid, newAcc);
                if(newAcc.Website != null){           
                    //BIRDEYE-105946
                    updateDomainNameAccList.add(newAcc);             
                }
                AccountTriggerHandler_New.updateCurrencyISO(newAcc, null);
            }
            AccountTriggerHandler_New.updateRecordType(newList, null);
            AccountTriggerHandler_New.updateWelComeEmailFlag(newList, null);
            if(IndustrySubcategory_Helper.subcategoryConfig().Active__c)
            {
                IndustrySubcategory_Helper.defaultIndustryOnAccount(newList, null);
            } 
            AccountTriggerHandler_New.AccountActivityReports(newList, null); 
            //AccountTriggerHandler_New.LeadAttribution(newList, null);
            if(mapOwner != null && !mapOwner.isEmpty())
            { 
                AccountTriggerHandler_New.updateSDR(mapOwner);
            }
            AccountTriggerHandler_New.updateSalesSegment(newList, null); 
            //UtilityClass.updateChannel(Trigger.new,'Account');
      //      AccountTriggerHandler_New.updateActivityFields(newList, null);
            if(!updateDomainNameAccList.isEmpty()){
                AccountTriggerHandler_New.updateDomainName(updateDomainNameAccList); 
            }             
            // BIRDEYE-111014
            AccountTriggerHandler_New.updatePreviousMRRAndDate(newList, null); 
            // BIRDEYE-111596
            AccountTriggerHandler_New.updateAreaCode(newList, null);
            //BIRDEYE-119905 && BIRDEYE-119507
            AccountTriggerHandler_New.updateDowngradedAccounts(newList, null);
            
            AccountTriggerHandler_New.copyValueFromParentToChild(newList, null);
            AccountTriggerHandler_New.updateBirdeyeEntity(newList, null);
            AccountTriggerHandler_New.updateAccountTierForChannelProspect(newList, null);
            AccountTriggerHandler_New.updateIntegratedFlag(newList, null);
             
        }
        catch(exception e){
           batchProcessUtil.sendErrorNotificationEmail ('TAF_Account_BeforeInsert.beforeInsert\n',e.getmessage()+'\n'+e.getStackTraceString() );
        }
        
    }
}