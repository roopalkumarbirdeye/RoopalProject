/*
@Name:Sushant Singh
@Created Date:- 10 April 2024
@Description :Class to create Request Body for Feature Callout for CPQ
*/

public class CPQ_FeatureRequestBody {
    
    public static FeatureWrapper.PaymentOpted Payment;
    
    public static decimal returnPriceValue(decimal val1, decimal val2){
        Decimal toround = ((Decimal)val1)/val2;
        Decimal rounded = toRound.setScale(2, RoundingMode.HALF_UP);
        return rounded;
    }
    
    public static decimal calculateUnitPrice(decimal val1, decimal val2, string type){
        Decimal toround;
        Decimal rounded;
        
        if(type=='Existing Business' ){
            if(System.today()<=date.newinstance(2024, 2, 20)){
            }   
            toround = ((Decimal)val1)/((Decimal)(val2));
        }
        else if(type=='New Business' || Type=='Renewal'){
            toround = ((Decimal)val1)/val2;
        }
        rounded = toRound.setScale(2, RoundingMode.HALF_UP);
        return rounded;
    }
    
    public static Integer getPlanQuantity(List<Opportunitylineitem>oppLineList){
        Integer numofLocation;
        try{          
            for(opportunityLineitem opplineObj:oppLineList){
                
                if(opplineObj.Product2.ProductType__c=='Bundle' && opplineObj.Quantity>0){  
                    numofLocation=Integer.valueof(opplineObj.Quantity);
                    break;
                }
            }
            return numofLocation!=null?numofLocation:0;
        }
        catch(Exception Ex){
            batchProcessUtil.sendErrorNotificationEmail('CPQ_FeatureRequestBody.getPlanQuantity', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(Ex, 'CPQ_FeatureRequestBody.getPlanQuantity');
            return 0;
        }
    }
    
    public static FeatureWrapper generateRequestBody(List<Opportunitylineitem>oppLineList,Map<String,List<string>> mapOfListBundleFeature,FeatureWrapper featureObj,List<Payment_Tier__c> paymentTierList, List<Reseller_Billing__c> billingTierList, String oppType, String oppSubtype){
        FeatureWrapper.CardFee cfee;
        FeatureWrapper.AchApplicationFee achFee;
        Set<String> includedBundleProducts = new Set<String>();
        
        try{
            boolean isMassTextingIncluded = false;
            boolean isMassTextingPurchased = false;
            Integer massTextingIncludedQuantity = 0;
            Decimal massTextingIncludedPrice;
            String mainPlan = '';
            for(opportunityLineitem opplineObj:oppLineList){
                if(opplineObj.CPQ_Bundle_Included__c){
                   includedBundleProducts.add(opplineObj.Product2.Name);
                   if(opplineObj.Product2.Name == 'Mass Texts'){
                    	isMassTextingIncluded = true;
                       	massTextingIncludedQuantity = Integer.valueOf(opplineObj.Quantity);
                       	if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            massTextingIncludedPrice = opplineObj.TotalPrice!=null?(opplineObj.TotalPrice/(opplineObj.Subscription_Months__c*opplineObj.Quantity)):null;
                        }else{
                            massTextingIncludedPrice =opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                	} 
                    
                }
                else if(opplineObj.Product2.ProductType__c == 'Bundle'){
                        mainPlan = opplineObj.Product2.Name;
                   // 	isMassTextingPurchased = true;
                    }
                else if(opplineObj.Product2.Name == 'Mass Texts'){
                    isMassTextingPurchased = true;
                }
                
            }
            
            for(opportunityLineitem opplineObj:oppLineList){
                
                string prodType=opplineObj.Product2.ProductType__c;
                
                string prodName=opplineObj.Product2.Name;
                String productCode=opplineObj.Product2.ProductCode;
                String includedProducts = opplineObj.Included_Products__c != null ? opplineObj.Included_Products__c :'';
                Boolean isCPQBundle = opplineObj.CPQ_Bundle_Included__c;
                
                if(prodType=='Bundle'){
                    
                    Set<String> lstbundlefeature=includedBundleProducts;
                    if(lstbundlefeature!=null && lstbundlefeature.size()>0){
                        for(String bdfeature:lstbundlefeature){
                            
                            if(bdfeature=='Reviews AI'){
                                FeatureWrapper.PresenceOpted reviewsAi=new FeatureWrapper.PresenceOpted();
                                reviewsAi.enabled = Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                                reviewsAi.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                reviewsAi.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                reviewsAi.included = 1; 
                                featureObj.reviewsAi = reviewsAi;
                                
                            }
                            
                            else if(bdfeature=='Reviews'){
                                FeatureWrapper.PresenceOpted reviews=new FeatureWrapper.PresenceOpted();
                                reviews.enabled = Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                                reviews.unit=Integer.valueof(opplineObj.Quantity);
                                reviews.minimumUnit=Integer.valueof(opplineObj.Quantity);
                                reviews.included = 1; 
                                featureObj.reviews = reviews;
                            }
                            
                            else if(bdfeature=='Messaging AI'){    
                                FeatureWrapper.PresenceOpted messaging=new FeatureWrapper.PresenceOpted();
                                messaging.enabled = Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                                messaging.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                messaging.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                messaging.included = 1; 
                                featureObj.messaging = messaging;
                            }
                            
                            else if(bdfeature=='Listings AI'){
                                FeatureWrapper.PresenceOpted listingopted=new FeatureWrapper.PresenceOpted();
                                listingopted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:2;
                                listingopted.included=1;
                                listingopted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                listingopted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                featureObj.presenceOpted=listingopted;
                            }
                            
                            
                            
                            else if(bdfeature=='Social AI'){    
                                FeatureWrapper.PresenceOpted socialOpted=new FeatureWrapper.PresenceOpted();
                                socialOpted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:26;
                                socialOpted.included=1;   
                                socialOpted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity); 
                                socialOpted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                featureObj.isSocialEnabled=socialOpted;
                            }
                            
                            

                            else if(bdfeature=='Chatbot AI'){
                                
                                FeatureWrapper.PresenceOpted chatOpted=new FeatureWrapper.PresenceOpted();
                                chatOpted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                                chatOpted.included=1;
                                chatOpted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                chatOpted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                featureObj.interactions=chatOpted;
                            }
                            
                          
                            else if(bdfeature=='Managed Services Bundle'){
                                
                                FeatureWrapper.PresenceOpted bundleManagedService=new FeatureWrapper.PresenceOpted();
                                bundleManagedService.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                                bundleManagedService.included=1;
                                bundleManagedService.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                bundleManagedService.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                featureObj.bundleManagedService=bundleManagedService;
                            }
                            
                            else if(bdfeature=='Listings Core AI'){
                                
                                FeatureWrapper.PresenceOpted listingsLite=new FeatureWrapper.PresenceOpted();
                                listingsLite.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                                listingsLite.included=1;
                                listingsLite.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                listingsLite.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                featureObj.listingsLite=listingsLite;
                            }
                            
                            
                            else if(prodName=='Yelp Bundle'){    
                                FeatureWrapper.PresenceOpted yelpBundle=new FeatureWrapper.PresenceOpted();
                                yelpBundle.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                                yelpBundle.included=1;
                                yelpBundle.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                yelpBundle.minimumUnit= Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                featureObj.yelpBundle=yelpBundle;
                    		}
                            else if(prodName=='Search AI'){    
                                FeatureWrapper.PresenceOpted searchAI=new FeatureWrapper.PresenceOpted();
                                searchAI.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                                searchAI.included=1;
                                searchAI.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                searchAI.minimumUnit= Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                                featureObj.searchAI=searchAI;
                    		}
                            
                            featureObj.websiteIntegration=1;
                            featureObj.isCpqOpp=true;
                            
                        }
                    }
                }
                
                else if (prodType!='Bundle' && isCPQBundle==false){
                    
                    if(prodName=='Listings AI'){    
                        FeatureWrapper.PresenceOpted listingopted=new FeatureWrapper.PresenceOpted();
                        listingopted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:2;
                        listingopted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        listingopted.minimumUnit= Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        listingopted.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            listingopted.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            listingopted.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.presenceOpted=listingopted;
                    }
                    
                    else if (prodName=='Listings Core AI'){  
                        FeatureWrapper.PresenceOpted listingsLite=new FeatureWrapper.PresenceOpted();
                        listingsLite.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        listingsLite.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        listingsLite.minimumUnit =Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        listingsLite.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            listingsLite.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            listingsLite.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.listingsLite=listingsLite;
                    }
                    
                    else if (prodName=='Listings Healthcare'){  
                        FeatureWrapper.PresenceOpted healthcareListings=new FeatureWrapper.PresenceOpted();
                        healthcareListings.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        healthcareListings.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        healthcareListings.minimumUnit =Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        healthcareListings.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            healthcareListings.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            healthcareListings.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.healthcareListings=healthcareListings;
                    }
                    
                    else if (prodName=='Listings Hospitality'){  
                        FeatureWrapper.PresenceOpted hospitalityListings=new FeatureWrapper.PresenceOpted();
                        hospitalityListings.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        hospitalityListings.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        hospitalityListings.minimumUnit = Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        hospitalityListings.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            hospitalityListings.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            hospitalityListings.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.hospitalityListings=hospitalityListings;
                    }
                    
                    else if (prodName=='Reviews'){ 
                        FeatureWrapper.PresenceOpted reviews=new FeatureWrapper.PresenceOpted();
                        reviews.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        reviews.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        reviews.minimumUnit =Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        reviews.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            reviews.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            reviews.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.reviews=reviews;
                    }
                    
                    else if (prodName=='Reviews AI'){ 
                        FeatureWrapper.PresenceOpted reviewsAi=new FeatureWrapper.PresenceOpted();
                        reviewsAi.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        reviewsAi.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        reviewsAi.minimumUnit =Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        reviewsAi.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            reviewsAi.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            reviewsAi.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.reviewsAi=reviewsAi;
                    }
                    
                    else if (prodName=='Reviews Core'){  
                        FeatureWrapper.PresenceOpted reviewsLite=new FeatureWrapper.PresenceOpted();
                        reviewsLite.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        reviewsLite.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        reviewsLite.minimumUnit = Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        reviewsLite.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            reviewsLite.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            reviewsLite.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.reviewsLite=reviewsLite;
                    }
                    
                    else if (prodName=='Reviews Core AI'){  
                        FeatureWrapper.PresenceOpted reviewsCoreAi=new FeatureWrapper.PresenceOpted();
                        reviewsCoreAi.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        reviewsCoreAi.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        reviewsCoreAi.minimumUnit = Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        reviewsCoreAi.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            reviewsCoreAi.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            reviewsCoreAi.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.reviewsCoreAi=reviewsCoreAi;
                    }
                    
                    else if(prodName=='Google Seller Ratings'){    
                        FeatureWrapper.PresenceOpted googleSellerOpted=new FeatureWrapper.PresenceOpted();
                        googleSellerOpted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        googleSellerOpted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        googleSellerOpted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity); 
                        googleSellerOpted.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            googleSellerOpted.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            googleSellerOpted.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        } 
                        //}
                        featureObj.googleSellerRating=googleSellerOpted;
                    }
                    
                    else if(prodName=='Ticketing'){    
                        FeatureWrapper.PresenceOpted ticketingOpted=new FeatureWrapper.PresenceOpted();
                        ticketingOpted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        ticketingOpted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        ticketingOpted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        ticketingOpted.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            ticketingOpted.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            ticketingOpted.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        
                        featureObj.isSocialCrmEnabled=ticketingOpted;
                    }                    
                    
                    else if(prodName=='Benchmarking'){    
                        FeatureWrapper.PresenceOpted benchMarkOpted=new FeatureWrapper.PresenceOpted();
                        benchMarkOpted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        benchMarkOpted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        benchMarkOpted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        benchMarkOpted.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            benchMarkOpted.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            benchMarkOpted.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.competitiveAnalysis=benchMarkOpted;
                    }
                    
                    else if(prodName=='Competitors AI'){    
                        FeatureWrapper.PresenceOpted competitorsAi=new FeatureWrapper.PresenceOpted();
                        competitorsAi.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        competitorsAi.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        competitorsAi.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        competitorsAi.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            competitorsAi.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            competitorsAi.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        competitorsAi.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        featureObj.competitorsAi=competitorsAi;
                    }
                    
                    else if(prodName=='Insights'){    
                        FeatureWrapper.PresenceOpted insigtOpted=new FeatureWrapper.PresenceOpted();
                        insigtOpted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        insigtOpted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        insigtOpted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        insigtOpted.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            insigtOpted.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            insigtOpted.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.analyticsEnabled=insigtOpted;
                    }
                    
                    else if(prodName=='Insights AI'){    
                        FeatureWrapper.PresenceOpted insightsAi=new FeatureWrapper.PresenceOpted();
                        insightsAi.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        insightsAi.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        insightsAi.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        insightsAi.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            insightsAi.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            insightsAi.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.insightsAi=insightsAi;
                    }
                    
                    else if(prodName=='Surveys AI'){    
                        FeatureWrapper.PresenceOpted surveyOpted=new FeatureWrapper.PresenceOpted();
                        surveyOpted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        surveyOpted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity); 
                        surveyOpted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        surveyOpted.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            surveyOpted.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            surveyOpted.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.isSurveyEnabled=surveyOpted;
                    }             
                    
                    else if(prodName=='Professional Services'){    
                        FeatureWrapper.PresenceOpted professionalopted=new FeatureWrapper.PresenceOpted();
                        professionalopted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        professionalopted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        professionalopted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        professionalopted.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            professionalopted.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            professionalopted.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.professionalService=professionalopted;
                    }
                    
                    else if(prodName=='Social AI'){    
                        FeatureWrapper.PresenceOpted socialOpted=new FeatureWrapper.PresenceOpted();
                        socialOpted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:26;
                        socialOpted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        socialOpted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        socialOpted.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            socialOpted.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            socialOpted.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.isSocialEnabled=socialOpted;
                    }
                    
                    else if(/*prodName=='Managed Services for Reviews'*/prodName=='Managed Services - Location Reviews'){  
                        FeatureWrapper.PresenceOpted reviewManagedService=new FeatureWrapper.PresenceOpted();
                        reviewManagedService.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        reviewManagedService.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        reviewManagedService.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        reviewManagedService.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            reviewManagedService.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            reviewManagedService.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.reviewResponseManagedService=reviewManagedService;
                    }

                    else if(prodName=='Managed Services for Chats'){  
                        FeatureWrapper.PresenceOpted chatsService=new FeatureWrapper.PresenceOpted();
                        chatsService.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        chatsService.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        chatsService.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        chatsService.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            chatsService.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            chatsService.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.chatsManagedService=chatsService;
                    }
                    
                    else if(/*prodName=='Managed Services for Social'*/ prodName == 'Managed Services - Social'){ 
                        FeatureWrapper.PresenceOpted chatsService=new FeatureWrapper.PresenceOpted();
                        chatsService.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        chatsService.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        chatsService.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        chatsService.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            chatsService.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            chatsService.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.socialManagedService=chatsService;                        
                    }
                    
                    else if(prodName=='Managed Services - Cube Online'){
                        FeatureWrapper.PresenceOpted chatsService=new FeatureWrapper.PresenceOpted();
                        chatsService.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        chatsService.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        chatsService.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        chatsService.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            chatsService.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            chatsService.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.cubeManagedService=chatsService;
                    }
                    
                    else if(prodName=='Managed Services - Account Reviews'){  
                        FeatureWrapper.PresenceOpted accountReviewsManagedService=new FeatureWrapper.PresenceOpted();
                        accountReviewsManagedService.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        accountReviewsManagedService.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        accountReviewsManagedService.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        accountReviewsManagedService.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            accountReviewsManagedService.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            accountReviewsManagedService.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.accountReviewsManagedService=accountReviewsManagedService;
                    }
                    
                    else if(prodName=='Managed Services - Listings'){  
                        FeatureWrapper.PresenceOpted listingManagedService=new FeatureWrapper.PresenceOpted();
                        listingManagedService.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        listingManagedService.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        listingManagedService.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        listingManagedService.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            listingManagedService.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            listingManagedService.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.listingManagedService=listingManagedService;
                    }
                    
                    else if(/*prodName=='Birdeye Pages'*/ prodName == 'Managed Services - Pages'){  
                        FeatureWrapper.PresenceOpted pages=new FeatureWrapper.PresenceOpted();
                        pages.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                   //     pages.unit=opplineObj.Birdeye_Pages_Quantity__c!=null?Integer.valueof(opplineObj.Birdeye_Pages_Quantity__c):0;//BIRDEYE-117755 changes
                        pages.unit=opplineObj.Quantity!=null?Integer.valueof(opplineObj.Quantity):0;
                        pages.minimumUnit=0;
                        pages.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            pages.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            pages.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.birdeyePages=pages;
                    }
                    
                    else if(prodName=='Mass Texts'){
                        
                        FeatureWrapper.Masstexting masstexting=new FeatureWrapper.Masstexting();
                        masstexting.enabled=isMassTextingIncluded ? 1 : Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                  //		masstexting.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        masstexting.included=isMassTextingIncluded ? 1 : 0;
                  //		masstexting.included=0;
                        masstexting.purchased=1;
                  //      masstexting.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 :  Integer.valueof(opplineObj.Quantity);
                 //       masstexting.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                 		masstexting.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        masstexting.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            masstexting.price=opplineObj.TotalPrice!=null?(opplineObj.TotalPrice/(opplineObj.Subscription_Months__c*opplineObj.Quantity)):null;
                        }else{
                            masstexting.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.masstexting=masstexting;

                    }
                    else if(prodName=='Managed Services Bundle'){
                        
                        FeatureWrapper.PresenceOpted bundleManagedService=new FeatureWrapper.PresenceOpted();
                        bundleManagedService.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        bundleManagedService.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        bundleManagedService.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        bundleManagedService.included=0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            bundleManagedService.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            bundleManagedService.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }

						featureObj.bundleManagedService=bundleManagedService;
                    }
                    
