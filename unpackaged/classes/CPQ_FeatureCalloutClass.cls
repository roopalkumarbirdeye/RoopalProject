/*
@Name:Sushant Singh
@Created Date:- 10 April 2024
@Description :Class to call Update Product Feature API for CPQ
*/

public class CPQ_FeatureCalloutClass {
    
    @future(callout=true)
    public static void updateFeatureCalloutCPQ(Set<Id> setOfOppId){
        
        try{
            
            map<Id,FeatureWrapper> idToActivePoducts=new map<Id,FeatureWrapper>();
            List<Opportunity> oppList=new list<Opportunity>();
            map<Id,string> mapOptyIdToAccNum=new map<Id,string>();
            String planName='';
            String planId='';
            String industry = '';
            
            for(Opportunity oppObj:[Select Id,Opportunity_Sales_Segment__c,Account.Customer_Segment__c,Type,Plan_Name2__c,Industry__c,Upsell_Billing_Type__c,Downsell__c,RecordType.Name,Account.AccountNumber,accountId,Account.Type,Account.Account_Status__c,Upsell_Type__c, Pilot_Type__c, Is_Organic__c,(Select id,Unit_Price_Monthly__c,Subscription_Days__c, Service_Fee_Sell_Price__c,Transaction_Fee_Sell_Price__c,Transaction_Fee_Sell_Price_Max__c,Opportunity.Type, Opportunity.Opportunity_Sales_Segment__c,Opportunity.Reserve_Fund__c,Opportunity.Payments_Billing__c,Opportunity.RecordType.Name,Name,Opportunity.Upsell_Type__c, OpportunityId,UnitPrice,Hours__c,Quantity,Domain__c,Subscription_Months__c,Product2.Id,Product2.Name, Product2.ProductCode,Product2.producttype__c, Product2.Description, Appointments_Feature__c,Included_Products__c,Product2.Family,CPQ_Bundle_Included__c,TotalPrice,Prorate_Multiplier__c,  SBQQ__QuoteLine__r.Pilot__c from opportunityLineitems Where  SBQQ__QuoteLine__r.Pilot__c !='Free Trial' OR (SBQQ__QuoteLine__r.Pilot__c ='Free Trial' AND  Opportunity.Is_Organic__c = true) order by Conga_Table_Number__c asc),(Select id,Opportunity__c,Price__c,Product__r.Name,Start_Qty__c,Subscription_Months__c,Total_Price__c,Type__c,Unit_Price__c,Min_Qty__c,List_Price__c,Product__r.ProductType__c, Product__r.ProductCode, Opportunity__r.RecordType.Name, Opportunity__r.Opportunity_Sales_Segment__c, End_Qty__c,Active__c,Appointments_Feature__c, Opportunity__r.Is_Agnostic__c  FROM Reseller_Billings__r order by Start_Qty__c desc )
                                    from Opportunity where Id IN:setOfOppId AND Action_Type__c != 'Skip Product Feature API' AND Action_Type__c != 'MRR Adjustment']){
                                        oppList.add(oppObj);
                                        industry = oppObj.Industry__c;
                                        //System.debug(':: oppId oppId :: '+oppObj.Upsell_Type__c);
                                        //call restore api 
                                        if(oppObj.Account.Type!=null && oppObj.Account.Account_Status__c!=null && oppObj.Type=='New Business'){
                                            if(oppObj.Account.Type=='Customer' && oppObj.Account.Account_Status__c=='Inactive'){
                                                mapOptyIdToAccNum.put(oppObj.Id,oppObj.Account.AccountNumber);
                                            }
                                            else if(oppObj.Account.Type=='Customer' && oppObj.Account.Account_Status__c=='Demo'){
                                                mapOptyIdToAccNum.put(oppObj.Id,oppObj.Account.AccountNumber);
                                            }
                                            else if(oppObj.Account.Type=='Prospect' && oppObj.Account.Account_Status__c=='Demo'){
                                                mapOptyIdToAccNum.put(oppObj.Id,oppObj.Account.AccountNumber);
                                            }
                                            else if(oppObj.Account.Type=='Prospect' && oppObj.Account.Account_Status__c=='Inactive'){
                                                mapOptyIdToAccNum.put(oppObj.Id,oppObj.Account.AccountNumber);
                                            }
                                        } 
                                        
                                        for(opportunityLineitem oppLine : oppObj.opportunityLineitems){
                                            if(oppLine.Product2.ProductType__c=='Bundle'){
                                                planName = oppLine.Product2.Name;
                                                planId = oppLine.Product2.Id;
                                                break;
                                            }                      
                                        }                                              
                                    }
            
            Map<Opportunity,List<opportunityLineitem>> mapOfOppWithLineItems=new  Map<Opportunity,List<opportunityLineitem>>();
            map<id,List<Payment_Tier__c>> mapOfOppWIthPaymentTiers=new map<id,List<Payment_Tier__c>>();
            //Added part of BIRDEYE-94380
            Map<id,List<Reseller_Billing__c>> mapOfOppWIthBillingTiers = new Map<id,List<Reseller_Billing__c>>();
            System.debug('oppList-->'+oppList);
            FeatureWrapper featureObj=new FeatureWrapper();
            Map<String,List<String>> mapOfListBundleFeature=new  Map<String,List<String>>();
            LIST<SBQQ__ProductOption__c> listBundleFeature = new LIST<SBQQ__ProductOption__c>();
        //    industry=SelectProdHelperCtrl.getIndustryVal(industry);
            
            /*if(planName=='Flex' || planName=='Starter' || planName=='Dominate' || planName=='Growth'){
listBundleFeature = new LIST<SBQQ__ProductOption__c>([Select id, Name,SBQQ__ConfiguredSKU__r.Name,SBQQ__OptionalSKU__r.Name FROM SBQQ__ProductOption__c WHERE SBQQ__ConfiguredSKU__r.Available_For_Industry__c INCLUDES(:industry) AND SBQQ__ConfiguredSKU__c=:planId]);
}else{
listBundleFeature = new LIST<SBQQ__ProductOption__c>([Select id, Name,SBQQ__ConfiguredSKU__r.Name,SBQQ__OptionalSKU__r.Name FROM SBQQ__ProductOption__c WHERE SBQQ__Required__c = true]);
}*/
            
            listBundleFeature = new LIST<SBQQ__ProductOption__c>([Select id, Name,SBQQ__ConfiguredSKU__r.Name,SBQQ__OptionalSKU__r.Name FROM SBQQ__ProductOption__c WHERE SBQQ__Required__c = true]);
            
            for(SBQQ__ProductOption__c productOption : listBundleFeature){
                if(mapOfListBundleFeature.containsKey(productOption.SBQQ__ConfiguredSKU__r.Name )){
                    list<string> lstbd=mapOfListBundleFeature.get(productOption.SBQQ__ConfiguredSKU__r.Name);
                    lstbd.add(productOption.SBQQ__OptionalSKU__r.Name);
                    mapOfListBundleFeature.put(productOption.SBQQ__ConfiguredSKU__r.Name ,lstbd);
                }
                else{
                    mapOfListBundleFeature.put(productOption.SBQQ__ConfiguredSKU__r.Name ,new List<String>{productOption.SBQQ__OptionalSKU__r.Name});
                    
                }
            }
            System.debug('mapOfListBundleFeature--> 1st time'+mapOfListBundleFeature);
            
            for(Opportunity op:oppList){
                if(!mapOfOppWithLineItems.containsKey(op)){
                    mapOfOppWithLineItems.put(op,op.OpportunityLineItems);
                }
                if(!mapOfOppWIthPaymentTiers.containsKey(op.Id)){
                    mapOfOppWIthPaymentTiers.put(op.Id,op.Payment_Tiers__r);
                }
                //Added part of BIRDEYE-94380
                if(!mapOfOppWIthBillingTiers.containsKey(op.Id)){
                    mapOfOppWIthBillingTiers.put(op.Id,op.Reseller_Billings__r);
                }
                
            }
            System.debug('mapOfOppWIthBillingTiers--> 1st time'+mapOfOppWIthBillingTiers);
            System.debug('mapOfOppWithLineItems--> 1st time'+mapOfOppWithLineItems);
            for(Opportunity oppObj:mapOfOppWithLineItems.keyset()){
                //call restore api 
                if(mapOptyIdToAccNum.get(oppObj.Id)!=null){
                    string urlToCallouts;
                    API_Config__c apiConfig = API_Config__c.getInstance('RestoreAPI');
                    System.debug(':: apiConfig :: '+apiConfig );
                    
                    urlToCallouts = apiConfig!=null ?apiConfig.API_URL__c:'';
                    urlToCallouts=urlToCallouts.replace('{account-number}',mapOptyIdToAccNum.get(oppObj.Id));
                    System.debug(':: endPointUrl :: '+urlToCallouts);
                    Http http = new Http();
                    HttpRequest request = new HttpRequest();
                    /*request.setEndpoint(urlToCallouts);
                    request.setMethod('POST');
                    request.setHeader('Content-Type', 'application/json');
                    request.setHeader('Accept', 'application/json');*/
                    
                    request = UtilityClass.createRequest('POST', urlToCallouts, mapOptyIdToAccNum.get(oppObj.Id), null, null, null);
                    
                    HttpResponse response = http.send(request);
                    System.debug('Response Body'+response.getBody());
                    
                    Log.get().add('Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getbody(), 'CPQ_FeatureCalloutClass.updateFeatureCallout', oppObj.Id);
                }
                List<opportunitylineitem> oppLineList=mapOfOppWithLineItems.get(oppObj);
                List<Payment_Tier__c> paymentTierList =mapOfOppWIthPaymentTiers.get(oppObj.Id);
                //Added part of BIRDEYE-94380
                List<Reseller_Billing__c> billingTierList =mapOfOppWIthBillingTiers.get(oppObj.Id);
                
                System.debug('mapOfOppWithLineItems-->'+mapOfOppWithLineItems);
                if(oppLineList.size()>0){
                    //idToActivePoducts is not null means Opportunity is Plan upgrade
                    if(idToActivePoducts.get(oppObj.Id)!=null ){
                        featureObj=idToActivePoducts.get(oppObj.Id);
                    }
                    system.debug('featureObj'+featureObj);
                    system.debug('oppLineList'+JSON.serialize(oppLineList));
                    //modified paramaters as part of BIRDEYE-94380
                    FeatureWrapper featurerequest=CPQ_FeatureRequestBody.generateRequestBody(oppLineList,mapOfListBundleFeature,featureObj,paymentTierList,billingTierList, oppObj.Type, oppObj.Upsell_Type__c); 
                    //BIRD-15013
                    if(oppObj.Type == 'Existing Business' && featurerequest!= null && featurerequest.messaging != null && featurerequest.messaging.enabled == 0){
                        featurerequest.messaging.enabled = null;
                    }
                    Integer noOfLocation=CPQ_FeatureRequestBody.getPlanQuantity(oppLineList);
                    
                    System.debug(':: featurerequest :: '+JSON.serializepretty(featurerequest));
                    Http http = new Http();
                    HttpRequest request = new HttpRequest();
                    API_Config__c endURl = API_Config__c.getValues('UpdateFeature');
                    String endPointUrl = (endURl.API_URL__c!=null && endURl.API_URL__c!='')?endURl.API_URL__c:'';
                    //BIRDEYE-104760-Global API key used in checkin APIs from Salesforce
                    endPointUrl=endPointUrl+'/'+oppObj.Account.AccountNumber+'/updateproductfeatures?'+'noOfLocation='+noOfLocation;
                    
                    /*change starts here as part of BIRDEYE-106146 */
                    endPointUrl=endPointUrl+'&oppType='+EncodingUtil.urlEncode(oppObj.Type, 'UTF-8');
                    /*change ends here as part of BIRDEYE-106146 */
                    if (oppObj.Opportunity_Sales_Segment__c =='Channel'){
                     if(oppObj.Downsell__c == True && oppObj.Upsell_Type__c.contains('Upsell')){
                         endPointUrl=endPointUrl+'&upsellType='+EncodingUtil.urlEncode('amendment '+oppObj.Upsell_Type__c, 'UTF-8');}
                        else if (oppObj.Downsell__c == True) {
                        endPointUrl=endPointUrl+'&upsellType='+EncodingUtil.urlEncode(oppObj.Upsell_Type__c, 'UTF-8');
                        }
    
                    }
                    else {
                     if(oppObj.Downsell__c == True && oppObj.Upsell_Type__c.contains('Upsell')){
                         endPointUrl=endPointUrl+'&upsellType='+EncodingUtil.urlEncode('amendment '+oppObj.Upsell_Type__c, 'UTF-8');}
                        else if (oppObj.Downsell__c == True) {
                        endPointUrl=endPointUrl+'&upsellType='+EncodingUtil.urlEncode(oppObj.Upsell_Type__c, 'UTF-8');
                        }
                    }
                                        
                    if(oppObj.Type!=null && ((oppObj.Type=='New Business' && oppObj.Upsell_Type__c=='Reactivation') || oppObj.Type=='Renewal') ){
                        endPointUrl=endPointUrl+'&overrideFeatures=true';
                    }
                    
                    //BIRD-14844
                    if(oppObj.Type!=null && oppObj.Account.customer_segment__c!=null  ){
                        featurerequest.customerSegment=oppObj.Account.customer_segment__c;
                    }
                    
                    if(oppObj.Pilot_Type__c != null && oppObj.Pilot_Type__c == 'Free Trial' && oppObj.Is_Organic__c){
                        endPointUrl = endPointUrl +'&pilotType='+EncodingUtil.urlEncode(oppObj.Pilot_Type__c, 'UTF-8');
                    }
                    //System.debug(':: endPointUrl :: '+endPointUrl);
                    /*request.setEndpoint(endPointUrl);
                    request.setMethod('POST');
                    request.setHeader('Content-Type', 'application/json');
                    request.setHeader('Accept', 'application/json');
                    request.setBody(JSON.serializepretty(featurerequest));
                    System.debug(':: request body :: '+request);*/
                    
                    request = UtilityClass.createRequest('POST', endPointUrl, oppObj.Account.AccountNumber, null, JSON.serializepretty(featurerequest), null);
                    System.debug(':: request body :: '+request);
                    
                    HttpResponse response = http.send(request);
                    System.debug(':: response body :: '+response.getBody());
                    // Parse the JSON response
                    if (response.getStatusCode() == 200){
                        /*New Change converion*/
                        CallMultilocationapi(setOfOppId);   
                        /*New Change converion*/
                    }
                    else{
                        /*New Change converion*/
                        CallMultilocationapi(setOfOppId);                          
                        batchProcessUtil.sendErrorNotificationEmail ('CPQ_FeatureCalloutClass.updateFeatureCallout-->Http Callouts', request+'\n');
                    }                                         
                    Log.get().add('Request : '+request + '\n' +'Request body: '+JSON.serialize(featurerequest) + '\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getbody(), 'CPQ_FeatureCalloutClass.updateFeatureCallout', oppObj.Id);                    
                } 
                
            }
            Log.get().publish();
        }
        
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_FeatureCalloutClass.updateFeatureCallout', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'CPQ_FeatureCalloutClass.updateFeatureCallout');
        }
        
    }
    
    
    public static void CallMultilocationapi(Set<id> setOfOppId){
        
        try{       
            map<string,string> mapAcountNumToOpty=new map<string,string>();
            
            for(Opportunity oppOb:[Select Id,type,Account.AccountNumber,Account.Business_Type__c,IsConvertMultilocation__c,Account.Platform_Account_Type__c,accountId,Upsell_Type__c, RecordType.Name  from Opportunity where Id IN:setOfOppId]){
                if(((oppOb.Account.Platform_Account_Type__c==null && oppOb.Account.Business_Type__c=='Single Location') || oppOb.Account.Platform_Account_Type__c=='Business')  && (oppOb.IsConvertMultilocation__c || (oppOb.type=='Existing Business' && oppOb.Upsell_Type__c!=null && ( oppOb.Upsell_Type__c=='Upsell Location' || oppOb.Upsell_Type__c=='Upsell Multiple')))){
                    mapAcountNumToOpty.put(oppOb.Account.AccountNumber,oppOb.Id);
                }
            }
            if(!mapAcountNumToOpty.isEmpty()){
                for(string accNum : mapAcountNumToOpty.keyset()){
                    if(mapAcountNumToOpty.get(accNum)!=null){
                        FieldSetComponentController.convertToMultilocation(accNum,mapAcountNumToOpty.get(accNum));
                    }
                }
            } 
            /*New Change converion*/
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_FeatureCalloutClass.CallMultilocationapi', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().add(ex, 'CPQ_FeatureCalloutClass.CallMultilocationapi');
        }
    }
    
}