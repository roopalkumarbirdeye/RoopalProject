/*
@Name:Sushant Singh
@Created Date:- 10 April 2024
@Description :Class to call Billing Setup API for CPQ
*/


public class  CPQ_BillingSetupCalloutClass{
    
    @future(callout=true)
    public static void invokePilotActivation(Set<Id> setOfOppId){
        for ( Opportunity oppRec : [Select id, account.AccountNumber  from Opportunity where id in :setOfOppId]){
            string endPointUrl;
            API_Config__c apiConfig = API_Config__c.getInstance('PilotActivation');
            System.debug(':: apiConfig :: '+apiConfig );
            endPointUrl = apiConfig!=null ?apiConfig.API_URL__c:'';
            endPointUrl=endPointUrl.replace('{businessNum}',oppRec.Account.AccountNumber);
            endPointUrl=endPointUrl.replace('{oppid}',oppRec.Id);
            system.debug(endPointUrl);
            
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request = UtilityClass.createRequest('POST', endPointUrl, oppRec.Account.AccountNumber, 20000, null, null);
            /*request.setEndpoint(endPointUrl);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');
            request.setTimeout(20000);*/
            
            HttpResponse response = http.send(request);
            System.debug(':: response body :: '+response.getBody());
            // Parse the JSON response
            if (response.getStatusCode() == 200){
                system.debug('Successfull pilot activation');
                
            }
            else{
                batchProcessUtil.sendErrorNotificationEmail ('CPQ_BillingSetupCalloutClass.invokePilotActivation-->Http callout', request+'\n');
            } 
            
            //  Log.get().add('Request : '+request+'\n'+'\n'+'Status code : '+response.getStatusCode()+CPQ_BillingSetupCalloutClass.invokePilotActivation', oppRec.Id);
            Log.get().add('Request : '+request+'\n'+'Request body: '+'\n'+'Status code : '+response.getStatusCode(), 'CPQ_BillingSetupCalloutClass.invokeBillingSetup', oppRec.Id);     
            
            
        }  
    }
    
     @future(callout=true)
    public static void invokePilotDeactivation(Set<Id> setOfOppId){
        for ( Opportunity oppRec : [Select id, account.AccountNumber  from Opportunity where id in :setOfOppId]){
            string endPointUrl;
            API_Config__c apiConfig = API_Config__c.getInstance('PilotDeactivation');
            System.debug(':: apiConfig :: '+apiConfig );
            endPointUrl = apiConfig!=null ?apiConfig.API_URL__c:'';
            endPointUrl=endPointUrl.replace('{businessNum}',oppRec.Account.AccountNumber);
            //endPointUrl=endPointUrl.replace('{oppid}',oppRec.Id);
            system.debug(endPointUrl);
            
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            /*request.setEndpoint(endPointUrl);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');
            request.setTimeout(20000);*/
            
            request = UtilityClass.createRequest('POST', endPointUrl, oppRec.Account.AccountNumber, 20000, null, null);
            
            HttpResponse response = http.send(request);
            System.debug(':: response body :: '+response.getBody());
            // Parse the JSON response
            if (response.getStatusCode() == 200){
                system.debug('Successfull pilot deactivation');
                
            }
            else{
                batchProcessUtil.sendErrorNotificationEmail ('CPQ_BillingSetupCalloutClass.invokePilotDeactivation-->Http callout', request+'\n');
            } 
            
            //  Log.get().add('Request : '+request+'\n'+'\n'+'Status code : '+response.getStatusCode()+CPQ_BillingSetupCalloutClass.invokePilotActivation', oppRec.Id);
            Log.get().add('Request : '+request+'\n'+'Request body: '+'\n'+'Status code : '+response.getStatusCode(), 'CPQ_BillingSetupCalloutClass.invokePilotDeactivation', oppRec.Id);        
            
            
        }  
    }
    