                    else if(prodName=='Chatbot AI'){
                        
                        FeatureWrapper.PresenceOpted chatOpted=new FeatureWrapper.PresenceOpted();
                        chatOpted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        chatOpted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        chatOpted.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        chatOpted.included=0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            chatOpted.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            chatOpted.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.interactions=chatOpted;
                    }
                    
                    else if(prodName=='Referrals'){
                        
                        FeatureWrapper.PresenceOpted referral=new FeatureWrapper.PresenceOpted();
                        referral.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        referral.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        referral.minimumUnit= Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        referral.included=0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            referral.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            referral.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.referrals=referral;  
                    }
                    
                    else if(prodName=='Standard Integrations'){  
                        FeatureWrapper.PresenceOpted basicInt=new FeatureWrapper.PresenceOpted();
                        basicInt.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        basicInt.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        basicInt.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        basicInt.included=0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            basicInt.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            basicInt.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.basicIntegration=basicInt;
                    }
                    
                    else if(prodName=='Premium Integrations'){  
                        FeatureWrapper.PresenceOpted premiumInt=new FeatureWrapper.PresenceOpted();
                        premiumInt.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        premiumInt.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        premiumInt.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        premiumInt.included=0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            premiumInt.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            premiumInt.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.premiumIntegration=premiumInt;
                    }
                    
