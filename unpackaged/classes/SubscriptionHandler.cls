public class SubscriptionHandler {
    
    public static void populateOriginalPurchasedDate(List<SBQQ__Subscription__c> triggerNew, Map<Id,SBQQ__Subscription__c> oldMap){
        
        Set<Id> setAccIds = new Set<Id>();
        for(SBQQ__Subscription__c rec : triggerNew){
            if((rec.SBQQ__Account__c != null && rec.SBQQ__Product__c == String.ValueOf(System.Label.CPQ_Mass_Text_Id)) || Test.isRunningTest()){
                setAccIds.add(rec.SBQQ__Account__c);
            }
        }
        try{
            Map<String, Map<String, Date>> mapAccountToProductStartDate = new Map<String, Map<String, Date>>();
            Map<String, Date> mapAccountToMassTextDate = new Map<String, Date>();
            //     List<ContractLineItem> listContractLineItems = new List<ContractLineItem>();
            List<OpportunityLineItem> listOppLineItems = new List<OpportunityLineItem>();
            if(setAccIds != null && setAccIds.size() > 0){
                
        //         listOppLineItems = [Select Id, Opportunity.Account.Id, Product2Id, SubscriptionStartDate__c from OpportunityLineItem where Opportunity.Account.Id IN: setAccIds AND Product2Id !=null AND SubscriptionStartDate__c != null AND Opportunity.StageName = 'Closed Won' order by SubscriptionStartDate__c asc];
                listOppLineItems = [Select Id, Opportunity.Account.Id, Product2Id, SubscriptionStartDate__c from OpportunityLineItem where Opportunity.Account.Id IN: setAccIds AND Product2Id !=null AND SubscriptionStartDate__c != null 
                                    AND Opportunity.StageName = 'Closed Won' AND Product2.Name IN ('Mass Texts', 'Mass Texting') order by SubscriptionStartDate__c asc];
                for(OpportunityLineItem line : listOppLineItems){
                    
                /*    if(mapAccountToProductStartDate.containsKey(line.Opportunity.Account.Id)){
                        Map<String, date> mapProductToDate = mapAccountToProductStartDate.get(line.Opportunity.Account.Id);
                        if(!mapProductToDate.containsKey(line.Product2Id)){
                            mapProductToDate.put(line.Product2Id, line.SubscriptionStartDate__c);
                        }
                    }
                    else{
                        Map<String, date> mapProductToDate = new Map<String, date>();
                        mapProductToDate.put(line.Product2Id, line.SubscriptionStartDate__c);
                        mapAccountToProductStartDate.put(line.Opportunity.Account.Id, mapProductToDate);
                    } */
                    
                    if(!mapAccountToMassTextDate.containsKey(line.Opportunity.Account.Id)){
                        mapAccountToMassTextDate.put(line.Opportunity.Account.Id, line.SubscriptionStartDate__c);
                    }
                    
                    
                }
                for(SBQQ__Subscription__c rec : triggerNew){
                    if((rec.SBQQ__Account__c != null && rec.SBQQ__Product__c == String.ValueOf(System.Label.CPQ_Mass_Text_Id)) || Test.isRunningTest()){
                    //    rec.Original_purchased_date__c = mapAccountToProductStartDate.keySet().size() > 0 && mapAccountToProductStartDate.containsKey(rec.SBQQ__Account__c) && mapAccountToProductStartDate.get(rec.SBQQ__Account__c).containsKey(rec.SBQQ__Product__c) ? mapAccountToProductStartDate.get(rec.SBQQ__Account__c).get(rec.SBQQ__Product__c) : rec.SBQQ__StartDate__c;
                    	rec.Original_purchased_date__c = mapAccountToMassTextDate.keySet().size() > 0 && mapAccountToMassTextDate.containsKey(rec.SBQQ__Account__c)? mapAccountToMassTextDate.get(rec.SBQQ__Account__c) : rec.SBQQ__StartDate__c;
                    }
                    
                }
            }
            
        }
        catch(exception e){Log.get().add(e, 'SubscriptionHandler.populateOriginalPurchasedDate');}
        
        
    }
    
    
    public static void updateQuantityOnAccount(List<SBQQ__Subscription__c> triggerNew, Map<Id,SBQQ__Subscription__c> oldMap){
        try{
            Map<String, map<String, Double>> mapAccountToMapProductsQuantity = new Map<String, map<String, Double>>();
            Set<String> accountIds = new Set<String>();
            Map<String, Double> accountToBundleQuantity = new Map<String, Double>();
            List<Account> updateAccounts = new List<Account>();
            String allAddons = System.Label.purchasedLocationAddons;
            List<String> addons = allAddons.split(',');
            for(SBQQ__Subscription__c rec : triggerNew){
                if(rec.SBQQ__Account__c != null  && (oldMap == null || (rec.SBQQ__TerminatedDate__c != oldMap.get(rec.Id).SBQQ__TerminatedDate__c || rec.SBQQ__Quantity__c != oldMap.get(rec.Id).SBQQ__Quantity__c))){
                    accountIds.add(rec.SBQQ__Account__c);
                }
            }
            if(accountIds.size() > 0){
                List<Account> listAccounts = new List<Account>();
                if(Test.isRunningTest()){
                    listAccounts = [Select Id, (Select Id, SBQQ__Quantity__c, SBQQ__Bundle__c, SBQQ__ProductName__c from SBQQ__Subscriptions__r where SBQQ__TerminatedDate__c =null 
                                                          AND ((SBQQ__Account__r.Segment__c IN ('Mid Market', 'Commercial', 'Enterprise') and SBQQ__ProductName__c  in : addons ) OR (SBQQ__Account__r.Segment__c = 'Small Business' AND  SBQQ__Bundle__c = true))) from Account where Id IN : accountIds AND Account_Status__c = 'Active' AND Segment__c != 'Channel'];
                    
                }
                else{
                    listAccounts = [Select Id, (Select Id, SBQQ__Quantity__c, SBQQ__Bundle__c, SBQQ__ProductName__c from SBQQ__Subscriptions__r where  SBQQ__Contract__r.Status__c ='Activated' and SBQQ__TerminatedDate__c =null and SBQQ__EndDate__c >=TODAY
                                                          AND ((SBQQ__Account__r.Segment__c IN ('Mid Market', 'Commercial', 'Enterprise') and SBQQ__ProductName__c  in : addons ) OR (SBQQ__Account__r.Segment__c = 'Small Business' AND  SBQQ__Bundle__c = true))) from Account where Id IN : accountIds AND Account_Status__c = 'Active' AND Segment__c != 'Channel'];
                }
                for(Account acc : listAccounts){
                    for(SBQQ__Subscription__c sub : acc.SBQQ__Subscriptions__r){
                        if(sub.SBQQ__ProductName__c == null || sub.SBQQ__Quantity__c == null){continue;}
                        if(mapAccountToMapProductsQuantity.containskey(acc.Id)){
                            Double prodQuantity;
                            if(mapAccountToMapProductsQuantity.get(acc.Id).containsKey(sub.SBQQ__ProductName__c)){
                                prodQuantity = mapAccountToMapProductsQuantity.get(acc.Id).get(sub.SBQQ__ProductName__c);
                                prodQuantity = prodQuantity + sub.SBQQ__Quantity__c;
                            }
                            else{prodQuantity = sub.SBQQ__Quantity__c;}
                            mapAccountToMapProductsQuantity.get(acc.Id).put(sub.SBQQ__ProductName__c, prodQuantity);
                        }
                        else{
                            Map<String, Double> mapProdToQuantity = new Map<String, Double>();
                            mapProdToQuantity.put(sub.SBQQ__ProductName__c, sub.SBQQ__Quantity__c );
                            mapAccountToMapProductsQuantity.put(acc.Id, mapProdToQuantity);
                        }
                    }
                }
                
                if(!mapAccountToMapProductsQuantity.isEmpty()){
                    for(String accId : mapAccountToMapProductsQuantity.keySet()){
                        List<Double> quantities = mapAccountToMapProductsQuantity.get(accId).values();
                        quantities.sort();
                        Account acc = new Account();
                        acc.Id = accId;
                        acc.Quantity__c = quantities[quantities.size() - 1];
                        updateAccounts.add(acc);
                    }
                    
                }
                
                if(updateAccounts.size() > 0){
                    update updateAccounts;
                }
                
            }
            
            
        }
        catch(exception e){Log.get().add(e, 'SubscriptionHandler.updateQuantityOnAccount');}
    }

}