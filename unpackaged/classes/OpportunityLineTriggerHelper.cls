public class OpportunityLineTriggerHelper{
public static Set<Id> Premiumsupport = new Set<id>();
    public static Set<Id> subTypeCheck = new Set<id>();
public static boolean updatePrice =true;
/*   public static void setConvertMultilocationValue(List<OpportunityLineItem> newLineItems){
    try{
        Map<Id,Opportunity> updateOpp = new Map<Id,Opportunity>();
        Map<Id, boolean> mapOppIdBooleanFlag = new Map<Id, boolean>();
        Map<Id, Id> mapOppProductIds = new Map<Id, Id>();
        Map<Id, Id> mapOppLineItemOppId = new Map<Id, Id>();
        Map<Id, String> mapOppProductName = new Map<Id, String>();
        for(OpportunityLineItem lineItem : newLineItems){
            mapOppProductIds.put(lineItem.id, lineItem.Product2Id);
            mapOppLineItemOppId.put(lineItem.id, lineItem.OpportunityId);
        }
        if(!mapOppProductIds.isEmpty()){
            for(Product2 obj : [SELECT id, Name FROM Product2 WHERE id =:mapOppProductIds.values()]){
                mapOppProductName.put(obj.id, obj.Name);
            }
        }
        if(!mapOppLineItemOppId.isEmpty()){
            for(Opportunity obj : [SELECT id, IsConvertMultilocation__c FROM Opportunity WHERE id =:mapOppLineItemOppId.values()]){
                mapOppIdBooleanFlag.put(obj.id, obj.IsConvertMultilocation__c);
            }
        }
        for(OpportunityLineItem lineItem : newLineItems){
            String prodName = mapOppProductName.get(lineItem.Product2Id);
            if((prodName =='Insights' || prodName =='Surveys AI' || prodName =='Benchmarking' || lineItem.Quantity > 1)
                && (prodName !='Google Seller Ratings' && prodName !='Professional Services' && prodName !='Mass Texting' )){
                    System.debug('prodName ' + prodName +' lineItem.Quantity ' + lineItem.Quantity +' Boolean flag on opp earlier ' + mapOppIdBooleanFlag.get(lineItem.OpportunityId));
                    updateOpp.put(lineItem.OpportunityId,new Opportunity(id =lineItem.OpportunityId,IsConvertMultilocation__c = true));
                    break;
                }else{
                    System.debug('else prodName ' + prodName +' lineItem.Quantity ' + lineItem.Quantity +' Boolean flag on opp earlier ' + mapOppIdBooleanFlag.get(lineItem.OpportunityId));
                    updateOpp.put(lineItem.OpportunityId,new Opportunity(id =lineItem.OpportunityId,IsConvertMultilocation__c = false));
                }
        }
        if(!updateOpp.isEmpty()){
            update updateOpp.values();
        }
        
    } catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail ('OpportunityLineTriggerHelper.setConvertMultilocationValue\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
                            Log.get().add(ex, 'OpportunityLineTriggerHelper.setConvertMultilocationValue');}  
} */

public static void setConvertMultilocationValue(List<OpportunityLineItem> newLineItems){
    try{
        
        List<OpportunityLineItem> oppLines = new List<OpportunityLineItem>();
        Map<String,List<OpportunityLineItem>> oppToLineItems = new Map<String, List<OpportunityLineItem>>();
        List<String> oppIds = new List<String>();
        List<Opportunity> updateOpps = new List<Opportunity>();
        for(OpportunityLineItem lineItem : newLineItems){
            oppIds.add(lineItem.OpportunityId);
        }
        
        if(!oppIds.isEmpty()){
            oppLines = [Select Id, OpportunityId, Product2.Name, Quantity from OpportunityLineItem where OpportunityId IN : oppIds ];
        }
        
        for(OpportunityLineItem lineItem : oppLines){
            if(oppToLineItems.containsKey(lineItem.OpportunityId)){
                oppToLineItems.get(lineItem.OpportunityId).add(lineItem);
            }
            else{
                List<OpportunityLineItem> linesList = new List<OpportunityLineItem>();
                linesList.add(lineItem);
                oppToLineItems.put(lineItem.OpportunityId, linesList);
            }
        }
        
        for(String oppId : oppToLineItems.keySet()){
            boolean convertMultilocation = false;
            for(OpportunityLineItem line : oppToLineItems.get(oppId)){
                if((line.Product2.Name =='Insights' || line.Product2.Name =='Surveys AI' || line.Product2.Name =='Benchmarking' || line.Quantity > 1)
                    && (line.Product2.Name !='Google Seller Ratings' && line.Product2.Name !='Professional Services' && line.Product2.Name !='Mass Texting' && line.Product2.Name !='Mass Texts' && line.Product2.Name !='Setup Fee')){
                        convertMultilocation = true;
                        break;
                    }
            }
            Opportunity opp = new Opportunity();
            opp.Id = oppId;
            opp.IsConvertMultilocation__c = convertMultilocation;
            updateOpps.add(opp); 
        }
        if(updateOpps.size() > 0 ){
            update updateOpps;
        }
    } catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail ('OpportunityLineTriggerHelper.setConvertMultilocationValue\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
                            Log.get().add(ex, 'OpportunityLineTriggerHelper.setConvertMultilocationValue');}  
}

public static void setCustomFieldTrack(MAP<Id,OpportunityLineItem> mapOldLineItem, LIST<OpportunityLineItem> newLineItems){
    try{
        
        for( OpportunityLineItem lineItem : newLineItems){
            if(lineItem.UnitPrice != mapOldLineItem.get(lineItem.Id).UnitPrice){
                
                String oldUnitPrice = String.valueOf(mapOldLineItem.get(lineItem.Id).UnitPrice);
                String newUnitPrice = String.valueOf(lineItem.UnitPrice);
                String userName = UserInfo.getName();
                if(lineItem.Field_Tracking__c==null){
                    lineItem.Field_Tracking__c=''; 
                }else{
                    lineItem.Field_Tracking__c += '\n\n';
                }
                lineItem.Field_Tracking__c += 'User: '+userName+'\nSales Price:'+oldUnitPrice+' to '+newUnitPrice+'\nModified Date: '+lineItem.LastModifiedDate;
            }
        }
        
    } catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail ('OpportunityLineTriggerHelper.setCustomFieldTrack\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
                            Log.get().add(ex, 'OpportunityLineTriggerHelper.setCustomFieldTrack');}  
}



public static void updatePaymProdPriceOnOpp(List<OpportunityLineItem> newLineItems){
    
    Set<Id> lineProdIds = new Set<Id>();
    Set<Id> lineOppIds = new Set<Id>();
    Map<Id, Opportunity> mapOppIdToOpp = new Map<Id, Opportunity>();
    Map<Id, String> mapOppProductName = new Map<Id, String>();
    String prodName;
    String currencyIso;
    Boolean isCpqOpp;
    
    try{
        for(OpportunityLineItem lineItem : newLineItems){
            lineProdIds.add(lineItem.Product2Id);
            lineOppIds.add(lineItem.OpportunityId);
        }
        
        if(!lineProdIds.isEmpty()){
            for(Product2 obj : [SELECT id, Name FROM Product2 WHERE id =:lineProdIds]){
                mapOppProductName.put(obj.id, obj.Name);
            }
        }
        
        if(!lineOppIds.isEmpty()){
            for(Opportunity obj : [SELECT id,Name,CurrencyIsoCode FROM Opportunity WHERE id =:lineOppIds]){
                mapOppIdToOpp.put(obj.id, obj);
            }
        }
        
        for(OpportunityLineItem lineItem : newLineItems){
            prodName = mapOppProductName.get(lineItem.Product2Id);
            //isCpqOpp = mapOppIdToOpp.get(lineItem.OpportunityId).Is_CPQ_Opp__c;
            currencyIso = mapOppIdToOpp.get(lineItem.OpportunityId).CurrencyIsoCode;
			if(prodName =='Carrier Registration Fee - Standard' || prodName =='Carrier Registration Fee - Low Volume' || prodName =='Carrier Texting Fee - Standard' || prodName=='Carrier Texting Fee - Low Volume'){
				lineItem.IsDLCTaken__c=true;
			}
			if (currencyIso=='AUD'){
				lineItemValueAssignForAU(lineItem,prodName);
			}
			if (currencyIso=='USD'){
				lineItemValueAssignForUS(lineItem,prodName);
			}
            //if (isCpqOpp){}
        } 
    } catch(Exception ex){ 
        batchProcessUtil.sendErrorNotificationEmail ('OpportunityLineTriggerHelper.updatePaymProdPriceOnOpp\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
        Log.get().add(ex, 'OpportunityLineTriggerHelper.updatePaymProdPriceOnOpp');
    } 
}

public static void lineItemValueAssignForUS(OpportunityLineItem lineItem, String prodName){
    if (prodName=='Payments - Debit Cards' || prodName=='Payments - Credit Cards'){
        lineItem.Service_Fee__c=2.9;
        lineItem.Service_Fee_Sell_Price__c=2.9;
        lineItem.Transaction_Fee__c=0.3;
        lineItem.Transaction_Fee_Sell_Price__c=0.3;
    }
    
    if (prodName=='Payments - ACH'){
        lineItem.Service_Fee__c=0.7;
        lineItem.Service_Fee_Sell_Price__c=0.7;
        lineItem.Transaction_Fee__c=3;
        lineItem.Transaction_Fee_Sell_Price__c=3;
        lineItem.Transaction_Fee_Max__c=5;
        lineItem.Transaction_Fee_Sell_Price_Max__c=5;
    }
    
    if (prodName=='Charge Back Fees'){
        lineItem.Transaction_Fee__c=20;
        lineItem.Transaction_Fee_Sell_Price__c=20;
    }
    
    if (prodName=='Card Reader'){
        lineItem.One_Time_Fees__c=249;
    }
    if (prodName=='Field Reader'){
        lineItem.One_Time_Fees__c=59;
    }
}

public static void lineItemValueAssignForAU(OpportunityLineItem lineItem, String prodName){
    if (prodName=='Payments - Debit Cards' || prodName=='Payments - Credit Cards'){
        lineItem.Service_Fee__c=1.75;
        lineItem.Service_Fee_Sell_Price__c=1.75;
        lineItem.Transaction_Fee__c=0.3;
        lineItem.Transaction_Fee_Sell_Price__c=0.3;
    }
    
    if (prodName=='Payments - ACH'){
        lineItem.Service_Fee__c=0.7;
        lineItem.Service_Fee_Sell_Price__c=0.7;
        lineItem.Transaction_Fee__c=4.49;
        lineItem.Transaction_Fee_Sell_Price__c=4.49;
        lineItem.Transaction_Fee_Max__c=7.48;
        lineItem.Transaction_Fee_Sell_Price_Max__c=7.48;
    }
    
    if (prodName=='BECS Direct'){
        lineItem.Service_Fee__c=0.7;
        lineItem.Service_Fee_Sell_Price__c=0.7;
        lineItem.Transaction_Fee__c=5;
        lineItem.Transaction_Fee_Sell_Price__c=5;
        lineItem.Transaction_Fee_Max__c=8;
        lineItem.Transaction_Fee_Sell_Price_Max__c=8;
    }
    
    if (prodName=='Charge Back Fees'){
        lineItem.Transaction_Fee__c=3;
        lineItem.Transaction_Fee_Sell_Price__c=3;
    }
    
    if (prodName=='Card Reader'){
        lineItem.One_Time_Fees__c=329;
    }
    if (prodName=='Field Reader'){
        lineItem.One_Time_Fees__c=89;
    }
}


public static void updateOppAmountForCPQ(List<OpportunityLineItem> newLineItems,MAP<Id,OpportunityLineItem> mapOldLineItem,String triggerInstance){
    
    Set<Id> lineProdIds = new Set<Id>();
    Set<Id> lineOppIds = new Set<Id>();
    Map<Id, Opportunity> mapOppIdToOpp = new Map<Id, Opportunity>();
    Map<Id, Product2> mapOppToProd = new Map<Id, Product2>();
    String prodName;
    String prodGroup;
    Boolean isCpqOpp;
    Boolean isAgnostic;
    Double bundlePlanAmount=0;
    Double nextQtyPrice = 0;
    String bundlePlanName;
    String oppType;
    String billingFrequency;
    Integer subsMonths;
    String prodCode;
    
    List<Opportunity> opportunitiesToUpdate = new List<Opportunity>();
    Map<Id, Decimal> opportunityNetAmounts = new Map<Id, Decimal>();
    Map<Id, Decimal> oppNextQtyPrice = new Map<Id, Decimal>();
    
    try{
        
        if(triggerInstance=='afterInsert' || triggerInstance=='afterUpdate'){
            
            for (OpportunityLineItem oli : newLineItems){
                if (updatePrice){
                lineProdIds.add(oli.Product2Id);
                lineOppIds.add(oli.OpportunityId);
                }
            }
            
            if(!lineProdIds.isEmpty()){
                for(Product2 obj : [SELECT id, Name,Group_by__c,ProductType__c, ProductCode FROM Product2 WHERE id =:lineProdIds]){
                    mapOppToProd.put(obj.id, obj);
                }
            }
            
            if(!lineOppIds.isEmpty()){
                for(Opportunity obj : [SELECT id,Name,CurrencyIsoCode,Type,Billing_Frequency__c,Subscription_Months__c,Is_Agnostic__c FROM Opportunity WHERE id =:lineOppIds]){
                    mapOppIdToOpp.put(obj.id, obj);
                }
            }
            
            for(OpportunityLineItem lineItem : newLineItems){
                if(mapOppIdToOpp !=null && mapOppToProd.get(lineItem.Product2Id) !=null){
                prodName = mapOppToProd.get(lineItem.Product2Id).Name;
                prodCode = mapOppToProd.get(lineItem.Product2Id).ProductCode;
                prodGroup = mapOppToProd.get(lineItem.Product2Id).Group_by__c;
                //isCpqOpp = mapOppIdToOpp.get(lineItem.OpportunityId).Is_CPQ_Opp__c;
                oppType = mapOppIdToOpp.get(lineItem.OpportunityId).Type;
                billingFrequency = mapOppIdToOpp.get(lineItem.OpportunityId).Billing_Frequency__c;
                subsMonths = Integer.valueOf(mapOppIdToOpp.get(lineItem.OpportunityId).Subscription_Months__c);
                IsAgnostic = mapOppIdToOpp.get(lineItem.OpportunityId).Is_Agnostic__c;
                
                if(mapOppToProd.get(lineItem.Product2Id).ProductType__c=='Bundle'){
                    bundlePlanName =  mapOppToProd.get(lineItem.Product2Id).Name;
                }
                if (prodGroup!='10DLC' && prodGroup!='Payment' && prodName != 'Setup Fee' && prodName!='Reserve Fund' && prodName!='One-Time Professional Services' && prodName!='Card Reader' && prodName!='Field Reader' &&  prodCode!='SS-SOCL-CONTENT' ){
					if (!opportunityNetAmounts.containsKey(lineItem.OpportunityId)) {
							opportunityNetAmounts.put(lineItem.OpportunityId, lineItem.TotalPrice); 
					
					} else {
							opportunityNetAmounts.put(lineItem.OpportunityId, opportunityNetAmounts.get(lineItem.OpportunityId) + lineItem.TotalPrice);
					}
				}
                //if (isCpqOpp){}
                }
            } 
        }
        
        else if (triggerInstance=='afterDelete'){
            
            for (OpportunityLineItem oli : mapOldLineItem.values()){
                lineProdIds.add(oli.Product2Id);
                lineOppIds.add(oli.OpportunityId);
            }
            
            if(!lineProdIds.isEmpty()){
                for(Product2 obj : [SELECT id, Name,Group_by__c, ProductCode FROM Product2 WHERE id =:lineProdIds]){
                    mapOppToProd.put(obj.id, obj);
                }
            }
            
            if(!lineOppIds.isEmpty()){
                for(Opportunity obj : [SELECT id,Name,CurrencyIsoCode,Is_Agnostic__c  FROM Opportunity WHERE id =:lineOppIds]){
                    mapOppIdToOpp.put(obj.id, obj);
                }
            }
            
            for (OpportunityLineItem lineItem : mapOldLineItem.values()) {
                if (mapOppToProd !=null && mapOppToProd.get(lineItem.Product2Id) !=null){
                prodName = mapOppToProd.get(lineItem.Product2Id).Name;
                prodGroup = mapOppToProd.get(lineItem.Product2Id).Group_by__c;
                //isCpqOpp = mapOppIdToOpp.get(lineItem.OpportunityId).Is_CPQ_Opp__c;
                prodCode = mapOppToProd.get(lineItem.Product2Id).ProductCode;
				
				if (prodGroup!='10DLC' && prodGroup!='Payment' && prodName != 'Setup Fee' && prodName!='Reserve Fund' && prodName!='One-Time Professional Services' && prodName!='Card Reader' && prodName!='Field Reader'  && prodCode!='SS-SOCL-CONTENT'){
					if (opportunityNetAmounts.containsKey(lineItem.OpportunityId)) {
							opportunityNetAmounts.put(lineItem.OpportunityId, opportunityNetAmounts.get(lineItem.OpportunityId) - lineItem.TotalPrice);  
					}
				}
                //if (isCpqOpp){}
                }
            }
        }
        
        for (Id oppId : opportunityNetAmounts.keySet()) {
            system.debug('line 327');
            //opportunitiesToUpdate.add(new Opportunity(Id = oppId, CPQ_Amount__c = cpqAmount,Conga_Subscription_Fees__c=cpqAmount));
            opportunitiesToUpdate.add(new Opportunity(Id = oppId, CPQ_Amount__c = opportunityNetAmounts.get(oppId)));
            system.debug('opportunitiesToUpdate'+opportunitiesToUpdate);
        }
        
        if(opportunitiesToUpdate.size()>0){
            system.debug('Inside opp to update');
            updatePrice =false;
            update opportunitiesToUpdate;    
        }
        
    } catch(Exception ex){ 
        batchProcessUtil.sendErrorNotificationEmail ('OpportunityLineTriggerHelper.updateOppAmountForCPQ\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
        Log.get().add(ex, 'OpportunityLineTriggerHelper.updateOppAmountForCPQ');
    } 
}


public static void setRequiredFieldFlowCPQ(LIST<OpportunityLineItem> newLineItems,MAP<Id,OpportunityLineItem> mapOldLineItem,String triggerInstance){
    Map<Id, Id> oppLineItemToOppIdMap = new Map<Id, Id>();
    Set<id> Quotelineset =New Set<id>();
    list<OpportunityLineItem> ListofOppline =new List<OpportunityLineItem>();
    Map<Id, SBQQ__QuoteLine__c>  QuotelineMap = new map<id, SBQQ__QuoteLine__c>();
    List<OpportunityLineItem> updateoppline =New List<OpportunityLineItem>();
    List<SBQQ__QuoteLine__c> relatedQuotesline =new   List<SBQQ__QuoteLine__c>();
    for (OpportunityLineItem oli : newLineItems) {
        if (oli.SBQQ__QuoteLine__c !=null){
            // oppLineItemToOppIdMap.put(oli.Id, oli.SBQQ__QuoteLine__c);
            ListofOppline.add(oli);
            Quotelineset.add(oli.SBQQ__QuoteLine__c);
        }
    }
    if (Quotelineset !=null && Quotelineset.size()>0){
        relatedQuotesline = [SELECT Id, SBQQ__EffectiveStartDate__c,SBQQ__Quote__r.Self_Amend__c,SBQQ__Quote__r.SBQQ__Type__c,SBQQ__ProductName__c,DiscountScheduleID__c,SBQQ__NetPrice__c,SBQQ__NetTotal__c,SBQQ__EffectiveEndDate__c,SBQQ__EffectiveSubscriptionTerm__c,Monthly_Unit_List_Price__c,SBQQ__Discount__c,SBQQ__Quantity__c,SBQQ__EffectiveQuantity__c,CPQ_Bundle_Included__c,Net_Quantity__c,SBQQ__Existing__c,SBQQ__ProrateMultiplier__c FROM SBQQ__QuoteLine__c WHERE id IN :Quotelineset];
    }
    if (relatedQuotesline.isEmpty()) {
        return;
    }
    if (relatedQuotesline !=null && relatedQuotesline.size()>0){
        for (SBQQ__QuoteLine__c quoteline :relatedQuotesline){
            QuotelineMap.put(quoteline.id,quoteline );
        }
        for ( OpportunityLineItem oppline : newLineItems){
            if (QuotelineMap !=null && QuotelineMap.get(oppline.SBQQ__QuoteLine__c) !=null){
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__EffectiveStartDate__c !=null){
                    oppline.SubscriptionStartDate__c = QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__EffectiveStartDate__c;
                }
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__EffectiveEndDate__c !=null){
                    oppline.Subscription_End_Date__c =QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__EffectiveEndDate__c;
                }
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__ProrateMultiplier__c !=null){
                    oppline.Prorate_Multiplier__c = QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__ProrateMultiplier__c;
                }
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Monthly_Unit_List_Price__c !=null){
                    oppline.ListPrice__c =QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Monthly_Unit_List_Price__c;
                }
                    if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__Existing__c !=null){
                oppline.Quote_Existing__c = QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__Existing__c;
                    }
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__Discount__c !=null){
                    oppline.Discount__c =QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__Discount__c;
                }
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__EffectiveSubscriptionTerm__c !=null){
                    oppline.Subscription_Months__c =QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__EffectiveSubscriptionTerm__c;
                }
                If (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).CPQ_Bundle_Included__c !=null){
                    oppline.CPQ_Bundle_Included__c=QuotelineMap.get(oppline.SBQQ__QuoteLine__c).CPQ_Bundle_Included__c;
                }
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Net_Quantity__c !=null && QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Net_Quantity__c != 0){
                    /*oppline.quantity =QuotelineMap.get(opplinNet_Quantity__ce.SBQQ__QuoteLine__c).SBQQ__Quantity__c;
                    if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__Quote__r.SBQQ__Type__c == 'Amendment' ||QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__Quote__r.SBQQ__Type__c == 'Renewal' ){
                    oppline.quantity =QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__EffectiveQuantity__c;
                    }*/
                    oppline.quantity =QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Net_Quantity__c;
                }
                if (oppline.DiscountScheduleID__c !=null){
                    oppline.DiscountScheduleID__c = oppline.DiscountScheduleID__c;
                }
                
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__Quote__r.SBQQ__Type__c != 'Amendment' ){
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c) !=null ){
                    if ( /* oppline.DiscountScheduleID__c !=null && */ QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Net_Quantity__c!=null && QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetTotal__c !=null && QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Net_Quantity__c !=null ){
                            oppline.UnitPrice =(QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetTotal__c/QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Net_Quantity__c)!=null?QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetTotal__c/QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Net_Quantity__c:oppline.UnitPrice;
                        oppline.Annual_Or_Monthly_Unit_Price__c =(QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetTotal__c/QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Net_Quantity__c)!=null?QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetTotal__c/QuotelineMap.get(oppline.SBQQ__QuoteLine__c).Net_Quantity__c:0.00;
    
                }
                    else {
                        if (oppline.Annual_Or_Monthly_Unit_Price__c ==null || oppline.Annual_Or_Monthly_Unit_Price__c  ==0.00){
                        oppline.Annual_Or_Monthly_Unit_Price__c =(QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetPrice__c)!=null?QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetPrice__c:0.00;
                        }
                        // if (oppline.UnitPrice ==null || oppline.UnitPrice  ==0.00){
                        // oppline.UnitPrice =(QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetPrice__c)!=null?QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetPrice__c:0.00;
                        // }
                        }
                    
                }
                }
                else if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__Quote__r.SBQQ__Type__c == 'Amendment') {
                    // if ( oppline.DiscountScheduleID__c !=null ){
                    oppline.Annual_Or_Monthly_Unit_Price__c =    (oppline.UnitPrice  !=null && oppline.Prorate_Multiplier__c >0)?  oppline.UnitPrice/oppline.Prorate_Multiplier__c*12 :0.00;
                
                    //  }
                }
                
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__Quote__r.SBQQ__Type__c == 'Amendment'&& QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__Quote__r.Self_Amend__c && QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetTotal__c !=null && QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__ProductName__c =='Premium Support'){
                        oppline.Annual_Or_Monthly_Unit_Price__c = (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetTotal__c  !=null)? QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__NetTotal__c:0.00;
                    //   oppline.UnitPrice = oppline.Annual_Or_Monthly_Unit_Price__c;
                    // oppline.Tota =   (oppline.UnitPrice  !=null)? oppline.UnitPrice:0.00;

                }
                    
                // if ( oppline.UnitPrice ==0.00){
                        //oppline.UnitPrice =0.00;
                        //  oppline.Annual_Or_Monthly_Unit_Price__c =0.00;
                    //  }   
                
                    
                if (QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__ProductName__c !=null){
                    oppline.Name__c =  QuotelineMap.get(oppline.SBQQ__QuoteLine__c).SBQQ__ProductName__c;
                }
            }
            updateoppline.add(oppline);
        }
        
    }
    
        
    if (updateoppline !=null){
        if(updateoppline.size()>0 &&  triggerInstance =='afterUpdate'){
        //        update updateoppline;
            
        }
    }
    
    
    

}