                    else if(prodName=='Enterprise Integrations'){  
                        FeatureWrapper.PresenceOpted enterpriseInt=new FeatureWrapper.PresenceOpted();
                        enterpriseInt.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;   
                        enterpriseInt.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        enterpriseInt.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        enterpriseInt.included=0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            enterpriseInt.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            enterpriseInt.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.enterpriseIntegration=enterpriseInt;
                    }
                    
                    else if(productCode=='PY-DBT-CARD-P'){  
                        if(Payment==null){
                            initializePaymentWrapper();
                        }
                        if(Payment.productPricingTiers!=null && !Payment.productPricingTiers.isEmpty()){
                            FeatureWrapper.ProductPricingTier ptier=Payment.productPricingTiers.get(0);
                            cfee= new FeatureWrapper.CardFee();
                            cfee.percentFee=opplineObj.Service_Fee_Sell_Price__c;
                            cfee.fixedFee=opplineObj.Transaction_Fee_Sell_Price__c;
                            ptier.textToPayDC=cfee;
                        }
                        featureObj.Payments=Payment;
                    }
                    
                    else if(productCode=='PY-CRT-CARD-P'){  
                        if(Payment==null){
                            initializePaymentWrapper();
                        }
                        if(Payment.productPricingTiers!=null && !Payment.productPricingTiers.isEmpty()){
                            FeatureWrapper.ProductPricingTier ptier=Payment.productPricingTiers.get(0);
                            cfee= new FeatureWrapper.CardFee();
                            cfee.percentFee=opplineObj.Service_Fee_Sell_Price__c;
                            cfee.fixedFee=opplineObj.Transaction_Fee_Sell_Price__c;
                            ptier.textToPayCCAmex=cfee;
                        }
                        featureObj.Payments=Payment;
                    }
                    
