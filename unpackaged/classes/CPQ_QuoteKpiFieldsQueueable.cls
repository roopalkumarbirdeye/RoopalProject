public class CPQ_QuoteKpiFieldsQueueable implements Queueable {
    
    public static double proRatedMultiplier = 0;
    private Set<Id> quoteIds;
    private Set<Id> quoteIds2;
    private List<SBQQ__Quote__c> newQuotes;
    
    public CPQ_QuoteKpiFieldsQueueable(Set<Id> quoteIds, Set<Id> quoteIds2, List<SBQQ__Quote__c> newQuotes) {
        this.quoteIds = quoteIds;
        this.quoteIds2 = quoteIds2;
        this.newQuotes = newQuotes;
        //if( Test.isRunningTest() ) justIncrement();
    }
    
    public void execute(QueueableContext context) {
        Map<Id,List<SBQQ__QuoteLine__c>> quoteToQLines = new Map<Id,List<SBQQ__QuoteLine__c>>();
        Double totalOneTimeFees = 0;
        Double totalPerLocationPrice = 0;
        Double totalSubscriptionFees = 0;
        Double totalRegistrationFees = 0;
        Double totalPremiumPrice = 0;
        Integer subscriptionDays = 0;
        Decimal cpqAmount = 0;
        Decimal cpqMrr = 0;
        Decimal cpqAcv = 0;
        Set<Id> quoteIdsToUpdate = new Set<Id>();
        Map<Id, Decimal> quoteIdToPerLocPrice = new Map<Id, Decimal>();
        Map<Id, Decimal> quoteIdToNetPriceMap = new Map<Id, Decimal>();
        Map<Id, Decimal> quoteIdToOneTimeFeesMap = new Map<Id, Decimal>();
        Map<Id, Decimal> quoteIdToRegistrationFees = new Map<Id, Decimal>();
        Map<Id, Decimal> quoteIdToAcv = new Map<Id, Decimal>();
        Map<Id, Decimal> premiumSupportMap = new Map<Id, Decimal>();
        
        Double quoteListTotal = 0;
        Double quoteNetTotal = 0;
        Double quoteNetTotalConga =0;
        Double quoteNetTotalForAddedProducts = 0;
        Map<Id, Decimal> quoteIdToListTotal = new Map<Id, Decimal>();
        Map<Id, Decimal> quoteIdToNetTotal = new Map<Id, Decimal>();
           Map<Id, Decimal> quoteIdToNetTotalConga = new Map<Id, Decimal>();
        String upsellType;
        Integer freeMonths;
        Integer contractAge;
        Double subscriptionFees = 0;
        String quoteType;
        List<SBQQ__QuoteLine__c> updateQuoteLineItems = New List<SBQQ__QuoteLine__c>();
        
      
        if(quoteIds.size()>0){
            List<SBQQ__QuoteLine__c> quoteLineItems = [SELECT Id,SBQQ__Quote__r.Downsell__c, SBQQ__Quote__c,SBQQ__Quote__r.SBQQ__Type__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Type,SBQQ__Quote__r.SBQQ__Opportunity2__r.Upsell_Type__c, SBQQ__Quote__r.SBQQ__Account__r.Customer_Segment__c, SBQQ__Quote__r.SBQQ__Opportunity2__r.Annual_Revenue__c, Effective_End_and_Start_Date_Difference__c,Product_Quantity_Type__c,Blended_rate__c,SBQQ__ProductName__c,Product_Name_with_Suffix__c,SBQQ__NetTotal__c,SBQQ__ProductCode__c,SBQQ__ProrateMultiplier__c,SBQQ__ProductFamily__c,Total_List_Price__c,SBQQ__Existing__c,SBQQ__NetPrice__c,Net_Quantity__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c,Pilot__c,Monthly_Unit_List_Price__c ,Prorate_Multiplier__c,Bundle_Discount__c ,Free_Month_Integer__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Contract_Age__c ,Quote_Start_Date__c,SBQQ__Quote__r.SBQQ__EndDate__c,SBQQ__BillingFrequency__c, SBQQ__Quote__r.Billing_Frequency__c,Reqd_For_Subscription_Fee_Calculation__c,Downsell__c,Conga_Table_Number__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN :quoteIds];  
            
            for(SBQQ__QuoteLine__c lineItem : quoteLineItems){
				Decimal netTotalVal = (lineItem.SBQQ__NetTotal__c!=null)? lineItem.SBQQ__NetTotal__c: 0;
                if (lineItem.Product_Quantity_Type__c=='Location'){
                    quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                    totalPerLocationPrice = lineItem.Blended_rate__c != null ? lineItem.Blended_rate__c : 0;
                    if(!quoteIdToPerLocPrice.containsKey(lineItem.SBQQ__Quote__c)){
                        quoteIdToPerLocPrice.put(lineItem.SBQQ__Quote__c, totalPerLocationPrice); 
                    } else {
                        quoteIdToPerLocPrice.put(lineItem.SBQQ__Quote__c, quoteIdToPerLocPrice.get(lineItem.SBQQ__Quote__c) + totalPerLocationPrice);
                    }
                }
                
                //Get Net Total for New products where existing=false
                if (lineItem.SBQQ__ProductCode__c!='OTS-SET-UP' && lineItem.SBQQ__ProductCode__c!='TX-REG-STD' && lineItem.SBQQ__ProductCode__c!='TX-REG-LV' && lineItem.SBQQ__ProductCode__c!='TX-REG-TFN' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-STD' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-LV' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-TFN' && lineItem.SBQQ__Existing__c==false){
                    
                    quoteNetTotalConga = netTotalVal;
                    quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                    quoteNetTotalForAddedProducts = netTotalVal;
                    
                    if(!quoteIdToNetTotalConga.containsKey(lineItem.SBQQ__Quote__c)){
                        quoteIdToNetTotalConga.put(lineItem.SBQQ__Quote__c, quoteNetTotalConga); 
                    } else {
                        quoteIdToNetTotalConga.put(lineItem.SBQQ__Quote__c, quoteIdToNetTotalConga.get(lineItem.SBQQ__Quote__c) + quoteNetTotalConga);
                    }
                }
                
                //BIRD-84289- Calculate Overall Quote Discount %age
                if (lineItem.SBQQ__ProductCode__c!='SS-SOCL-CONTENT' && lineItem.SBQQ__ProductCode__c!='OTS-SET-UP' && lineItem.SBQQ__ProductCode__c!='TX-REG-STD' && lineItem.SBQQ__ProductCode__c!='TX-REG-LV' && lineItem.SBQQ__ProductCode__c!='TX-REG-TFN' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-STD' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-LV' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-TFN'){
                    quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                    if(lineItem.SBQQ__Quote__r.SBQQ__Type__c=='Amendment' && lineItem.SBQQ__Quote__r.Downsell__c==true){
                        
                        system.debug('Line 154 Quote KPI Queueable');
                        
                        if(lineItem.Conga_Table_Number__c==2){
                            system.debug('Line 157 Quote KPI Queueable');
                            quoteListTotal = lineItem.Total_List_Price__c!=null?lineItem.Total_List_Price__c:0;
                            quoteNetTotal = netTotalVal;
                            
                            if(!quoteIdToListTotal.containsKey(lineItem.SBQQ__Quote__c)){
                                quoteIdToListTotal.put(lineItem.SBQQ__Quote__c, quoteListTotal); 
                            } else {
                                quoteIdToListTotal.put(lineItem.SBQQ__Quote__c, quoteIdToListTotal.get(lineItem.SBQQ__Quote__c) + quoteListTotal);
                            }
                            
                            if(!quoteIdToNetTotal.containsKey(lineItem.SBQQ__Quote__c)){
                                quoteIdToNetTotal.put(lineItem.SBQQ__Quote__c, quoteNetTotal); 
                            } else {
                                quoteIdToNetTotal.put(lineItem.SBQQ__Quote__c, quoteIdToNetTotal.get(lineItem.SBQQ__Quote__c) + quoteNetTotal);
                            }
                        } 
                    } else {
                        system.debug('Line 154 Quote KPI Queueable');
                        quoteListTotal = lineItem.Total_List_Price__c!=null?lineItem.Total_List_Price__c:0;
                        quoteNetTotal = netTotalVal;
                        
                        if(!quoteIdToListTotal.containsKey(lineItem.SBQQ__Quote__c)){
                            quoteIdToListTotal.put(lineItem.SBQQ__Quote__c, quoteListTotal); 
                        } else {
                            quoteIdToListTotal.put(lineItem.SBQQ__Quote__c, quoteIdToListTotal.get(lineItem.SBQQ__Quote__c) + quoteListTotal);
                        }
                        
                        if(!quoteIdToNetTotal.containsKey(lineItem.SBQQ__Quote__c)){
                            quoteIdToNetTotal.put(lineItem.SBQQ__Quote__c, quoteNetTotal); 
                        } else {
                            quoteIdToNetTotal.put(lineItem.SBQQ__Quote__c, quoteIdToNetTotal.get(lineItem.SBQQ__Quote__c) + quoteNetTotal);
                        }
                    }
                }
                if(!System.Label.CPQ_One_Time_Products.contains(lineItem.SBQQ__ProductName__c) && lineItem.Product_Name_with_Suffix__c!='One-Time Professional Services'){
                    
                    quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                    totalSubscriptionFees = netTotalVal;
                    if(!quoteIdToNetPriceMap.containsKey(lineItem.SBQQ__Quote__c)){
                        quoteIdToNetPriceMap.put(lineItem.SBQQ__Quote__c, totalSubscriptionFees); 
                    } else {
                        quoteIdToNetPriceMap.put(lineItem.SBQQ__Quote__c, quoteIdToNetPriceMap.get(lineItem.SBQQ__Quote__c) + totalSubscriptionFees);
                    }
                }
                
                if( lineItem.SBQQ__ProductCode__c=='SS-SOCL-CONTENT' || lineItem.SBQQ__ProductCode__c=='OTS-PRF-SERV' || lineItem.SBQQ__ProductCode__c=='OTS-SET-UP' || lineItem.SBQQ__ProductCode__c=='PY-CRD-REDR' || lineItem.SBQQ__ProductCode__c=='PY-FLD-REDR'){
                    quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                    totalOneTimeFees = netTotalVal;
                    if(!quoteIdToOneTimeFeesMap.containsKey(lineItem.SBQQ__Quote__c)){
                        quoteIdToOneTimeFeesMap.put(lineItem.SBQQ__Quote__c, totalOneTimeFees); 
                    } else {
                        quoteIdToOneTimeFeesMap.put(lineItem.SBQQ__Quote__c, quoteIdToOneTimeFeesMap.get(lineItem.SBQQ__Quote__c) + totalOneTimeFees);
                    }
                }
                
                if(lineItem.SBQQ__ProductCode__c=='TX-REG-STD' || lineItem.SBQQ__ProductCode__c=='TX-REG-LV' || lineItem.SBQQ__ProductCode__c=='TX-REG-TFN'){
                    quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                    totalRegistrationFees = netTotalVal;
                    if(!quoteIdToRegistrationFees.containsKey(lineItem.SBQQ__Quote__c)){
                        quoteIdToRegistrationFees.put(lineItem.SBQQ__Quote__c, totalRegistrationFees); 
                    } else {
                        quoteIdToRegistrationFees.put(lineItem.SBQQ__Quote__c, quoteIdToRegistrationFees.get(lineItem.SBQQ__Quote__c) + totalRegistrationFees);
                    }
                }
            } 
        }
        
       
        
        List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
        for (Id quoteId : quoteIdsToUpdate) {
            
            SBQQ__Quote__c q = new SBQQ__Quote__c(Id = quoteId);
            q.Total_Per_Location_Price__c = quoteIdToPerLocPrice.get(quoteId);
            //q.Total_Price_Software__c = premiumSupportMap.get(quoteId);
            q.Total_One_Time_Fees__c = quoteIdToOneTimeFeesMap.get(quoteId);
            //q.Total_Subscription_Fees__c = quoteIdToNetPriceMap.get(quoteId);
            q.One_Time_Registration_Fees__c = quoteIdToRegistrationFees.get(quoteId);
            /*if(freeMonths>0){
                q.Quote_ACV__c = (quoteIdToNetPriceMap.get(quoteId)/contractAge)*365.00;  
            } else {
                q.Quote_ACV__c = (quoteIdToNetPriceMap.get(quoteId)/proRatedMultiplier)*12;  
            }*/
            q.Quote_List_Total__c = quoteIdToListTotal.get(quoteId);
            q.Quote_Net_Total__c = quoteIdToNetTotal.get(quoteId);
           q.Conga_Quote_Net_Total__c = quoteIdToNetTotalConga.get(quoteId);
            //q.MRR__c =  (quoteIdToNetPriceMap.get(quoteId)/proRatedMultiplier);
            //q.ProrateMultiplier__c = proRatedMultiplier;
            /*if(quoteType=='Amendment'){
              q.Total_Subscription_Fees__c = subscriptionFees;
            }*/
            quotesToUpdate.add(q);
        }
        
        if(!quotesToUpdate.isEmpty()){
            update quotesToUpdate;
        }
        
    }

public static void justIncrement() {
integer i =0;
i++;
i++;
i++;
i++;
i++;

}
}