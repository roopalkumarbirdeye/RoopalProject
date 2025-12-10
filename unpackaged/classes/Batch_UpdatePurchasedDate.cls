public class Batch_UpdatePurchasedDate implements Database.Batchable<sObject>,Database.stateful {
    
    public Database.QueryLocator start(Database.BatchableContext BC){
        String query = 'Select Id, Name from Account where Is_CPQ_Account__c = true';
       
        return Database.getQueryLocator(query);
    }
    public void execute(Database.BatchableContext BC, List<Account> listAccounts){
    /*    Map<String, Map<String, Date>> mapAccountToProductStartDate = new Map<String, Map<String, Date>>();
        List<ContractLineItem> listContractLineItems = new List<ContractLineItem>();
        List<OpportunityLineItem> listOppLineItems = new List<OpportunityLineItem>();
        List<ContractLineItem> lineItemsToUpdate = new List<ContractLineItem>();
        List<String> accIds = new List<String>();
        try{
            for(Account acc : listAccounts){
                accIds.add(acc.Id);
            }
            if(accIds.size() > 0){
                
           //     listContractLineItems = [SELECT Id, ServiceContractId, Account_Id__c, Product2Id, StartDate, Original_purchased_date__c, ServiceContract.Account.Id FROM ContractLineItem where ServiceContract.Account.Id IN : accIds AND Product2Id != null AND StartDate != null AND Original_purchased_date__c = null order by StartDate asc];
                 listContractLineItems = [SELECT Id, ServiceContractId, ServiceContract.Account.Id, Product2Id, Product2.Name, StartDate, Original_purchased_date__c FROM ContractLineItem where ServiceContract.Account.Id IN : accIds AND Product2Id != null AND StartDate != null] ;
                listOppLineItems = [Select Id, Opportunity.Account.Id, Product2Id, SubscriptionStartDate__c from OpportunityLineItem where Opportunity.Account.Id IN: accIds AND Product2Id !=null AND SubscriptionStartDate__c != null order by SubscriptionStartDate__c asc];  */
           /*     for(ContractLineItem line : listContractLineItems){
                        if(mapAccountToProductStartDate.containsKey(line.ServiceContract.Account.Id)){
                            Map<String, date> mapProductToDate = mapAccountToProductStartDate.get(line.ServiceContract.Account.Id);
                            if(!mapProductToDate.containsKey(line.Product2Id)){
                                mapProductToDate.put(line.Product2Id, line.StartDate);
                            }
                        }
                        else{
                            Map<String, date> mapProductToDate = new Map<String, date>();
                            mapProductToDate.put(line.Product2Id, line.StartDate);
                            mapAccountToProductStartDate.put(line.ServiceContract.Account.Id, mapProductToDate);
                        }
                       
                    }*/
                
                
       /*         for(OpportunityLineItem line : listOppLineItems){if(mapAccountToProductStartDate.containsKey(line.Opportunity.Account.Id)){Map<String, date> mapProductToDate = mapAccountToProductStartDate.get(line.Opportunity.Account.Id);if(!mapProductToDate.containsKey(line.Product2Id)){mapProductToDate.put(line.Product2Id, line.SubscriptionStartDate__c);
                        }
                    }
                    else{Map<String, date> mapProductToDate = new Map<String, date>();mapProductToDate.put(line.Product2Id, line.SubscriptionStartDate__c);mapAccountToProductStartDate.put(line.Opportunity.Account.Id, mapProductToDate);
                    }
                   
                }
            
            
                for(ContractLineItem cli : listContractLineItems){
                    ContractLineItem conLine = new ContractLineItem();
                    conLine.Id = cli.Id;
                    conLine.Original_purchased_date__c = mapAccountToProductStartDate.keySet().size() > 0 && mapAccountToProductStartDate.containsKey(cli.ServiceContract.Account.Id) && mapAccountToProductStartDate.get(cli.ServiceContract.Account.Id).containsKey(cli.Product2Id) ? mapAccountToProductStartDate.get(cli.ServiceContract.Account.Id).get(cli.Product2Id) : cli.StartDate;
                    lineItemsToUpdate.add(conLine);
                }
            
                if(lineItemsToUpdate.size() > 0){
                    Database.SaveResult[] srList = Database.update(lineItemsToUpdate, false);
                    for(Database.SaveResult sr:srList){
                        if(!sr.isSuccess()){
                            for(Database.Error err : sr.getErrors()) {
                                Log.get().add('The following error has occurred.\n' + err.getStatusCode() + ': ' + err.getMessage()+ '\n' +'fields that affected this error: ' + err.getFields()+ '\n', 'Batch_UpdatePurchasedDate.execute', sr.getId());
                            }
                            
                        }
                    }
                    
                }
                
            }
            Log.get().publish();
        }
        
        catch(Exception ex)
        {
            Log.get().publish(ex, 'Batch_UpdatePurchasedDate.execute');
        }
        
        
        */
        
        
         Map<String, Map<String, Date>> mapAccountToProductStartDate = new Map<String, Map<String, Date>>();
  //      List<ContractLineItem> listContractLineItems = new List<ContractLineItem>();
  //      
  		Map<String, Date> mapAccountToMassTextDate = new Map<String, Date>();
        
        List<SBQQ__Subscription__c> listSubscriptions = new List<SBQQ__Subscription__c>();
        List<OpportunityLineItem> listOppLineItems = new List<OpportunityLineItem>();
        List<SBQQ__Subscription__c> lineItemsToUpdate = new List<SBQQ__Subscription__c>();
        List<String> accIds = new List<String>();
        try{
            for(Account acc : listAccounts){
                accIds.add(acc.Id);
            }
            if(accIds.size() > 0){
                
           		listSubscriptions = [Select Id, SBQQ__Account__c, SBQQ__Product__c, SBQQ__StartDate__c from SBQQ__Subscription__c where SBQQ__Account__c IN : accIds AND SBQQ__Product__c!= null AND SBQQ__Product__r.Name IN  ('Mass Texts')   AND SBQQ__StartDate__c !=null];
                listOppLineItems = [Select Id, Opportunity.Account.Id, Product2Id, SubscriptionStartDate__c from OpportunityLineItem where Opportunity.Account.Id IN: accIds AND Product2Id !=null AND SubscriptionStartDate__c != null AND Opportunity.StageName = 'Closed Won' AND Product2.Name IN ('Mass Texts', 'Mass Texting')  order by SubscriptionStartDate__c asc];  
           
                
                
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
            
            
             /*   for(ContractLineItem cli : listContractLineItems){
                    ContractLineItem conLine = new ContractLineItem();
                    conLine.Id = cli.Id;
                    conLine.Original_purchased_date__c = mapAccountToProductStartDate.keySet().size() > 0 && mapAccountToProductStartDate.containsKey(cli.ServiceContract.Account.Id) && mapAccountToProductStartDate.get(cli.ServiceContract.Account.Id).containsKey(cli.Product2Id) ? mapAccountToProductStartDate.get(cli.ServiceContract.Account.Id).get(cli.Product2Id) : cli.StartDate;
                    lineItemsToUpdate.add(conLine);
                } */
                
                for(SBQQ__Subscription__c cli : listSubscriptions){
                    SBQQ__Subscription__c conLine = new SBQQ__Subscription__c();
                    conLine.Id = cli.Id;
               //     conLine.Original_purchased_date__c = mapAccountToProductStartDate.keySet().size() > 0 && mapAccountToProductStartDate.containsKey(cli.SBQQ__Account__c) && mapAccountToProductStartDate.get(cli.SBQQ__Account__c).containsKey(cli.SBQQ__Product__c) ? mapAccountToProductStartDate.get(cli.SBQQ__Account__c).get(cli.SBQQ__Product__c) : cli.SBQQ__StartDate__c;
                    conLine.Original_purchased_date__c = mapAccountToMassTextDate.keySet().size() > 0 && mapAccountToMassTextDate.containsKey(cli.SBQQ__Account__c)? mapAccountToMassTextDate.get(cli.SBQQ__Account__c) : cli.SBQQ__StartDate__c;
                    
                    lineItemsToUpdate.add(conLine);
                }
            
                if(lineItemsToUpdate.size() > 0){
                    Database.SaveResult[] srList = Database.update(lineItemsToUpdate, false);
                    for(Database.SaveResult sr:srList){
                        if(!sr.isSuccess()){
                            for(Database.Error err : sr.getErrors()) {
                                Log.get().add('The following error has occurred.\n' + err.getStatusCode() + ': ' + err.getMessage()+ '\n' +'fields that affected this error: ' + err.getFields()+ '\n', 'Batch_UpdatePurchasedDate.execute', sr.getId());
                            }
                            
                        }
                    }
                    
                }
                
            }
            Log.get().publish();
        }
        
        catch(Exception ex)
        {
            Log.get().publish(ex, 'Batch_UpdatePurchasedDate.execute');
        }
        
        
        
    }
    public void finish(Database.BatchableContext BC){
        
    }

}