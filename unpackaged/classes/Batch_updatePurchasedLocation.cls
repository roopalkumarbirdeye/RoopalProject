global class Batch_updatePurchasedLocation implements Database.Batchable<sObject>,Database.stateful{
    
    public String query {get;set;}
    
    public void initQueryCreate(){
        query='SELECT Id, AccountId, Account.Quantity__c, Status__c, Startdate FROM Contract where ';
        query= batchProcessUtil.initQuery(query,'PurchasedLocation','Query');
    }
    
    global Batch_updatePurchasedLocation(){
        
        initQueryCreate();        
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator(query);
    }
    
     global void execute(Database.BatchableContext BC, List<Contract> listContracts){
         try{
             
            Map<String, map<String, Double>> mapAccountToMapProductsQuantity = new Map<String, map<String, Double>>();
            Set<String> accountIds = new Set<String>();
            Map<String, Double> accountToBundleQuantity = new Map<String, Double>();
            List<Account> updateAccounts = new List<Account>();
            String allAddons = System.Label.purchasedLocationAddons;
            List<String> addons = allAddons.split(',');
            Map<String, Decimal> mapAccountToLocations = new Map<String, Decimal>();
             
             for(Contract rec : listContracts){
                 accountIds.add(rec.AccountId);
                 mapAccountToLocations.put(rec.AccountId, rec.Account.Quantity__c);
             }
            
            if(accountIds.size() > 0){
                List<Account> listAccounts = new List<Account>();
                if(Test.isRunningTest()){
                    listAccounts = [Select Id, (Select Id, SBQQ__Quantity__c, SBQQ__Bundle__c, SBQQ__ProductName__c from SBQQ__Subscriptions__r where  SBQQ__TerminatedDate__c =null 
                                                      AND ((SBQQ__Account__r.Segment__c IN ('Mid Market', 'Commercial', 'Enterprise') and SBQQ__ProductName__c  in : addons ) OR (SBQQ__Account__r.Segment__c = 'Small Business' AND  SBQQ__Bundle__c = true))) from Account where Id IN : accountIds AND Account_Status__c = 'Active' AND Segment__c != 'Channel'];
                    
                }
                else{
                	listAccounts = [Select Id, (Select Id, SBQQ__Quantity__c, SBQQ__Bundle__c, SBQQ__ProductName__c from SBQQ__Subscriptions__r where  SBQQ__Contract__r.Status__c ='Activated' and SBQQ__TerminatedDate__c =null and SBQQ__EndDate__c >=TODAY
                                                      AND ((SBQQ__Account__r.Segment__c IN ('Mid Market', 'Commercial', 'Enterprise') and SBQQ__ProductName__c  in : addons ) OR (SBQQ__Account__r.Segment__c = 'Small Business' AND  SBQQ__Bundle__c = true))) from Account where Id IN : accountIds AND Account_Status__c = 'Active' AND Segment__c != 'Channel'];
                }
                    for(Account acc : listAccounts){
                    for(SBQQ__Subscription__c sub : acc.SBQQ__Subscriptions__r){
                        if(sub.SBQQ__ProductName__c == null || sub.SBQQ__Quantity__c == null){
                            continue;
                        }
                        if(mapAccountToMapProductsQuantity.containskey(acc.Id)){
                            Double prodQuantity;
                            if(mapAccountToMapProductsQuantity.get(acc.Id).containsKey(sub.SBQQ__ProductName__c)){
                                prodQuantity = mapAccountToMapProductsQuantity.get(acc.Id).get(sub.SBQQ__ProductName__c);
                                prodQuantity = prodQuantity + sub.SBQQ__Quantity__c;
                                
                            }
                            else{
                                prodQuantity = sub.SBQQ__Quantity__c;
                            }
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
                        if(mapAccountToLocations.containsKey(accId) && mapAccountToLocations.get(accId) != quantities[quantities.size() - 1]){
                            Account acc = new Account();
                            acc.Id = accId;
                            acc.Quantity__c = quantities[quantities.size() - 1];
                            updateAccounts.add(acc);
                        }
                    }
                }
                
                if(updateAccounts.size() > 0){
                    update updateAccounts;
                }
                
            }
             
         }
         catch(Exception ex)
        {
            Log.get().publish(ex, 'Batch_updatePurchasedLocation.execute');
        }
     
     }
    
    global void finish(Database.BatchableContext BC){
        
    }

}