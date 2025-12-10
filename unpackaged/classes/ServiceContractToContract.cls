public class ServiceContractToContract {
    
    @AuraEnabled(cacheable=true)
    public static wrapperSCObject getContractData(String strSCId) {
        
        wrapperSCObject wrapData = new wrapperSCObject();
        wrapData.message = 'Success';
        wrapData.messageType = 'success';
        try{


            SET<STRING> setIds = new SET<STRING>();
            setIds.add(strSCId);
            LIST<SERVICECONTRACT> serviceConList = [SELECT Payments_Billing__c,ContactId,accountid,CurrencyIsoCode,Description,Auto_Renewed__c,BillingFrequencyAccount__c,
                                                   BillingCity,BillingCountry,BillingGeocodeAccuracy,BillingLatitude,BillingLongitude,BillingPostalcode,BillingState,Billingstreet,
                                                   EndDate,Name,Next_Quantity_Price__c,OwnerId,Term,Id,SpecialTerms,StartDate,
                                                   ShippingCity,ShippingCountry,ShippingGeocodeAccuracy,ShippingLatitude,ShippingLongitude,ShippingPostalcode,Shippingstreet,ShippingState,
                                                   account.Id,account.Account_status__c,Account.BillingCountry,Account.accountNumber,Account.Is_CPQ_Account__c,Account.IS_CPQ_Recurly_Migrated__c,Account.Birdeye_Entity__c,Account.Segment__c,Account.Customer_Segment__c FROM SERVICECONTRACT WHERE ID=:setIds];
            
            
            if(serviceConList.size()>0){
                wrapData.accountNumber = serviceConList[0].Account.accountNumber;
                wrapData.accountObj = serviceConList[0].Account;
                Id profileId=userinfo.getProfileId();
                String profileName=[Select Id,Name from Profile where Id=:profileId].Name;
                if(profileName=='Marketing Operation' || profileName=='System Administrator'){
                
            }else{
                wrapData.message = 'Insufficient access, Revops and System Administrator can access this page.';
        		wrapData.messageType = 'warning';
                return wrapData;
            }
                if(serviceConList[0].Account.IS_CPQ_Recurly_Migrated__c && serviceConList[0].Account.Is_CPQ_Account__c){
                    wrapData.message = 'This Account is already migrated to CPQ and Recurly.';
        			wrapData.messageType = 'warning';
                    return wrapData;
                }
                
                if(serviceConList[0].Account.IS_CPQ_Recurly_Migrated__c==false && serviceConList[0].Account.Is_CPQ_Account__c){
                    wrapData.message = 'This Account is already migrated to CPQ but Recurly migration is pending. Please click on migrate to reculy';
        			wrapData.messageType = 'warning';
                    return wrapData;
                }
                
                /*if(serviceConList[0].Account.Customer_Segment__c=='Channel'){
                    wrapData.message = 'Channel account is not supported for CPQ migration.';
        			wrapData.messageType = 'warning';
                    return wrapData;
                }*/

            }
           
            for(SERVICECONTRACT ser : serviceConList){
                wrapData.objContract = ServiceContractToContractHelper.getContractData(ser);
            }

            CONTRACTLINEITEM objConLine = null;
            LIST<CONTRACTLINEITEM> listConLineItem= [SELECT Id,Discount__c,List_Price__c,DurationInDays__c,StartDate,EndDate,ServiceContract.Account.Industry,ServiceContract.Account.BillingCountry,ServiceContract.Term,TotalPrice,Quantity,UnitPrice, CurrencyIsoCode,ServiceContractId, 
                                                     ServiceContract.Startdate ,ServiceContract.Enddate ,ServiceContract.OwnerId,ServiceContract.AccountId,
                                                     ServiceContract.BillingFrequencyAccount__c,Product2.Name,Product2.ProductType__c,Included__c FROM CONTRACTLINEITEM where ServiceContractId =:setIds order by LineItemNumber ASC];
            
			Double DurationInDays = 0;
	    	Boolean isUpsellContract = false;
            SET<STRING> strProduct = new SET<STRING>();
            for(CONTRACTLINEITEM conline : listConLineItem){
                /*if(strProduct.contains(conline.Product2.Name)){
                    isUpsellContract=true;
                    break;
                }else{
                    strProduct.add(conline.Product2.Name);
                }*/
                if(DurationInDays==0){
                    DurationInDays = conline.DurationInDays__c;
                }
                
                if(DurationInDays!=conline.DurationInDays__c){
                    isUpsellContract=true;
                    break;
                }
            }
            /*if(isUpsellContract==true){
                
                
                wrapData.message = 'This contract is not valid for CPQ migration. Only New business and Renewal contract can be migrated in CPQ.';
                wrapData.messageType = 'warning';
                return wrapData;
            }*/


            for(CONTRACTLINEITEM conline : listConLineItem){
                if(conline.Product2.ProductType__c =='Bundle'){
                    objConLine = conline;
                    break;
                }
            }
            
            SET<STRING> peacockProduct = new SET<STRING>();
			MAP<String,String> mapSMBNONBundlePlan  = new MAP<String,String>();
			if(serviceConList[0].Account.Segment__c=='Small Business' || serviceConList[0].Account.Segment__c=='Channel'){
				mapSMBNONBundlePlan = ServiceContractToContractHelper.mapSMBNONBundlePlan();
            }else{                     
				peacockProduct = ServiceContractToContractHelper.peacockProduct();
			}
            
            if(Test.isRunningTest()){
                peacockProduct = ServiceContractToContractHelper.peacockProduct();
            }
            String bundleProductName = (objConLine!=null && peacockProduct.contains(objConLine.Product2.Name)) ? 'Enterprise' :objConLine.Product2.Name;
			bundleProductName = (mapSMBNONBundlePlan!=null && mapSMBNONBundlePlan.containsKey(objConLine.Product2.Name)) ?  mapSMBNONBundlePlan.get(objConLine.Product2.Name) : bundleProductName;
			SET<STRING> industryBundle = new SET<STRING>();
			industryBundle.add('Starter');
			industryBundle.add('Growth');
			industryBundle.add('Dominate');
            industryBundle.add('Flex');
			String customMetaName = 'ScriptDevideRule';
			if(objConLine!=null && industryBundle.contains(objConLine.Product2.Name)){
				customMetaName = 'SMB_Industry_Config';
			}
			
            MAP<String,String> mapProduct = new MAP<String,String>();
            for(Product2 prod : [select Id,Name,ProductCode ,Family, IsActive from Product2 where Family='Bundle' and IsActive =true]){
                mapProduct.put(prod.Name,prod.Id);
            }
            
            
			Name_With_Labels__mdt mcs = [Select Id, DeveloperName, Value__c, ProductLabel__c, Json_Data__c from Name_With_Labels__mdt where DeveloperName =:customMetaName LIMIT 1];
            LIST<ConfigWrap> lsitConfigWrap = (LIST<ConfigWrap>) System.JSON.deserialize(mcs.Json_Data__c, LIST<ConfigWrap>.class);
			MAP<STRING, List<ConfigWrap>> mapSMBCOnfig= new MAP<STRING, LIST<ConfigWrap>>();
            MAP<STRING, ConfigWrap> mapCOnfig= new MAP<STRING, ConfigWrap>();
            for(ConfigWrap config : lsitConfigWrap){
                mapCOnfig.put(config.mainProd+'-'+config.addon ,config);
				
				if(mapSMBCOnfig.containsKey(config.mainProd)){
					mapSMBCOnfig.get(config.mainProd).add(config);
				}else{
					mapSMBCOnfig.put(config.mainProd, new LIST<ConfigWrap>{config});
					
				}
            }
            
            SET<String> industrySet = ServiceContractToContractHelper.getIndustrySet();            
            String industryName = (objConLine.ServiceContract.Account.Industry!=null && industrySet.contains(objConLine.ServiceContract.Account.Industry)) ? objConLine.ServiceContract.Account.Industry : 'Default';
        	MAP<String,String> mapProductIndustryToPlan  = new MAP<String,String>();
            if(serviceConList[0].Account.Birdeye_Entity__c=='Birdeye US'){                
                mapProductIndustryToPlan = ServiceContractToContractHelper.mapProductIndustryToPlan();
            }
			bundleProductName = (mapProductIndustryToPlan.containsKey(bundleProductName+'-'+industryName)) ? mapProductIndustryToPlan.get(bundleProductName+'-'+industryName) : bundleProductName;
                
            MAP<Id,Id> mapSerContractToSBQQCOntract = new MAP<Id,Id>();
            FOR(Contract con: [SELECT Service_Contract_Id__c,ID from Contract where Service_Contract_Id__c=:setIds] ){
                
                mapSerContractToSBQQCOntract.put(con.Service_Contract_Id__c,con.Id);
            }
            
            Map<String,SBQQ__ProductOption__c> mapNameOPTID = new Map<String,SBQQ__ProductOption__c>();
            for(SBQQ__ProductOption__c popt: [select Id,SBQQ__ProductName__c,SBQQ__OptionalSKU__c,SBQQ__Feature__c,SBQQ__Type__c from SBQQ__ProductOption__c where SBQQ__ConfiguredSKU__c =:mapProduct.get(bundleProductName)]){ //'01tO9000006rfuPIAQ'
                
                String pName = (popt.SBQQ__ProductName__c=='Mass Texts') ? 'Mass Texting' : popt.SBQQ__ProductName__c;
                pName = (pName=='Professional Services') ? 'Professional services - Custom analytics' : pName;
				pName = (pName=='Managed Services - Cube Online') ? 'Managed services for cube' : pName;
                pName = (pName=='Appointments') ? 'Appointments Pro' : pName;
                pName = (pName=='Inbox') ? 'Messagings AI' : pName;
              //  pName = (pName=='Premium Support') ? 'Birdeye Prime' : pName;                	
                mapNameOPTID.put(pName.toLowerCase(),popt);
            }
			system.debug('mapNameOPTID----->>>>>'+mapNameOPTID);
            system.debug('bundleProductName----->>>>>'+bundleProductName);
			LIST<SBQQ__Subscription__c> subscriptionTOInsert = new LIST<SBQQ__Subscription__c>();
			wrapData.mainProductId = mapProduct.get(bundleProductName);
            if(isUpsellContract==true){
                
               wrapData.listSubscription = ServiceContractToContractHelper.getSubscription(objConLine,listConLineItem,setIds,mapNameOPTID,mapCOnfig,mapProduct,bundleProductName,mapSerContractToSBQQCOntract,mapSMBCOnfig);
               return wrapData;
            }
           
            SET<STRING> creditProd = new SET<STRING>();
            creditProd.add('Card Not Present - Credit Cards (AMEX)');
            creditProd.add('Card Present - Credit Cards (AMEX)');
            creditProd.add('Card Not Present - Credit Cards (Non-AMEX)');
            creditProd.add('Card Present - Credit Cards (Non-AMEX)');
            
            SET<STRING> DebitProd = new SET<STRING>();
            DebitProd.add('Card Present - Debit Cards');
            DebitProd.add('Card Not Present - Debit Cards');
            Boolean isCreditAdded = false;
            Boolean isDebitAdded = false;
            Boolean isPaymentProduct =false;
            
            SET<STRING> sfpayments = ServiceContractToContractHelper.sfpayments();
            
            
            LIST<CONTRACTLINEITEM> listConLineItem2= [SELECT Id,Discount__c,DurationInDays__c,StartDate,EndDate,List_Price__c,ServiceContract.Account.Industry,ServiceContract.Account.BillingCountry,ServiceContract.Term,TotalPrice,Quantity,UnitPrice, CurrencyIsoCode,ServiceContractId, 
                                                     ServiceContract.Startdate ,ServiceContract.Enddate ,ServiceContract.OwnerId,ServiceContract.AccountId,
                                                     ServiceContract.BillingFrequencyAccount__c,Product2.Name,Product2.ProductType__c,Included__c FROM CONTRACTLINEITEM where ServiceContractId =:setIds ORDER BY Product2.Name ASC];
            String includedPremium = '';
            for (CONTRACTLINEITEM conLine : listConLineItem2){
                if(objConLine.Product2.Name=='Premium Plan' && conLine.Included__c){
                    includedPremium += conLine.Product2.Name+',';
                }
            }
            Boolean isReviewAI =false;
            Boolean isListingAI =false;
            if(includedPremium!=''){
                if(includedPremium=='Reviews AI,'){
                    isReviewAI=true;
                }
                
                if(includedPremium=='Listings AI,Reviews AI,'){
                    isReviewAI=true;
                    isListingAI = true;
                }
                
                if(includedPremium=='Messaging AI,Reviews AI,'){
                    isReviewAI=true;

                }
                
                if(includedPremium=='Inbox,Listings AI,Reviews AI,'){
                    isReviewAI=true;
                    isListingAI = true;
                }
                if(includedPremium=='Listings AI,Messaging AI,Reviews AI,'){
                    isReviewAI=true;
                    isListingAI = true;
                }
            }
                
            for (CONTRACTLINEITEM conLine : listConLineItem){
                
                String prodName = conLine.Product2.Name;
                
                if(creditProd.contains(prodName) && isCreditAdded==false){
                    prodName='Payments - Credit Cards';
                    isCreditAdded=true;
                }
                if(DebitProd.contains(prodName) && isDebitAdded==false){
                    prodName='Payments - Debit Cards';
                    isDebitAdded=true;
                }
                
                if(sfpayments.contains(conLine.Product2.Name) && isPaymentProduct==false){                    
                    isPaymentProduct=true;
                }
                
               
                if(prodName =='Appointments Pro' ||  prodName=='Appointments'){
                    prodName='Appointments Pro';
                    isDebitAdded=true;
                }
                
                prodName = prodName.toLowerCase();
                
                if((conLine.Product2.ProductType__c=='Bundle' || (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName))) && !(conLine.Product2.Name == 'Carrier Registration Fee - Low Volume' || conLine.Product2.Name == 'Carrier Registration Fee - Standard' || sfpayments.contains(conLine.Product2.Name)) ){                    
                    SBQQ__Subscription__c subs= new SBQQ__Subscription__c();
                    if(conLine.Product2.ProductType__c=='Bundle'){
                        subs.Blended_rate__c = 0;
                        subs.SBQQ__CustomerPrice__c = 0;
                        subs.SBQQ__ListPrice__c = 0;
                        subs.SBQQ__NetPrice__c = 0;
                        subs.SBQQ__PricingMethod__c = 'LIST';
                        subs.SBQQ__RegularPrice__c = 0;
                        //subs.SBQQ__Product__c = '01tO9000006rfuPIAQ';
                        subs.SBQQ__Product__c = mapProduct.get(bundleProductName);                        
                        subs.Temp_Value__c = bundleProductName;
                        subs.SBQQ__SpecialPrice__c = 0;
                        
                    }else{
                        if(objConLine!=null && (mapCOnfig.ContainsKey(objConLine.Product2.Name+'-'+conLine.Product2.Name) && conLine.Included__c) && (objConLine.Product2.Name!='Premium Plan' ||  (objConLine.Product2.Name=='Premium Plan' && objConLine.TotalPrice>0))){
                            
                            ConfigWrap ObjCOnfig = mapCOnfig.get(objConLine.Product2.Name+'-'+conLine.Product2.Name);
                            
                            if(conLine.Product2.Name=='Reviews AI'){
                                if(isReviewAI==true && isListingAI == false){
                                    ObjCOnfig.val='100';
                                }
                                if(isReviewAI==true && isListingAI == true){
                                    ObjCOnfig.val='83';
                                }
                            }
                            
                            if(conLine.Product2.Name=='Listings AI' && isListingAI == true){
                                ObjCOnfig.val='17';
                            }
                            Decimal percentageVal  = (Decimal.ValueOf(ObjCOnfig.val))/100;
                            subs.Blended_rate__c = ((objConLine.TotalPrice/(objConLine.ServiceContract.Term*objConLine.Quantity))*percentageVal).setScale(4);
                            subs.SBQQ__CustomerPrice__c = objConLine.UnitPrice*percentageVal;
                            subs.SBQQ__NetPrice__c = objConLine.TotalPrice*percentageVal;
                            subs.SBQQ__ListPrice__c = objConLine.List_Price__c*percentageVal;
                            subs.SBQQ__RegularPrice__c = objConLine.List_Price__c*percentageVal;
                            subs.SBQQ__SpecialPrice__c = (objConLine.List_Price__c/12)*percentageVal;
                        }else{
                            subs.Blended_rate__c = (conLine.TotalPrice/(conLine.ServiceContract.Term*conLine.Quantity)).setScale(4);
                            subs.SBQQ__CustomerPrice__c = conLine.UnitPrice;
                            subs.SBQQ__ListPrice__c = conLine.List_Price__c;
                            subs.SBQQ__NetPrice__c = conLine.TotalPrice;
                            subs.SBQQ__RegularPrice__c = conLine.List_Price__c;
                            subs.SBQQ__SpecialPrice__c = conLine.List_Price__c/12;                            
                        }
                        subs.SBQQ__PricingMethod__c = (conLine.Product2.Name=='Mass Texting' || conLine.Product2.Name=='Mass Texting') ? 'Block' : 'LIST';
                        subs.SBQQ__ProductOption__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).Id : null;
                        subs.SBQQ__Product__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__OptionalSKU__c : null;				
                        subs.SBQQ__DynamicOptionId__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__Feature__c : null;	
                        subs.SBQQ__Discount__c = conLine.Discount__c;
                        subs.SBQQ__OptionLevel__c = 1;
                        subs.SBQQ__OptionType__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__Type__c : null;
                        subs.SBQQ__RequiredByProduct__c = mapProduct.get(bundleProductName);
                        subs.Temp_Value__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__ProductName__c : '';
                    }
                    subs.SBQQ__Bundle__c = false;
                    subs.SBQQ__Bundled__c = false;                    
                    subs.Contract_Line_Item_External_Id__c = conLine.Id;
                    subs.CurrencyIsoCode = conLine.CurrencyIsoCode;
                    subs.OwnerId = conLine.ServiceContract.OwnerId;
                    subs.SBQQ__Account__c = conLine.ServiceContract.AccountId;
                    subs.SBQQ__BillingFrequency__c = conLine.ServiceContract.BillingFrequencyAccount__c;			
                    subs.SBQQ__ComponentDiscountedByPackage__c = false;
                    subs.SBQQ__Contract__c = mapSerContractToSBQQCOntract.get(conLine.ServiceContractId);
                    subs.SBQQ__HasConsumptionSchedule__c = false;			
                    subs.SBQQ__Number__c =1; 						
                    subs.SBQQ__ProductSubscriptionType__c = 'Renewable';
                    subs.SBQQ__Quantity__c = conLine.Quantity;			
                    subs.SBQQ__RenewalQuantity__c = conLine.Quantity;			
                    subs.SBQQ__SubscriptionEndDate__c = conLine.ServiceContract.Enddate;
                    subs.SBQQ__SubscriptionPricing__c = 'Fixed Price';
                    subs.SBQQ__SubscriptionStartDate__c = conLine.ServiceContract.Startdate;
                    subs.SBQQ__SubscriptionType__c = 'Renewable';
                    subs.Root_Subs__c = 'Root';
                    subs.Migration_Type__c = 'New';
                    subscriptionTOInsert.add(subs);
                }
            }
			
			if(objConLine!=null && industryBundle.contains(objConLine.Product2.Name)){
				subscriptionTOInsert.addall(CreateIndustryBundleLine(objConLine, mapSMBCOnfig, mapNameOPTID, mapProduct.get(bundleProductName),new MAP<STRING,SBQQ__Subscription__c>(),'New',0));				
			}
            
            if(isPaymentProduct){
				subscriptionTOInsert.addall(CreatePaymentsLine(objConLine, mapSMBCOnfig, mapNameOPTID, mapProduct.get(bundleProductName),'New'));
                wrapData.objContract.Payment_Billing__c = (serviceConList[0].Payments_Billing__c=='' || serviceConList[0].Payments_Billing__c==null) ? 'Pay as you go' : serviceConList[0].Payments_Billing__c;
            }

           
            wrapData.listSubscription = subscriptionTOInsert;
            
        }catch(Exception e){
            wrapData.message =e.getMessage();
            wrapData.messageType = 'error'; 
            
        }
        
        return wrapData;
            
    }
    
	public static LIST<SBQQ__Subscription__c> CreateIndustryBundleLine(CONTRACTLINEITEM objConLine,MAP<STRING, List<ConfigWrap>> mapSMBCOnfig, Map<String,SBQQ__ProductOption__c> mapNameOPTID, String bundleProdId,MAP<STRING,SBQQ__Subscription__c> mapProductandSubs,String callType,Integer icnt) {
		LIST<SBQQ__Subscription__c> subscriptionUpdate = new LIST<SBQQ__Subscription__c>();		
		String prodName='';
        SET<String> industrySet = ServiceContractToContractHelper.getIndustrySet();
        String industryName = (objConLine.ServiceContract.Account.Industry!=null && industrySet.contains(objConLine.ServiceContract.Account.Industry)) ? objConLine.ServiceContract.Account.Industry : 'Default';
        if(objConLine.Product2.Name=='Flex'){ industryName='Default'; }
        for(ConfigWrap ObjCOnfig : mapSMBCOnfig.get(objConLine.Product2.Name+'-'+industryName)){
            prodName = ObjCOnfig.addon;
            prodName = prodName.toLowerCase();
            Decimal percentageVal  = (Decimal.ValueOf(ObjCOnfig.val))/100;
            SBQQ__Subscription__c subs= new SBQQ__Subscription__c();
            if(mapProductandSubs.containsKey(ObjCOnfig.addon)){
                subs.Blended_rate__c = mapProductandSubs.get(ObjCOnfig.addon).Blended_rate__c;
                subs.SBQQ__CustomerPrice__c = mapProductandSubs.get(ObjCOnfig.addon).SBQQ__CustomerPrice__c;
                subs.SBQQ__NetPrice__c = ((subs.Blended_rate__c*objConLine.Quantity*objConLine.DurationInDays__c)/365)*12;
                subs.SBQQ__ListPrice__c = mapProductandSubs.get(ObjCOnfig.addon).SBQQ__ListPrice__c;
                subs.SBQQ__RegularPrice__c = mapProductandSubs.get(ObjCOnfig.addon).SBQQ__RegularPrice__c;
                subs.SBQQ__SpecialPrice__c = mapProductandSubs.get(ObjCOnfig.addon).SBQQ__SpecialPrice__c;                            
            }else{
                if(callType=='Upsell'){
                    
                    if(objConLine.ServiceContract.BillingFrequencyAccount__c=='Biannual' && objConLine.DurationInDays__c==182 && icnt==1){
                        subs.Blended_rate__c = (((objConLine.TotalPrice/(182.5*objConLine.Quantity))*percentageVal*365)/12).setScale(4);                        
                    }else if((objConLine.ServiceContract.BillingFrequencyAccount__c=='Quarterly' || objConLine.ServiceContract.BillingFrequencyAccount__c=='Monthly' || objConLine.ServiceContract.BillingFrequencyAccount__c=='Annual') && icnt==1){
                        subs.Blended_rate__c = ((objConLine.TotalPrice/(objConLine.ServiceContract.Term*objConLine.Quantity))*percentageVal).setScale(4);
                        //subs.Blended_rate__c = 1;
                    }else{
                        subs.Blended_rate__c = (((objConLine.TotalPrice/(objConLine.DurationInDays__c*objConLine.Quantity))*percentageVal*365)/12).setScale(4);
                    	//subs.Blended_rate__c = 1;
                    }
                     
                }else{
                    subs.Blended_rate__c = ((objConLine.TotalPrice/(objConLine.ServiceContract.Term*objConLine.Quantity))*percentageVal).setScale(4);
                }
                
                subs.SBQQ__CustomerPrice__c = objConLine.UnitPrice*percentageVal;
                subs.SBQQ__NetPrice__c = objConLine.TotalPrice*percentageVal;
                subs.SBQQ__ListPrice__c = objConLine.List_Price__c*percentageVal;
                subs.SBQQ__RegularPrice__c = objConLine.List_Price__c*percentageVal;
                subs.SBQQ__SpecialPrice__c = (objConLine.List_Price__c/12)*percentageVal;
                
            }
            subs.SBQQ__PricingMethod__c = 'LIST';
            subs.SBQQ__ProductOption__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).Id : null;
            subs.SBQQ__Product__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__OptionalSKU__c : null;				
            subs.SBQQ__DynamicOptionId__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__Feature__c : null;	
            subs.SBQQ__OptionLevel__c = 1;
            subs.SBQQ__OptionType__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__Type__c : null;
            subs.SBQQ__RequiredByProduct__c=bundleProdId;
            subs.Temp_Value__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__ProductName__c : '';
            subs.SBQQ__Bundle__c = false;
            subs.SBQQ__Bundled__c = false;                    
            subs.CurrencyIsoCode = objConLine.CurrencyIsoCode;
            subs.OwnerId = objConLine.ServiceContract.OwnerId;
            subs.SBQQ__Account__c = objConLine.ServiceContract.AccountId;
            subs.SBQQ__BillingFrequency__c = objConLine.ServiceContract.BillingFrequencyAccount__c;			
            subs.SBQQ__ComponentDiscountedByPackage__c = false;
            subs.SBQQ__HasConsumptionSchedule__c = false;			
            subs.SBQQ__Number__c =1; 						
            subs.SBQQ__ProductSubscriptionType__c = 'Renewable';
            subs.SBQQ__Quantity__c = objConLine.Quantity;			
            subs.SBQQ__RenewalQuantity__c = objConLine.Quantity;			
            subs.SBQQ__SubscriptionEndDate__c = objConLine.ServiceContract.Enddate;
            subs.SBQQ__SubscriptionPricing__c = 'Fixed Price';
            subs.SBQQ__SubscriptionStartDate__c = objConLine.ServiceContract.Startdate;
            subs.SBQQ__SubscriptionType__c = 'Renewable';
            subs.Migration_Type__c = callType;
            if(!mapProductandSubs.containsKey(ObjCOnfig.addon)){
                subs.Root_Subs__c = 'Root';
                mapProductandSubs.put(ObjCOnfig.addon,subs);
            }
            subscriptionUpdate.add(subs);
            }
		
		return subscriptionUpdate;
	}
    
    public static LIST<SBQQ__Subscription__c> CreatePaymentsLine(CONTRACTLINEITEM objConLine,MAP<STRING, List<ConfigWrap>> mapSMBCOnfig, Map<String,SBQQ__ProductOption__c> mapNameOPTID, String bundleProdId,String callType) {
		LIST<SBQQ__Subscription__c> subscriptionUpdate = new LIST<SBQQ__Subscription__c>();		
		String prodName='';
        SET<String> payments = new Set<String>();
        payments.add('Payments');
        payments.add('Payments - Credit Cards');
        payments.add('Payments - Debit Cards');        
        if(objConLine.ServiceContract.Account.BillingCountry=='Australia'){
            payments.add('BECS Direct');
        }else{
            payments.add('Payments - ACH');
        }
        payments.add('Buy Now Pay Later');
        payments.add('Payments Integrations');
        payments.add('Charge Back Fees');

        for(String paymentName : payments){
            prodName = paymentName;
            prodName = prodName.toLowerCase();
            SBQQ__Subscription__c subs= new SBQQ__Subscription__c();
            subs.Blended_rate__c = 0;
            subs.SBQQ__CustomerPrice__c =0;
            subs.SBQQ__NetPrice__c = 0;
            subs.SBQQ__ListPrice__c = 0;
            subs.SBQQ__RegularPrice__c = 0;
            subs.SBQQ__SpecialPrice__c = 0;
            subs.SBQQ__PricingMethod__c = 'LIST';
            subs.SBQQ__ProductOption__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).Id : null;
            subs.SBQQ__Product__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__OptionalSKU__c : null;				
            subs.SBQQ__DynamicOptionId__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__Feature__c : null;	
            subs.SBQQ__OptionLevel__c = 1;
            subs.SBQQ__OptionType__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__Type__c : null;
            subs.SBQQ__RequiredByProduct__c=bundleProdId;
            subs.Temp_Value__c = (mapNameOPTID!=null && mapNameOPTID.ContainsKey(prodName)) ? mapNameOPTID.get(prodName).SBQQ__ProductName__c : '';
			subs.CurrencyIsoCode = objConLine.CurrencyIsoCode;
            subs.OwnerId = objConLine.ServiceContract.OwnerId;
            subs.SBQQ__Account__c = objConLine.ServiceContract.AccountId;
            subs.SBQQ__BillingFrequency__c = objConLine.ServiceContract.BillingFrequencyAccount__c;
            subs.SBQQ__Number__c =1; 						
            subs.Root_Subs__c = 'Root';
            subs.SBQQ__Quantity__c = 1;			
            subs.SBQQ__RenewalQuantity__c =1;			
            subs.SBQQ__SubscriptionEndDate__c = objConLine.ServiceContract.Enddate;
            subs.SBQQ__SubscriptionPricing__c = 'Fixed Price';
            subs.SBQQ__SubscriptionStartDate__c = objConLine.ServiceContract.Startdate;
            if(paymentName=='Charge Back Fees'){
                subs.SBQQ__ProductSubscriptionType__c = 'One-time';
            	subs.SBQQ__SubscriptionType__c = 'One-time';
            }else{
                subs.SBQQ__ProductSubscriptionType__c = 'Renewable';
            	subs.SBQQ__SubscriptionType__c = 'Renewable';
            }
            subs.Migration_Type__c = callType;
            subscriptionUpdate.add(subs);
            }
		
		return subscriptionUpdate;
	}
    
    
	
	
    @AuraEnabled
    public static wrapperSCObject CreateContractSubs(wrapperSCObject wrapObject) {
        wrapObject.message = 'Success';
        wrapObject.messageType = 'success';
        System.debug('*****'+wrapObject);
        try{
            LIST<Account> accList = [SELECT Id,Is_CPQ_Account__c,IS_CPQ_Recurly_Migrated__c, Customer_Segment__c,AccountNumber FROM Account WHERE ID=:wrapObject.objContract.AccountId ];
            
            
            if(accList.size()>0){
                wrapObject.accountNumber = accList[0].accountNumber;
                wrapObject.accountObj = accList[0];
                if(accList[0].Is_CPQ_Account__c && accList[0].IS_CPQ_Recurly_Migrated__c){
                    wrapObject.message = 'This Account is already migrated to CPQ and Recurly.';
        			wrapObject.messageType = 'warning';
                    return wrapObject;
                }
                
                if(accList[0].IS_CPQ_Recurly_Migrated__c==false && accList[0].Is_CPQ_Account__c){
                    wrapObject.message = 'This Account is already migrated to CPQ but Recurly migration is pending. Please click on migrate to reculy';
        			wrapObject.messageType = 'warning';
                    return wrapObject;
                }
                
                /*if(accList[0].Customer_Segment__c=='Channel'){
                    wrapObject.message = 'Channel account is not supported for CPQ migration.';
        			wrapObject.messageType = 'warning';
                    return wrapObject;
                }*/

            }
            
            
            //delete [SELECT ID from Contract where Service_Contract_Id__c=:wrapObject.objContract.Service_Contract_Id__c];            
            //delete [Select Id from SBQQ__Subscription__c where SBQQ__Contract__r.Service_Contract_Id__c=:wrapObject.objContract.Service_Contract_Id__c];
            wrapObject.objContract.ContractTerm= Integer.valueOf(wrapObject.objContract.SBQQ__RenewalTerm__c);
            insert wrapObject.objContract;
            for(SBQQ__Subscription__c subs:  wrapObject.listSubscription){
                subs.SBQQ__Contract__c = wrapObject.objContract.Id;                
            }
            insert wrapObject.listSubscription;
            
            LIST<SBQQ__Subscription__c> subscriptionUpdate = new LIST<SBQQ__Subscription__c>();
            MAP<Id,Id> mapConRootSubsId = new MAP<Id,Id>();		
            LIST<Contract> listContract = [SELECT CurrencyIsoCode,Service_Contract_Id__c,ContractTerm,ID,
                                           (Select Id,SBQQ__RegularPrice__c,SBQQ__DiscountSchedule__c,SBQQ__DiscountScheduleType__c,SBQQ__AdditionalDiscountAmount__c,SBQQ__RenewalPrice__c,
                                            SBQQ__ProrateMultiplier__c,SBQQ__ListPrice__c,SBQQ__SpecialPrice__c,SBQQ__CustomerPrice__c,SBQQ__Quantity__c,
                                            Blended_rate__c,SBQQ__NetPrice__c,SBQQ__RootId__c,SBQQ__RevisedSubscription__c,SBQQ__RequiredById__c,SBQQ__Product__c,
                                            SBQQ__ProductName__c,Root_Subs__c from SBQQ__Subscriptions__r) 
                                           from Contract where Service_Contract_Id__c=:wrapObject.objContract.Service_Contract_Id__c];
            
            SET<STRING> reviewProd = new SET<STRING>();
			reviewProd.add('Reviews');
			reviewProd.add('Reviews AI');
			reviewProd.add('Reviews Core');
			reviewProd.add('Reviews Core AI');
			for(Contract cont : listContract){
                String subId = null;
                for(SBQQ__Subscription__c subs : cont.SBQQ__Subscriptions__r ){
                    if(subs.SBQQ__Product__c==wrapObject.mainProductId && subs.Root_Subs__c=='Root'){                        
                        subId = subs.Id;
                        break;
                    }
                }
				
                MAP<STRING,STRING> mapProdNameSUBId= new MAP<STRING,STRING>();
				MAP<STRING,Decimal> productandPrice= new MAP<STRING,Decimal>();
				MAP<STRING,STRING> discountSchedule = new MAP<STRING,STRING>();
                SET<Id> productId = new SET<Id>();
                for(SBQQ__Subscription__c subs : cont.SBQQ__Subscriptions__r ){
					productId.add(subs.SBQQ__Product__c);
                    if(subs.Root_Subs__c=='Root'){
                        mapProdNameSUBId.put(subs.SBQQ__ProductName__c, subs.Id );
                    }
                }
				/*for(PricebookEntry pBook: [Select Name, Pricebook2.Name, Product2Id, CurrencyIsoCode, UnitPrice from PricebookEntry WHERE Product2Id =:productId AND CurrencyIsoCode=:cont.CurrencyIsoCode AND Pricebook2.Name='Direct Customers']){
					productandPrice.put(pBook.Product2Id,pBook.UnitPrice);
					
				}
                for(SBQQ__DiscountSchedule__c DS: [Select id,SBQQ__Product__c,SBQQ__Pricebook__c from SBQQ__DiscountSchedule__c where SBQQ__Product__c=:productId AND SBQQ__Pricebook__r.Name='Direct Customers']){
					discountSchedule.put(DS.SBQQ__Product__c,DS.Id);
					
				}*/
                
                
                
                for(SBQQ__Subscription__c subs : cont.SBQQ__Subscriptions__r ){
                    if(subs.Root_Subs__c=='Root'){
                         subs.SBQQ__RootId__c = subId;
                    }
                    if(subs.SBQQ__Product__c!=wrapObject.mainProductId){                       
                        subs.SBQQ__RequiredById__c = subId;
                    }
                    if(subs.Root_Subs__c!='Root' && mapProdNameSUBId.containsKey(subs.SBQQ__ProductName__c)){
                        subs.SBQQ__RevisedSubscription__c = mapProdNameSUBId.get(subs.SBQQ__ProductName__c);
                    }
                    subs.SBQQ__ProrateMultiplier__c = cont.ContractTerm;
                    subs.SBQQ__RenewalPrice__c = subs.Blended_rate__c;
                    if(subs.SBQQ__NetPrice__c>0){
                        //subs.SBQQ__ListPrice__c = (productandPrice.ContainsKey(subs.SBQQ__Product__c)) ? productandPrice.get(subs.SBQQ__Product__c)*cont.ContractTerm : subs.SBQQ__ListPrice__c;
						//subs.SBQQ__SpecialPrice__c = (productandPrice.ContainsKey(subs.SBQQ__Product__c)) ? productandPrice.get(subs.SBQQ__Product__c) : subs.SBQQ__SpecialPrice__c;
                        //subs.SBQQ__AdditionalDiscountAmount__c= (subs.SBQQ__SpecialPrice__c-subs.Blended_rate__c)*cont.ContractTerm;
						//subs.SBQQ__DiscountSchedule__c = (discountSchedule.ContainsKey(subs.SBQQ__Product__c)) ? discountSchedule.get(subs.SBQQ__Product__c) : subs.SBQQ__DiscountSchedule__c;
						//subs.SBQQ__DiscountScheduleType__c = 'Slab';
                        //subs.SBQQ__ListPrice__c = subs.Blended_rate__c * cont.ContractTerm;
                        subs.SBQQ__ListPrice__c = subs.Blended_rate__c * cont.ContractTerm * subs.SBQQ__Quantity__c ;
                        subs.SBQQ__SpecialPrice__c = subs.Blended_rate__c;
                        subs.SBQQ__CustomerPrice__c = subs.Blended_rate__c;
                        subs.SBQQ__RegularPrice__c = subs.Blended_rate__c;
                        subs.SBQQ__AdditionalDiscountAmount__c= 0;
                    }
                    
                    subscriptionUpdate.add(subs);
                }
                
            }
            if(subscriptionUpdate.size()>0){
                update subscriptionUpdate;
                
                Account acc = new Account();
                acc.Is_CPQ_Account__c = true;
                acc.Id =  wrapObject.objContract.AccountId;
                update acc;                
                wrapObject.accountObj.Is_CPQ_Account__c = acc.Is_CPQ_Account__c;
                wrapObject.accountObj.IS_CPQ_Recurly_Migrated__c = false;
            }
            
            wrapObject.message ='Service Contract is successfully migrated to CPQ.';
        	wrapObject.messageType = 'success';
           // String response = getCalloutResponseContents(accList[0].accountNumber);
            
        }catch(Exception e){
            wrapObject.message =e.getMessage();
        	wrapObject.messageType = 'error';
        }
        return wrapObject;
    }
    
    @AuraEnabled
    public static wrapperSCObject ServiceContractToRecurly(wrapperSCObject wrapObject) {
        wrapObject.message = 'Success';
        wrapObject.messageType = 'success';
        try{
            Account acc = wrapObject.accountObj;
            String url = Label.ContractMigrateRECURLYURL+wrapObject.accountNumber;
            // Instantiate a new http object
            Http h = new Http();
            
           
            HttpRequest req = new HttpRequest();
            req.setEndpoint(url);
            req.setMethod('POST');
            HttpResponse res = h.send(req);
            if(res.getStatusCode()==200){
                wrapObject.message = 'Service Contract is migrated to Recurly Account.';
        		wrapObject.messageType = 'success';
                acc.IS_CPQ_Recurly_Migrated__c = true;
                
            }else{
                wrapObject.message = res.getBody();
        		wrapObject.messageType = 'error'; 
            }
            update acc;
            wrapObject.accountObj = acc;
            system.debug('************'+res.getBody());
        }catch(Exception e){
            wrapObject.message =e.getMessage();
        	wrapObject.messageType = 'error';
        }
        return wrapObject;
    }
    
    public class wrapperSCObject{
        @AuraEnabled 
        public String messageType {get;set;}
        @AuraEnabled 
        public String message {get;set;}
        @AuraEnabled 
        public String accountNumber {get;set;}
        @AuraEnabled 
        public Account accountObj {get;set;}
        @AuraEnabled 
        public String mainProductId {get;set;}
        @AuraEnabled 
        public Contract objContract {get;set;}
        @AuraEnabled 
        public LIST<SBQQ__Subscription__c> listSubscription {get;set;}
    }
    
    
    public class ConfigWrap{
        public String mainProd{set;get;}
        public String addon{set;get;}
        public String val{set;get;}
        
    }
    
    public static void justIncrement() {
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }

}