/*
@Name:Sushant Singh
@Change:New
@Created Date:- 17th April 2024
@Description :Class to create Request Body for Billing Setup Callout for CPQ
*/

public class CPQ_BillingRequestBody{
    
    public static Boolean isInboxAdded=false;
    //public static boolean isPremiumPlan=false;
    
    public static BillingSetupWrapper generateRequestBody(List<Opportunitylineitem>oppLineList,Map<String,List<string>> mapOfListBundleFeature,BillingSetupWrapper billingObj){
        
        Id opptyId;
        try{
            set<String> setProd=new set<string>{'Chatbot', 'Live Chat', 'Interactions', 'Inbox', 'Chatbot AI','Receptionist','Email Via Inbox'};
                for(opportunityLineitem opplineObj:oppLineList){
                    
                    string prodType=opplineObj.Product2.ProductType__c;
                    string prodName=opplineObj.Product2.Name;
                    string prodCode=opplineObj.Product2.ProductCode;
                    Boolean isCPQBundle = opplineObj.CPQ_Bundle_Included__c;
                    String billingFrequency = billingObj.billingFrequency;
                    String billingCountry = billingObj.billingCountry;
                    String birdeyeEntity = billingObj.birdeyeEntity;
                    
                    if(prodType=='Bundle'){

                        billingObj.planCode=CPQ_RestOnboardingPaymentInfo.getPlanCode(billingFrequency,billingCountry,prodName,birdeyeEntity);
                        Set<String> lstbundlefeature;
                        if(mapOfListBundleFeature.get(prodName)!=null){
                            lstbundlefeature=new set<string>(mapOfListBundleFeature.get(prodName));
                        }
                        
                        opptyId=opplineObj.OpportunityId;

                        if(lstbundlefeature!=null && lstbundlefeature.size()>0){
                            if(opplineObj.Quantity!=null){
                                billingObj.quantity=Integer.valueof(opplineObj.Quantity);
                            }
                            else{
                                billingObj.quantity=0;
                            }
                            
                            for(String bdfeature:lstbundlefeature){
                                if(bdfeature=='Listings AI'){
                                    billingObj.products.add(bdfeature);
                                }
                                else if(prodName=='Listings Core AI' ){
                                    billingObj.products.add('listingslite');
                                }
                                else if(bdfeature=='Reviews AI'){
                                    billingObj.products.add(bdfeature);
                                }
                                else if(prodName=='Reviews Core AI' ){
                                    billingObj.products.add('reviewslite');
                                }
				else if(bdfeature=='Reviews'){
                                    billingObj.products.add(bdfeature);
                                }
                                else if(prodName=='Reviews Core' ){
                                    billingObj.products.add('reviewslite');
                                }
                                else if(bdfeature=='Social AI'){  
                                    billingObj.addOns.add(bdfeature);
                                }
                                else if(bdfeature=='Messaging AI'){
                                    billingObj.products.add('Messaging AI');
                                    //billingObj.products.add('Email Via Inbox');
                                    isInboxAdded=true;
                                }
                                else if(bdfeature=='Chatbot AI'){
                                    billingObj.products.add('Chatbot AI');
                                    
                                }
                                else if(prodName=='Payments' ){
                                    billingObj.products.add('payments');
                                }  
                            }
                        }
                    }
                    else if (prodType!='Bundle' && isCPQBundle==false){
                        
                        if(prodName=='Listings AI'){ 
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Listings Core AI' ){
                            billingObj.addOns.add('listingslite');
                        }
                        else if(prodName=='Listings Healthcare' ){
                            billingObj.addOns.add('Healthcare_listings');
                        }
                        else if(prodName=='Listings Hospitality' ){
                            billingObj.addOns.add('Food_listings');
                        }
                        else if(prodName=='Google Seller Ratings'){ 
                            billingObj.addOns.add('GSR');
                        }
                        else if(prodName=='Managed Services - Cube Online'){ 
                            billingObj.addOns.add('SS-MNG-SERV-CUBE');
                        }
                        else if(/*prodName=='Managed Services for Social'*/ prodName=='Managed Services - Social'){ 
                            billingObj.addOns.add('SS-MNG-SERV-SOCL');
                        }
                        else if(prodName=='Ticketing'){ 
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Benchmarking'){  
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Competitors AI'){  
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Insights'){
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Insights AI'){
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Surveys AI'){ 
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Professional Services'){  
                            billingObj.addOns.add('SS-PRF-SERV');
                        }
                        else if(prodName=='Social AI'){  
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Mass Texts'){  
                            billingObj.addOns.add('SW-MAS-TEXT');
                        }
                        else if(prodName=='Chatbot AI' ){
                              billingObj.addOns.add('Chatbot AI');
                        }
                        else if(prodName=='Referrals' ){
                            billingObj.addOns.add('Referrals');
                        }
                        else if(prodName=='Payments' ){
                            billingObj.addOns.add('payments');
                        }
                        else if(prodName=='Appointments Pro' ){
                            billingObj.addOns.add('appointments');
                        }
                        else if(prodName=='Appointments' ){
                            billingObj.addOns.add('appointmentbookgoogle');
                        }
                        else if(prodName=='Reviews Core AI' ){
                            billingObj.addOns.add('reviewslite');
                        }
                        else if(prodName=='Reviews' ){
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Reviews AI' ){
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Reviews Core AI' ){
                            billingObj.addOns.add(prodName);
                        }
                        else if(prodName=='Messaging AI'){
                            billingObj.addOns.add(prodName);
                            isInboxAdded=true;
                        }
                    }
                }
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_BillingRequestBody.generateRequestBody', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'CPQ_BillingRequestBody.generateRequestBody');
        }
        return billingObj;
        
    }
    
}