    @future(callout=true)
    public static void invokeBillingSetupCPQ(Set<Id> setOfOppId){
        Set<Id> accId=new Set<Id>();
        Set<Id> contactId=new Set<Id>();
        Contact objCon;
        List<Contact> lstContactToUpdate=new List<Contact>();
        List<Opportunity> oppList=new list<Opportunity>();
        Map<Id,List<contact>> mapOfAccountToContacts=new  Map<Id,List<contact>>();
        Map<Opportunity,List<opportunityLineitem>> mapOfOppWithLineItems=new  Map<Opportunity,List<opportunityLineitem>>();
        BillingSetupWrapper billingObj=new BillingSetupWrapper();
        BillingSetupWrapper.wrapperContact billingConObj;
        List<BillingSetupWrapper.wrapperContact> lstContobj=new List<BillingSetupWrapper.wrapperContact>();
        Map<String,List<String>> mapOfListBundleFeature=new  Map<String,List<String>>();
        List<Opportunity> lstResellers=new List<Opportunity>();
 
        System.debug(':: oppId oppId :: '+setOfOppId);
        try{
            //BIRDEYE-99820 -For Channel, please remove restriction on reviews minimum >=2
            for(Opportunity oppObj:[Select Id,Opportunity_Sales_Segment__c,Type,Pilot_Type__c,Subscription_Months__c,Upsell_Billing_Type__c,RecordType.Name,Upsell_Type__c,Contract_End_Date__c,Contract_Start_Date__c,Setup_Fees__c,Special_Terms__c,Accountid,Account.AccountNumber,business_contact__c,CurrencyIsoCode,Account.BillingCountry,Billing_Frequency__c,Account.Birdeye_Entity__c,(Select id,Max_survey_per_year__c, Name, OpportunityId,UnitPrice,Hours__c,Quantity,Domain__c,Subscription_Months__c,Product2.Name, Product2.producttype__c,Product2.Description,Product2.ProductCode,Plan_With_Zero_Quantity__c,CPQ_Bundle_Included__c from opportunityLineitems),(SELECT Id, Name, Service_Contract__c, Account__c, Opportunity__c, Price__c, Start_Qty__c, End_Qty__c, Min_Qty__c, Type__c FROM Reseller_Billings__r  WHERE  Type__c='Tier') from Opportunity where Id IN:setOfOppId]){
                
                oppList.add(oppObj);
                
                if(oppObj.RecordType.Name!=null && oppObj.Opportunity_Sales_Segment__c=='Channel'&& oppObj.Account.AccountNumber!=null && (oppObj.Type=='Renewal'|| oppObj.Type=='New Business' || oppObj.Upsell_Type__c=='Reactivation') ){
                    
                    lstResellers.add(oppObj);  
                }
            }
            
            if(!lstResellers.isEmpty()){
                try{
                    
                    Integer planQuantity=0;
                    Integer planforzero=0;
                    //BIRDEYE-99820 -For Channel, please remove restriction on reviews minimum >=2
                    Boolean planwithzero ;
                    for(Opportunity oppObj:lstResellers){
                        
                        if(oppObj.Reseller_Billings__r!=null && !oppObj.Reseller_Billings__r.isEmpty()){
                            for(opportunityLineitem opplineObj:oppObj.opportunityLineitems){
                                
                                if(opplineObj.Product2.ProductType__c =='Bundle'){
                                    
                                    planQuantity=Integer.valueof(opplineObj.Quantity);
                                    
                                    //BIRDEYE-99820 -For Channel, please remove restriction on reviews minimum >=2
                                    Planwithzero =opplineObj.Plan_With_Zero_Quantity__c; // Mapping in progress
                                   // break;
                                }
                                else {
                                   planQuantity =Integer.valueof(opplineObj.Quantity);
                                }
                            }
                            string endPointUrl;
                            API_Config__c apiConfig = API_Config__c.getInstance('PricingTierApi');
                            System.debug(':: apiConfig :: '+apiConfig );
                            
                            endPointUrl = apiConfig!=null ?apiConfig.API_URL__c:'';
                            //BIRDEYE-104760 Global API key used in checkin APIs from Salesforce
                            endPointUrl=endPointUrl.replace('{account_number}',oppObj.Account.AccountNumber);
                            system.debug(endPointUrl);
                            
                            System.debug(':: endPointUrl :: '+endPointUrl);
                            PricingTierWrapper.Messages message;
                            List<PricingTierWrapper.Messages> lstmessages=new List<PricingTierWrapper.Messages>();
                            
                            //Need to check TIER Pricing change for CPQ
                            //Need to understand start and end quantity
                            for(Reseller_Billing__c rbObj:oppObj.Reseller_Billings__r){
                                message=new PricingTierWrapper.Messages();
                                message.startQty=rbObj.Start_Qty__c!=null?Integer.ValueOf(rbObj.Start_Qty__c):0 ;
                                message.endQty=rbObj.End_Qty__c!=null?Integer.ValueOf(rbObj.End_Qty__c):0 ;
                                message.pricePerUnit=rbObj.Price__c!=null?rbObj.Price__c:0 ;
                                lstmessages.add(message); 
                            }
                            
                            PricingTierWrapper pricingWrap=new PricingTierWrapper();
                            //BIRDEYE-99820 -For Channel, please remove restriction on reviews minimum >=2
                            
                            if(Planwithzero  && planQuantity ==1){
                            pricingWrap.minSubscriptionQuantity=string.valueOf(Planforzero);
                            }
                            else{
                              
                             pricingWrap.minSubscriptionQuantity=string.valueOf(planQuantity);
                               
                            }
                            pricingWrap.discountType='Tier';
                            pricingWrap.messages=lstmessages;
                            Http http = new Http();
                            HttpRequest request = new HttpRequest();
                            /*request.setEndpoint(endPointUrl);
                            request.setMethod('PUT');
                            request.setHeader('Content-Type', 'application/json');
                            request.setHeader('Accept', 'application/json');
                            request.setTimeout(20000);
                            System.debug(pricingWrap);
                            System.debug(JSON.serializepretty(pricingWrap));
                            request.setBody(JSON.serializepretty(pricingWrap));*/
                            
                            request = UtilityClass.createRequest('PUT', endPointUrl, oppObj.Account.AccountNumber, 20000, JSON.serializepretty(pricingWrap), null);
                            HttpResponse response= http.send(request);
                            Log.get().add('Request : '+request+'\n'+'Request body: '+JSON.serialize(pricingWrap)+'\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'CPQ_BillingSetupCalloutClass.invokeBillingSetup', oppObj.Id);
                        }
                    }
                    
                }catch(Exception ex){
                    batchProcessUtil.sendErrorNotificationEmail ('CPQ_BillingSetupCalloutClass.invokeBillingSetup', ex.getmessage()+'\n'+ex.getStackTraceString());
                    Log.get().add(ex, 'CPQ_BillingSetupCalloutClass.invokeBillingSetup');
                }
            }
            
            for(SBQQ__ProductOption__c productOption:[Select id, SBQQ__ConfiguredSKU__r.Name,SBQQ__OptionalSKU__r.Name FROM SBQQ__ProductOption__c WHERE SBQQ__Required__c = true]){
                
                if(mapOfListBundleFeature.containsKey(productOption.SBQQ__ConfiguredSKU__r.Name)){
                    
                    list<string> lstbd=mapOfListBundleFeature.get(productOption.SBQQ__ConfiguredSKU__r.Name);
                    lstbd.add(productOption.SBQQ__OptionalSKU__r.Name);
                    mapOfListBundleFeature.put(productOption.SBQQ__ConfiguredSKU__r.Name ,lstbd);
                }
                else{
                    mapOfListBundleFeature.put(productOption.SBQQ__ConfiguredSKU__r.Name ,new List<String>{productOption.SBQQ__OptionalSKU__r.Name});
                }
            }
            
            system.debug('mapOfListBundleFeature'+mapOfListBundleFeature);
            for(Opportunity op:oppList){
                
                accId.add(op.Accountid);
                contactId.add(op.business_contact__c); 
                
                if(!mapOfOppWithLineItems.containsKey(op)){
                    mapOfOppWithLineItems.put(op,op.OpportunityLineItems); 
                }
            }
            
            system.debug('mapOfOppWithLineItems'+mapOfOppWithLineItems);
            
            for(Contact conObj:[Select Id,AccountId,Is_POC_Available__c,Name,User_Title__c,firstName,lastname,MobilePhone,phone,Email,title from Contact where Is_POC_Available__c=true AND User_Title__c='Implementation POC'  AND AccountId IN:accId  ]){
                
                if(mapOfAccountToContacts.containsKey(conObj.AccountId)){
                    list<contact> lstcontact=mapOfAccountToContacts.get(conObj.AccountId);
                    lstcontact.add(conObj);
                    mapOfAccountToContacts.put(conObj.AccountId,lstcontact);
                }
                else{
                    mapOfAccountToContacts.put(conObj.AccountId,new List<Contact>{conObj}); 
                }
            }
            
            system.debug('mapOfAccountToContacts'+mapOfAccountToContacts);
            
            for(Opportunity oppObj:mapOfOppWithLineItems.keyset()){
                
                billingObj.sfdcOpportunityId=oppObj.Id;
                billingObj.sfdcAccountId=oppObj.AccountId;
                billingObj.currencyCode=oppObj.CurrencyIsoCode;
                billingObj.billingFrequency=oppObj.Billing_Frequency__c;
                billingObj.billingCountry=oppObj.Account.BillingCountry;
                billingObj.birdeyeEntity = oppObj.Account.Birdeye_Entity__c;
                
                if(oppObj.Setup_Fees__c!=null){
                    billingObj.setupFees=String.valueof(oppObj.Setup_Fees__c);
                    if (oppObj.Pilot_Type__c !=null && oppObj.Pilot_Type__c !='No Pilot' ){
                         if (oppObj.Billing_Frequency__c !=null && oppObj.Billing_Frequency__c=='Monthly'){    
                     billingObj.setupFees= String.valueof(oppObj.Setup_Fees__c !=null ? ((oppObj.Setup_Fees__c))/Integer.valueOf(oppObj.Subscription_Months__c): 0);
                        }
                        else if (oppObj.Billing_Frequency__c !=null && oppObj.Billing_Frequency__c=='Quarterly'){
                            billingObj.setupFees= String.valueof(oppObj.Setup_Fees__c !=null ? ((oppObj.Setup_Fees__c))/Integer.valueOf(oppObj.Subscription_Months__c)*3: 0);
                       
                        }
                        else if (oppObj.Billing_Frequency__c !=null && oppObj.Billing_Frequency__c=='Biannual'){
                           billingObj.setupFees=  String.valueof(oppObj.Setup_Fees__c !=null ? ((oppObj.Setup_Fees__c))/Integer.valueOf(oppObj.Subscription_Months__c)*6: 0);
                       
                        }
                        else {
                            billingObj.setupFees=  String.valueof(oppObj.Setup_Fees__c !=null ? ((oppObj.Setup_Fees__c)): 0);
                      
                        }
                        
                    }
                }
                else{
                    billingObj.setupFees='0';  
                }
                
                List<opportunitylineitem> oppLineList=mapOfOppWithLineItems.get(oppObj);
                system.debug('oppLineList'+oppLineList);
                List<Contact> contactList=mapOfAccountToContacts.get(oppObj.AccountId);
                system.debug('contactList'+contactList);
                if(contactList!=null && contactList.size()>0){
                    for(Contact con:contactList){
                        billingConObj=new BillingSetupWrapper.wrapperContact();
                        billingConObj.firstName=con.firstName;
                        billingConObj.lastName=con.lastname;
                        billingConObj.phone=con.phone;
                        if(con.MobilePhone!=null && con.MobilePhone!=''){
                            billingConObj.mobilePhone=con.MobilePhone;
                        }
                        billingConObj.email=con.Email;
                        billingConObj.title=con.User_Title__c;
                        
                        lstContobj.add(billingConObj);
                    }
                    billingObj.contactList=lstContobj;
                }
                if(oppLineList.size()>0){
                    
                    system.debug('oppLineList'+oppLineList);
                    system.debug('mapOfListBundleFeature'+mapOfListBundleFeature);
                    system.debug('billingObj'+billingObj);
                    BillingSetupWrapper billingrequest=CPQ_BillingRequestBody.generateRequestBody(oppLineList,mapOfListBundleFeature,billingObj);
                    
                    System.debug(':: billingrequest :: '+JSON.serializepretty(billingrequest));
                    Http http = new Http();
                    HttpRequest request = new HttpRequest();
                    API_Config__c endURl = API_Config__c.getValues('BillingSetup');
                    //BIRDEYE-104760 Global API key used in checkin APIs from Salesforce
                    String endPointUrl = (endURl.API_URL__c!=null && endURl.API_URL__c!='')?endURl.API_URL__c:'';
                    endPointUrl=endPointUrl+oppObj.Account.AccountNumber+'/submitV2?';/*api_key='+endURl.BirdEye_API_Key__c*/
                    
                    /*New Change For Fix*/
                    if(oppObj.Type=='Renewal'){
                      endPointUrl=endPointUrl+'&isRenewal=true';
                    }
                    else{
                       endPointUrl=endPointUrl+'&isRenewal=false';
                    }
                    /*New Change For Fix*/
                    
                    if(oppObj.Opportunity_Sales_Segment__c=='Channel' && (oppObj.Type=='Renewal'|| (oppObj.Upsell_Type__c!=null &&(oppObj.Upsell_Type__c=='New'||oppObj.Upsell_Type__c=='Upsell Product')  )) && oppObj.Upsell_Billing_Type__c!=null ){
                        if(oppObj.Upsell_Billing_Type__c=='Immediately'){
                            endPointUrl=endPointUrl+'&immediateBilling=true';
                        }else{ 
                            endPointUrl=endPointUrl+'&immediateBilling=false';
                        }                    
                    }
                    /*request.setEndpoint(endPointUrl);
                    request.setMethod('POST');
                    request.setHeader('Content-Type', 'application/json');
                    request.setHeader('Accept', 'application/json');
                    request.setTimeout(120000);
                    request.setBody(JSON.serializepretty(billingrequest));*/
                    
                    request = UtilityClass.createRequest('POST', endPointUrl, oppObj.Account.AccountNumber, 120000, JSON.serializepretty(billingrequest), null);
                    System.debug(':: request body :: '+request);
                    HttpResponse response = http.send(request);
                    System.debug(':: response body :: '+response.getBody());
                    // Parse the JSON response
                    if (response.getStatusCode() == 200){
                        if(contactList!=null && !contactList.isEmpty()){
                            for(Contact con:contactList){
                                objCon=new Contact();
                                objCon.Is_POC_Available__c=false;
                                objCon.id=con.id;
                                lstContactToUpdate.add(objCon);
                            }
                        }
                    }
                    else{
                        batchProcessUtil.sendErrorNotificationEmail ('CPQ_BillingSetupCalloutClass.invokeBillingSetup-->Http callout', request+'\n');
                    }               
                    Log.get().add('Request : '+request+'\n'+'Request body: '+JSON.serialize(billingrequest)+'\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'CPQ_BillingSetupCalloutClass.invokeBillingSetup', oppObj.Id);
                } 
                
            }   
            if(!lstContactToUpdate.isEmpty()){
                update lstContactToUpdate;
            }
            Log.get().publish();
        }
        
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_BillingSetupCalloutClass.invokeBillingSetup', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'CPQ_BillingSetupCalloutClass.invokeBillingSetup');
        }
    }
    
    
}