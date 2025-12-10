/*****************************************************************************************
* Class         : ContractLineItemHandler
* Purpose       : Handler class of Trigger_ContractLineItem, It inserts bundled included products 
* Created       : Mar  31, 2020    Om Shankar
* Modifications : 
*****************************************************************************************/
Public class ContractLineItemHandler{
    public static void justIncrement(){
        Integer i = 0;
    }
    
    /*
    //boolean variable to maintain the state
    Public static boolean isBundledInserted=false;
    // function to insert bundled included products based on after insert trigger
    //Input Trigger.New and Trigger.OldMap return void
    Public static void InsertBundledProducts(List<contractLineItem> newList,Map<Id,contractLineItem> oldMap){
        if(!isBundledInserted){
            try{
                Set<Id> setOppIds=new set<Id>();
                ContractLineItem cli;
                map<Id,Id> mapOppIdToContart=new Map<Id,id>();
                Map<Id,Id> mapOppToPlanName = new Map<Id,Id>();
                map<Id,Id> mapProd2ToPbe=new map<Id,Id>();
                Map<Id,contractLineItem> mapOptyIdToCli=new Map<Id,contractLineItem>();
                List<OpportunityLineItem> lstLineItems=new List<OpportunityLineItem>();
                map<Id,List<Bundle_Feature__c>> mapIdToBundledProds=new map<Id,List<Bundle_Feature__c>>();
                //map<Id,Id> mapOptyIdToCliId=new map<Id,id>();
                set<Id> setFeaturedProds=new set<Id>();
                List<ContractLineItem> lstSCItem = new List<ContractLineItem>();
                map<Id,Opportunity> mapOfOpportunities = new map<Id,Opportunity>();
                for(contractLineItem clItem:newList){
                    if(clItem.Opportunity__c !=null && clItem.ServiceContractId!=null ){
                        setOppIds.add(clItem.Opportunity__c);
                        mapOppIdToContart.put(clItem.Opportunity__c,clItem.ServiceContractId);
                    }
                    
                }   
                if(!setOppIds.isempty()){
                   mapOfOpportunities= new map<Id,Opportunity>([Select id,Account.Birdeye_Entity__c,CurrencyIsoCode,Upsell_Type__c,Billing_Frequency__c,Plan_Name__c,Payment_Mode__c,TotalDiscount__c,setup_fees__c,Subscription_Months__c,Pricebook2id,OwnerId,Type,name,Account.name,business_Contact__c,Account.BillingStreet,Account.BillingCity,Account.BillingState,Account.BillingCountry,Account.BillingPostalCode,Accountid,Contract_Start_Date__c,Contract_End_Date__c,Contract_Start_Date_Datetime__c,Special_Terms__c,Total_Tax__c,(Select OpportunityId,product2Id,listprice__c,quantity,unitprice,Discount__c,Description,PricebookEntryId,CurrencyIsoCode   from OpportunityLineItems WHERE Product2.ProductType__c='Bundle') from Opportunity where id in : setOppIds and account.parentid=null AND Plan_Name__c !=null]);
                    
                }
                Set<String> currencyCode = new Set<String>();
                if(!mapOfOpportunities.isEmpty()){
                    for(Opportunity objOpp: mapOfOpportunities.values()){
                        currencyCode.add(objOpp.CurrencyIsoCode);
                        //BIRD-53431
                         if(objOpp.type=='Renewal' || !(objOpp.Upsell_Type__c!=null && ( objOpp.Upsell_Type__c=='Upsell Location' || objOpp.Upsell_Type__c=='Upsell Product' || objOpp.Upsell_Type__c=='Upsell Multiple'
                                                                                       || objOpp.Upsell_Type__c=='Downsell Location' || objOpp.Upsell_Type__c=='Downsell Product' || objOpp.Upsell_Type__c=='Downsell Multiple'))){
                             for(OpportunityLineItem oli:objOpp.OpportunityLineItemS){
                                mapOppToPlanName.put(oli.OpportunityId,oli.product2Id);
                        
                                }
                         
                         }
                        
                    
                    }
                }
                if(!mapOppToPlanName.isEmpty()){
                    List<Bundle_Feature__c> tempFeture;
                    for(Bundle_Feature__c bunFeature:[SELECT Id, Name, Bundle_Product__c, Feature_Product__c, Included__c, Is_Addon_Editable__c FROM Bundle_Feature__c WHERE Included__c=true and Bundle_Product__c In :mapOppToPlanName.values()]){
                        setFeaturedProds.add(bunFeature.Feature_Product__c);
                        if(mapIdToBundledProds.get(bunFeature.Bundle_Product__c)!=null){
                            
                            tempFeture= mapIdToBundledProds.get(bunFeature.Bundle_Product__c);
                            tempFeture.add(bunFeature);
                            mapIdToBundledProds.put(bunFeature.Bundle_Product__c,tempFeture);
                        }
                        else{
                            tempFeture = new List<Bundle_Feature__c>();
                            tempFeture.add(bunFeature);
                            mapIdToBundledProds.put(bunFeature.Bundle_Product__c,tempFeture);
                        } 
                    }
                    for(ContractLineItem cliObj:[ SELECT Id,PricebookEntryId,Opportunity__c,Product2Id FROM ContractLineItem WHERE Opportunity__c IN :mapOppToPlanName.keySet() ]){
                        if(mapOppToPlanName.get(cliObj.Opportunity__c)!=null && cliObj.Product2Id!=null){
                            if(cliObj.Product2Id==mapOppToPlanName.get(cliObj.Opportunity__c)){
                                mapOptyIdToCli.put(cliObj.Opportunity__c,cliObj);
                            }
                            
                        }
                        
                    }
                }
                
                if(setFeaturedProds != null && setFeaturedProds.size() >0){
                    for(PricebookEntry pbe : [SELECT Id, Product2Id FROM PricebookEntry WHERE Product2Id IN: setFeaturedProds AND IsActive = true AND CurrencyIsoCode=:currencyCode]){
                        mapProd2ToPbe.put(pbe.Product2Id, pbe.Id);
                    }
                }
                for(Opportunity objOpp : mapOfOpportunities.values()) 
                {
                    for(OpportunityLineItem objOppli : objOpp.OpportunityLineItems)
                    {
                        if(mapIdToBundledProds.get(objOppli.product2Id)!=null){
                            lstLineItems.add(objOppli);
                            //mapOptyIdToCliId.put(objOpp.id,objOppli.id);
                        }
                        
                    }     
                }
                system.debug('mapOfOpportunities'+mapOfOpportunities);
                system.debug('mapOfOpportunities'+mapOfOpportunities);
                if(!lstLineItems.isempty()){
                    for(OpportunityLineItem objOppli: lstLineItems ){
                        for(Bundle_Feature__c  bProduct : mapIdToBundledProds.get(objOppli.product2Id)){
                            system.debug(bProduct);
                            cli = new ContractLineItem();
                            cli.Discount__c =0;
                            cli.Included__c=true;                       
                            cli.Description = objOppli.Description;
                            cli.PricebookEntryId= mapProd2ToPbe.get(bProduct.Feature_Product__c);
                            //cli.Parent_Plan__c=mapIdToBundledProds.get(objOppli.OpportunityId).Bundle_Product__c;
                            cli.Parent_Plan__c=bProduct.Bundle_Product__c;
                            //cli.ParentContractLineItemid=mapOppToParentId.get(objOppli.opportunityId);
                            cli.ParentContractLineItemid=mapOptyIdToCli.get(objOppli.opportunityId).Id;
                            //cli.ParentContractLineItemid=bProduct.Bundle_Product__c;
                            cli.Quantity = objOppli.Quantity;
                            //BIRD-22625
                            Date contractStartPST;
                            Date contractEndPST;
                            Opportunity opp = mapOfOpportunities.get(objOppli.opportunityId);
                            if(opp.Contract_Start_Date__c != null && opp.Contract_End_Date__c != null 
                               && opp.Contract_Start_Date_Datetime__c != null){
                                Integer daysBetween = opp.Contract_Start_Date__c.daysBetween(opp.Contract_End_Date__c);
                                Datetime dt = opp.Contract_Start_Date_Datetime__c;
                                //String dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'PST');
                                   String dtPST ='';
                        if (opp.Account.Birdeye_Entity__c =='Birdeye US'){
                         dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'America/Los_Angeles');
                        }
                        if (opp.Account.Birdeye_Entity__c =='Birdeye UK'){
                         dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'Europe/London');
                        }
                        if (opp.Account.Birdeye_Entity__c =='Birdeye AU'){
                         dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'Australia/Sydney');
                        }
                                DateTime d2= DateTime.valueOf(dtPST);
                                contractStartPST = d2.date();
                                contractEndPST = contractStartPST.addDays(daysBetween);
                            }
                            if(contractStartPST == null){
                                contractStartPST = opp.Contract_Start_Date__c;
                                contractEndPST = opp.Contract_End_Date__c;
							}
                       //     cli.startdate =mapOfOpportunities.get(objOppli.opportunityId).Contract_Start_date__c;
                       //     cli.enddate = mapOfOpportunities.get(objOppli.opportunityId).Contract_end_date__c; 
                            cli.startdate = contractStartPST;
                            cli.enddate = contractEndPST; 
                            cli.UnitPrice = 0;
                            cli.List_Price__c = 0;
                            cli.Opportunity__c= objOppli.OpportunityId;
                            cli.ServiceContractId=mapOppIdToContart.get(objOppli.opportunityId);
                                  
                            lstSCItem.add(cli);
                        }
                    }
                }
                if(!lstSCItem.isempty()){
                    isBundledInserted=true;
                    insert lstSCItem;
                }
            }Catch(Exception e)
            {
                batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.UpsertContract\n',e.getmessage()+'\n'+e.getStackTraceString());
                Log.get().add(e, 'ContractLineItemHandler.InsertBundledProducts');
            } 
            
        }
    }
    
    //Update Bundle Produc WF to Code (BIRDEYE-112340)
    Public static void updateBundleProduc(List<contractLineItem> newList,Map<Id,contractLineItem> oldMap){
        try{
            Set<Id> pricebookEntryIdSet = new Set<Id>();
            Map<Id, contractLineItem> mapOfPricebookEntryIdToCli = new Map<Id, contractLineItem>();
            for(contractLineItem cli :newList){
                if(cli.Is_BundledProduct__c == false && 
                   ((trigger.IsInsert && (cli.PricebookEntryId != null || cli.Is_BundledProduct__c != null)) || 
                    (trigger.IsUpdate && (cli.PricebookEntryId != oldMap.get(cli.Id).PricebookEntryId || cli.Is_BundledProduct__c != oldMap.get(cli.Id).Is_BundledProduct__c))) ){
                        pricebookEntryIdSet.add(cli.PricebookEntryId);
                        mapOfPricebookEntryIdToCli.put(cli.PricebookEntryId, cli);
                }
            }
            if(pricebookEntryIdSet.size() > 0 ){
                List<PricebookEntry> pbData = [Select Id From PricebookEntry Where Id IN:pricebookEntryIdSet and Product2.ProductType__c = 'Bundle'];
                if(pbData.size() > 0){                    
                    for(PricebookEntry pb: pbData){
                        if(mapOfPricebookEntryIdToCli.containsKey(pb.Id)){
                            contractLineItem temp = mapOfPricebookEntryIdToCli.get(pb.Id);
                            temp.Is_BundledProduct__c = true;
                        }
                    }
                }
            }
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_ContractLineItem. updateBundleProduc\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'ContractLineItemHandler.updateBundleProduc');
        }
    }*/
}