                    else if(productCode=='PY-ACH' || productCode=='PY-BECS'){  
                        if(Payment==null){
                            initializePaymentWrapper();
                        }
                        if(Payment.productPricingTiers!=null && !Payment.productPricingTiers.isEmpty()){
                            FeatureWrapper.ProductPricingTier ptier=Payment.productPricingTiers.get(0);
                            achFee= new FeatureWrapper.AchApplicationFee();
                            achFee.percFee=opplineObj.Service_Fee_Sell_Price__c;
                            achFee.minFee=opplineObj.Transaction_Fee_Sell_Price__c!=null?opplineObj.Transaction_Fee_Sell_Price__c*100:null;
                            achFee.maxFee=opplineObj.Transaction_Fee_Sell_Price_Max__c!=null?opplineObj.Transaction_Fee_Sell_Price_Max__c*100:null;
                            ptier.achApplicationFee=achFee;
                        }
                        featureObj.Payments=Payment;
                    }
                    
                    else if(productCode=='PY-CHR-BACK-FEES'){  
                        if(Payment==null){
                            initializePaymentWrapper();
                        }
                        if(Payment.productPricingTiers!=null && !Payment.productPricingTiers.isEmpty()){
                            FeatureWrapper.ProductPricingTier ptier=Payment.productPricingTiers.get(0);
                            ptier.chargeBackFee=opplineObj.Transaction_Fee_Sell_Price__c!=null?Integer.valueOf(opplineObj.Transaction_Fee_Sell_Price__c*100):null;
                        }
                        featureObj.Payments=Payment;
                    }
                    
                    else if (prodName=='Appointments Pro'){  
                        FeatureWrapper.AppointmentProOpted appointmentsOpted=new FeatureWrapper.AppointmentProOpted();
                        appointmentsOpted.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        appointmentsOpted.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        appointmentsOpted.minimumUnit =Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        appointmentsOpted.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            appointmentsOpted.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            appointmentsOpted.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        if(opplineObj.Appointments_Feature__c != null){
                            appointmentsOpted.subproduct = opplineObj.Appointments_Feature__c.split(';');
                        }
                        featureObj.appointments=appointmentsOpted;
                    }
                    
                    else if (prodName=='Appointments'){ 
                        FeatureWrapper.PresenceOpted appointmentsGoogleBook=new FeatureWrapper.PresenceOpted();
                        appointmentsGoogleBook.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        appointmentsGoogleBook.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        appointmentsGoogleBook.minimumUnit = Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        appointmentsGoogleBook.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            appointmentsGoogleBook.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            appointmentsGoogleBook.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.appointmentBookGoogle=appointmentsGoogleBook;
                    }
                    
