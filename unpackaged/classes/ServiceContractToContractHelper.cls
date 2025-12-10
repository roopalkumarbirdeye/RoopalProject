public class ServiceContractToContractHelper {
    
    public static SET<String> sfpayments() {
        SET<STRING> sfpayments = new SET<STRING>();
        sfpayments.add('Payments');
        sfpayments.add('ACH Payments');
        sfpayments.add('Card Present - Credit Cards (AMEX)');
        sfpayments.add('Card Present - Credit Cards (Non-AMEX)');
        sfpayments.add('Card Present - Debit Cards');
        sfpayments.add('Payments Chargeback fees (each occurrence)');
        sfpayments.add('Payments - Card Readers');
        sfpayments.add('Payments Integrations');
        sfpayments.add('Payments - Field Readers');
        sfpayments.add('Card Not Present - Credit Cards (AMEX)');
        sfpayments.add('Card Not Present - Credit Cards (Non-AMEX)');
        sfpayments.add('Card Not Present - Debit Cards');
        sfpayments.add('BECS Direct Debit');
        return sfpayments;
    }
    
    public static SET<String> getIndustrySet() {
        SET<String> industrySet = new Set<String>();
        industrySet.add('Dental');
        industrySet.add('Healthcare');
        industrySet.add('Home Services');
        industrySet.add('Real Estate');
        industrySet.add('Legal');
        industrySet.add('Automotive');
        industrySet.add('Contractors');
        industrySet.add('Construction');
        return industrySet;
    }
    
    public static MAP<String,String> mapSMBNONBundlePlan() {
		MAP<String,String> mapSMBNONBundlePlan  = new MAP<String,String>();
		mapSMBNONBundlePlan.put('Professional - AU','Dominate');
		mapSMBNONBundlePlan.put('Standard - AU','Growth');
		//mapSMBNONBundlePlan.put('Premium - AU','Dominate');
        mapSMBNONBundlePlan.put('Premium - AU','Flex');
		mapSMBNONBundlePlan.put('Flex - AU','Flex');
		mapSMBNONBundlePlan.put('Standard - UK','Growth');
		//mapSMBNONBundlePlan.put('Premium2 - UK','Dominate');
		mapSMBNONBundlePlan.put('Premium2 - UK','Flex');
		mapSMBNONBundlePlan.put('Premium1 - UK','Flex');
		mapSMBNONBundlePlan.put('Professional - UK','Dominate');
		mapSMBNONBundlePlan.put('Flex - UK','Flex');
        mapSMBNONBundlePlan.put('Basic - AU','Flex');
		
		mapSMBNONBundlePlan.put('Basic Plan','Flex');
		mapSMBNONBundlePlan.put('Standard Plan','Starter');
		mapSMBNONBundlePlan.put('Professional Plan','Flex');
		mapSMBNONBundlePlan.put('Premium Plan','Flex');
        
        mapSMBNONBundlePlan.put('Reseller Cobranded','Reseller Cobranded');
		mapSMBNONBundlePlan.put('Reseller Cobranded-AU','Reseller Cobranded');
		mapSMBNONBundlePlan.put('Reseller Cobranded-UK','Reseller Cobranded');
		mapSMBNONBundlePlan.put('Reseller Whitelabel-AU','Reseller Whitelabel');
        mapSMBNONBundlePlan.put('Reseller Whitelabel-UK','Reseller Whitelabel');
		mapSMBNONBundlePlan.put('Reseller Whitelabel','Reseller Whitelabel');
		
	return mapSMBNONBundlePlan;
}
    
    public static SET<STRING> peacockProduct() {
        SET<STRING> peacockProduct = new SET<STRING>();
        peacockProduct.add('Standard Plan');
        peacockProduct.add('Professional Plan');
        peacockProduct.add('Premium Plan');
        peacockProduct.add('Standard - UK');
        peacockProduct.add('Premium2 - UK');
        peacockProduct.add('Premium1 - UK');
        peacockProduct.add('Professional - UK');
        peacockProduct.add('Professional - AU');
        peacockProduct.add('Standard - AU');
        peacockProduct.add('Premium - AU');
        peacockProduct.add('Basic Plan');
        peacockProduct.add('Flex - AU');
        peacockProduct.add('Flex - UK');
        return peacockProduct;
    }
    public static MAP<String,String> mapProductIndustryToPlan() {
        MAP<String,String> mapProductIndustryToPlan  = new MAP<String,String>();
        mapProductIndustryToPlan.put('Growth-Default','Starter');
        mapProductIndustryToPlan.put('Growth-Dental','Starter');
        mapProductIndustryToPlan.put('Growth-Legal','Starter');
        mapProductIndustryToPlan.put('Growth-Automotive','Starter');
        mapProductIndustryToPlan.put('Dominate-Dental','Starter');
        mapProductIndustryToPlan.put('Dominate-Home Services','Starter');
        mapProductIndustryToPlan.put('Dominate-Contractors','Starter');
        mapProductIndustryToPlan.put('Dominate-Construction','Starter');
        return mapProductIndustryToPlan;
    }
    
    public static Contract getContractData(SERVICECONTRACT ser) {
        Contract con = new Contract();
        con.AccountId=ser.accountid;
        con.Auto_Renewal__c=ser.Auto_Renewed__c;
        con.Billing_Frequency__c=ser.BillingFrequencyAccount__c;
        con.BillingCity=ser.BillingCity;
        con.BillingCountry=ser.BillingCountry;
        con.BillingGeocodeAccuracy=ser.BillingGeocodeAccuracy;
        con.BillingLatitude=ser.BillingLatitude;
        con.BillingLongitude=ser.BillingLongitude;
        con.BillingPostalcode=ser.BillingPostalcode;
        con.BillingState=ser.BillingState;
        con.Shippingstreet=ser.Billingstreet;
        //con.ContractTerm=ser.Term;
        con.CurrencyIsoCode=ser.CurrencyIsoCode;
        con.Description=ser.Description;
        con.EndDate=ser.EndDate;
        con.Name=ser.Name;
        con.Next_Quantity_Price2__c=ser.Next_Quantity_Price__c;
        con.OwnerId=ser.OwnerId;
        con.SBQQ__AmendmentRenewalBehavior__c='Latest End Date';
        con.SBQQ__DefaultRenewalContactRoles__c=true;
        con.SBQQ__DefaultRenewalPartners__c=true;
        con.SBQQ__DisableAmendmentCoTerm__c=false;
        con.SBQQ__Evergreen__c=false;
        con.SBQQ__MasterContract__c=false;
        con.SBQQ__PreserveBundleStructureUponRenewals__c=true;
        con.SBQQ__RenewalTerm__c=ser.Term;
        con.SBQQ__SubscriptionQuantitiesCombined__c=false;
        con.Service_Contracts__c=ser.Id;
        con.Service_Contract_Id__c=ser.Id;
        con.SpecialTerms=ser.SpecialTerms;
        con.StartDate=ser.StartDate;
        con.Status='Draft';
        con.ShippingCity=ser.ShippingCity;
        con.ShippingCountry=ser.ShippingCountry;
        con.ShippingGeocodeAccuracy=ser.ShippingGeocodeAccuracy;
        con.ShippingLatitude=ser.ShippingLatitude;
        con.ShippingLongitude=ser.ShippingLongitude;
        con.ShippingPostalcode=ser.ShippingPostalcode;
        con.ShippingCountry=ser.ShippingCountry;
        con.Shippingstreet=ser.Shippingstreet;
        con.ShippingState=ser.ShippingState;
        con.CustomerSignedId = ser.ContactId;
        return con;
    }

    
    public static LIST<SBQQ__Subscription__c> getSubscription(
        CONTRACTLINEITEM objConLine,
        LIST<CONTRACTLINEITEM> listConLineItem,
        Set<STRING> setIds,
        Map<String,SBQQ__ProductOption__c> mapNameOPTID,
        MAP<STRING, ServiceContractToContract.ConfigWrap> mapCOnfig,
        MAP<String,String> mapProduct,
        String bundleProductName,
        MAP<Id,Id> mapSerContractToSBQQCOntract,
   		MAP<STRING, List<ServiceContractToContract.ConfigWrap>> mapSMBCOnfig
    ) {
        
                                                            
            MAP<DOUBLE,LIST<CONTRACTLINEITEM>> mapDurationContractLineItem = new MAP<DOUBLE,LIST<CONTRACTLINEITEM>>();
            SET<STRING> industryBundle = new SET<STRING>();
            industryBundle.add('Starter');
            industryBundle.add('Growth');
            industryBundle.add('Dominate');
            industryBundle.add('Flex');
            for(CONTRACTLINEITEM conLineItem : listConLineItem){
                if(mapDurationContractLineItem.containsKey(conLineItem.DurationInDays__c)){
                    mapDurationContractLineItem.get(conLineItem.DurationInDays__c).add(conLineItem);
                }else{
                    mapDurationContractLineItem.put(conLineItem.DurationInDays__c, new LIST<CONTRACTLINEITEM>{conLineItem});
                }
            }
            
            LIST<SBQQ__Subscription__c> subscriptionTOInsert = new LIST<SBQQ__Subscription__c>();
            LIST<SBQQ__Subscription__c> subscriptionPaymentProduct = new LIST<SBQQ__Subscription__c>();
            LIST<ContractLineItem> tempListConLine = new LIST<ContractLineItem>();
            MAP<STRING,SBQQ__Subscription__c> mapProductandSubs = new MAP<STRING,SBQQ__Subscription__c>();
        	Integer icnt  =0;
            for(Double keyDouble : mapDurationContractLineItem.keySet()){
                icnt++;
                LIST<CONTRACTLINEITEM> listContractLineData = mapDurationContractLineItem.get(keyDouble);
                objConLine=null;
                for(CONTRACTLINEITEM conLine : listContractLineData){
                    if(conLine.Product2.ProductType__c == 'Bundle'){
                        objConLine = conLine;
                        break;
                    }
                }
                subscriptionTOInsert.addall(getSubscription2(objConLine,listContractLineData,setIds,mapNameOPTID,mapCOnfig,mapProduct,bundleProductName,mapSerContractToSBQQCOntract,'Normal',mapProductandSubs,subscriptionPaymentProduct,icnt));
                
                if(objConLine!=null && industryBundle.contains(objConLine.Product2.Name)){
                    subscriptionTOInsert.addall(ServiceContractToContract.CreateIndustryBundleLine(objConLine, mapSMBCOnfig, mapNameOPTID, mapProduct.get(bundleProductName),mapProductandSubs,'Upsell',icnt));				
                }
                
                if(tempListConLine.size()>0 && objConLine!=null){
                    subscriptionTOInsert.addall(getSubscription2(objConLine,tempListConLine,setIds,mapNameOPTID,mapCOnfig,mapProduct,bundleProductName,mapSerContractToSBQQCOntract,'Temp',mapProductandSubs, subscriptionPaymentProduct,icnt));
                }
                
                for(CONTRACTLINEITEM conLine : listContractLineData){
                    if(conLine.Product2.ProductType__c != 'Bundle'){
                        tempListConLine.add(conLine);
                    }
                }
            }
        
        return subscriptionTOInsert;
    }
    
    
    public static LIST<SBQQ__Subscription__c> getSubscription2(
        CONTRACTLINEITEM objConLine,
        LIST<CONTRACTLINEITEM> listConLineItem,
        Set<STRING> setIds,
        Map<String,SBQQ__ProductOption__c> mapNameOPTID,
        MAP<STRING, ServiceContractToContract.ConfigWrap> mapCOnfig,
        MAP<String,String> mapProduct,
        String bundleProductName,
        MAP<Id,Id> mapSerContractToSBQQCOntract,
        String typeofSubs,
        MAP<STRING,SBQQ__Subscription__c> mapProductandSubs,
        LIST<SBQQ__Subscription__c> subscriptionPaymentProduct,
        Integer icnt
    ){
        system.debug('mapProductandSubs------->>>'+mapProductandSubs);
        SET<STRING> creditProd = new SET<STRING>();
        LIST<SBQQ__Subscription__c> subscriptionTOInsert = new LIST<SBQQ__Subscription__c>();
        creditProd.add('Card Not Present - Credit Cards (AMEX)');
        creditProd.add('Card Present - Credit Cards (AMEX)');
        creditProd.add('Card Not Present - Credit Cards (Non-AMEX)');
        creditProd.add('Card Present - Credit Cards (Non-AMEX)');
        
        SET<STRING> DebitProd = new SET<STRING>();
        DebitProd.add('Card Present - Debit Cards');
        DebitProd.add('Card Not Present - Debit Cards');
        Boolean isCreditAdded = false;
        Boolean isDebitAdded = false;
        Boolean isPaymentProduct = false;
        SET<STRING> sfpayments = sfpayments();
        
        
        LIST<CONTRACTLINEITEM> listConLineItem2= [SELECT Id,Discount__c,List_Price__c,ServiceContract.Account.Industry,ServiceContract.Account.BillingCountry,ServiceContract.Term,TotalPrice,Quantity,UnitPrice, CurrencyIsoCode,ServiceContractId, 
                                                  ServiceContract.Startdate ,ServiceContract.Enddate ,ServiceContract.OwnerId,ServiceContract.AccountId,
                                                  ServiceContract.BillingFrequencyAccount__c,Product2.Name,Product2.ProductType__c,Included__c FROM CONTRACTLINEITEM where ServiceContractId =:setIds ORDER BY Product2.Name ASC];
        String includedPremium = '';
        for (CONTRACTLINEITEM conLine : listConLineItem2){
            if(objConLine!=null && objConLine.Product2.Name=='Premium Plan' && conLine.Included__c){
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
        SET<STRING> skipProducts = new SET<STRING>();
        skipProducts.add('Managed services for reviews');
        skipProducts.add('Managed services for chats');
        skipProducts.add('Managed services for Google');
        skipProducts.add('Managed services for Cube');
        skipProducts.add('Google Seller Ratings');
        skipProducts.add('Professional Services');
        skipProducts.add('Professional services - Custom analytics');
   //     skipProducts.add('Managed services for social');
   		skipProducts.add('Managed Services - Social');
        skipProducts.add('Competitors AI');
        skipProducts.add('Mass Texting');
        
        
        
        for (CONTRACTLINEITEM conLine : listConLineItem){
            if(skipProducts.contains(conLine.Product2.Name) && typeofSubs =='Temp'){
                continue;
            }
            Double durationinDays = conLine.DurationInDays__c;
            if(objConLine!=null && typeofSubs =='Temp'){
                durationinDays = objConLine.DurationInDays__c;
                conLine.StartDate = objConLine.StartDate;                
                conLine.EndDate = objConLine.EndDate;
                conLine.Quantity = objConLine.Quantity;
                
            }
            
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
                        system.debug('----objConLine.Product2.Name----'+objConLine.Product2.Name);
                        ServiceContractToContract.ConfigWrap ObjCOnfig = mapCOnfig.get(objConLine.Product2.Name+'-'+conLine.Product2.Name);
                        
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
                        if(mapProductandSubs.containsKey(conLine.Product2.Name)){
                            subs.Blended_rate__c = mapProductandSubs.get(conLine.Product2.Name).Blended_rate__c;
							subs.SBQQ__CustomerPrice__c = mapProductandSubs.get(conLine.Product2.Name).SBQQ__CustomerPrice__c;
                            subs.SBQQ__NetPrice__c = ((subs.Blended_rate__c*conLine.Quantity*durationinDays)/365)*12;
                            subs.SBQQ__ListPrice__c = mapProductandSubs.get(conLine.Product2.Name).SBQQ__ListPrice__c;
                            subs.SBQQ__RegularPrice__c = mapProductandSubs.get(conLine.Product2.Name).SBQQ__RegularPrice__c;
                            subs.SBQQ__SpecialPrice__c = mapProductandSubs.get(conLine.Product2.Name).SBQQ__SpecialPrice__c;                            
                        }else{
                            Decimal percentageVal  = (Decimal.ValueOf(ObjCOnfig.val))/100;
                            if(conLine.ServiceContract.BillingFrequencyAccount__c=='Biannual' && durationinDays==182 && icnt==1){
                            	subs.Blended_rate__c = (((objConLine.TotalPrice/(182.5*conLine.Quantity))*percentageVal*365)/12).setScale(4);
                            }else if((conLine.ServiceContract.BillingFrequencyAccount__c=='Quarterly' || conLine.ServiceContract.BillingFrequencyAccount__c=='Monthly' || conLine.ServiceContract.BillingFrequencyAccount__c=='Annual') && icnt==1){
                                subs.Blended_rate__c = ((objConLine.TotalPrice/(conLine.ServiceContract.Term*conLine.Quantity))*percentageVal).setScale(4);
                                //subs.Blended_rate__c=1;
                            }else{
                            	subs.Blended_rate__c = (((objConLine.TotalPrice/(durationinDays*conLine.Quantity))*percentageVal*365)/12).setScale(4);
                            	//subs.Blended_rate__c=1;
                            }
                            subs.SBQQ__CustomerPrice__c = objConLine.UnitPrice*percentageVal;
                            subs.SBQQ__NetPrice__c = objConLine.TotalPrice*percentageVal;
                            subs.SBQQ__ListPrice__c = objConLine.List_Price__c*percentageVal;
                            subs.SBQQ__RegularPrice__c = objConLine.List_Price__c*percentageVal;
                            subs.SBQQ__SpecialPrice__c = (objConLine.List_Price__c/12)*percentageVal;

                        }
                        
                    }else{
                        if(mapProductandSubs.containsKey(conLine.Product2.Name)){
                            subs.Blended_rate__c = mapProductandSubs.get(conLine.Product2.Name).Blended_rate__c;
                            subs.SBQQ__NetPrice__c = ((subs.Blended_rate__c*conLine.Quantity*durationinDays)/365)*12;
                        }else{
                            if(conLine.ServiceContract.BillingFrequencyAccount__c=='Biannual' && durationinDays==182 && icnt==1){                                
                                subs.Blended_rate__c = (((conLine.TotalPrice/(182.5*conLine.Quantity))*365)/12).setScale(4);                                
                            }else if((conLine.ServiceContract.BillingFrequencyAccount__c=='Quarterly' || conLine.ServiceContract.BillingFrequencyAccount__c=='Monthly' || conLine.ServiceContract.BillingFrequencyAccount__c=='Annual') && icnt==1){
                                subs.Blended_rate__c = (conLine.TotalPrice/(conLine.ServiceContract.Term*conLine.Quantity)).setScale(4);                                
                            }else{
                                subs.Blended_rate__c = (((conLine.TotalPrice/(durationinDays*conLine.Quantity))*365)/12).setScale(4);
                                //subs.Blended_rate__c =1;
                            }
                            
                            subs.SBQQ__NetPrice__c = conLine.TotalPrice;                            
                        }
                        subs.SBQQ__CustomerPrice__c = conLine.UnitPrice;
                        subs.SBQQ__ListPrice__c = conLine.List_Price__c;
                        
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
                //subs.Contract_Line_Item_External_Id__c = conLine.Id;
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
                subs.SBQQ__SubscriptionStartDate__c = conLine.Startdate;
                subs.SBQQ__SubscriptionType__c = 'Renewable';
                subs.Migration_Type__c = 'Upsell';
                if(!mapProductandSubs.containsKey(conLine.Product2.Name)){
                    subs.Root_Subs__c = 'Root';
                    mapProductandSubs.put(conLine.Product2.Name,subs);
                }
                subscriptionTOInsert.add(subs);
            }
        }
        if(subscriptionPaymentProduct.size()==0 && isPaymentProduct==true){
        	subscriptionPaymentProduct.addall(ServiceContractToContract.CreatePaymentsLine((objConLine!=null) ? objConLine : listConLineItem[0] ,null,mapNameOPTID,mapProduct.get(bundleProductName),'Upsell'));
        	subscriptionTOInsert.addall(subscriptionPaymentProduct);
        }
        return subscriptionTOInsert;
    }
    
}