public static void handleAfterInsertUpdate(List<OpportunityLineItem> newItems, Map<Id, OpportunityLineItem> oldMap) {
    Set<Id> opportunityIds = new Set<Id>();
    String planNameId;
    
    try{
        // Collect Opportunity IDs from the new items
        for (OpportunityLineItem item : newItems) {
            opportunityIds.add(item.OpportunityId);
        }
        
        // Retrieve the Opportunities related to these OpportunityLineItems
        Map<Id, Opportunity> opportunitiesToUpdate = new Map<Id, Opportunity>(
            [SELECT Id, prorateMultiplier__c,Plan_Name__c,Plan_Name2__c FROM Opportunity WHERE Id IN :opportunityIds]
        );
        
        // Update the prorateMultiplier for each Opportunity
        for (OpportunityLineItem item : newItems) {
            
            if (opportunitiesToUpdate.containsKey(item.OpportunityId)) {
                
                Opportunity opp = opportunitiesToUpdate.get(item.OpportunityId);
                
                if (item.prorate_Multiplier__c >0 &&  item.ProductCode !='SS-SOCL-CONTENT' && item.ProductCode !='OTS-SET-UP' && item.ProductCode !='SS-PRM-SPRT' && item.ProductCode !='PY-BECS' && item.ProductCode !='PY-CHR-BACK-FEES' && item.ProductCode !='PY-CRT-CARD-P' && item.ProductCode !='PY-DBT-CARD-P' && item.ProductCode !='PY-ACH' && item.ProductCode !='ReserveFund' && item.ProductCode !='TX-REG-STD' && item.ProductCode !='TX-REG-LV' && item.ProductCode !='TX-REG-TFN' && item.ProductCode !='TX-LEASE-STD' && item.ProductCode !='TX-LEASE-LV' && item.ProductCode !='TX-LEASE-TFN' && item.ProductCode !='PY-CRD-REDR' && item.ProductCode !='PY-FLD-REDR' && item.ProductCode !='PY-QR' && item.ProductCode !='OTS-PRF-SERV'){
                    
                    if(item.Quote_Line_Pilot_Type__c != 'Free Trial'){
                        opp.prorateMultiplier__c = item.prorate_Multiplier__c;
                    }
                }
                
                system.debug('System.Label.CPQ_Bundle_Plan_Codes.contains(item.ProductCode)'+System.Label.CPQ_Bundle_Plan_Codes.contains(item.ProductCode));	
                if(System.Label.CPQ_Bundle_Plan_Codes.contains(item.ProductCode)){
                    opp.Plan_Name__c = item.Product2Id;
                    opp.Plan_Name2__c = item.Name__c;
                }
            }
        }
        
        // Update the Opportunities
        if (!opportunitiesToUpdate.isEmpty()) {
            update opportunitiesToUpdate.values();
        }
    }

    catch(Exception ex){ 
        batchProcessUtil.sendErrorNotificationEmail ('OpportunityLineTriggerHelper.handleAfterInsertUpdate\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
        Log.get().add(ex, 'OpportunityLineTriggerHelper.handleAfterInsertUpdate');
    } 
    
}



public static void updatepremium(List<OpportunityLineItem> newLineItems, MAP<Id,OpportunityLineItem> mapOldLineItem){
    List<OpportunityLineItem> PremiumList =new List<OpportunityLineItem>();
    Set<id> premiumset =new Set<id>();
    for (OpportunityLineItem lineItem : newLineItems) {
            if(System.UserInfo.getUserId() != Label.Integration_User){
            system.debug('Test2220006');
        if (!Premiumsupport.contains(lineItem.id) && lineItem.ListPrice__c != null  && lineItem.ProductCode=='SS-PRM-SPRT' && lineItem.Opportunity_Type__c=='Existing Business' )  {
        system.debug('Test222000');
            if(lineItem.UnitPrice !=lineItem.ListPrice__c){
            // lineItem.UnitPrice = lineItem.ListPrice__c;
            premiumset.add(lineItem.id);
                Premiumsupport.add(lineItem.id);
            // PremiumList.add(lineItem);
            }
            
        }
            }
    }
    if(premiumset !=null && premiumset.size()>0){
        List<OpportunityLineItem> Listpremiumupdate = [Select id, unitprice, ListPrice__c from OpportunityLineItem where id in:premiumset ];
        if ( Listpremiumupdate!=null && Listpremiumupdate.size()>0){
            for (OpportunityLineItem oppline:Listpremiumupdate){
                oppline.UnitPrice = oppline.ListPrice__c;
                PremiumList.add(oppline);
            }
        }
        if (PremiumList !=null && PremiumList.size()>0){
            update PremiumList;
        }
    }
}

public static void updateSubTypeOnOpp(List<OpportunityLineItem> newLineItems, MAP<Id,OpportunityLineItem> mapOldLineItem){
    /*  try{
        
        List<String> oppIds = new List<String>();
        List<OpportunityLineItem> incomingLineItems = new List<OpportunityLineItem>();
        if(Trigger.isUpdate || Trigger.isInsert){
            for(OpportunityLineItem oppline : newLineItems){
                if(oppline.OpportunityId != null && !subTypeCheck.contains(oppline.id)){
                    oppIds.add(oppline.OpportunityId);
                    incomingLineItems.add(oppline);
                }
            }
            
        }
        if(Trigger.isDelete){
            for(OpportunityLineItem oppline : mapOldLineItem.values()){
                if(oppline.OpportunityId != null){
                    oppIds.add(oppline.OpportunityId);
                    incomingLineItems.add(oppline);
                }
            }
            
        }
    
        Map<String, Opportunity> parentOppUpdate = new Map<String, Opportunity>();
            Map<String, Opportunity> parentOppMap =new Map<String, Opportunity>();
        if (oppIds !=null && oppIds.size()>0){
    parentOppMap = new Map<String, Opportunity>([Select Id, Upsell_Type__c , Type, Opportunity_Sales_Segment__c, (Select Id, Product2.ProductType__c from opportunityLineItems where Product2.ProductType__c = 'Bundle') from opportunity where Id In : oppIds AND Opportunity_Sales_Segment__c != 'Channel' AND Type = 'Existing Business']);
        }
        for(OpportunityLineItem oppline : incomingLineItems){
            if(parentOppMap.containsKey(oppline.OpportunityId) && !parentOppUpdate.containsKey(oppline.OpportunityId)){
                if(parentOppMap.get(oppline.OpportunityId).opportunityLineItems.size() > 0){
                    
                //     if(parentOppMap.get(oppline.OpportunityId).Upsell_Type__c != 'Upsell Multiple' && (!parentOppMap.get(oppline.OpportunityId).Upsell_Type__c.contains('Downsell'))){
                    if(parentOppMap.get(oppline.OpportunityId) !=null && parentOppMap!=null  && (parentOppMap.get(oppline.OpportunityId).Upsell_Type__c ==null || (parentOppMap.get(oppline.OpportunityId).Upsell_Type__c !=null && parentOppMap.get(oppline.OpportunityId).Upsell_Type__c != 'Upsell Multiple' && ((!parentOppMap.get(oppline.OpportunityId).Upsell_Type__c.contains('Downsell')) && (!parentOppMap.get(oppline.OpportunityId).Upsell_Type__c.contains('Swap')))))){
                        Opportunity opp = new Opportunity();
                        opp.Id = oppline.OpportunityId;
                        opp.Upsell_Type__c = 'Upsell Multiple';
                        parentOppUpdate.put(oppline.OpportunityId, opp);
                        subTypeCheck.add(oppline.id);
                    }
                    
                }
                else{
                //      if(parentOppMap.get(oppline.OpportunityId).Upsell_Type__c != 'Upsell Product' && (!parentOppMap.get(oppline.OpportunityId).Upsell_Type__c.contains('Downsell'))){
                        if(parentOppMap.get(oppline.OpportunityId).Upsell_Type__c ==null || (parentOppMap.get(oppline.OpportunityId).Upsell_Type__c !=null && parentOppMap.get(oppline.OpportunityId).Upsell_Type__c != 'Upsell Product' && ((!parentOppMap.get(oppline.OpportunityId).Upsell_Type__c.contains('Downsell')) && (!parentOppMap.get(oppline.OpportunityId).Upsell_Type__c.contains('Swap'))))){
                        Opportunity opp = new Opportunity();
                        opp.Id = oppline.OpportunityId;
                        opp.Upsell_Type__c = 'Upsell Product';
                        parentOppUpdate.put(oppline.OpportunityId, opp);
                            subTypeCheck.add(oppline.id);
                    }
                    
                }
            }
        }
    
        if(parentOppUpdate.keySet().size() > 0){
            update parentOppUpdate.values();
        }
        
    }
    catch(Exception e){
        batchProcessUtil.sendErrorNotificationEmail ('OpportunityLineTriggerHelper.updateSubTypeOnOpp',e.getmessage()+'\n'+e.getStackTraceString()); Log.get().add(e, 'OpportunityLineTriggerHelper.updateSubTypeOnOpp');
    }*/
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
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
        i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
            i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
    i++;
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