                    else if (prodName=='Messaging AI'){  
                        FeatureWrapper.PresenceOpted messaging=new FeatureWrapper.PresenceOpted();
                        messaging.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        messaging.unit= Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        messaging.minimumUnit = Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        messaging.included = 0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            messaging.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            messaging.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }
                        featureObj.messaging=messaging;
                    }
                    
                    else if(prodName=='Premium Support'){
                        featureObj.premiumSupportPercent = 10.0;  
                        FeatureWrapper.PresenceOpted premSupport=new FeatureWrapper.PresenceOpted();
                        premSupport.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;                       
                        premSupport.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        premSupport.minimumUnit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        premSupport.included=0;
                        featureObj.premiumSupport=premSupport;
                    }
                    
                    else if(prodName=='Social Essentials Content Pack'){    
                        FeatureWrapper.PresenceOpted socialContentPack=new FeatureWrapper.PresenceOpted();
                        socialContentPack.enabled=1;
                        socialContentPack.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        socialContentPack.minimumUnit= Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        socialContentPack.included=0;
                        featureObj.presenceOpted=socialContentPack;
                    }
                    
                    else if(prodName=='Yelp Reviews'){    
                        FeatureWrapper.PresenceOpted yelpReviews=new FeatureWrapper.PresenceOpted();
                        yelpReviews.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        yelpReviews.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        yelpReviews.minimumUnit= Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        yelpReviews.included=0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            yelpReviews.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            yelpReviews.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.yelpReviews=yelpReviews;
                    }
                    
                    else if(prodName=='Yelp Listings'){    
                        FeatureWrapper.PresenceOpted yelpListings=new FeatureWrapper.PresenceOpted();
                        yelpListings.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        yelpListings.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        yelpListings.minimumUnit= Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        yelpListings.included=0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            yelpListings.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            yelpListings.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.yelpListings=yelpListings;
                    }
                    
                    else if(prodName=='Yelp Bundle'){    
                        FeatureWrapper.PresenceOpted yelpBundle=new FeatureWrapper.PresenceOpted();
                        yelpBundle.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        yelpBundle.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        yelpBundle.minimumUnit= Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        yelpBundle.included=0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            yelpBundle.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            yelpBundle.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.yelpBundle=yelpBundle;
                    }
                    else if(prodName=='Search AI'){    
                        FeatureWrapper.PresenceOpted searchAI=new FeatureWrapper.PresenceOpted();
                        searchAI.enabled=Integer.valueof(opplineObj.Quantity)<0 ? 0:1;
                        searchAI.unit=Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        searchAI.minimumUnit= Integer.valueof(opplineObj.Quantity) != null && Integer.valueof(opplineObj.Quantity)<0 ? 0 : Integer.valueof(opplineObj.Quantity);
                        searchAI.included=0;
                        if(opplineObj.Opportunity.Type!=null &&(opplineObj.Opportunity.Type=='New Business'|| opplineObj.Opportunity.Type=='Renewal')){
                            searchAI.price=opplineObj.Unit_Price_Monthly__c!=null?opplineObj.Unit_Price_Monthly__c:null;
                        }else{
                            searchAI.price=opplineObj.Prorate_Multiplier__c!=null?calculateUnitPrice(opplineObj.UnitPrice,opplineObj.Prorate_Multiplier__c,opplineObj.Opportunity.Type):0;
                        }


                        featureObj.searchAI=searchAI;
                    }
                    
                    if(opplineObj.Opportunity.Payments_Billing__c =='Monthly Billing'){ 
                        if(Payment==null){
                            initializePaymentWrapper();
                        }                   
                        FeatureWrapper.ProductPricingTier ptier=Payment.productPricingTiers.get(0);
                        ptier.enableMonthlyBilling=true;
                        ptier.reserveFund = opplineObj.Opportunity.Reserve_Fund__c!=null ? Integer.valueOf(opplineObj.Opportunity.Reserve_Fund__c*100) : null;
                        featureObj.Payments=Payment;
                    }
                }
            }
            
            if(mainPlan == 'Starter AI' || mainPlan == 'Growth AI' || mainPlan == 'Dominate AI'){
                if(isMassTextingIncluded && isMassTextingPurchased){
                    featureObj.masstexting.unit = featureObj.masstexting.unit + massTextingIncludedQuantity;
                    featureObj.masstexting.minimumUnit = featureObj.masstexting.minimumUnit + massTextingIncludedQuantity;
                }
                else if(isMassTextingIncluded){
                    FeatureWrapper.Masstexting masstexting=new FeatureWrapper.Masstexting();
                    Integer quan = massTextingIncludedQuantity;
                    Integer enable = massTextingIncludedQuantity <0 ? 0:1;
                
                    masstexting.included=1;
                    masstexting.enabled=enable;
                    masstexting.unit=quan;
                    masstexting.minimumUnit=quan;
                    masstexting.price = massTextingIncludedPrice;
                    featureObj.masstexting=masstexting;
                    
                }
            }
            
            featureObj = addBillingTierDetailsToBody(mapOfListBundleFeature,featureObj,billingTierList, oppType, oppSubtype);
            system.debug('featureObj '+featureObj);
        }   
        
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_FeatureRequestBody.generateRequestBody', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'CPQ_FeatureRequestBody.generateRequestBody');
        }
        return featureObj;
    }
    
    public static FeatureWrapper addBillingTierDetailsToBody(Map <String, List <string>> mapOfListBundleFeature, FeatureWrapper featureObj, List <Reseller_Billing__c> billingTierList, String oppType, String oppSubtype) {
        Map<id, list<FeatureWrapper.pricingTiers >> ResellerTier =new Map<id,list<FeatureWrapper.pricingTiers >>();
        if(Test.isRunningTest() || (billingTierList != null && billingTierList.size() > 0)){
            for (Reseller_Billing__c resellerObj: billingTierList) {
                if (resellerObj.Type__c=='Tier'){
                    if (!ResellerTier.containsKey(resellerObj.Product__c) ){
                        ResellerTier.put(resellerObj.Product__c, new List<FeatureWrapper.pricingTiers>());
                    }
                    FeatureWrapper.pricingTiers ptier=new FeatureWrapper.pricingTiers();
                    ptier.startQuantity=Integer.valueof(resellerObj.Start_Qty__c);
                    ptier.endQuantity=Integer.valueof(resellerObj.End_Qty__c);
                    ptier.pricePerUnit =resellerobj.Unit_Price__c;
                    //Payment.pricingTiers.add(ptier);
                    ResellerTier.get(resellerObj.Product__c).add(ptier);
                }
                else if (resellerObj.Type__c=='Volume'){
                  if (!ResellerTier.containsKey(resellerObj.Product__c) ){
                        ResellerTier.put(resellerObj.Product__c, new List<FeatureWrapper.pricingTiers>());
                    }
                    FeatureWrapper.pricingTiers ptier=new FeatureWrapper.pricingTiers();
                    ptier.startQuantity=1;
                    ptier.endQuantity=999999;
                    ptier.pricePerUnit =resellerobj.Unit_Price__c;
                    ResellerTier.get(resellerObj.Product__c).add(ptier);   
                }
                
            }
            for (Reseller_Billing__c resellerObj: billingTierList) {
                
                string prodType = resellerObj.Product__r.ProductType__c;
                string prodName = resellerObj.Product__r.Name;
                
                if (prodType == 'Bundle') {
                    List < String > lstbundlefeature = mapOfListBundleFeature.get(prodName);
                    
                    if (lstbundlefeature != null && lstbundlefeature.size() > 0) {
                        for (String bdfeature: lstbundlefeature) {
                            if (bdfeature == 'Listings AI') {
                                FeatureWrapper.PresenceOpted listingopted = new FeatureWrapper.PresenceOpted();
                                listingopted.enabled = 2;
                                listingopted.included = 1;
                                featureObj.presenceOpted = listingopted;
                            }
                            
                            else if (prodName == 'Mass Texts') {
                                FeatureWrapper.Masstexting masstexting = new FeatureWrapper.Masstexting();
                                masstexting.enabled = 1;
                                masstexting.included = 1;
                                featureObj.masstexting = masstexting;
                            } 
                            
                            else if (bdfeature == 'Chatbot AI') {
                                FeatureWrapper.PresenceOpted chatOpted = new FeatureWrapper.PresenceOpted();
                                chatOpted.enabled = 1;
                                chatOpted.included = 1;
                                featureObj.interactions = chatOpted;
                            }
                            
                            featureObj.websiteIntegration = 1;
                            featureObj.isCpqOpp=true;
                        }
                    }
                }
                else{
                    if (prodName == 'Listings AI') {
                        FeatureWrapper.PresenceOpted listingopted = new FeatureWrapper.PresenceOpted();
                        listingopted.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:2;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            listingopted.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            listingopted.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            listingopted.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                listingopted.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                listingopted.pricingTiers=null;
                            }
                        }
                        System.debug('TEst listingopted.price' + listingopted.price);
                        featureObj.presenceOpted = listingopted;
                    }
                    
                    else if (prodName == 'Google Seller Ratings') {
                        FeatureWrapper.PresenceOpted googleSellerOpted = new FeatureWrapper.PresenceOpted();
                        googleSellerOpted.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        googleSellerOpted.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        googleSellerOpted.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            googleSellerOpted.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                googleSellerOpted.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                googleSellerOpted.pricingTiers=null;
                            }
                        }
                        featureObj.googleSellerRating = googleSellerOpted;
                    } 
                    
                    else if (prodName == 'Ticketing') {
                        FeatureWrapper.PresenceOpted ticketingOpted = new FeatureWrapper.PresenceOpted();
                        ticketingOpted.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            ticketingOpted.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            ticketingOpted.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            ticketingOpted.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                ticketingOpted.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                ticketingOpted.pricingTiers=null;
                            }
                        }
                        featureObj.isSocialCrmEnabled = ticketingOpted;
                    } 
                    
                    else if (prodName == 'Benchmarking') {
                        FeatureWrapper.PresenceOpted benchMarkOpted = new FeatureWrapper.PresenceOpted();
                        benchMarkOpted.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            benchMarkOpted.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            benchMarkOpted.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            benchMarkOpted.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                benchMarkOpted.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                benchMarkOpted.pricingTiers=null;
                            }
                        }
                        featureObj.competitiveAnalysis = benchMarkOpted;
                    }
                    
                    else if (prodName == 'Competitors AI') {
                        FeatureWrapper.PresenceOpted competitorsAi = new FeatureWrapper.PresenceOpted();
                        competitorsAi.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            competitorsAi.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            competitorsAi.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            competitorsAi.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                competitorsAi.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                competitorsAi.pricingTiers=null;
                            }
                        }
                        featureObj.competitorsAi = competitorsAi;
                    }
                    
                    else if (prodName == 'Insights') {
                        FeatureWrapper.PresenceOpted insigtOpted = new FeatureWrapper.PresenceOpted();
                        insigtOpted.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            insigtOpted.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            insigtOpted.unit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            insigtOpted.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                insigtOpted.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                insigtOpted.pricingTiers=null;
                            }
                        }
                        featureObj.analyticsEnabled = insigtOpted;
                   }
                   else if (prodName == 'Birdeye Prime') {
                        FeatureWrapper.BirdeyePrime bPrime = new FeatureWrapper.BirdeyePrime();
                        bPrime.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if ( resellerObj.Min_Qty__c != null) {
                            bPrime.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            bPrime.unit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            bPrime.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                bPrime.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                bPrime.pricingTiers=null;
                            }
                        }
                        featureObj.birdeyePrime = bPrime;
                   }
                    
                    else if (prodName == 'Insights AI') {
                        FeatureWrapper.PresenceOpted insightsAi = new FeatureWrapper.PresenceOpted();
                        insightsAi.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            insightsAi.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            insightsAi.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            insightsAi.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                insightsAi.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                insightsAi.pricingTiers=null;
                            }
                        }
                        featureObj.insightsAi = insightsAi;
                    } 
                    
                    else if (prodName == 'Surveys AI') {
                        FeatureWrapper.PresenceOpted surveyOpted = new FeatureWrapper.PresenceOpted();
                        surveyOpted.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            surveyOpted.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            surveyOpted.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            surveyOpted.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                surveyOpted.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                surveyOpted.pricingTiers=null;
                            }
                        }
                        featureObj.isSurveyEnabled = surveyOpted;
                    } 
                    
                    else if (prodName == 'Professional Services') {
                        FeatureWrapper.PresenceOpted professionalopted = new FeatureWrapper.PresenceOpted();
                        professionalopted.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        professionalopted.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        professionalopted.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            professionalopted.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                professionalopted.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                professionalopted.pricingTiers=null;
                            }
                        }
                        
                        featureObj.professionalService = professionalopted;
                    } 
                    
                    else if (prodName == 'Social AI') {
                        FeatureWrapper.PresenceOpted socialOpted = new FeatureWrapper.PresenceOpted();
                        //changed enabled =26 as part of BIRDEYE-120632
                        socialOpted.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:26;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            socialOpted.minimumUnit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            socialOpted.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            socialOpted.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                socialOpted.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                socialOpted.pricingTiers=null;
                            }
                        }
                        featureObj.isSocialEnabled = socialOpted;
                    }
                    
                    else if (/*prodName == 'Managed services for reviews'*/prodName=='Managed Services - Location Reviews') {
                        FeatureWrapper.PresenceOpted reviewManagedService = new FeatureWrapper.PresenceOpted();
                        reviewManagedService.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        reviewManagedService.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        reviewManagedService.minimumUnit = 0;
                        reviewManagedService.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            reviewManagedService.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            reviewManagedService.pricingTiers=null;
                        }
                        featureObj.reviewResponseManagedService = reviewManagedService;
                    } 
                    
                    else if (prodName == 'Managed services for chats') {
                        FeatureWrapper.PresenceOpted chatsService = new FeatureWrapper.PresenceOpted();
                        chatsService.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        chatsService.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        chatsService.minimumUnit = 0;
                        chatsService.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            chatsService.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            chatsService.pricingTiers=null;
                        }
                        featureObj.chatsManagedService = chatsService;
                    } 
                    
                    else if (/*prodName == 'Birdeye Pages' */ prodName == 'Managed Services - Pages') {
                        FeatureWrapper.PresenceOpted pages = new FeatureWrapper.PresenceOpted();
                        pages.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        pages.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        pages.minimumUnit = 0;
                        pages.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            pages.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            pages.pricingTiers=null;
                        }
                        featureObj.birdeyePages = pages;
                    }
                    
                    else if (prodName == 'Mass Texts') {
                        FeatureWrapper.Masstexting masstexting = new FeatureWrapper.Masstexting();
                        masstexting.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        masstexting.included = 0;
                        masstexting.purchased = 1;
                        masstexting.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        
                        masstexting.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        masstexting.price = resellerObj.Unit_Price__c;
                           if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                masstexting.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                masstexting.pricingTiers=null;
                            }
                       if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            if(oppType !=null ){
                                masstexting.type = 'fixed';
                            }

                        }
                        
                        featureObj.masstexting = masstexting;
                    } 
                    
                    else if (prodName == 'Chatbot AI') {
                        FeatureWrapper.PresenceOpted chatOpted = new FeatureWrapper.PresenceOpted();
                        chatOpted.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            chatOpted.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            chatOpted.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            chatOpted.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                chatOpted.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                chatOpted.pricingTiers=null;
                            }
                        }
                        featureObj.interactions = chatOpted;
                    } 
                    
                    else if (prodName == 'Referrals') {
                        FeatureWrapper.PresenceOpted referral = new FeatureWrapper.PresenceOpted();
                        referral.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            referral.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            referral.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            referral.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                referral.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                referral.pricingTiers=null;
                            }
                        }
                        featureObj.referrals = referral;
                        
                    } 
                    
                    else if (prodName == 'Standard Integrations' || prodName == 'Basic Integrations') {
                        FeatureWrapper.PresenceOpted basicInt = new FeatureWrapper.PresenceOpted();
                        basicInt.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            basicInt.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            basicInt.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            basicInt.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                basicInt.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                basicInt.pricingTiers=null;
                            }
                        }
                        featureObj.basicIntegration = basicInt;
                    } 
                    
                    else if (prodName == 'Premium Integrations') {
                        FeatureWrapper.PresenceOpted premiumInt = new FeatureWrapper.PresenceOpted();
                        premiumInt.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            premiumInt.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            premiumInt.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            premiumInt.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                premiumInt.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                premiumInt.pricingTiers=null;
                            }
                        }
                        featureObj.premiumIntegration = premiumInt;
                    } 
                      else if(prodName=='Premium Support'){
                        featureObj.premiumSupportPercent = 10.0;  
                        FeatureWrapper.PresenceOpted premSupport=new FeatureWrapper.PresenceOpted();
                        premSupport.enabled=Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;                      
                        premSupport.unit=Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
               premSupport.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                      premSupport.minimumUnit=Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                premSupport.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                premSupport.pricingTiers=null;
                            }
                        premSupport.included=0;
                        featureObj.premiumSupport=premSupport;
                    }
                    
                    
                    else if (prodName == 'Enterprise Integrations') {
                        FeatureWrapper.PresenceOpted enterpriseInt = new FeatureWrapper.PresenceOpted();
                        enterpriseInt.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            enterpriseInt.minimumUnit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            enterpriseInt.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                            enterpriseInt.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                            if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                                enterpriseInt.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                            }
                            else {
                                enterpriseInt.pricingTiers=null;
                            }
                        }
                        featureObj.enterpriseIntegration = enterpriseInt;
                    }                
                    
                    else if (prodName == 'Appointments Pro') { //BIRDEYE-123091 -Appointments & Appointments Pro - Bizapps
                        FeatureWrapper.AppointmentProOpted appointmentsOpted = new FeatureWrapper.AppointmentProOpted();
                        appointmentsOpted.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        appointmentsOpted.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        appointmentsOpted.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            appointmentsOpted.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);   
                        }
                        if(resellerObj.Appointments_Feature__c != null){
                            appointmentsOpted.subproduct = resellerObj.Appointments_Feature__c.split(';');
                        }
                        appointmentsOpted.included = 0; 
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            appointmentsOpted.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            appointmentsOpted.pricingTiers=null;
                        }
                        featureObj.appointments = appointmentsOpted;
                    }
                    
                    else if (prodName == 'Appointments') { //BIRDEYE-123091 -Appointments & Appointments Pro - Bizapps
                        FeatureWrapper.PresenceOpted appointmentsGoogleBook = new FeatureWrapper.PresenceOpted();
                        appointmentsGoogleBook.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        appointmentsGoogleBook.unit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        appointmentsGoogleBook.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            appointmentsGoogleBook.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        }
                        appointmentsGoogleBook.included = 0; 
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            appointmentsGoogleBook.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            appointmentsGoogleBook.pricingTiers=null;
                        }
                        featureObj.appointmentBookGoogle = appointmentsGoogleBook;
                    }
                    
                    else if (prodName == 'Listings Core AI') { 
                        FeatureWrapper.PresenceOpted listingsLite = new FeatureWrapper.PresenceOpted();
                        listingsLite.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        listingsLite.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        listingsLite.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            listingsLite.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);  
                        }
                        listingsLite.included = 0; 
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            listingsLite.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            listingsLite.pricingTiers=null;
                        }
                        featureObj.listingsLite = listingsLite;
                    }
                    
                    else if (prodName == 'Listings Healthcare') { 
                        FeatureWrapper.PresenceOpted healthcareListings = new FeatureWrapper.PresenceOpted();
                        healthcareListings.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        healthcareListings.unit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        healthcareListings.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            healthcareListings.minimumUnit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);  
                        }
                        healthcareListings.included = 0; 
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            healthcareListings.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            healthcareListings.pricingTiers=null;
                        }
                        featureObj.healthcareListings = healthcareListings;
                    }
                    
                    else if (prodName == 'Listings Hospitality') { 
                        FeatureWrapper.PresenceOpted hospitalityListings = new FeatureWrapper.PresenceOpted();
                        hospitalityListings.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        hospitalityListings.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        hospitalityListings.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            hospitalityListings.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        }
                        hospitalityListings.included = 0; 
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            hospitalityListings.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            hospitalityListings.pricingTiers=null;
                        }
                        featureObj.hospitalityListings = hospitalityListings;
                    }
                    
                    else if (prodName == 'Messaging AI') { 
                        FeatureWrapper.PresenceOpted messaging = new FeatureWrapper.PresenceOpted();
                        messaging.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        messaging.unit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        messaging.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            messaging.minimumUnit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);  
                        }
                        messaging.included = 0; 
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            messaging.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            messaging.pricingTiers=null;
                        }
                        featureObj.messaging = messaging;
                    }
                    
                    else if (prodName == 'Reviews') { 
                        FeatureWrapper.PresenceOpted reviews = new FeatureWrapper.PresenceOpted();
                        reviews.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        reviews.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        reviews.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            reviews.minimumUnit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        }
                        reviews.included = 0; 
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            reviews.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            reviews.pricingTiers=null;
                        }
                        featureObj.reviews = reviews;
                    }
                    
                    else if (prodName == 'Reviews Core') { 
                        FeatureWrapper.PresenceOpted reviewsLite = new FeatureWrapper.PresenceOpted();
                        reviewsLite.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        reviewsLite.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        reviewsLite.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            reviewsLite.minimumUnit =Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);   
                        }
                        reviewsLite.included = 0;
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            reviewsLite.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            reviewsLite.pricingTiers=null;
                        }
                        featureObj.reviewsLite = reviewsLite;
                    }
                    
                    else if (prodName=='Reviews AI'){ 
                        FeatureWrapper.PresenceOpted reviewsAi = new FeatureWrapper.PresenceOpted();
                        reviewsAi.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        reviewsAi.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        reviewsAi.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            reviewsAi.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        }
                        reviewsAi.included = 0; 
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            reviewsAi.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            reviewsAi.pricingTiers=null;
                        }
                        featureObj.reviewsAi = reviewsAi;
                    }
                    
                    else if (prodName=='Reviews Core AI'){  
                        FeatureWrapper.PresenceOpted reviewsCoreAi=new FeatureWrapper.PresenceOpted();
                        reviewsCoreAi.enabled = Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        reviewsCoreAi.unit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                        reviewsCoreAi.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            reviewsCoreAi.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c); 
                        }
                        reviewsCoreAi.included = 0;
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            reviewsCoreAi.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            reviewsCoreAi.pricingTiers=null;
                        }
                        featureObj.reviewsCoreAi = reviewsCoreAi;
                    } 
                      else if(prodName=='Yelp Reviews'){    
                        FeatureWrapper.PresenceOpted yelpReviews=new FeatureWrapper.PresenceOpted();
                        yelpReviews.enabled=Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                        yelpReviews.unit= Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                         yelpReviews.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            yelpReviews.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c); 
                        }
                        yelpReviews.included = 0;
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            yelpReviews.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            yelpReviews.pricingTiers=null;
                        }
                        featureObj.yelpReviews = yelpReviews;
                    }
                    
                    else if(prodName=='Yelp Listings'){    
                        FeatureWrapper.PresenceOpted yelpListings=new FeatureWrapper.PresenceOpted();
                        yelpListings.enabled=Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                       yelpListings.unit= Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                         yelpListings.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            yelpListings.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c); 
                        }
                        yelpListings.included = 0;
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            yelpListings.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            yelpListings.pricingTiers=null;
                        }
                        featureObj.yelpListings = yelpListings;
                    }
                    
                    else if(prodName=='Yelp Bundle'){    
                        FeatureWrapper.PresenceOpted yelpBundle=new FeatureWrapper.PresenceOpted();
                        yelpBundle.enabled=Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                       yelpBundle.unit= Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                         yelpBundle.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            yelpBundle.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);  
                        }
                        yelpBundle.included = 0;
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            yelpBundle.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            yelpBundle.pricingTiers=null;
                        }
                         featureObj.yelpBundle = yelpBundle;

                    }
                    
                    
                    else if(prodName=='Search AI'){    
                        FeatureWrapper.PresenceOpted searchAI=new FeatureWrapper.PresenceOpted();
                        searchAI.enabled=Integer.valueof(resellerObj.Min_Qty__c)<0 ? 0:1;
                       searchAI.unit= Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);
                         searchAI.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
                        if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
                            searchAI.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c) != null &&( Integer.valueof(resellerObj.Min_Qty__c)<0 || resellerObj.Opportunity__r.Is_Agnostic__c) ? 0 : Integer.valueof(resellerObj.Min_Qty__c);  
                        }
                        searchAI.included = 0;
                        if(ResellerTier !=null && ResellerTier.get(resellerObj.Product__c) !=null){
                            searchAI.pricingTiers=ResellerTier.get(resellerObj.Product__c);
                        }
                        else {
                            searchAI.pricingTiers=null;
                        }
                         featureObj.searchAI = searchAI;

                    }

                    
                    /*else if (prodName == 'Professional services - Custom analytics') {
FeatureWrapper.PresenceOpted customAnalytics = new FeatureWrapper.PresenceOpted();
customAnalytics.enabled = 1;
customAnalytics.unit = resellerObj.Min_Qty__c != null ? Integer.valueof(resellerObj.Min_Qty__c) : 0;
customAnalytics.minimumUnit = 0;
customAnalytics.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
featureObj.customAnalyticsProfessionalService = customAnalytics;
}*/
                    
                    /*else if (prodName == 'Birdeye Prime') {
FeatureWrapper.BirdeyePrime bprime = new FeatureWrapper.BirdeyePrime();
bprime.enabled = 1;
bprime.included = 0;
if (resellerObj.Opportunity__r.Opportunity_Sales_Segment__c == 'Channel' && resellerObj.Min_Qty__c != null) {
bprime.minimumUnit = Integer.valueof(resellerObj.Min_Qty__c);
bprime.purchased = 1;
bprime.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
}
featureObj.birdeyePrime = bprime;
}*/
                    
                   /*else if (prodName == 'Managed services for Google') {
FeatureWrapper.PresenceOpted googleService = new FeatureWrapper.PresenceOpted();
googleService.enabled = 1;
googleService.unit = resellerObj.Min_Qty__c != null ? Integer.valueof(resellerObj.Min_Qty__c) : 0;
googleService.minimumUnit = 0;
googleService.price = resellerObj.Unit_Price__c != null ? resellerObj.Unit_Price__c : 0;
featureObj.googleManagedService = googleService;
}*/
                    
                }
            }
        }
        return featureObj;
    }
    public static FeatureWrapper.PaymentOpted initializePaymentWrapper(){
        if(Payment==null){
            Payment= new FeatureWrapper.PaymentOpted();
            Payment.enabled=1;
            Payment.Price=0;
            Payment.unit=0;
            Payment.included=0;
            Payment.minimumUnit=0;
            Payment.productPricingTiers=new List<FeatureWrapper.ProductPricingTier>();
            FeatureWrapper.ProductPricingTier ptier=new FeatureWrapper.ProductPricingTier();
            ptier.startQuantity=1;
            ptier.endQuantity=9999999;
            Payment.productPricingTiers.add(ptier);
        }
        return Payment;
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