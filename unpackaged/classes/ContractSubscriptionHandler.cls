public class ContractSubscriptionHandler {
     
    /*public static void processSubscriptions(List<Contract> ContractNewList, Map<Id, Contract> oldmap) {
          Set<Id> contractIds = new Set<Id>();
            for (Contract con : ContractNewList) {
                if (con.Status__c =='Activated' && con.SBQQ__Opportunity__c !=null) {
                    contractIds.add(con.id);
                }
            }
            
            if (contractIds.isEmpty()) {
                return; // No contracts to process
            }
            
            // Query Opportunities linked to these contracts with specified criteria
            Map<Id, id> contractToOpportunityMap = new Map<Id, id>();
            List<Contract> contractList = [
                SELECT Id, SBQQ__Opportunity__c, SBQQ__Opportunity__r.recordtype.Name 
                FROM contract 
                WHERE Id IN :contractIds AND SBQQ__Opportunity__r.recordtype.Name = 'Channel'
            ];
            
           for (Contract con : contractList) {
                contractToOpportunityMap.put(con.Id, con.SBQQ__Opportunity__c);
            }
           // Create a map of contract IDs to their related opportunities
            //for (Opportunity opp : opportunities) {
            //    contractToOpportunityMap.put(opp.Contract__c, opp);
            //}
    
            // Prepare list to delete subscriptions that meet the criteria
           List<SBQQ__Subscription__c> subscriptionsToDelete = new List<SBQQ__Subscription__c>();
         if (contractToOpportunityMap !=null &&contractToOpportunityMap.size()>0){
         for (SBQQ__Subscription__c sub : [Select id,SBQQ__Contract__c from SBQQ__Subscription__c where SBQQ__Quantity__c =0 and SBQQ__Contract__c in :contractToOpportunityMap.keyset()]) {
                if (contractToOpportunityMap.containsKey(sub.SBQQ__Contract__c)) {
                  subscriptionsToDelete.add(sub);
                
                }
            }
         }
            
            // Perform the deletion outside of before context
            if (!subscriptionsToDelete.isEmpty()) {
                try {
                    delete subscriptionsToDelete;
                    System.debug(subscriptionsToDelete.size() + ' subscriptions deleted.');
                } catch (DmlException e) {
                    System.debug('Error deleting subscriptions: ' + e.getMessage());
                }
            }
        
     }*/

    public static void exprireOriginalContractOnRenewal(List<Contract> newList) {
        try{
            
            Set<Id> contractIds = new Set<Id>();
            Set<Id> accountIds = new Set<Id>();
            Map<Id,LIST<Contract>> accountvsOldcontract = new Map<Id,LIST<Contract>>();
            LIST<Contract> contract= new LIST<Contract>();
            for(Contract con: newList){		
                if(con.AccountId != null){
                    accountIds.add(con.AccountId); 
                }
                if(con.Id != null){
                    contractIds.add(con.Id); 
                }
            }
            if(!contractIds.isEmpty()){
                for(Contract con : [SELECT Id,AccountId, StartDate, EndDate FROM CONTRACT WHERE AccountId!=null AND AccountId=:accountIds AND Status__c in ('Activated') AND Id!=:contractIds ORDER BY EndDate desc]){
                    if(accountvsOldcontract.containsKey(con.AccountId)){
                        accountvsOldcontract.get(con.AccountId).add(con);
                    }else{
                        accountvsOldcontract.put(con.AccountId, new LIST<Contract>{con});
                    }
                }
                
                if(accountvsOldcontract.keySet().size()>0){
                    List<Contract> conListToUpdate = new List<Contract>();
                    for(Contract con: newList){
                        for(Contract conOld : accountvsOldcontract.get(con.AccountId)){
                            //conOld.EndDate = con.StartDate-1;
                            conListToUpdate.add(new Contract(Id = conOld.id,EndDate = con.StartDate-1));
                        }
                    }
                    update conListToUpdate; 
                }
                
            }    
        }catch(Exception ex){ 
            batchProcessUtil.sendErrorNotificationEmail ('ContractSubscriptionHandler.processSubscriptions\n',ex.getmessage()+'\n'+ex.getStackTraceString() );  Log.get().add(ex, 'ContractSubscriptionHandler.processSubscriptions');
        }
    }   
    
    public static void updateContractName(List<Contract> contractList) {
        Set<Id> oppIds = new Set<Id>();
        
        // Collect all related Opportunity IDs
        for (Contract con : contractList) {
            if (con.SBQQ__Opportunity__c != null && con.Migrated_Contract__c == false) {
                oppIds.add(con.SBQQ__Opportunity__c);
            }
            con.SBQQ__PreserveBundleStructureUponRenewals__c = true;
        }
        
        if (!oppIds.isEmpty()) {
            // Query related Opportunities with Account Name, Type, and Upsell_Type__c
            Map<Id, Opportunity> oppMap = new Map<Id, Opportunity>(
                [SELECT Id, Account.Name, Type, Upsell_Type__c   FROM Opportunity   WHERE Id IN :oppIds]
            );
            
            // Update Contract Name field based on related Opportunity details
            for (Contract con : contractList) {
                if (con.SBQQ__Opportunity__c != null && oppMap.containsKey(con.SBQQ__Opportunity__c)) {
                    Opportunity objOpp = oppMap.get(con.SBQQ__Opportunity__c);
                    
                    // Limit Account Name to 50 characters
                    String accountName = objOpp.Account.Name != null ? objOpp.Account.Name : '';   accountName = accountName.length() > 50 ? accountName.substring(0, 50) : accountName;
                    
                    // Construct the new Name field value
                    con.Name = accountName + ' - ' + objOpp.Type + ' - ' + objOpp.Upsell_Type__c;
                }
            }
        }
    }
    
    public static void handleAfterUpdate(List<Contract> newContracts, Map<Id, Contract> oldContractMap) {
        Set<Id> contractIdsToUpdate = new Set<Id>();
        
        // Identify Contracts where Minimum_Monthly_Spend__c has changed
        for (Contract con : newContracts) { Contract oldCon = oldContractMap.get(con.Id);
                                           if (oldCon != null && con.Minimum_Monthly_Spend__c != oldCon.Minimum_Monthly_Spend__c) {
                                               contractIdsToUpdate.add(con.Id);
                                           }
                                          }
        
        if (!contractIdsToUpdate.isEmpty()) {     updateRelatedSubscriptions(contractIdsToUpdate);
                                            }
    }
    
    public static void updateRelatedSubscriptions(Set<Id> contractIds) {
        List<SBQQ__Subscription__c> subscriptionsToUpdate = new List<SBQQ__Subscription__c>();
        
        // Fetch related subscriptions
        for (SBQQ__Subscription__c sub : [
            SELECT Id, SBQQ__Contract__c,SBQQ__Contract__r.Minimum_Monthly_Spend__c, Minimum_monthly_spend__c  FROM SBQQ__Subscription__c      WHERE SBQQ__Contract__c IN :contractIds  ]) {
                
                
                sub.Minimum_Monthly_Spend__c = sub.SBQQ__Contract__r.Minimum_Monthly_Spend__c;    subscriptionsToUpdate.add(sub);
            }
        
        if (!subscriptionsToUpdate.isEmpty()) {  update subscriptionsToUpdate;  }  }
    
    
    public static void updateRenewalOppData(List<Contract> newContracts, Map<Id, Contract> oldContractMap) {
        try {
            Set<Id> oppIdSet = new Set<Id>();
            Map<Id, Contract> oppIDToContractMap = new Map<Id, Contract>();
            
            for (Contract con : newContracts) {
                Contract oldCon = oldContractMap.get(con.Id);
                if (oldCon != null && con.ContractTerm != null && con.SBQQ__RenewalOpportunity__c != null && con.EndDate == System.today() && con.SBQQ__RenewalOpportunity__c != oldCon.SBQQ__RenewalOpportunity__c) {
                    oppIdSet.add(con.SBQQ__RenewalOpportunity__c);
                    oppIDToContractMap.put(con.SBQQ__RenewalOpportunity__c, con);
                }
            }
            
            if (!oppIdSet.isEmpty()) {
                Map<Id, Opportunity> oppMapToUpdate = new Map<Id, Opportunity>();
                List<SBQQ__Quote__c> quoteToUpdate = new List<SBQQ__Quote__c>();
                
                for (Opportunity opp : [SELECT Id, Contract_Start_Date__c, CloseDate, Contract_End_Date__c,(SELECT Id, SBQQ__StartDate__c, SBQQ__EndDate__c, SBQQ__ExpirationDate__c, SBQQ__RenewalTerm__c FROM SBQQ__Quotes2__r WHERE SBQQ__Primary__c = true) FROM Opportunity WHERE Id IN :oppIdSet]) {
                    Contract tempRec = oppIDToContractMap.get(opp.Id);
                    if (tempRec != null) {
                        opp.Contract_Start_Date__c = tempRec.EndDate;
                        opp.CloseDate = tempRec.EndDate.addMonths(tempRec.ContractTerm);
                        opp.Contract_End_Date__c = tempRec.EndDate.addMonths(tempRec.ContractTerm);
                        oppMapToUpdate.put(opp.Id, opp);
                        
                        if(!opp.SBQQ__Quotes2__r.isEmpty()) {
                            SBQQ__Quote__c tempQuoteRec = opp.SBQQ__Quotes2__r[0];
                            tempQuoteRec.SBQQ__StartDate__c = tempRec.EndDate;
                            tempQuoteRec.SBQQ__RenewalTerm__c = tempRec.ContractTerm;
                            tempQuoteRec.SBQQ__ExpirationDate__c = tempRec.EndDate.addMonths(tempRec.ContractTerm);
                            tempQuoteRec.SBQQ__EndDate__c = tempRec.EndDate.addMonths(tempRec.ContractTerm);
                            quoteToUpdate.add(tempQuoteRec);
                        }
                    }
                }
                
                if (!oppMapToUpdate.isEmpty()) {
                    TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass = true;
                    TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass = true;
                    update oppMapToUpdate.values();
                }
                if (!quoteToUpdate.isEmpty()) {
                    CPQ_QuoteTriggerHandler.skipCPQQuoteTrigger = true;
                    update quoteToUpdate;
                    CPQ_QuoteTriggerHandler.skipCPQQuoteTrigger = false;
                }
            }
        } catch (Exception ex) {Log.get().add(ex, 'ContractSubscriptionHandler.updateRenewalOppData');}
    }
}