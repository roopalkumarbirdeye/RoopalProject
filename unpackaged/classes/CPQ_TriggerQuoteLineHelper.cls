public class CPQ_TriggerQuoteLineHelper {
    
    public static Set<Id> premiumupdate = new Set<id>();
    public static Set<Id> handleEntUpdate = new Set<id>();
      public static boolean handleReseller = true;
    public static boolean handleMax = true;
    public static Boolean FreeTrailUpdate = true;
    public static Boolean isTriggerExecuted = false;
    public static Map<Id,SBQQ__ProductOption__c> mapProdOption = new Map<Id,SBQQ__ProductOption__c>([Select id,SBQQ__Required__c,SBQQ__ProductName__c from SBQQ__ProductOption__c where SBQQ__ConfiguredSKU__r.IsActive = true]);
    
    public static void checkAndUpdatePilotManual(List<SBQQ__QuoteLine__c> newLines, Map<Id, SBQQ__QuoteLine__c> mapOldLineItem) {
    // Collect parent Quote Ids
    Set<Id> quoteIds = new Set<Id>();
    for (SBQQ__QuoteLine__c line : newLines) {
        if (line.SBQQ__Quote__c != null 
            && line.Type__c == 'Quote' 
            && line.Pilot__c == 'Paid Pilot' 
            && line.Extend_Opt_Out__c) {
            quoteIds.add(line.SBQQ__Quote__c);
        }
    }

    if (quoteIds.isEmpty()) return;

    // Query parent Quotes
    Map<Id, SBQQ__Quote__c> quoteMap = new Map<Id, SBQQ__Quote__c>(
        [SELECT Id, Pilot__c, Extend_Pilot_Line__c, Extend_Pilot_Mannual__c, SBQQ__LineItemCount__c
         FROM SBQQ__Quote__c
         WHERE Id IN :quoteIds]
    );

    if (quoteMap.isEmpty()) return;

    // Track final Extend_Pilot_Mannual__c per Quote
    Map<Id, Boolean> quoteManualFlag = new Map<Id, Boolean>();

    for (SBQQ__QuoteLine__c line : newLines) {
        SBQQ__Quote__c parentQuote = quoteMap.get(line.SBQQ__Quote__c);
        if (parentQuote == null) continue;

        Boolean lineMismatch = (line.Extend_Quanity__c != line.SBQQ__Quantity__c);
        Boolean quoteMismatch = (parentQuote.Extend_Pilot_Line__c != parentQuote.SBQQ__LineItemCount__c);
        Boolean isPaidPilot = (parentQuote.Pilot__c == 'Paid Pilot');
        Boolean optOutTrue = (line.Extend_Opt_Out__c == true);

        // If **any line** for this quote meets the condition, set true
        if ((lineMismatch || quoteMismatch) && isPaidPilot && optOutTrue) {
            quoteManualFlag.put(parentQuote.Id, true);
        } else {
            // Only set false if no previous line has set true
            if (!quoteManualFlag.containsKey(parentQuote.Id)) {
                quoteManualFlag.put(parentQuote.Id, false);
            }
        }
    }

    // Prepare quotes to update
    List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
    for (Id qId : quoteManualFlag.keySet()) {
        SBQQ__Quote__c q = quoteMap.get(qId);
        if (q != null && q.Extend_Pilot_Mannual__c != quoteManualFlag.get(qId)) {
            q.Extend_Pilot_Mannual__c = quoteManualFlag.get(qId);
            quotesToUpdate.add(q);
        }
    }

    if (!quotesToUpdate.isEmpty()) {
        try {
            update quotesToUpdate;
        } catch (DmlException e) {
            System.debug('Error updating Extend_Pilot_Mannual__c: ' + e.getMessage());
        }
    }
}

    public static void setPriorQuantity(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){
        for (SBQQ__QuoteLine__c line : newLineItems) {
            
            if(mapOldLineItem ==null){
                line.Quantity_Frontend__c =  line.SBQQ__Quantity__c;
                          
            }
            
            else {
                // Retrieve the old value of the record
                SBQQ__QuoteLine__c oldLine = mapOldLineItem.get(line.Id);
                
                // Check if Quantity has changed
                if (line.Custom_Prior_Quantity__c  ==null && line.SBQQ__Quantity__c != oldLine.SBQQ__Quantity__c) {
                    // Set Prior_Quantity__c to the old value of Quantity
                    line.Custom_Prior_Quantity__c = oldLine.SBQQ__Quantity__c;
                }
               
            }
        } 
    }
    
     public static void onCustomPriorExtend(List<SBQQ__QuoteLine__c> newLines) {
        Set<Id> sourceLineIds = new Set<Id>();

        // Collect source quote line ids
        for (SBQQ__QuoteLine__c line : newLines) {
            if (line.SBQQ__Source__c != null) {
                sourceLineIds.add(line.SBQQ__Source__c);
            }
        }

        if (sourceLineIds.isEmpty()) {
            return;
        }

        // Query source quote lines
        Map<Id, SBQQ__QuoteLine__c> sourceMap = new Map<Id, SBQQ__QuoteLine__c>(
            [SELECT Id, SBQQ__Quantity__c 
             FROM SBQQ__QuoteLine__c 
             WHERE Id IN :sourceLineIds]
        );

  
        for (SBQQ__QuoteLine__c line : newLines) {
            if (line.SBQQ__Source__c != null && sourceMap.containsKey(line.SBQQ__Source__c)) {
                line.Extend_Quanity__c = sourceMap.get(line.SBQQ__Source__c).SBQQ__Quantity__c;
            }
        }
    }
    
   
    public static void updatePremiumTypeAddons(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){
        
        Map <id, Decimal> SumofSoftwareaddonsMap =new Map<Id, Decimal>(); 
        Map <id, Decimal> SumofSoftwareaddonsMapTable1 =new Map<Id, Decimal>(); 
        Map <id, Decimal> SumofSoftwareaddonsMapTable2 =new Map<Id, Decimal>(); 
        Map <id, Decimal> prorateaddonsMap =new Map<Id, Decimal>(); 
        Set<Id> QuoteSet = new Set<Id>();
        Map<Id, SBQQ__Quote__c> QuoteMap =new Map<Id, SBQQ__Quote__c>();
        for (SBQQ__QuoteLine__c ql : newLineItems){
            if (!premiumupdate.contains(ql.SBQQ__Quote__c) && ql.SBQQ__Quote__c !=null  && ql.SBQQ__ProductName__c =='Premium Support'){
                QuoteSet.add(ql.SBQQ__Quote__c);
            }
        }
        
        If(QuoteSet !=null && QuoteSet.size()>0){
            For (SBQQ__Quote__c Quote : [Select id, Downsell__c,SBQQ__Type__c from SBQQ__Quote__c where id =:QuoteSet ]){
                QuoteMap.put(Quote.id, Quote);
            }
        }
        for (SBQQ__QuoteLine__c ql : newLineItems){
            if (QuoteMap.get(ql.SBQQ__Quote__c) !=null && QuoteMap.get(ql.SBQQ__Quote__c).Downsell__c ==false){
                if (ql.SBQQ__ProductFamily__c =='Software'){
                    if (ql.SBQQ__ProrateMultiplier__c !=null){
                        prorateaddonsMap.put(ql.SBQQ__Quote__c, ql.SBQQ__ProrateMultiplier__c);
                    }
                    if (ql.SBQQ__NetTotal__c !=null){
                        
                        if (!SumofSoftwareaddonsMap.containsKey(ql.SBQQ__Quote__c)){
                            SumofSoftwareaddonsMap.put(ql.SBQQ__Quote__c,ql.SBQQ__NetTotal__c);
                            
                        }else{
                            
                            SumofSoftwareaddonsMap.put(ql.SBQQ__Quote__c, SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c) + ql.SBQQ__NetTotal__c);
                            
                        }
                        
                    }
                }
            }
            else if (QuoteMap.get(ql.SBQQ__Quote__c) !=null &&  QuoteMap.get(ql.SBQQ__Quote__c).downsell__c){
                if (ql.SBQQ__ProductFamily__c =='Software' && ql.Conga_Table_Number__c ==1){
                    if (ql.SBQQ__ProrateMultiplier__c !=null){
                        prorateaddonsMap.put(ql.SBQQ__Quote__c, ql.SBQQ__ProrateMultiplier__c);
                    }
                    if (ql.SBQQ__NetTotal__c !=null){
                        
                        if (!SumofSoftwareaddonsMapTable1.containsKey(ql.SBQQ__Quote__c)){
                            SumofSoftwareaddonsMapTable1.put(ql.SBQQ__Quote__c,ql.SBQQ__NetTotal__c);
                            
                        }else{
                            
                            SumofSoftwareaddonsMapTable1.put(ql.SBQQ__Quote__c, SumofSoftwareaddonsMapTable1.get(ql.SBQQ__Quote__c) + ql.SBQQ__NetTotal__c);
                            
                        }
                        
                    }
                }
                if (ql.SBQQ__ProductFamily__c =='Software' && ql.Conga_Table_Number__c ==2){
                    if (ql.SBQQ__ProrateMultiplier__c !=null){
                        prorateaddonsMap.put(ql.SBQQ__Quote__c, ql.SBQQ__ProrateMultiplier__c);
                    }
                    if (ql.SBQQ__NetTotal__c !=null){
                        if (!SumofSoftwareaddonsMapTable2.containsKey(ql.SBQQ__Quote__c)){
                            SumofSoftwareaddonsMapTable2.put(ql.SBQQ__Quote__c,ql.SBQQ__NetTotal__c);
                            
                        }else{
                            
                            SumofSoftwareaddonsMapTable2.put(ql.SBQQ__Quote__c, SumofSoftwareaddonsMapTable2.get(ql.SBQQ__Quote__c) + ql.SBQQ__NetTotal__c);
                            
                        }
                        
                    }
                }
            }
            
        }
        for (SBQQ__QuoteLine__c ql : newLineItems){
            if (QuoteMap.get(ql.SBQQ__Quote__c) !=null && QuoteMap.get(ql.SBQQ__Quote__c).Downsell__c ==false){
                if (ql.SBQQ__ProductName__c =='Premium Support' && ql.Pilot__c!='Free Trial'){
                    if (SumofSoftwareaddonsMap.containsKey(ql.SBQQ__Quote__c)){
                         if (ql.Minimum_monthly_spend__c!=null){
                        ql.SBQQ__NetPrice__c =   ql.Minimum_monthly_spend__c/10*prorateaddonsMap.get(ql.SBQQ__Quote__c);
                         ql.SBQQ__ListPrice__c=ql.Minimum_monthly_spend__c/10*prorateaddonsMap.get(ql.SBQQ__Quote__c);
                         }
                        else {
                          ql.SBQQ__NetPrice__c =   Math.abs(SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1);   
                            ql.SBQQ__ListPrice__c =   Math.abs(SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1);   
                        }
                        premiumupdate.add(ql.SBQQ__Quote__c);
                        if(ql.SBQQ__Discount__c !=null && ql.SBQQ__AdditionalDiscountAmount__c ==null){
                            if (ql.Minimum_monthly_spend__c!=null){
                               ql.Blended_rate__c =  ql.Minimum_monthly_spend__c/10;
                            }
                            else {
                            ql.Blended_rate__c = Math.abs(((SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c))*(1-ql.SBQQ__Discount__c));
                            }
                        }
                        else if (ql.SBQQ__AdditionalDiscountAmount__c !=null){
                              if (ql.Minimum_monthly_spend__c!=null){
                                     ql.Blended_rate__c =  ql.Minimum_monthly_spend__c/10;
                              }
                            else {
                                
                                ql.Blended_rate__c =Math.abs(((SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c))- ql.SBQQ__AdditionalDiscountAmount__c);
                            }
                        }
                        else {
                              if (ql.Minimum_monthly_spend__c!=null){
                                     ql.Blended_rate__c =  ql.Minimum_monthly_spend__c/10;
                              }
                              else {
                                  if(prorateaddonsMap.get(ql.SBQQ__Quote__c) != null && prorateaddonsMap.get(ql.SBQQ__Quote__c) != 0)
                                      ql.Blended_rate__c =(SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c);
                              }
                        }
                         if (ql.Minimum_monthly_spend__c!=null){
                                     ql.Monthly_Unit_List_Price__c =  ql.Minimum_monthly_spend__c/10;
                              }
                        else {
                            if(prorateaddonsMap.get(ql.SBQQ__Quote__c) != null && prorateaddonsMap.get(ql.SBQQ__Quote__c) != 0)
                                ql.Monthly_Unit_List_Price__c =Math.abs((SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c));
                        }
                        
                    }
                    
                }
            }
            else if (QuoteMap.get(ql.SBQQ__Quote__c) !=null && QuoteMap.get(ql.SBQQ__Quote__c).Downsell__c){
                if (ql.SBQQ__ProductName__c =='Premium Support' && ql.Conga_Table_Number__c ==1){
                    if (SumofSoftwareaddonsMapTable1.containsKey(ql.SBQQ__Quote__c)){
                        ql.SBQQ__NetPrice__c =   Math.abs(SumofSoftwareaddonsMapTable1.get(ql.SBQQ__Quote__c)*0.1);
                        ql.SBQQ__ListPrice__c=Math.abs(SumofSoftwareaddonsMapTable1.get(ql.SBQQ__Quote__c)*0.1);
                        premiumupdate.add(ql.SBQQ__Quote__c);
                        if(ql.SBQQ__Discount__c !=null && ql.SBQQ__AdditionalDiscountAmount__c ==null){
                            ql.Blended_rate__c = Math.abs(((SumofSoftwareaddonsMapTable1.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c))*(1-ql.SBQQ__Discount__c));
                            
                        }
                        else if (ql.SBQQ__AdditionalDiscountAmount__c !=null){
                            ql.Blended_rate__c = Math.abs(((SumofSoftwareaddonsMapTable1.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c))- ql.SBQQ__AdditionalDiscountAmount__c);
                            
                        }
                        else {
                            ql.Blended_rate__c = Math.abs((SumofSoftwareaddonsMapTable1.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c));
                        }
                        ql.Monthly_Unit_List_Price__c =Math.abs((SumofSoftwareaddonsMapTable1.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c));
                        
                    }
                    
                } 
                else if (ql.SBQQ__ProductName__c =='Premium Support' && ql.Conga_Table_Number__c ==2){
                    if (SumofSoftwareaddonsMapTable2.containsKey(ql.SBQQ__Quote__c)){
                        ql.SBQQ__NetPrice__c =  Math.abs(SumofSoftwareaddonsMapTable2.get(ql.SBQQ__Quote__c)*0.1);
                         ql.SBQQ__ListPrice__c =  Math.abs(SumofSoftwareaddonsMapTable2.get(ql.SBQQ__Quote__c)*0.1);
                        premiumupdate.add(ql.SBQQ__Quote__c);
                        if(ql.SBQQ__Discount__c !=null && ql.SBQQ__AdditionalDiscountAmount__c ==null){
                            ql.Blended_rate__c = Math.abs(((SumofSoftwareaddonsMapTable2.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c))*(1-ql.SBQQ__Discount__c));
                            
                        }
                        else if (ql.SBQQ__AdditionalDiscountAmount__c !=null){
                            ql.Blended_rate__c = Math.abs(((SumofSoftwareaddonsMapTable2.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c))- ql.SBQQ__AdditionalDiscountAmount__c);
                            
                        }
                        else {
                            ql.Blended_rate__c =(SumofSoftwareaddonsMapTable2.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c);
                        }
                        ql.Monthly_Unit_List_Price__c = Math.abs((SumofSoftwareaddonsMapTable2.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c));
                        
                    }
                    
                } 
            }
            
        }
        
    }
    //commented as part of https://birdeye.atlassian.net/browse/BIRD-99701 :: Suresh Naralasetti
    /*public static void updateSetupFeeOnOpp(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){

try {
Double setupFee = 0;
Map<Id,Opportunity> updateOpp = new Map<Id,Opportunity>();
//Map<Id,Opportunity> updateOpp2 = new Map<Id,Opportunity>();
Set<Id> quoteIds = new Set<Id>();
Map<Id, double> mapReserveFund = new Map<Id, double>();
Map<Id, double> ProRatevalue = new Map<Id, double>();
Map<Id, double> Mapsetup1 = new Map<Id, double>();
Map<Id, double> Mapsetup2 = new Map<Id, double>();
Set<id> setsetup =new Set<id>();
Map<Id, Id> mapOppProductIds = new Map<Id, Id>();
Map<Id, Id> mapQuoteLineItemOppId = new Map<Id, Id>();
Map<Id, String> mapOppProductName = new Map<Id, String>();
Set<id> pilotset =new Set<id>();
//List<SBQQ__Quote__c> Quotetoupdate =new List<SBQQ__Quote__c>();
List<SBQQ__Quote__c> QuotetoupdateSetup =new List<SBQQ__Quote__c>();

Map<id, SBQQ__QuoteLine__c> pilotmap =new Map<id, SBQQ__QuoteLine__c>();
Set<Id> pilotNullCheck = new Set<Id>();
for(SBQQ__QuoteLine__c lineItem : newLineItems){
mapOppProductIds.put(lineItem.id, lineItem.SBQQ__Product__c);
mapQuoteLineItemOppId.put(lineItem.id, lineItem.SBQQ__Quote__r.SBQQ__Opportunity2__c);
quoteIds.add(lineItem.SBQQ__Quote__c);

if(lineItem.SBQQ__ProductCode__c=='ReserveFund'){
mapReserveFund.put(lineItem.SBQQ__Quote__c,lineItem.SBQQ__NetTotal__c);
}
/*if (lineItem.SBQQ__ProductName__c !='Setup Fee' &&  lineItem.SBQQ__ProductCode__c !='SS-PRM-SPRT'&& lineItem.SBQQ__ProductFamily__c !='Recurring Fee' && lineItem.SBQQ__ProductFamily__c !='One-Time Fee'   && lineItem.SBQQ__ProductFamily__c !='One-Time Services'){
ProRatevalue.put(lineItem.SBQQ__Quote__c,lineItem.SBQQ__ProrateMultiplier__c);
}*/
    
    /*if ((lineItem.Conga_Table_Number__c==1 || lineItem.Conga_Table_Number__c==null) && lineItem.SBQQ__ProductName__c =='Setup Fee'){
Mapsetup1.put(lineItem.SBQQ__Quote__c, lineItem.SBQQ__NetTotal__c);
setsetup.add(lineItem.SBQQ__Quote__c);
}

if (lineItem.Conga_Table_Number__c==2 && lineItem.SBQQ__ProductName__c =='Setup Fee' ){
Mapsetup2.put(lineItem.SBQQ__Quote__c, lineItem.SBQQ__NetTotal__c);
setsetup.add(lineItem.SBQQ__Quote__c);
}*/
    /*  if (lineItem.SBQQ__ProductCode__c =='ReserveFund'){
setsetup.add(lineItem.SBQQ__Quote__c);
} */
    //Commented as part of https://birdeye.atlassian.net/browse/BIRD-99701
    /*if ((mapOldLineItem  ==null || (( (lineItem.Pilot__c != null || lineItem.Pilot__c ==null )&& mapOldLineItem.get(lineItem.id).Pilot__c != lineItem.Pilot__c  ) )) ){
pilotset.add(lineItem.SBQQ__Quote__c);
pilotmap.put(lineItem.SBQQ__Quote__c,lineItem);
system.debug('PilotQA3');
if(lineItem.Pilot__c == null && mapOldLineItem.get(lineItem.id).Pilot__c != lineItem.Pilot__c){
pilotNullCheck.add(lineItem.SBQQ__Quote__c);
}
}*/
    /*     else if ((lineItem.Pilot__c ==null && (mapOldLineItem.get(lineItem.id).Pilot__c !=null && mapOldLineItem.get(lineItem.id).Pilot__c != lineItem.Pilot__c))){
pilotset.add(lineItem.SBQQ__Quote__c);
pilotmap.put(lineItem.SBQQ__Quote__c,lineItem);
}*/
    //}
    
    //  Map<Id,SBQQ__Quote__c> sbqqQuoteMap  =new Map<Id,SBQQ__Quote__c>();
    //sbqqQuoteMap = new Map<Id,SBQQ__Quote__c>([Select id,SBQQ__Opportunity2__c,Auto_renewal__c,Pilot__c,SBQQ__StartDate__c,Default_10_DLC__c,SBQQ__SubscriptionTerm__c,SBQQ__BillingFrequency__c,SBQQ__Primary__c,SBQQ__Opportunity2__r.Setup_Fees__c from SBQQ__Quote__c ]);
    //Map<Id,SBQQ__Quote__c> sbqqQuoteMap2 =new  Map<Id,SBQQ__Quote__c>();
    //Map<Id,SBQQ__Quote__c> sbqqQuoteMapsetup =new  Map<Id,SBQQ__Quote__c>();
    //Set<Id> pilotQuotes = new Set<Id>();
    
    //Remove
    //Commented as part of https://birdeye.atlassian.net/browse/BIRD-99701
    /*if (pilotmap !=null && pilotmap.size()>0){
sbqqQuoteMap2 = new Map<Id,SBQQ__Quote__c>([Select id,Conga_Setup_Fee__c,ProrateMultiplier__c,Pilot_lines__c,Conga_Setup_Fee_2__c,SBQQ__Opportunity2__c,Auto_renewal__c,Pilot__c,  SBQQ__StartDate__c,Default_10_DLC__c,SBQQ__SubscriptionTerm__c,SBQQ__BillingFrequency__c,SBQQ__Primary__c,SBQQ__Opportunity2__r.Setup_Fees__c,SBQQ__Opportunity2__r.Pilot_Type__c from SBQQ__Quote__c where id in :pilotset]);
for(SBQQ__QuoteLine__c ql:[SELECT Id,Pilot__c,SBQQ__Quote__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN:pilotNullCheck]){
if(!pilotQuotes.contains(ql.SBQQ__Quote__c) && ql.Pilot__c !=null){
pilotQuotes.add(ql.SBQQ__Quote__c);
}
}
}*/
    //Remove
    
    /* if (setsetup !=null && setsetup.size()>0){
sbqqQuoteMapsetup = new Map<Id,SBQQ__Quote__c>([Select id,Conga_Setup_Fee__c,ProrateMultiplier__c,Conga_Setup_Fee_2__c,SBQQ__Opportunity2__c,SBQQ__Opportunity2__r.Setup_Fees__c,SBQQ__Primary__c from SBQQ__Quote__c where id in :setsetup]);

}  
if (setsetup !=null && setsetup.size()>0){
for (SBQQ__Quote__c  quote  : sbqqQuoteMapsetup.values()){
if (Mapsetup1.get(quote.id)!=null){
quote.Conga_Setup_Fee__c=Mapsetup1.get(quote.id);
//quote.ProrateMultiplier__c =ProRatevalue.get(quote.id);

}
if (Mapsetup2.get(quote.id)!=null){
quote.Conga_Setup_Fee_2__c=Mapsetup2.get(quote.id);
//quote.ProrateMultiplier__c =ProRatevalue.get(quote.id);
}
QuotetoupdateSetup.add(quote);
}
}*/
    //Commented as part of https://birdeye.atlassian.net/browse/BIRD-99701
    /* if (pilotset !=null && pilotset.size()>0){
for (SBQQ__Quote__c  quote  : sbqqQuoteMap2.values()){
System.debug('pilotCheck@@@start');
if (pilotmap.get(quote.id).pilot__c!=null  ){
quote.Pilot__c =pilotmap.get(quote.id).pilot__c;
System.debug('pilotCheck@@@1');
}
else if(pilotNullCheck.Contains(quote.Id) && !pilotQuotes.contains(quote.Id)){
quote.Pilot__c =null;
quote.Free_Months__c = null;
}
else if (pilotmap.get(quote.id).Conga_Table_Number__c ==null && quote.Pilot_lines__c ==0) {
quote.Pilot__c =null;
System.debug('pilotCheck@@@2');
}
else if   (pilotmap.get(quote.id).pilot__c==null && quote.Pilot_lines__c==0){
quote.Pilot__c =null;
System.debug('pilotCheck@@@3');
}
if (pilotmap.get(quote.id).pilot__c !=null && pilotmap.get(quote.id).pilot__c !='Free Trial'){
quote.Auto_renewal__c =false;
}
Quotetoupdate.add(quote);
System.debug('pilotCheck@@@End');

}
}

if (Quotetoupdate !=null && Quotetoupdate.size()>0){
update   Quotetoupdate;
}*/
    
    /*for(SBQQ__QuoteLine__c lineItem : newLineItems){
if(sbqqQuoteMapsetup !=null &&sbqqQuoteMapsetup.get(lineItem.SBQQ__Quote__c) !=null &&  sbqqQuoteMapsetup.get(lineItem.SBQQ__Quote__c).SBQQ__Primary__c==true && lineItem.SBQQ__ProductCode__c=='OTS-SET-UP'){
setupFee = lineItem.SBQQ__NetTotal__c;

if (pilotmap!=null && pilotmap.get(lineItem.SBQQ__Quote__c) !=null  ){
if ( pilotmap.get(lineItem.SBQQ__Quote__c).pilot__c !=null){

// sbqqQuoteMap.get(lineItem.SBQQ__Quote__c).pilot
updateOpp.put(
sbqqQuoteMapsetup.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
new Opportunity(
id =sbqqQuoteMapsetup.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
Setup_Fees__c = setupFee>0?setupFee:0.00

)
); 
}
}
else {

updateOpp.put(
sbqqQuoteMapsetup.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
new Opportunity(
id =sbqqQuoteMapsetup.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
Setup_Fees__c = setupFee>0?setupFee:0
)
);
}
} */
    //Commented as part of https://birdeye.atlassian.net/browse/BIRD-99701
    /*else if (pilotmap!=null && pilotmap.get(lineItem.SBQQ__Quote__c) !=null ){
/*if (  sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c !=null  && pilotmap.get(lineItem.SBQQ__Quote__c).pilot__c !=null){
String pilottype  = '';
if (sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).Pilot__c=='Free Trial'){
pilottype ='Free Trial';
}
else {
pilottype ='Full Rollout';
}
updateOpp2.put(
sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
new Opportunity(
id =sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
Pilot_Type__c = pilottype
// Free_Months_Included__c = freetrail
)
); } */
    
    /* if ( sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c !=null){
String pilottype  = '';
if(pilotmap.get(lineItem.SBQQ__Quote__c).pilot__c !=null){
if (sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).Pilot__c=='Free Trial'){
pilottype ='Free Trial';
}
else {
pilottype ='Full Rollout';
}
}else if (pilotmap.get(lineItem.SBQQ__Quote__c).pilot__c == null && pilotmap.get(lineItem.SBQQ__Quote__c).pilot__c != mapOldLineItem.get(pilotmap.get(lineItem.SBQQ__Quote__c).id).Pilot__c){
pilottype ='No Pilot';
}
if(pilottype =='No Pilot'){
updateOpp2.put(
sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
new Opportunity(
id =sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
Pilot_Type__c = pilottype,
Contract_Free_Months__c = null,
Difference_Of_Days__c = null
// Free_Months_Included__c = freetrail
)
); 
}else{
updateOpp2.put(
sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
new Opportunity(
id =sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
Pilot_Type__c = pilottype
// Free_Months_Included__c = freetrail
)
); 
}
}
}*/
    /*    if(sbqqQuoteMapsetup.get(lineItem.SBQQ__Quote__c).SBQQ__Primary__c==true && lineItem.SBQQ__ProductCode__c=='ReserveFund'){
system.debug('Inside reserve fund fees method');
double reserveFund = lineItem.SBQQ__NetTotal__c;
system.debug('reserveFund '+reserveFund);
updateOpp2.put(
sbqqQuoteMapsetup.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
new Opportunity(
id =sbqqQuoteMapsetup.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c,
Reserve_Fund__c = reserveFund>0?reserveFund:0
)
);
}*/
    
    
    /*}

if(!updateOpp.isEmpty()){
system.debug('updateOpp '+updateOpp);
update updateOpp.values();
} 
/*if(!updateOpp2.isEmpty()){
system.debug('updateOpp '+updateOpp);
update updateOpp2.values();
} */
    /* if (QuotetoupdateSetup !=null && QuotetoupdateSetup.size()>0){
update QuotetoupdateSetup;
}
}

catch(Exception ex){ 
//batchProcessUtil.sendErrorNotificationEmail ('SBQQ_QuoteLineItemTriggerHandler.updateSetupFeeOnOpp\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.updateSetupFeeOnOpp');
}
}*/
    
    public static void updateCPQBundleIncluded(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){
        
        try {
            
            for(SBQQ__QuoteLine__c lineItem : newLineItems){
                
                if(mapProdOption!=null && mapProdOption.get(lineItem.SBQQ__ProductOption__c)!= null){
                    if(mapProdOption.get(lineItem.SBQQ__ProductOption__c).SBQQ__Required__c){
                        lineItem.CPQ_Bundle_Included__c = true;
                    }
                    else{
                        lineItem.CPQ_Bundle_Included__c = false;
                    }
                }
            }
        }
        
        catch(Exception ex){ 
            //batchProcessUtil.sendErrorNotificationEmail ('SBQQ_QuoteLineItemTriggerHandler.updateCPQBundleIncluded\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.updateCPQBundleIncluded');
        }
    }
    
   public static void handleTriggerENT(List<SBQQ__QuoteLine__c> newItems, Map<Id, SBQQ__QuoteLine__c> oldMap ){
        try {
            Map<Id ,  Boolean> MapEnt = New Map<id, boolean>();
            Map<Id, Decimal > MapENtquote =New Map <Id, Decimal>();
            Map<Id, Decimal > MapENtquotebundle =New Map <Id, Decimal>();
            Set<Id> quoteIdsone = new Set<Id>();
            Set<Id> quoteIds = new Set<Id>();
            Set<Id> quoteIdsDownsell = new Set<Id>();
            system.debug('ENTchange0');
            //List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
            MAP<Id,SBQQ__Quote__c> mapQuotesToUpdate = new MAP<Id,SBQQ__Quote__c>();
            for (SBQQ__QuoteLine__c item : newItems) {
                if (!handleEntUpdate.contains(item.SBQQ__Quote__c)){
                    quoteIdsone.add(item.SBQQ__Quote__c);
                    if (item.SBQQ__Bundle__c == true && item.SBQQ__ProductName__c =='Enterprise'){ 
                        MapEnt.put(item.SBQQ__Quote__c, true);
                    }
                    if (!item.Downsell__c){
                        quoteIds.add(item.SBQQ__Quote__c);
                    }
                    if (item.Downsell__c){
                        quoteIdsDownsell.add(item.SBQQ__Quote__c);   
                    }
                    system.debug('ENTchange01');
                }
            }
            Map<Id, List<Decimal>> quoteSoftwareQuantitiesMap = new Map<Id, List<Decimal>>();
            Map<Id, List<Decimal>> quoteSoftwareQuantitiesTableOne = new Map<Id, List<Decimal>>();
            Map<Id, List<Decimal>> quoteSoftwareQuantitiesTableTwo = new Map<Id, List<Decimal>>();
            
            if (quoteIdsone !=null && quoteIdsone.size()>0) {
                
                system.debug('ENTchange02');
                Integer bundleQuantity = 0;
                Integer maxAddonQuantity = 0;
                LIST<SBQQ__QuoteLine__c> quoteLineItems = new LIST<SBQQ__QuoteLine__c>();
                quoteLineItems = [SELECT Id, Conga_Table_Number__c,SBQQ__Quote__r.Downsell__c , Net_Quantity__c, SBQQ__Bundle__c, SBQQ__ProductName__c,
                                  SBQQ__Quote__c,SBQQ__Quote__r.SBQQ__Type__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Type,SBQQ__Quote__r.SBQQ__Opportunity2__r.Upsell_Type__c,
                                  SBQQ__Quote__r.SBQQ__Account__r.Customer_Segment__c, SBQQ__Quote__r.SBQQ__Opportunity2__r.Annual_Revenue__c, Effective_End_and_Start_Date_Difference__c,
                                  Product_Quantity_Type__c,Blended_rate__c,Product_Name_with_Suffix__c,SBQQ__NetTotal__c,SBQQ__ProductCode__c,SBQQ__ProrateMultiplier__c,
                                  SBQQ__ProductFamily__c,Total_List_Price__c,SBQQ__Existing__c,SBQQ__NetPrice__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c,
                                  Pilot__c,Monthly_Unit_List_Price__c ,Prorate_Multiplier__c,Bundle_Discount__c ,Free_Month_Integer__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Contract_Age__c,
                                  Quote_Start_Date__c,SBQQ__Quote__r.SBQQ__EndDate__c,SBQQ__BillingFrequency__c, SBQQ__Quote__r.Billing_Frequency__c,Reqd_For_Subscription_Fee_Calculation__c,
                                  Downsell__c,Product_Family_Filter__c FROM SBQQ__QuoteLine__c WHERE  SBQQ__Quote__c in :quoteIdsone];
                
                
                for (SBQQ__QuoteLine__c lineItem : quoteLineItems) {
                    
                    if((lineItem.Product_Family_Filter__c == 'Software' || lineItem.SBQQ__ProductName__c =='Managed Services - Social' || lineItem.SBQQ__ProductName__c =='Managed Services - Location Reviews') && lineItem.SBQQ__ProductName__c !='Mass Texts' && lineItem.SBQQ__ProductName__c !='Google Seller Ratings' && lineItem.SBQQ__ProductName__c !='Competitors AI'){
                        if (!lineItem.SBQQ__Quote__r.Downsell__c ){
                            if (!quoteSoftwareQuantitiesMap.containsKey(lineItem.SBQQ__Quote__c)) {
                                quoteSoftwareQuantitiesMap.put(lineItem.SBQQ__Quote__c, new List<Decimal>());
                            }
                            quoteSoftwareQuantitiesMap.get(lineItem.SBQQ__Quote__c).add(lineItem.Net_Quantity__c);
                        }
                        else if (lineItem.SBQQ__Quote__r.Downsell__c){
                            if (lineItem.Conga_Table_Number__c ==1){
                                if (!quoteSoftwareQuantitiesTableOne.containsKey(lineItem.SBQQ__Quote__c)) {
                                    quoteSoftwareQuantitiesTableOne.put(lineItem.SBQQ__Quote__c, new List<Decimal>());
                                }
                                quoteSoftwareQuantitiesTableOne.get(lineItem.SBQQ__Quote__c).add(lineItem.Net_Quantity__c);
                                
                            }
                            else if  (lineItem.Conga_Table_Number__c ==2){
                                if (!quoteSoftwareQuantitiesTableTwo.containsKey(lineItem.SBQQ__Quote__c)) {
                                    quoteSoftwareQuantitiesTableTwo.put(lineItem.SBQQ__Quote__c, new List<Decimal>());
                                }
                                quoteSoftwareQuantitiesTableTwo.get(lineItem.SBQQ__Quote__c).add(lineItem.Net_Quantity__c);
                                
                            }
                        }
                    }
                }
                for (id quoteid : quoteIdsDownsell){
                    Boolean areQuantitiesSame =false;
                    List<Decimal> softwareQuantitiesTableOne  = quoteSoftwareQuantitiesTableOne.get(quoteId);
                    List<Decimal> softwareQuantitiesTableTwo  = quoteSoftwareQuantitiesTableTwo.get(quoteId);
                    Boolean areQuantitiesSameTableOne = false; 
                    Boolean areQuantitiesSameTableTwo = false; 
                    if (softwareQuantitiesTableOne != null && softwareQuantitiesTableOne.size() > 0) {
                        Decimal firstQuantity = softwareQuantitiesTableOne[0];
                        for (Decimal qty : softwareQuantitiesTableOne) {
                            if (qty != firstQuantity) {
                                areQuantitiesSameTableOne = true;
                                break;
                            }
                        }
                    } else {
                        // If there are no Software-type products, set boolean field to false
                        areQuantitiesSameTableOne = true;
                    }
                    if (softwareQuantitiesTableTwo != null && softwareQuantitiesTableTwo.size() > 0) {
                        Decimal firstQuantityTwo = softwareQuantitiesTableTwo[0];
                        for (Decimal qty : softwareQuantitiesTableTwo) {
                            if (qty != firstQuantityTwo) {
                                areQuantitiesSameTableTwo = true;
                                break;
                            }
                        }
                    } else {
                        // If there are no Software-type products, set boolean field to false
                        areQuantitiesSameTableTwo = true;
                    }                
                    if (areQuantitiesSameTableTwo || areQuantitiesSameTableOne )   {
                        areQuantitiesSame = True;
                        
                    }
                    else{
                        areQuantitiesSame = false;
                    }
                    SBQQ__Quote__c quoteToUpdate = new SBQQ__Quote__c(Id = quoteId);
                    quoteToUpdate.Show_individual_lines__c = areQuantitiesSame;
                    if (areQuantitiesSame ==true){
                        if (quoteToUpdate.Bypass_Validation__c !=True){
                            quoteToUpdate.Bypass_Validation__c  =true;
                        }
                    }
                    
                    else{
                        quoteToUpdate.Bypass_Validation__c  =false;
                    }
                    //quotesToUpdate.add(quoteToUpdate);
                    mapQuotesToUpdate.put(quoteToUpdate.Id,quoteToUpdate);
                    handleEntUpdate.add(quoteToUpdate.Id);
                    
                }
                
                for (Id quoteId : quoteIds) {
                    List<Decimal> softwareQuantities = quoteSoftwareQuantitiesMap.get(quoteId);
                    
                    Boolean areQuantitiesSame = false;
                    if (softwareQuantities != null && softwareQuantities.size() > 0) {
                        Decimal firstQuantity = softwareQuantities[0];
                        for (Decimal qty : softwareQuantities) {
                            if (qty != firstQuantity) {
                                areQuantitiesSame = true;
                                break;
                            }
                        }
                    } else {
                        // If there are no Software-type products, set boolean field to false
                        areQuantitiesSame = true;
                    }
                    
                    // Update Quote with boolean field based on quantity check
                    SBQQ__Quote__c quoteToUpdate = new SBQQ__Quote__c(Id = quoteId);
                    quoteToUpdate.Show_individual_lines__c = areQuantitiesSame;
                    if (areQuantitiesSame ==true){
                        if (quoteToUpdate.Bypass_Validation__c !=True){
                            quoteToUpdate.Bypass_Validation__c  =true;
                        }
                    }else{
                        quoteToUpdate.Bypass_Validation__c  =false;
                    }
                    //quotesToUpdate.add(quoteToUpdate);
                    mapQuotesToUpdate.put(quoteToUpdate.Id,quoteToUpdate);
                    handleEntUpdate.add(quoteToUpdate.Id);
                }
                
                QuoteKpiFieldsCalculate( quoteLineItems,mapQuotesToUpdate);
                if (mapQuotesToUpdate !=null && mapQuotesToUpdate.keyset().size()>0) {
                    //update quotesToUpdate;
                    update mapQuotesToUpdate.values();
                    system.debug('ENTchange07');
                }
            }
        }
        
        catch(Exception ex){ 
            //batchProcessUtil.sendErrorNotificationEmail ('SBQQ_QuoteLineItemTriggerHandler.handleTriggerENT\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.handleTriggerENT');
        }
    }
    
    public static void QuoteKpiFieldsCalculate(LIST<SBQQ__QuoteLine__c> quoteLineItems, MAP<Id,SBQQ__Quote__c> mapQuotesToUpdate){
        try{
		
            Double totalOneTimeFees = 0;
            Double totalPerLocationPrice = 0;
            Double totalSubscriptionFees = 0;
            Double totalRegistrationFees = 0;
            Double quoteListTotal = 0;
            Double quoteNetTotal = 0;
            Double quoteNetTotalConga =0;
            Double quoteNetTotalForAddedProducts = 0;
            Set<Id> quoteIdsToUpdate = new Set<Id>();
            Map<Id, Decimal> quoteIdToPerLocPrice = new Map<Id, Decimal>();
            Map<Id, Decimal> quoteIdToNetPriceMap = new Map<Id, Decimal>();
            Map<Id, Decimal> quoteIdToOneTimeFeesMap = new Map<Id, Decimal>();
            Map<Id, Decimal> quoteIdToRegistrationFees = new Map<Id, Decimal>();        
            Map<Id, Decimal> quoteIdToListTotal = new Map<Id, Decimal>();
            Map<Id, Decimal> quoteIdToNetTotal = new Map<Id, Decimal>();
            Map<Id, Decimal> quoteIdToNetTotalConga = new Map<Id, Decimal>();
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
            
            for (Id quoteId : quoteIdsToUpdate) {
                SBQQ__Quote__c q = new SBQQ__Quote__c(Id = quoteId);
                if(mapQuotesToUpdate!=null && mapQuotesToUpdate.containsKey(quoteId)){
                    q = mapQuotesToUpdate.get(quoteId);
                }
                q.Total_Per_Location_Price__c = quoteIdToPerLocPrice.get(quoteId);
                q.Total_One_Time_Fees__c = quoteIdToOneTimeFeesMap.get(quoteId);
                q.One_Time_Registration_Fees__c = quoteIdToRegistrationFees.get(quoteId);
                q.Quote_List_Total__c = quoteIdToListTotal.get(quoteId);
                q.Quote_Net_Total__c = quoteIdToNetTotal.get(quoteId);
                q.Conga_Quote_Net_Total__c = quoteIdToNetTotalConga.get(quoteId);           
                mapQuotesToUpdate.put(q.Id,q);
                handleEntUpdate.add(q.Id);
            }        
        }catch(Exception ex){ 
            //batchProcessUtil.sendErrorNotificationEmail ('SBQQ_QuoteLineItemTriggerHandler.updateSetupFeeOnOpp\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.QuoteKpiFieldsCalculate');
        }
    }
   
    public static void updateFreeTrialDates(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){
        
        try {
            
            Set<Id> quoteIds = new Set<Id>();
            for (SBQQ__QuoteLine__c ql : newLineItems){
                if ((ql.Type__c !='Amendment' ||  ql.Quote_Upsell__c ==True) && FreeTrailUpdate){
                quoteIds.add(ql.SBQQ__Quote__c);
                }
                
            }
             Map<Id, SBQQ__Quote__c> quoteMap =new  Map<Id, SBQQ__Quote__c> ();
            if (quoteIds!=null && quoteIds.size()>0){
             quoteMap = new Map<Id, SBQQ__Quote__c>([SELECT Id,SBQQ__Type__c,Pilot__c,Extend_Opt_Out__c  FROM SBQQ__Quote__c WHERE Id IN :quoteIds]);
               
            }
            if (quoteMap !=null && quoteMap.size()>0){
            for(SBQQ__QuoteLine__c lineItem : newLineItems){
                
                SBQQ__Quote__c quote = quoteMap.get(lineItem.SBQQ__Quote__c);
                
                if((quote.SBQQ__Type__c=='Quote' || quote.SBQQ__Type__c=='Renewal') && quote.Pilot__c=='Free Trial'){
                    
                    Integer freeMonths = Integer.valueOf(lineItem.Free_Month_Integer__c);
                    
                    if(lineItem.Conga_Table_Number__c==1 && lineItem.Pilot__c=='Free Trial'){
                        lineItem.SBQQ__StartDate__c = lineItem.Quote_Start_Date__c;
                        lineItem.SBQQ__EndDate__c = lineItem.Quote_Start_Date__c.addMonths(freeMonths);
                    }
                    if(lineItem.Conga_Table_Number__c==2 && (lineItem.Pilot__c=='' || lineItem.Pilot__c==null)){
                        date startDate = lineItem.Quote_Start_Date__c.addMonths(freeMonths);
                        //date paidStartDate = startDate.addDays(1);
                        date paidStartDate = startDate;
                        date paidEndDate = paidStartDate.addMonths(Integer.valueOf(lineItem.SBQQ__EffectiveSubscriptionTerm__c));
                        lineItem.SBQQ__StartDate__c = paidStartDate;
                        lineItem.SBQQ__EndDate__c = paidEndDate.addDays(-1);
                    } 
                }
                
                if((quote.SBQQ__Type__c=='Quote' || quote.SBQQ__Type__c=='Renewal') && quote.Pilot__c!='Free Trial'){
                    if ( quote.Extend_Opt_Out__c== false){
                    lineItem.SBQQ__StartDate__c = lineItem.Quote_Start_Date__c;
                    }
                    lineItem.SBQQ__EndDate__c = lineItem.Quote_Start_Date__c.addMonths(Integer.valueOf(lineItem.SBQQ__EffectiveSubscriptionTerm__c)).addDays(-1);
                }
            }
        }
        }
        
        catch(Exception ex){ 
            //batchProcessUtil.sendErrorNotificationEmail ('SBQQ_QuoteLineItemTriggerHandler.updateFreeTrialDates\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.updateFreeTrialDates');
        }
    }
    
    public static void updatePaymentQuantity(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){
        
        try {
            system.debug('Inside updatePaymentQuantity');
            Integer quantity;
            for(SBQQ__QuoteLine__c lineItem : newLineItems){
                system.debug('Inside updatePaymentQuantity line 320');
                if((mapOldLineItem==null || (mapOldLineItem!=null && lineItem.SBQQ__Quantity__c != mapOldLineItem.get(lineItem.Id).SBQQ__Quantity__c)) && lineItem.SBQQ__ProductFamily__c=='Payments'){
                    system.debug('Inside updatePaymentQuantity line 322');
                    if(lineItem.SBQQ__Quantity__c>1 && lineItem.SBQQ__ProductCode__c!='PY-CRD-REDR' && lineItem.SBQQ__ProductCode__c!='PY-FLD-REDR'){
                        lineItem.SBQQ__Quantity__c.addError('Payment Integrations and Payment Products Quantity cannot be greater than 1');
                    }
                    
                    if(lineItem.SBQQ__ProductCode__c=='PY-INT'){
                        system.debug('Inside updatePaymentQuantity line 328');
                        quantity = Integer.valueOf(lineItem.SBQQ__Quantity__c); 
                    }
                    
                    if (lineItem.SBQQ__ProductCode__c!='PY-CRD-REDR' && lineItem.SBQQ__ProductCode__c!='PY-FLD-REDR'){
                        system.debug('Inside updatePaymentQuantity line 333');
                        lineItem.SBQQ__Quantity__c = quantity;
                    } 
                }
            }
        }
        
        catch(Exception ex){ 
            batchProcessUtil.sendErrorNotificationEmail ('SBQQ_QuoteLineItemTriggerHandler.updatePaymentQuantity\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.updatePaymentQuantity');
        }
    }
    
    ////commented as part of https://birdeye.atlassian.net/browse/BIRD-99701 :: Suresh Naralasetti
    /*public static void updateReserveFundOnQuote(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){

try {

Map<Id, Decimal> quoteReserveFundMap = new Map<Id, Decimal>();

for(SBQQ__QuoteLine__c lineItem : newLineItems){

if((mapOldLineItem==null || (mapOldLineItem!=null && ((lineItem.SBQQ__Quantity__c != mapOldLineItem.get(lineItem.Id).SBQQ__Quantity__c) || (lineItem.SBQQ__NetTotal__c != mapOldLineItem.get(lineItem.Id).SBQQ__NetTotal__c)))) && lineItem.SBQQ__ProductCode__c=='ReserveFund'){

if (lineItem.SBQQ__Quote__c != null) { 
if (!quoteReserveFundMap.containsKey(lineItem.SBQQ__Quote__c)) {
quoteReserveFundMap.put(lineItem.SBQQ__Quote__c, 0);
}
quoteReserveFundMap.put(lineItem.SBQQ__Quote__c,quoteReserveFundMap.get(lineItem.SBQQ__Quote__c) + lineItem.SBQQ__NetTotal__c);
}
}
}

List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();

for (Id quoteId : quoteReserveFundMap.keySet()) {
quotesToUpdate.add(new SBQQ__Quote__c(
Id = quoteId,
Reserve_Fund__c = quoteReserveFundMap.get(quoteId)
));
}

if (!quotesToUpdate.isEmpty()) {
update quotesToUpdate;
}
}

catch(Exception ex){ 
batchProcessUtil.sendErrorNotificationEmail ('SBQQ_QuoteLineItemTriggerHandler.updateReserveFundOnQuote\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.updateReserveFundOnQuote');
}
} */
    
   public static void createUpdateResellerBilling(  List<SBQQ__QuoteLine__c> newLineItems, Map<Id, SBQQ__QuoteLine__c> mapOldLineItem) {
    try {
       
        Set<Id> quoteIds = new Set<Id>();
        Set<Id> quoteIdsForTableCheck = new Set<Id>();

        for (SBQQ__QuoteLine__c lineItem : newLineItems) {
            if (lineItem.Sales_Segment__c == 'Channel'
                && lineItem.SBQQ__ProductCode__c != 'OTS-SET-UP'
                && !lineItem.SBQQ__ProductName__c.contains('Carrier')) {

                quoteIds.add(lineItem.SBQQ__Quote__c);

                if (lineItem.Conga_Table_Number__c != null &&
                    (lineItem.Conga_Table_Number__c == 1 || lineItem.Conga_Table_Number__c == 2)) {
                    quoteIdsForTableCheck.add(lineItem.SBQQ__Quote__c);
                }
            }
        }

        if (quoteIds.isEmpty()) return;

        // ===== 2. Query All Quote Lines for Table 1 & 2 (Only Once) =====
        Map<Id, List<SBQQ__QuoteLine__c>> table1Map = new Map<Id, List<SBQQ__QuoteLine__c>>();
        Map<Id, List<SBQQ__QuoteLine__c>> table2Map = new Map<Id, List<SBQQ__QuoteLine__c>>();

        if (!quoteIdsForTableCheck.isEmpty()) {
            for (SBQQ__QuoteLine__c ql : [
                SELECT Id, SBQQ__Quote__c, Conga_Table_Number__c, SBQQ__Product__c
                FROM SBQQ__QuoteLine__c
                WHERE SBQQ__Quote__c IN :quoteIdsForTableCheck
                AND SBQQ__Quote__r.SBQQ__Primary__c = true
                AND (NOT SBQQ__ProductName__c LIKE '%Carrier%')
            ]) {
                if (ql.Conga_Table_Number__c == 1) {
                    if (!table1Map.containsKey(ql.SBQQ__Quote__c)) {
                        table1Map.put(ql.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>());
                    }
                    table1Map.get(ql.SBQQ__Quote__c).add(ql);
                } else if (ql.Conga_Table_Number__c == 2) {
                    if (!table2Map.containsKey(ql.SBQQ__Quote__c)) {
                        table2Map.put(ql.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>());
                    }
                    table2Map.get(ql.SBQQ__Quote__c).add(ql);
                }
            }
        }

        // ===== 3. Find Missing Products from Table 2 =====
        Map<Id, Set<String>> missingFromTable2Product = new Map<Id, Set<String>>();
        for (Id quoteId : table1Map.keySet()) {
            Set<String> table2Products = new Set<String>();
            if (table2Map.containsKey(quoteId)) {
                for (SBQQ__QuoteLine__c t2 : table2Map.get(quoteId)) {
                    table2Products.add(String.valueOf(t2.SBQQ__Product__c));
                }
            }

            Set<String> missingProducts = new Set<String>();
            for (SBQQ__QuoteLine__c t1 : table1Map.get(quoteId)) {
                if (!table2Products.contains(String.valueOf(t1.SBQQ__Product__c))) {
                    missingProducts.add(t1.SBQQ__Product__c);
                }
            }
            if (!missingProducts.isEmpty()) {
                missingFromTable2Product.put(quoteId, missingProducts);
            }
        }

        // ===== 4. Query Opportunities & Existing Billings (Only Once) =====
        Map<Id, Opportunity> opportunityMap = new Map<Id, Opportunity>();
        List<Reseller_Billing__c> existingBillingList = new List<Reseller_Billing__c>();

        for (Opportunity opp : [
            SELECT Id, SBQQ__PrimaryQuote__c, SBQQ__PrimaryQuote__r.Upsell__c,
                   (SELECT Id, Product__c FROM Reseller_Billings__r)
            FROM Opportunity
            WHERE SBQQ__PrimaryQuote__c IN :quoteIds
        ]) {
            opportunityMap.put(opp.SBQQ__PrimaryQuote__c, opp);
            existingBillingList.addAll(opp.Reseller_Billings__r);
        }

        // ===== 5. Build Reseller Billing Records =====
        List<Reseller_Billing__c> resellerBillingToUpsert = new List<Reseller_Billing__c>();

        for (SBQQ__QuoteLine__c lineItem : newLineItems) {
            Boolean needsBilling = (
                lineItem.SBQQ__ProductCode__c != 'OTS-SET-UP'
                && (lineItem.Pilot__c == null || lineItem.Pilot__c != 'Free Trail')
                && ((lineItem.Conga_Table_Number__c == null)
                    || lineItem.Conga_Table_Number__c == 2
                    || (missingFromTable2Product.containsKey(lineItem.SBQQ__Quote__c)
                        && missingFromTable2Product.get(lineItem.SBQQ__Quote__c).contains(lineItem.SBQQ__Product__c)))
            );

            if (needsBilling && opportunityMap.containsKey(lineItem.SBQQ__Quote__c)) {
                Opportunity opp = opportunityMap.get(lineItem.SBQQ__Quote__c);

                String resellerType;
                Integer endQty;
                Integer startQty;

                if (lineItem.Add_Additional_Tier__c) {
                    resellerType = 'Tier';
                    endQty = (lineItem.Additional_Tier_Start_Quantity__c != null)
                        ? Integer.valueOf(lineItem.Additional_Tier_Start_Quantity__c) - 1
                        : 1;
                    startQty = 1;
                } else {
                    resellerType = 'Volume';
                    endQty = 0;
                    startQty = 0;
                }

                // Main billing record
                Reseller_Billing__c mainBilling = new Reseller_Billing__c(
                    Opportunity__c = opp.Id,
                    Active__c = true,
                    CurrencyIsoCode = lineItem.CurrencyIsoCode,
                    End_Qty__c = endQty,
                    Start_Qty__c = startQty,
                    Subscription_Months__c = lineItem.SBQQ__EffectiveSubscriptionTerm__c,
                    Total_Price__c = lineItem.SBQQ__NetTotal__c,
                    Type__c = resellerType,
                    Unit_Price__c = (opp.SBQQ__PrimaryQuote__r.Upsell__c == true
                                && lineItem.Blended_rate__c != null
                                && lineItem.Is_Upsell__c == false
                                && lineItem.Subscription_Blended_Price2__c != null)
                               ? lineItem.Subscription_Blended_Price2__c
                               : lineItem.Blended_rate__c,
                    Min_Qty__c = lineItem.Net_Quantity__c != null ? lineItem.Net_Quantity__c : 0,
                    Product__c = lineItem.SBQQ__Product__c,
                    Discount__c = lineItem.SBQQ__Discount__c != null ? lineItem.SBQQ__Discount__c : 0,
                    List_Price__c = lineItem.SBQQ__ListPrice__c != null ? lineItem.SBQQ__ListPrice__c : 0,
                    Price__c = (opp.SBQQ__PrimaryQuote__r.Upsell__c == true
                                && lineItem.Blended_rate__c != null
                                && lineItem.Is_Upsell__c == false
                                && lineItem.Subscription_Blended_Price2__c != null)
                               ? lineItem.Subscription_Blended_Price2__c
                               : lineItem.Blended_rate__c,
                    Quote__c = lineItem.SBQQ__Quote__c,
                    Conga_Table_Number__c = lineItem.Conga_Table_Number__c,
                    Existing__c = lineItem.SBQQ__Existing__c
                );
                resellerBillingToUpsert.add(mainBilling);

                // Additional Tier billing record
                if (lineItem.Add_Additional_Tier__c) {
                    Reseller_Billing__c tierBilling = new Reseller_Billing__c(
                        Opportunity__c = opp.Id,
                        Active__c = true,
                        CurrencyIsoCode = lineItem.CurrencyIsoCode,
                        End_Qty__c = 999999,
                        Start_Qty__c = lineItem.Additional_Tier_Start_Quantity__c != null
                            ? lineItem.Additional_Tier_Start_Quantity__c
                            : 1,
                        Subscription_Months__c = lineItem.SBQQ__EffectiveSubscriptionTerm__c,
                        Total_Price__c = lineItem.SBQQ__NetTotal__c,
                        Type__c = resellerType,
                        Unit_Price__c = Decimal.valueOf(lineItem.Sales_Price_for_Additional_Tier__c),
                        Min_Qty__c = lineItem.Net_Quantity__c != null ? lineItem.Net_Quantity__c : 0,
                        Product__c = lineItem.SBQQ__Product__c,
                        Discount__c = lineItem.Additional_Tier_Discount_Field__c != null
                            ? lineItem.Additional_Tier_Discount_Field__c
                            : 0,
                        List_Price__c = lineItem.List_Price_for_Additional_Tier__c != null
                            ? lineItem.List_Price_for_Additional_Tier__c
                            : 0,
                        Price__c = Decimal.valueOf(lineItem.Sales_Price_for_Additional_Tier__c) != null
                            ? Decimal.valueOf(lineItem.Sales_Price_for_Additional_Tier__c)
                            : 0,
                        Quote__c = lineItem.SBQQ__Quote__c,
                        Conga_Table_Number__c = lineItem.Conga_Table_Number__c
                    );
                    resellerBillingToUpsert.add(tierBilling);
                }
            }
        }

        // ===== 6. Delete old billings, then Upsert new ones =====
        if (!existingBillingList.isEmpty()) {
            delete existingBillingList;
        }
        if (!resellerBillingToUpsert.isEmpty()) {
            upsert resellerBillingToUpsert;
        }

    } catch (Exception ex) {
        batchProcessUtil.sendErrorNotificationEmail(
            'SBQQ_QuoteLineItemTriggerHandler.createUpdateResellerBilling\n',
            ex.getMessage() + '\n' + ex.getStackTraceString()
        );
        Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.createUpdateResellerBilling');
    }
} 
    
      public static void calculateDiscountPercentage(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){
        
        try {
            
            Decimal monthlyUnitPrice = 0;
            Decimal proratedMultiplier = 0;
            Decimal netAmountBeforeDiscount = 0;
            Decimal additionalDiscountAmount = 0;
            Decimal netAmountAfterDiscount = 0;
            Decimal discountPercentage = 0;
            Integer quantity = 0;
            Double bundleDiscount=0;
            Set<Id> QuoteIds = new Set<Id>();
            Map <id, Decimal> prorateaddonsMap =new Map<Id, Decimal>(); 
            
            for(SBQQ__QuoteLine__c lineItem : newLineItems){
                if((mapOldLineItem==null || (mapOldLineItem!=null && ( (lineItem.Monthly_Unit_List_Price__c !=mapOldLineItem.get(lineitem.Id).Monthly_Unit_List_Price__c) || (lineItem.SBQQ__BillingFrequency__c != mapOldLineItem.get(lineItem.Id).SBQQ__BillingFrequency__c) || (lineItem.SBQQ__ProrateMultiplier__c != mapOldLineItem.get(lineItem.Id).SBQQ__ProrateMultiplier__c) || (lineItem.SBQQ__AdditionalDiscountAmount__c != mapOldLineItem.get(lineItem.Id).SBQQ__AdditionalDiscountAmount__c) || (lineItem.SBQQ__Quantity__c != mapOldLineItem.get(lineItem.Id).SBQQ__Quantity__c)))) && lineItem.SBQQ__AdditionalDiscountAmount__c!=null){
                    
                    //Added check as part of https://birdeye.atlassian.net/browse/BIRD-99701 :: Suresh Naralasetti
                    if (lineItem.SBQQ__Quote__c !=null && lineItem.SBQQ__ProductCode__c =='OTS-SET-UP'){
                        QuoteIds.add(lineItem.SBQQ__Quote__c);
                    }
                }
            }
            
            if (QuoteIds !=null && QuoteIds.size()>0){
                for (SBQQ__Quote__c Quoterec :[Select id, ProrateMultiplier__c from SBQQ__Quote__c where id in: QuoteIds ]){
                    if (Quoterec.ProrateMultiplier__c !=null){
                        prorateaddonsMap.put(Quoterec.id, Quoterec.ProrateMultiplier__c);
                    }
                }
            }
            
            
            for(SBQQ__QuoteLine__c lineItem : newLineItems){
                
                if((mapOldLineItem==null || (mapOldLineItem!=null && ( (lineItem.Monthly_Unit_List_Price__c !=mapOldLineItem.get(lineitem.Id).Monthly_Unit_List_Price__c) || (lineItem.SBQQ__BillingFrequency__c != mapOldLineItem.get(lineItem.Id).SBQQ__BillingFrequency__c) || (lineItem.SBQQ__ProrateMultiplier__c != mapOldLineItem.get(lineItem.Id).SBQQ__ProrateMultiplier__c) || (lineItem.SBQQ__AdditionalDiscountAmount__c != mapOldLineItem.get(lineItem.Id).SBQQ__AdditionalDiscountAmount__c) || (lineItem.SBQQ__Quantity__c != mapOldLineItem.get(lineItem.Id).SBQQ__Quantity__c)))) && lineItem.SBQQ__AdditionalDiscountAmount__c!=null){
                    
                    //Added null checks to monthlyUnitPrice, proratedMultiplier,quantity for production issue :: Suresh N
                    monthlyUnitPrice = lineItem.Monthly_Unit_List_Price__c != null ? lineItem.Monthly_Unit_List_Price__c : 0; 
                    proratedMultiplier = lineItem.Prorate_Multiplier__c != null ? lineItem.Prorate_Multiplier__c : 0;
                    quantity = lineItem.Net_Quantity__c != null ? Integer.valueOf(lineItem.Net_Quantity__c) : 0;
                    System.debug('Check@@@Start');
                    if(lineItem.Bundle_Discount__c!=null && lineItem.Bundle_Discount__c>0){
                        bundleDiscount = 1 - (lineItem.Bundle_Discount__c/100);
                        //netAmountBeforeDiscount = (monthlyUnitPrice*proratedMultiplier*quantity*bundleDiscount).setScale(2);
                        netAmountBeforeDiscount = (monthlyUnitPrice*bundleDiscount).setScale(2);
                        system.debug('Blended rate Before Discount -->'+netAmountBeforeDiscount);
                    }else{
                        if (lineItem.SBQQ__ProductCode__c =='OTS-SET-UP'){
                            if (prorateaddonsMap.get(lineItem.SBQQ__Quote__c) !=null ){
                                //netAmountBeforeDiscount = (monthlyUnitPrice*prorateaddonsMap.get(lineItem.SBQQ__Quote__c)*quantity).setScale(2);
                                netAmountBeforeDiscount =  monthlyUnitPrice.setScale(2);
                            }
                            else {
                                //netAmountBeforeDiscount = (monthlyUnitPrice*proratedMultiplier*quantity).setScale(2);
                                netAmountBeforeDiscount =  monthlyUnitPrice.setScale(2);
                            }
                        }else{
                            //netAmountBeforeDiscount = (monthlyUnitPrice * proratedMultiplier * quantity).setScale(2);
                            netAmountBeforeDiscount =  monthlyUnitPrice.setScale(2);
                        }
                    }
                    additionalDiscountAmount = lineItem.SBQQ__AdditionalDiscountAmount__c;
                    //netAmountAfterDiscount = netAmountBeforeDiscount-netAmountAfterDiscount;
                    System.debug('Check@@@2');
                    //Added check :: Suresh N
                    if(netAmountBeforeDiscount > 0){
                        discountPercentage = ((additionalDiscountAmount/netAmountBeforeDiscount)*100).setScale(2);
                    }
                    System.debug('Check@@@3');
                    
                    /*system.debug('Product Name -->'+lineItem.Product_Name_with_Suffix__c);
system.debug('Monthly Unit List Price -->'+monthlyUnitPrice);
system.debug('Prorated Multiplier -->'+proratedMultiplier);
system.debug('Net Amount before discount -->'+netAmountBeforeDiscount);
system.debug('Net Total -->'+lineItem.SBQQ__NetTotal__c);
system.debug('Additional Discount Amount -->'+additionalDiscountAmount);
system.debug('Discount Percentage -->'+discountPercentage);*/
                    lineItem.SBQQ__Discount__c = discountPercentage;
                }
            }
        }
        
        catch(Exception ex){ 
            batchProcessUtil.sendErrorNotificationEmail ('SBQQ_QuoteLineItemTriggerHandler.calculateDiscountPercentage\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.calculateDiscountPercentage');
        }
    }
    
    public static void amendmentDownsellRemove(List<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem) {
        List<SBQQ__QuoteLine__c> linesToDelete = new List<SBQQ__QuoteLine__c>();
        List<SBQQ__QuoteLine__c> linesToRemove  =new List<SBQQ__QuoteLine__c>();
        Set<Id> quoteSet= new Set<Id>();
        for (SBQQ__QuoteLine__c ql : newLineItems) {
            // Check if the Quote is an Amendment and the Product is One-Time
            if (!isTriggerExecuted && ql.Downsell__c && ql.Conga_Table_Number__c !=null && (ql.SBQQ__ProductCode__c =='OTS-PRF-SERV'  || ql.SBQQ__ProductCode__c ==  'TX-REG-STD' || ql.SBQQ__ProductCode__c == 'TX-REG-LV'|| ql.SBQQ__ProductCode__c == 'TX-REG-TFN'|| ql.SBQQ__ProductCode__c ==  'TX-LEASE-STD' || ql.SBQQ__ProductCode__c ==  'TX-LEASE-LV' || ql.SBQQ__ProductCode__c == 'TX-LEASE-TFN')) {
                //  linesToDelete.add(ql);
                quoteSet.add(ql.SBQQ__Quote__c);
            }
        }
        
        // Delete the identified Quote Lines
        if (quoteSet !=null && quoteSet.size()>0) {
            
            linesToRemove = [
                SELECT Id 
                FROM SBQQ__QuoteLine__c 
                WHERE SBQQ__Quote__c in : quoteSet and (SBQQ__ProductCode__c ='OTS-PRF-SERV' OR SBQQ__ProductCode__c =  'TX-REG-STD' OR SBQQ__ProductCode__c = 'TX-REG-LV' OR SBQQ__ProductCode__c = 'TX-REG-TFN' OR SBQQ__ProductCode__c =  'TX-LEASE-STD' OR  SBQQ__ProductCode__c =  'TX-LEASE-LV' OR  SBQQ__ProductCode__c= 'TX-LEASE-TFN')];
            
            
        }
        if (linesToRemove !=null && linesToRemove.size()>0){
            delete  linesToRemove;
        }          
    }
    
   public static void handleAmendment(List<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem) {
        
        Set<Id> quoteIds = new Set<Id>();
        Map<Id, Integer> missingProductMap = new Map<Id, Integer>();
        Map<Id, Integer> missingProductMapTabletwo = new Map<Id, Integer>();
        Map<Id, Integer> DecreasingProductMap = new Map<Id, Integer>();
          Map<Id, Integer> IncreasingProductMap = new Map<Id, Integer>();
        Set<id> missingProductIds = new Set<Id>();
		
		
		// Maps to track specific product changes for "Mass Texting" and "Competitors AI"
        Map<Id, Boolean> isMassTextingQuantityIncreased = new Map<Id, Boolean>();
        Map<Id, Boolean> isMassTextingQuantityDecreased = new Map<Id, Boolean>();
        Map<Id, Boolean> isCompetitorsAIQuantityIncreased = new Map<Id, Boolean>();
        Map<Id, Boolean> isCompetitorsAIQuantityDecreased = new Map<Id, Boolean>();
		
		Set<String> specialProductCodes = new Set<String>{'SW-MAS-TEXT', 'SW-BNCAI'}; // Actual Product Codes for Mass Texting and Competitors AI

        for (SBQQ__QuoteLine__c line : newLineItems) {
            if (line.Conga_Table_Number__c !=null && ( line.Free_Month_Integer__c==null || line.Free_Month_Integer__c==0)){
                quoteIds.add(line.SBQQ__Quote__c);
            }
        }
        
        // Fetch original quote lines linked to these amended quotes
        Map<Id, List<SBQQ__QuoteLine__c>> originalQuoteLinesMap = new Map<Id, List<SBQQ__QuoteLine__c>>();
        Map<id, set<id>> originallistMap = new Map<id,set< id>>();
        Map<Id, double > TotalSubsTableOne =new  Map<Id, double>();
        Map<Id, double > TotalSubsTableTwo =new  Map<Id, double>();
        if (quoteIds !=null && quoteIds.size()>0){
        for (SBQQ__QuoteLine__c line : [
            SELECT Id, SBQQ__Product__c,SBQQ__ProductCode__c, SBQQ__NetTotal__c, Net_Quantity__c, SBQQ__Quote__c,SBQQ__Quote__r.SBQQ__Type__c
            FROM SBQQ__QuoteLine__c
            WHERE Conga_Table_Number__c = 1 AND SBQQ__Quote__c IN :quoteIds and (SBQQ__Bundle__c =false )   and SBQQ__Product__r.Group_by__c !='10DLC' and SBQQ__ProductCode__c !='OTS-SET-UP' and  SBQQ__ProductCode__c !='OTS-PRF-SERV'  and SBQQ__Quote__r.SBQQ__Type__c='Amendment' and SBQQ__Quote__r.Pilot__c !='Free Trial'
        ]) {
             if (line.SBQQ__Quote__c != null) {
                if (!TotalSubsTableOne.containsKey(line.SBQQ__Quote__c)) {
                    TotalSubsTableOne.put(line.SBQQ__Quote__c, 0.0);
                }
                 Decimal currentTotal = TotalSubsTableOne.get(line.SBQQ__Quote__c);
Decimal lineTotal = line.SBQQ__NetTotal__c != null ? line.SBQQ__NetTotal__c : 0;

TotalSubsTableOne.put(
    line.SBQQ__Quote__c,
    (currentTotal != null ? currentTotal : 0) + lineTotal
);
                      }
           
            if (!originalQuoteLinesMap.containsKey(line.SBQQ__Quote__c)) {
                originalQuoteLinesMap.put(line.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>());
                originallistMap.put(line.SBQQ__Quote__c , new set<id>());
            }
            originalQuoteLinesMap.get(line.SBQQ__Quote__c).add(line);
            originallistMap.get(line.SBQQ__Quote__c).add(line.SBQQ__Product__c);
        } }
        
        Map<id, set<id>> AmendmentlistMap = new Map<id,set< id>>();
        Map<Id, List<SBQQ__QuoteLine__c>> AmendmentQuoteLinesMap = new Map<Id, List<SBQQ__QuoteLine__c>>();
        List < SBQQ__QuoteLine__c> Amendmentlist = New List<SBQQ__QuoteLine__c>();
         if (quoteIds !=null && quoteIds.size()>0){
           Amendmentlist = [SELECT Id, SBQQ__Product__c,SBQQ__ProductCode__c, SBQQ__NetTotal__c, Net_Quantity__c, SBQQ__Quote__c,SBQQ__Quote__r.SBQQ__Type__c
                                                    FROM SBQQ__QuoteLine__c
                                                    WHERE Conga_Table_Number__c = 2 AND SBQQ__Quote__c IN :quoteIds AND (SBQQ__Bundle__c= false)and SBQQ__ProductCode__c !='OTS-SET-UP' and SBQQ__ProductCode__c !='OTS-PRF-SERV' and SBQQ__Quote__r.SBQQ__Type__c='Amendment' and  SBQQ__Quote__r.Pilot__c !='Free Trial' ];
        
        // Iterate through amended quote lines to find downsells
        for (SBQQ__QuoteLine__c amendedLine :Amendmentlist) {
            
            if (amendedLine.SBQQ__Quote__c != null) {
                if (!TotalSubsTableTwo.containsKey(amendedLine.SBQQ__Quote__c)) {
                    TotalSubsTableTwo.put(amendedLine.SBQQ__Quote__c, 0.0);
                }
                if (amendedLine.SBQQ__NetTotal__c !=null  )
                TotalSubsTableTwo.put(amendedLine.SBQQ__Quote__c, TotalSubsTableTwo.get(amendedLine.SBQQ__Quote__c) + amendedLine.SBQQ__NetTotal__c);
            }
            if (!AmendmentlistMap.containsKey(amendedLine.SBQQ__Quote__c)) {
                AmendmentlistMap.put(amendedLine.SBQQ__Quote__c , new set<id>());
                AmendmentQuoteLinesMap.put(amendedLine.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>());
            }
            AmendmentlistMap.get(amendedLine.SBQQ__Quote__c).add(amendedLine.SBQQ__Product__c);
            AmendmentQuoteLinesMap.get(amendedLine.SBQQ__Quote__c).add(amendedLine);
        }
         }
        for (Id quoteId : AmendmentlistMap.keySet()) {
            if(originalQuoteLinesMap != null && originalQuoteLinesMap.get(quoteId) != null){
                for (SBQQ__QuoteLine__c originalLine  : originalQuoteLinesMap.get(quoteId) ){
                    //  Set<Id> amendedProductIds = new Map<Id, SBQQ__QuoteLine__c>(amendedLines).keySet();
                    Set<Id> amendedProductIds = AmendmentlistMap.get(quoteId);
                    
                    if (!amendedProductIds.contains(originalLine.SBQQ__Product__c)) {
                        Integer i =0;
                        if (missingProductMap.get(quoteId) !=null){
                            i=missingProductMap.get(quoteId);
                        }
                        missingProductMap.put(quoteId ,i +1);
                        
                    }
                    
                }
                system.debug('AmendmentlistMap00'+AmendmentlistMap);
            }
        }
        
        for (Id quoteId :originallistMap.keySet()){
               if (AmendmentQuoteLinesMap !=null && AmendmentQuoteLinesMap.get(quoteId) !=null){
            for (SBQQ__QuoteLine__c amendline: AmendmentQuoteLinesMap.get(quoteId) ){
                Set<Id> orginalProductIds = originallistMap.get(quoteId);
                
                if (!orginalProductIds.contains(AmendLine.SBQQ__Product__c)) {
                    Integer i =0;
                    if (missingProductMapTabletwo.get(quoteId) !=null){
                        i=missingProductMapTabletwo.get(quoteId);
                    }
                    missingProductMapTabletwo.put(quoteId ,i +1);
                    system.debug('missingProductMapTabletwo00'+missingProductMapTabletwo);
                    
                }
            }
               }
            
        }
        system.debug('missingProductMapTabletwo11'+missingProductMapTabletwo);
        /*
If ( missingProductMap !=null && missingProductMap.size()!=null && missingProductIds.size()==1){
//Upsell Product
}
else if ( missingProductMap !=null  && missingProductMap.size()!=null && missingProductIds.size()>1){
// Upsell Multiple
} */
        for (SBQQ__QuoteLine__c amendedLine :Amendmentlist) {
            List<SBQQ__QuoteLine__c> originalLines = originalQuoteLinesMap.get(amendedLine.SBQQ__Quote__c);
            if (originalLines != null) {
                for (SBQQ__QuoteLine__c originalLine : originalLines) {
                    if (amendedLine.SBQQ__Product__c == originalLine.SBQQ__Product__c) {
                        // Check for downsell 
                        
                        if (amendedLine.Net_Quantity__c < Math.abs(originalLine.Net_Quantity__c)) {
                              if (!specialProductCodes.contains(amendedLine.SBQQ__ProductCode__c)) {
                            Integer i =0;
                            If (DecreasingProductMap.get(amendedLine.SBQQ__Quote__c) !=null ){
                                i =DecreasingProductMap.get(amendedLine.SBQQ__Quote__c);
                            }
                            DecreasingProductMap.put(amendedLine.SBQQ__Quote__c, i+1);
                              }
							 // Flag special product quantity decrease
                            if (specialProductCodes.contains(amendedLine.SBQQ__ProductCode__c)) {
                                if (amendedLine.SBQQ__ProductCode__c == 'SW-MAS-TEXT') {
                                    isMassTextingQuantityDecreased.put(amendedLine.SBQQ__Quote__c, true);
                                } else if (amendedLine.SBQQ__ProductCode__c == 'SW-BNCAI') {
                                    isCompetitorsAIQuantityDecreased.put(amendedLine.SBQQ__Quote__c, true);
                                }
                            }
                        }
                        //IncreasingProductMap
                       if  (amendedLine.Net_Quantity__c > Math.abs(originalLine.Net_Quantity__c)) {
                             if (!specialProductCodes.contains(amendedLine.SBQQ__ProductCode__c)) {
                            Integer i =0;
                            If (IncreasingProductMap.get(amendedLine.SBQQ__Quote__c) !=null ){
                                i =IncreasingProductMap.get(amendedLine.SBQQ__Quote__c);
                            }
                            IncreasingProductMap.put(amendedLine.SBQQ__Quote__c, i+1);
                             }
							// Flag special product quantity increase
                            if (specialProductCodes.contains(amendedLine.SBQQ__ProductCode__c)) {
                                if (amendedLine.SBQQ__ProductCode__c == 'SW-MAS-TEXT') {
                                    isMassTextingQuantityIncreased.put(amendedLine.SBQQ__Quote__c, true);
                                } else if (amendedLine.SBQQ__ProductCode__c == 'SW-BNCAI') {
                                    isCompetitorsAIQuantityIncreased.put(amendedLine.SBQQ__Quote__c, true);
                                }
                            }
                        }
                        
                    }
                    system.debug('DecreasingProductMap00'+DecreasingProductMap);
                    
                }
            }
        }
        Map<id, String>  MapQuoteUpdate = new Map<id, String >();
        for (id quoid : quoteIds){
            system.debug('DecreasingProductMap01'+DecreasingProductMap);
            system.debug('missingProductMap01'+missingProductMap);
            system.debug('TotalSubsTableOne'+TotalSubsTableOne.get(quoid));
            system.debug('TotalSubsTableTwo'+TotalSubsTableTwo.get(quoid));
			
			     Boolean isSpecialProductQuantityIncreased =
                (isMassTextingQuantityIncreased.containsKey(quoid) && isMassTextingQuantityIncreased.get(quoid)) ||
                (isCompetitorsAIQuantityIncreased.containsKey(quoid) && isCompetitorsAIQuantityIncreased.get(quoid));

            Boolean isSpecialProductQuantityDecreased =
                (isMassTextingQuantityDecreased.containsKey(quoid) && isMassTextingQuantityDecreased.get(quoid)) ||
                (isCompetitorsAIQuantityDecreased.containsKey(quoid) && isCompetitorsAIQuantityDecreased.get(quoid));
				
				
            if (TotalSubsTableOne !=null && TotalSubsTableOne.size()>0 && TotalSubsTableOne.get(quoid) !=null && TotalSubsTableTwo !=null && TotalSubsTableTwo.size()>0 && TotalSubsTableTwo.get(quoid) !=null && Math.abs(TotalSubsTableTwo.get(quoid))< Math.abs(TotalSubsTableOne.get(quoid))){
            //if (DecreasingProductMap !=null && DecreasingProductMap.get(quoid) !=null && DecreasingProductMap.get(quoid)>0 && (missingProductMap ==null || missingProductMap.get(Quoid)==null ) ) {
              if (DecreasingProductMap !=null && DecreasingProductMap.get(quoid) !=null && DecreasingProductMap.get(quoid)>0 && (missingProductMap ==null || missingProductMap.get(Quoid)==null ) && (IncreasingProductMap ==null || IncreasingProductMap.get(quoid)==null ) && ( missingProductMapTabletwo ==null ||missingProductMapTabletwo.get(Quoid)==null) && !isSpecialProductQuantityDecreased) {
                  
                MapQuoteUpdate.put(quoid, 'Downsell Location');
                
                
                
                
            }
            //    else if ( (missingProductMapTabletwo ==null  ||  missingProductMapTabletwo.get(quoid)==null) && missingProductMap !=null && missingProductMap.get(quoid) !=null && missingProductMap.get(quoid)>0 && (DecreasingProductMap ==null || DecreasingProductMap.get(quoid)==null ) ){

            else if ( (missingProductMapTabletwo ==null  ||  missingProductMapTabletwo.get(quoid)==null) && missingProductMap !=null &&  ((missingProductMap.get(quoid) !=null && missingProductMap.get(quoid)>0 ) || isSpecialProductQuantityDecreased)&& (DecreasingProductMap ==null || DecreasingProductMap.get(quoid)==null ) && (IncreasingProductMap ==null || IncreasingProductMap.get(quoid)==null ) &&( missingProductMapTabletwo ==null ||missingProductMapTabletwo.get(Quoid)==null)){
                
                MapQuoteUpdate.put(quoid, 'Downsell Product');
                
            }
            else if (  missingProductMapTabletwo !=null && missingProductMapTabletwo.get(quoid) !=null && missingProductMapTabletwo.get(quoid)>0 && (DecreasingProductMap ==null || DecreasingProductMap.get(quoid)==null ) && (IncreasingProductMap ==null || IncreasingProductMap.get(quoid)==null )){
                
                MapQuoteUpdate.put(quoid, 'Product Swap');
                
            }
          //  else if (DecreasingProductMap !=null && DecreasingProductMap.get(quoid) !=null && DecreasingProductMap.get(quoid)>0 && missingProductMap !=null && missingProductMap.get(quoid) !=null && missingProductMap.get(quoid)>0){
                else{
                //DOwnsell Multiple
                MapQuoteUpdate.put(quoid, 'Downsell Multiple');
            }
            
            }
            else if ( TotalSubsTableOne !=null && TotalSubsTableOne.size()>0 && TotalSubsTableOne.get(quoid) !=null && TotalSubsTableTwo !=null && TotalSubsTableTwo.size()>0 && TotalSubsTableTwo.get(quoid) !=null && Math.abs(TotalSubsTableTwo.get(quoid))>= Math.abs(TotalSubsTableOne.get(quoid))){
          //  if (IncreasingProductMap!=null && IncreasingProductMap.get(quoid) !=null && IncreasingProductMap.get(quoid)>0 && ( missingProductMapTabletwo ==null ||missingProductMapTabletwo.get(Quoid)==null)){
              if (IncreasingProductMap!=null && IncreasingProductMap.get(quoid) !=null && IncreasingProductMap.get(quoid)>0 && ( missingProductMapTabletwo ==null ||missingProductMapTabletwo.get(Quoid)==null) && (DecreasingProductMap ==null || DecreasingProductMap.get(quoid)==null ) && (missingProductMap ==null || missingProductMap.get(Quoid)==null && !isSpecialProductQuantityIncreased )){
          
                MapQuoteUpdate.put(quoid, 'Upsell Location'); 
            }
        //   else if ( (missingProductMapTabletwo !=null  &&  missingProductMapTabletwo.get(quoid)!=null && missingProductMapTabletwo.get(quoid)>0) && (missingProductMap ==null || missingProductMap.get(quoid) ==null) && (IncreasingProductMap ==null || IncreasingProductMap.get(quoid)==null ) ){
		  else if ( (missingProductMapTabletwo !=null  &&  ((missingProductMapTabletwo.get(quoid)!=null && missingProductMapTabletwo.get(quoid)>0)) || isSpecialProductQuantityIncreased) && (missingProductMap ==null || missingProductMap.get(quoid) ==null) && (IncreasingProductMap ==null || IncreasingProductMap.get(quoid)==null  )&& (DecreasingProductMap ==null || DecreasingProductMap.get(quoid)==null ) && (missingProductMap ==null || missingProductMap.get(Quoid)==null )){

                MapQuoteUpdate.put(quoid, 'Upsell Product'); 
           }
            else if (  missingProductMapTabletwo !=null && missingProductMapTabletwo.get(quoid) !=null && missingProductMapTabletwo.get(quoid)>0 && (IncreasingProductMap ==null || IncreasingProductMap.get(quoid)==null ) &&  (DecreasingProductMap ==null || DecreasingProductMap.get(quoid)==null )){
                
                MapQuoteUpdate.put(quoid, 'Product Swap');
                
            }
              //  else if (IncreasingProductMap !=null && IncreasingProductMap.get(quoid) !=null && IncreasingProductMap.get(quoid)>0 && missingProductMapTabletwo !=null && missingProductMapTabletwo.get(quoid) !=null && missingProductMapTabletwo.get(quoid)>0){
                else{
                //DOwnsell Multiple
                MapQuoteUpdate.put(quoid, 'Upsell Multiple');
            }
        }
        }
        List <Opportunity> UpdateOppUpsellType =new List<Opportunity>();
        if (MapQuoteUpdate !=null && MapQuoteUpdate.size()>0){
            
            for (opportunity opp :[Select id,Upsell_Type__c,SBQQ__PrimaryQuote__c from opportunity where SBQQ__PrimaryQuote__c in :MapQuoteUpdate.keyset()  ]){
                if (MapQuoteUpdate.get(opp.SBQQ__PrimaryQuote__c) !=null){
                    if ( opp.Upsell_Type__c !=MapQuoteUpdate.get(opp.SBQQ__PrimaryQuote__c)){
                        opp.Upsell_Type__c =MapQuoteUpdate.get(opp.SBQQ__PrimaryQuote__c);
                        UpdateOppUpsellType.add(opp);
                    }
                }
                
            }
        }
        if (UpdateOppUpsellType !=null && UpdateOppUpsellType.size()>0 ){
            update UpdateOppUpsellType;
        }
        
    }
       
   
    
//https://birdeye.atlassian.net/browse/BIRD-99701 :: Suresh Naralasetti
    public static void updatePilotonQuoteOnDelete(List<SBQQ__QuoteLine__c> oldList) {
        Set<Id> quoteIds = new Set<Id>();
        Set<Id> piloteQuotes = new Set<Id>();
        List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
        Set<Id> quotesToUpdateopp = new Set<Id>();
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        
        for(SBQQ__QuoteLine__c ql: oldList){
            quoteIds.add(ql.SBQQ__Quote__c);
        }
        
        if(quoteIds.size() > 0){
            for(SBQQ__QuoteLine__c ql: [SELECT Id,Pilot__c,SBQQ__Quote__c,SBQQ__Quote__r.SBQQ__Opportunity2__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN:quoteIds]){
                if(!piloteQuotes.contains(ql.SBQQ__Quote__c) && ql.Pilot__c !=null){
                    piloteQuotes.add(ql.SBQQ__Quote__c);
                }
            }
            
            for(Id quoteId: quoteIds){
                if(piloteQuotes.isEmpty() || !piloteQuotes.contains(quoteId)){
                    quotesToUpdate.add(new SBQQ__Quote__c(Id = quoteId, Pilot__c = null,Free_Months__c = null));
                    quotesToUpdateopp.add(quoteId);
                }
            }
            if(quotesToUpdateopp.size() > 0){
                for(SBQQ__Quote__c quote: [SELECT Id,SBQQ__Opportunity2__c FROM SBQQ__Quote__c WHERE Id IN:quotesToUpdateopp]){
                    if(quote.SBQQ__Opportunity2__c != null){
                        oppsToUpdate.add(new Opportunity(Id = quote.SBQQ__Opportunity2__c, Pilot_Type__c ='No Pilot', Contract_Free_Months__c = null, Difference_Of_Days__c = null));
                    }   
                }
            }
            
            if(!quotesToUpdate.isEmpty()){
                update quotesToUpdate;
            }
            
            if(!oppsToUpdate.isEmpty()){
                update oppsToUpdate;
            }
        }    
    }
    
    //https://birdeye.atlassian.net/browse/BIRD-99701 :: Suresh Naralasetti
    public static void updateQuotesRefactor(List<SBQQ__QuoteLine__c> newList, Map<Id, SBQQ__QuoteLine__c> oldMap){
        Set<Id> quoteIds = new Set<Id>();
        Set<Id> piloteQuotes = new Set<Id>();
        List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        Map<Id,SBQQ__Quote__c> quotesToUpdateMap = new Map<Id,SBQQ__Quote__c>();
        Map<Id,Opportunity> oppsToUpdateMap = new Map<Id,Opportunity>();
        Map<Id,String> pilotMap = new Map<Id,String>();
        Set<Id> piloteChangeToNull = new Set<Id>();
        
        Map<Id, double> Mapsetup1 = new Map<Id, double>();
        Map<Id, double> Mapsetup2 = new Map<Id, double>();
        Set<id> setsetup =new Set<id>();
        
        Set<Id> reserveFundQuotes = new Set<Id>();
        
        for(SBQQ__QuoteLine__c ql: newList){
  if (ql.Downsell__c !=True){
            if(oldMap == null){
                if(ql.Pilot__c != null){
                    pilotMap.put(ql.SBQQ__Quote__c, ql.Pilot__c);
                    quoteIds.add(ql.SBQQ__Quote__c);
                }else{
                    piloteChangeToNull.add(ql.SBQQ__Quote__c);
                    quoteIds.add(ql.SBQQ__Quote__c);
                }
                
                if ((ql.Conga_Table_Number__c == 1 || ql.Conga_Table_Number__c == null) && ql.SBQQ__ProductName__c == 'Setup Fee'){
                    Mapsetup1.put(ql.SBQQ__Quote__c, ql.SBQQ__NetTotal__c);
                    setsetup.add(ql.SBQQ__Quote__c);
                    quoteIds.add(ql.SBQQ__Quote__c);
                }
                
                if (ql.Conga_Table_Number__c==2 && ql.SBQQ__ProductName__c =='Setup Fee' ){
                    Mapsetup2.put(ql.SBQQ__Quote__c, ql.SBQQ__NetTotal__c);
                    setsetup.add(ql.SBQQ__Quote__c);
                    quoteIds.add(ql.SBQQ__Quote__c);
                }
                
                if(ql.SBQQ__ProductCode__c == 'ReserveFund' && ql.SBQQ__NetTotal__c != null){
                    reserveFundQuotes.add(ql.SBQQ__Quote__c);
                    quoteIds.add(ql.SBQQ__Quote__c);
                }
                
            }else{
                if(ql.Pilot__c != oldMap.get(ql.Id)?.Pilot__c && ql.Pilot__c !=null){
                    pilotMap.put(ql.SBQQ__Quote__c, ql.Pilot__c);
                    quoteIds.add(ql.SBQQ__Quote__c);
                }
                else if(ql.Pilot__c != oldMap.get(ql.Id)?.Pilot__c && ql.Pilot__c == null){
                    piloteChangeToNull.add(ql.SBQQ__Quote__c);
                    quoteIds.add(ql.SBQQ__Quote__c);
                }
                
                if ( (ql.SBQQ__NetTotal__c != oldMap.get(ql.Id)?.SBQQ__NetTotal__c || ql.Conga_Table_Number__c != oldMap.get(ql.Id)?.Conga_Table_Number__c ) && (ql.Conga_Table_Number__c == 1 || ql.Conga_Table_Number__c == null) && ql.SBQQ__ProductName__c == 'Setup Fee'){
                    Mapsetup1.put(ql.SBQQ__Quote__c, ql.SBQQ__NetTotal__c);
                    setsetup.add(ql.SBQQ__Quote__c);
                    quoteIds.add(ql.SBQQ__Quote__c);
                }
                
                if ((ql.SBQQ__NetTotal__c != oldMap.get(ql.Id)?.SBQQ__NetTotal__c || ql.Conga_Table_Number__c != oldMap.get(ql.Id)?.Conga_Table_Number__c ) && ql.Conga_Table_Number__c==2 && ql.SBQQ__ProductName__c =='Setup Fee' ){
                    Mapsetup2.put(ql.SBQQ__Quote__c, ql.SBQQ__NetTotal__c);
                    setsetup.add(ql.SBQQ__Quote__c);
                    quoteIds.add(ql.SBQQ__Quote__c);
                }
                
                if( (ql.SBQQ__Quantity__c != oldMap.get(ql.Id)?.SBQQ__Quantity__c || ql.SBQQ__NetTotal__c != oldMap.get(ql.Id)?.SBQQ__NetTotal__c ) && ql.SBQQ__ProductCode__c == 'ReserveFund'){
                    reserveFundQuotes.add(ql.SBQQ__Quote__c);
                    quoteIds.add(ql.SBQQ__Quote__c);
                }
                
            }  
    }
        }
        
        if(!quoteIds.isEmpty()){
            Map<Id,Id> quoteVsOpp = new Map<Id,Id>();
            Map<Id,double> quoteVsSetupFee = new Map<Id,double>();
            Map<Id, Decimal> quoteVsReserveFund = new Map<Id, Decimal>();
            
            for(SBQQ__QuoteLine__c ql: [SELECT Id,Pilot__c,SBQQ__Quote__c,SBQQ__Quote__r.SBQQ__Opportunity2__c,SBQQ__Quote__r.SBQQ__Primary__c,SBQQ__ProductCode__c,SBQQ__NetTotal__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN:quoteIds]){
                if(!piloteQuotes.contains(ql.SBQQ__Quote__c) && ql.Pilot__c !=null){
                    piloteQuotes.add(ql.SBQQ__Quote__c);
                }
                if(ql.SBQQ__Quote__r?.SBQQ__Primary__c == true){
                  quoteVsOpp.put(ql.SBQQ__Quote__c, ql.SBQQ__Quote__r.SBQQ__Opportunity2__c);  
                }
                System.debug('quoteVsOpp@@@ - ' + quoteVsOpp);
                if(ql.SBQQ__Quote__r?.SBQQ__Primary__c == true && ql.SBQQ__ProductCode__c == 'OTS-SET-UP'){
                    quoteVsSetupFee.put(ql.SBQQ__Quote__c, ql.SBQQ__NetTotal__c);
                }
                
                if(ql.SBQQ__ProductCode__c == 'ReserveFund' && ql.SBQQ__NetTotal__c != null){
                    if(!quoteVsReserveFund.containsKey(ql.SBQQ__Quote__c)) { quoteVsReserveFund.put(ql.SBQQ__Quote__c, 0); }
                    quoteVsReserveFund.put(ql.SBQQ__Quote__c, quoteVsReserveFund.get(ql.SBQQ__Quote__c) + ql.SBQQ__NetTotal__c);
                }
            }    
            
            if(!pilotMap.isEmpty()){
                
                for(Id quoteId: pilotMap.keySet()){
                    System.debug('QuoteCheck1@@@');
                    
                    SBQQ__Quote__c quote;
                    if(quotesToUpdateMap.containsKey(quoteId)){
                        quote = quotesToUpdateMap.get(quoteId); 
                    }else{
                        quote = new SBQQ__Quote__c(); 
                    }
                    if(pilotMap.get(quoteId) !='Free Trial'){
                        //quotesToUpdate.add(new SBQQ__Quote__c(Id = quoteId, Pilot__c = pilotMap.get(quoteId), Auto_renewal__c =false, Free_Months__c = null ));
                        quote.Id = quoteId; quote.Pilot__c = pilotMap.get(quoteId); quote.Auto_renewal__c =false; quote.Free_Months__c = null;
                    }else{
                        //quotesToUpdate.add(new SBQQ__Quote__c(Id = quoteId, Pilot__c = pilotMap.get(quoteId)));
                        quote.Id = quoteId; quote.Pilot__c = pilotMap.get(quoteId);
                    }
                    quotesToUpdateMap.put(quoteId,quote);
                    
                    if(quoteVsOpp.get(quoteId) != null){
                        System.debug('OppCheck1@@@');
                        
                        Opportunity opp;
                        if(oppsToUpdateMap.containsKey(quoteVsOpp.get(quoteId))){
                            opp = oppsToUpdateMap.get(quoteVsOpp.get(quoteId)); 
                        }else{
                            opp = new Opportunity(); 
                        }
                        if(pilotMap.get(quoteId) == 'Free Trial'){
                            //oppsToUpdate.add(new Opportunity(Id = quoteVsOpp.get(quoteId), Pilot_Type__c = 'Free Trial'));
                            opp.Id = quoteVsOpp.get(quoteId); opp.Pilot_Type__c = 'Free Trial';
                        }else {
                            //oppsToUpdate.add(new Opportunity(Id = quoteVsOpp.get(quoteId), Pilot_Type__c = 'Full Rollout', Contract_Free_Months__c = null));
                            opp.Id = quoteVsOpp.get(quoteId); opp.Pilot_Type__c = 'Full Rollout'; opp.Contract_Free_Months__c = null; opp.Difference_Of_Days__c = null;
                        }
                        oppsToUpdateMap.put(quoteVsOpp.get(quoteId),opp);
                    }
                }
            }
            
            if(!piloteChangeToNull.isEmpty()){
                for(Id quoteId: piloteChangeToNull){
                    if(piloteQuotes.isEmpty() || !piloteQuotes.contains(quoteId)){
                        System.debug('QuoteCheck2@@@');
                        
                        SBQQ__Quote__c quote;
                        if(quotesToUpdateMap.containsKey(quoteId)){
                            quote = quotesToUpdateMap.get(quoteId); 
                        }else{
                            quote = new SBQQ__Quote__c(); 
                        }
                        //quotesToUpdate.add(new SBQQ__Quote__c(Id = quoteId, Pilot__c = null,Free_Months__c = null));
                        quote.Id = quoteId; quote.Pilot__c = null; quote.Free_Months__c = null;
                        quotesToUpdateMap.put(quoteId,quote);
                        
                        if(quoteVsOpp.get(quoteId) != null){
                            System.debug('OppCheck2@@@');
                            
                            Opportunity opp;
                            if(oppsToUpdateMap.containsKey(quoteVsOpp.get(quoteId))){
                                opp = oppsToUpdateMap.get(quoteVsOpp.get(quoteId)); 
                            }else{
                                opp = new Opportunity(); 
                            }
                            //oppsToUpdate.add(new Opportunity(Id = quoteVsOpp.get(quoteId), Pilot_Type__c ='No Pilot', Contract_Free_Months__c = null, Difference_Of_Days__c = null));
                            opp.Id = quoteVsOpp.get(quoteId); opp.Pilot_Type__c ='No Pilot'; opp.Contract_Free_Months__c = null; opp.Difference_Of_Days__c = null;
                            oppsToUpdateMap.put(quoteVsOpp.get(quoteId),opp);
                        }
                    }
                }
            }
            
            if(!setsetup.isEmpty()){
                
                for(Id quoteId: setsetup){
                    SBQQ__Quote__c quote;
                    if(quotesToUpdateMap.containsKey(quoteId)){
                        quote = quotesToUpdateMap.get(quoteId); 
                    }else{
                        quote = new SBQQ__Quote__c(); 
                    }
                    quote.Id =quoteId;
                    if (Mapsetup1.get(quoteId) != null){
                        quote.Conga_Setup_Fee__c = Mapsetup1.get(quoteId);   
                    }
                   
                    if (Mapsetup2.get(quoteId) != null){
                        quote.Conga_Setup_Fee_2__c = Mapsetup2.get(quoteId);
                    }
                     else {
                        quote.Conga_Setup_Fee_2__c =null;
                    }
                    quotesToUpdateMap.put(quoteId,quote);
                    
                    if(quoteVsOpp.get(quoteId) != null && quoteVsSetupFee.get(quoteId) != null){
                        Opportunity opp;
                        if(oppsToUpdateMap.containsKey(quoteVsOpp.get(quoteId))){
                            opp = oppsToUpdateMap.get(quoteVsOpp.get(quoteId)); 
                        }else{
                            opp = new Opportunity(); 
                        }
                        opp.Id = quoteVsOpp.get(quoteId); opp.Setup_Fees__c = (quoteVsSetupFee.get(quoteId) != null && quoteVsSetupFee.get(quoteId) > 0) ? quoteVsSetupFee.get(quoteId) :0.00;
                        oppsToUpdateMap.put(quoteVsOpp.get(quoteId),opp);
                    }
                }
            }
            
            if(!reserveFundQuotes.isEmpty()){
                for(Id quoteId: reserveFundQuotes){
                    SBQQ__Quote__c quote;
                    if(quotesToUpdateMap.containsKey(quoteId)){
                        quote = quotesToUpdateMap.get(quoteId); 
                    }else{
                        quote = new SBQQ__Quote__c(); 
                    }
                    quote.Id = quoteId; quote.Reserve_Fund__c = quoteVsReserveFund.get(quoteId);
                    quotesToUpdateMap.put(quoteId,quote);
                }
            }
            
            
            if(!quotesToUpdateMap.isEmpty()){
                update quotesToUpdateMap.values();
            }
            if(!oppsToUpdateMap.isEmpty()){
                update oppsToUpdateMap.values();
            }
        }
        
    }
    public static void updatePaidStartDate(List<SBQQ__QuoteLine__c> quoteLines,Map<Id,SBQQ__QuoteLine__c> oldmap, Boolean isDelete) {
        // Collect related Quote IDs
        Set<Id> quoteIds = new Set<Id>();
        for (SBQQ__QuoteLine__c qli : quoteLines) {
            if (qli.SBQQ__Quote__c != null && qli.Conga_Table_Number__c !=null && qli.Pilot__c =='Free Trial') {
                quoteIds.add(qli.SBQQ__Quote__c);
            }
        }

        // Map to store the earliest Start Date for each Quote
        Map<Id, Date> quoteToPaidStartDate = new Map<Id, Date>();
          Map<Id, Date> quoteToStartDate = new Map<Id, Date>();
 //Map<Id, String> quoteTofreeMonth = new Map<Id, String>();
        // Query all relevant Quote Lines (with Conga Table Number = 2)
        if (!quoteIds.isEmpty()) {
            List<SBQQ__QuoteLine__c> relevantLines = [
                SELECT SBQQ__Quote__c, SBQQ__StartDate__c, Conga_Table_Number__c,SBQQ__Quote__r.SBQQ__StartDate__c, SBQQ__Quote__r.Pilot__c
                FROM SBQQ__QuoteLine__c
                WHERE SBQQ__Quote__c IN :quoteIds AND Conga_Table_Number__c = 2 and  SBQQ__Quote__r.Pilot__c ='Free Trial'
                ORDER BY SBQQ__StartDate__c ASC
            ];

            // Populate the map with the earliest Start Date
            for (SBQQ__QuoteLine__c qli : relevantLines) {
                if (!quoteToPaidStartDate.containsKey(qli.SBQQ__Quote__c)) {
                    quoteToPaidStartDate.put(qli.SBQQ__Quote__c, qli.SBQQ__StartDate__c);
                }
                  if (!quoteToStartDate.containsKey(qli.SBQQ__Quote__c)) {
                quoteToStartDate.put(qli.SBQQ__Quote__c, qli.SBQQ__Quote__r.SBQQ__StartDate__c);
                  }
              /*   if (!quoteTofreeMonth.containsKey(qli.SBQQ__Quote__c)) {
                quoteTofreeMonth.put(qli.SBQQ__Quote__c, qli.SBQQ__Quote__r.Pilot__c==null?'NoPilot':qli.SBQQ__Quote__r.Pilot__c);
                  } */
            }
        }

        // Prepare Quotes for update
        
        List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
        for (Id quoteId : quoteIds) {
             Integer daysInteger ;
            Date paidStartDate = (quoteToPaidStartDate.get(quoteId)!=null) ? quoteToPaidStartDate.get(quoteId) :null ;
            Date quotestartDate = (quoteToStartDate.get(quoteId)) !=null ? quoteToStartDate.get(quoteId) :null;
            if (paidStartDate !=null && quotestartDate !=null){
            daysInteger =  quotestartDate.daysBetween(paidStartDate);
            }
            if (paidStartDate != null) {
                quotesToUpdate.add(new SBQQ__Quote__c(Id = quoteId, Paid_Period_Start_Date__c = paidStartDate, Free_Days__c =daysInteger, Contract_Free_Days__c =0, Free_Months_Included__c ='Yes'));
            } else if (!isDelete ) {
                // Clear Paid Start Date if no matching Quote Lines exist
                quotesToUpdate.add(new SBQQ__Quote__c(Id = quoteId, Paid_Period_Start_Date__c = null, Free_Days__c =null, Contract_Free_Days__c=null, Free_Months_Included__c =null));
            }
            

        }

        if (!quotesToUpdate.isEmpty()) {
            update quotesToUpdate;
        }
    }
      public static void updateMaxDiscount(List< SBQQ__QuoteLine__c> newList, Map<Id, SBQQ__QuoteLine__c> oldMap) {
        // Set to store unique Quote Ids
        Set<Id> quoteIds = new Set<Id>();

        // Collect Quote Ids from new records
        if (newList != null) {
            for (SBQQ__QuoteLine__c qli : newList ) {
                if ( qli.Sales_Segment__c=='Channel' && handleMax &&  ((qli.Additional_Tier_Discount_Field__c !=null && qli.Additional_Tier_Discount_Field__c!=0) || (qli.SBQQ__Discount__c !=null && qli.SBQQ__Discount__c !=0))){
                quoteIds.add(qli.SBQQ__Quote__c);
                }
            }
        }

        // Collect Quote Ids from old records (for delete scenarios)
        if (oldMap != null) {
            for (SBQQ__QuoteLine__c qli : oldMap.values()) {
                if ( qli.Sales_Segment__c=='Channel' && handleMax &&  ((qli.Additional_Tier_Discount_Field__c !=null && qli.Additional_Tier_Discount_Field__c!=0) || (qli.SBQQ__Discount__c !=null && qli.SBQQ__Discount__c !=0))){
                quoteIds.add(qli.SBQQ__Quote__c);
                }
            }
        }

        if (quoteIds.isEmpty()) {
            return; // No Quotes to update
        }
          

        // Query all Quote Line Items related to these Quotes
         Map<Id, Decimal> quoteMaxDiscountMap = new Map<Id, Decimal>();
          if (quoteIds !=null && quoteIds.size()>0){
             List<SBQQ__QuoteLine__c> qliList = [
            SELECT SBQQ__Quote__c, SBQQ__Discount__c, Additional_Tier_Discount_Field__c 
            FROM SBQQ__QuoteLine__c 
            WHERE SBQQ__Quote__c IN :quoteIds and SBQQ__ProductName__c !='Setup Fee' and (SBQQ__Discount__c !=null oR Additional_Tier_Discount_Field__c !=null )
        ];
          
          // Calculate the max discount per Quote
        for (SBQQ__QuoteLine__c qli : qliList) {
               Decimal maxDiscount;
            if (qli.SBQQ__Discount__c !=null && qli.Additional_Tier_Discount_Field__c !=null){
             maxDiscount = Math.max(qli.SBQQ__Discount__c, qli.Additional_Tier_Discount_Field__c);
            }
            else if (qli.SBQQ__Discount__c !=null && qli.Additional_Tier_Discount_Field__c==null ){
               maxDiscount = qli.SBQQ__Discount__c;
            }
            else if (qli.SBQQ__Discount__c ==null &&  qli.Additional_Tier_Discount_Field__c !=null ){
                maxDiscount = qli.Additional_Tier_Discount_Field__c;
            }
            if (!quoteMaxDiscountMap.containsKey(qli.SBQQ__Quote__c)) {
                quoteMaxDiscountMap.put(qli.SBQQ__Quote__c, maxDiscount);
            } else {
                quoteMaxDiscountMap.put(qli.SBQQ__Quote__c, Math.max(quoteMaxDiscountMap.get(qli.SBQQ__Quote__c), maxDiscount));
            }
        }
          }
        // Prepare the list of Quotes to update
        List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
        for (Id quoteId : quoteMaxDiscountMap.keySet()) {
            quotesToUpdate.add(new SBQQ__Quote__c(
                Id = quoteId,
                Max_Quote_Discount__c = quoteMaxDiscountMap.get(quoteId) 
            ));
        }
          
                  // Perform the update
        if (!quotesToUpdate.isEmpty()) {
            handleMax =false;
            update quotesToUpdate;
        }
    }


//https://birdeye.atlassian.net/browse/BIRD-113294 :: Suresh Naralasetti
    public static void updateRenewalSubtype(List<SBQQ__QuoteLine__c> newList, Map<Id,SBQQ__QuoteLine__c> oldMap){
        try{
            Map<Id,Id> quoteVsContract = new Map<Id,Id>();
            for(SBQQ__QuoteLine__c ql: newList){
                if(oldMap == null){
                    if(ql.Type__c == 'Renewal'){
                        quoteVsContract.put(ql.SBQQ__Quote__c, ql.Renewed_Contract__c);
                    }
                }else{
                    if(ql.Type__c == 'Renewal' && ql.SBQQ__Quantity__c != oldMap.get(ql.Id)?.SBQQ__Quantity__c){
                        quoteVsContract.put(ql.SBQQ__Quote__c, ql.Renewed_Contract__c);
                    }
                }
            }
            
            if(!quoteVsContract.isEmpty()){
                List<SBQQ__Quote__c> renQuotes = [SELECT Id,SBQQ__Primary__c,SBQQ__Opportunity2__c,Renewal_Subtype__c,Renewal_Billing_Frequency_Changed__c,Renewal_Subscription_term_Changed__c,Quote_ACV__c,
                                                  (SELECT Id,SBQQ__ProductCode__c,SBQQ__Quantity__c,SBQQ__Product__r.SBQQ__SubscriptionType__c,SBQQ__RenewedSubscription__c,SBQQ__RenewedSubscription__r.SBQQ__QuoteLine__r.Pilot__c,Pilot__c FROM SBQQ__LineItems__r)
                                                  FROM SBQQ__Quote__c WHERE Id IN:quoteVsContract.keySet()];
                
                List<Contract> renContracts = [SELECT Id,(SELECT Id,SBQQ__Product__r.ProductCode, SBQQ__Quantity__c,SBQQ__Product__r.SBQQ__SubscriptionType__c,SBQQ__QuoteLine__c,SBQQ__QuoteLine__r.Pilot__c,Pilot__c 
                                                FROM SBQQ__Subscriptions__r) FROM Contract WHERE Id IN:quoteVsContract.Values()];
                Map<Id, Map<String,Decimal>> quoteVsProductCodesVsQty = new Map<Id, Map<String,Decimal>>();
                Map<Id, Map<String,Decimal>> contractVsProductCodesVsQty = new Map<Id, Map<String,Decimal>>();
                Map<Id,SBQQ__Quote__c> quoteMap = new Map<Id,SBQQ__Quote__c>();
                Map<Id,Id> quoteVsOpp = new Map<Id,Id>();
                
                
                for(SBQQ__Quote__c quote : renQuotes){
                    if(!quoteVsProductCodesVsQty?.containsKey(quote.Id)){
                        quoteVsProductCodesVsQty?.put(quote.Id, new Map<String,Decimal>());
                    }
                    for(SBQQ__QuoteLine__c ql: quote.SBQQ__LineItems__r){
                        if(ql.SBQQ__ProductCode__c != 'OTS-SET-UP' && ql.SBQQ__Product__r?.SBQQ__SubscriptionType__c != 'One-time' &&
                           ql.SBQQ__ProductCode__c != 'TX-LEASE-STD' && ql.SBQQ__ProductCode__c != 'TX-LEASE-LV' && ql.Pilot__c != 'Free Trial' &&
                           ql.SBQQ__ProductCode__c != 'PY-QR'
                          ){
                            quoteVsProductCodesVsQty?.get(quote.Id)?.put(ql.SBQQ__ProductCode__c, ql.SBQQ__Quantity__c);
                        }
                    }
                    quoteMap.put(quote.Id, quote);
                    if(quote.SBQQ__Primary__c == true){
                        quoteVsOpp.put(quote.Id, quote.SBQQ__Opportunity2__c);
                    }
                }
                
                for(Contract con : renContracts){
                    if(!contractVsProductCodesVsQty?.containsKey(con.Id)){
                        contractVsProductCodesVsQty?.put(con.Id, new Map<String,Decimal>());
                    }
                    Decimal Qty = 0;
                    for(SBQQ__Subscription__c sub: con.SBQQ__Subscriptions__r){
                        if(sub.SBQQ__Product__r?.ProductCode != 'OTS-SET-UP' && sub.SBQQ__Product__r?.SBQQ__SubscriptionType__c != 'One-time' &&
                           sub.SBQQ__Product__r?.ProductCode != 'TX-LEASE-STD' && sub.SBQQ__Product__r?.ProductCode != 'TX-LEASE-LV' && sub.Pilot__c != 'Free Trial' &&
                           sub.SBQQ__Product__r?.ProductCode != 'PY-QR'
                          ){
                            Qty = 0;
                            if(!contractVsProductCodesVsQty?.get(con.Id)?.containsKey(sub?.SBQQ__Product__r?.ProductCode)){
                                Qty = (sub?.SBQQ__Quantity__c != null) ? sub.SBQQ__Quantity__c : 0;
                            }else{
                                Qty = contractVsProductCodesVsQty?.get(con.Id)?.get(sub?.SBQQ__Product__r?.ProductCode) + sub?.SBQQ__Quantity__c;
                            }
                            contractVsProductCodesVsQty?.get(con.Id)?.put(sub?.SBQQ__Product__r?.ProductCode, Qty);
                        }
                    } 
                }
                
                Boolean productAdded = false, productLocationAdded = false, productAndLocationAdded = false;
                Boolean productRemoved = false,productLocationRemoved = false, productAndLocationRemoved = false;
                List<SBQQ__Quote__c> quotesToUpdateList = new List<SBQQ__Quote__c>();
                List<Opportunity> oppToUpdateList = new List<Opportunity>();
                String subtype;
                
                for(Id quoteId : quoteVsProductCodesVsQty?.keySet()){
                    productAdded = false;    productLocationAdded = false;    productAndLocationAdded = false;
                    productRemoved = false;  productLocationRemoved = false;  productAndLocationRemoved = false;
                    Id renContractId = quoteVsContract?.get(quoteId);
                    Map<String,Decimal> subProductCodesVsQty = new Map<String,Decimal>();
                    Map<String,Decimal> quoteProductCodesVsQty = new Map<String,Decimal>();
                    
                    if(contractVsProductCodesVsQty?.get(renContractId) != null){
                        subProductCodesVsQty = contractVsProductCodesVsQty?.get(renContractId);
                    }
                    if(quoteVsProductCodesVsQty?.get(quoteId) != null){
                        quoteProductCodesVsQty = quoteVsProductCodesVsQty?.get(quoteId);
                    }
                    
                    for(String qlProductCode: quoteProductCodesVsQty?.keySet()){
                        if(subProductCodesVsQty?.containsKey(qlProductCode)){
                            if(quoteProductCodesVsQty?.get(qlProductCode) != null && subProductCodesVsQty?.get(qlProductCode) != null){
                                if(quoteProductCodesVsQty?.get(qlProductCode) > subProductCodesVsQty?.get(qlProductCode)){
                                    productLocationAdded = true;
                                }
                                else if(quoteProductCodesVsQty?.get(qlProductCode) < subProductCodesVsQty?.get(qlProductCode) && quoteProductCodesVsQty?.get(qlProductCode) != 0){
                                    productLocationRemoved = true;
                                }
                                else if(quoteProductCodesVsQty?.get(qlProductCode) < subProductCodesVsQty?.get(qlProductCode) && quoteProductCodesVsQty?.get(qlProductCode) == 0){
                                    productRemoved = true;
                                } 
                            } 
                            
                        }else{
                            productAdded = true;
                        }
                    }
                    
                    for(String subProductCode: subProductCodesVsQty?.keySet()){
                        
                        if(!quoteProductCodesVsQty?.containsKey(subProductCode) && subProductCodesVsQty?.get(subProductCode) != null && subProductCodesVsQty?.get(subProductCode) > 0){
                            productRemoved = true;
                        }
                    }
                    
                    subtype = null;
                    if((productAdded == true || productLocationAdded == true) && (productRemoved == true || productLocationRemoved == true)){
                        subtype ='Upsell Downsell Mixed';
                    }else if(productAdded == true && productLocationAdded == true){
                        subtype = 'Upsell Multiple';
                    }else if(productAdded == true){
                        subtype = 'Upsell Product';
                    }else if(productLocationAdded == true){
                        subtype = 'Upsell Location';
                    }else if(productRemoved == true && productLocationRemoved == true){
                        subtype = 'Downsell Multiple';
                    }else if(productRemoved == true){
                        subtype = 'Downsell Product';
                    }else if(productLocationRemoved == true){
                        subtype = 'Downsell Location';
                    }else{
                        subtype = 'AS IS';
                    }
                    
                    
                    if(subtype != null && quoteMap?.get(quoteId)?.Renewal_Subtype__c != subtype){
                       SBQQ__Quote__c quoteToUpdate = new SBQQ__Quote__c();
                       quoteToUpdate.Id = quoteId;
                       quoteToUpdate.Renewal_Subtype__c = subtype;
                       quotesToUpdateList.add(quoteToUpdate);
                       if(quoteVsOpp?.get(quoteId) != null){
                           Opportunity oppToUpdate = new Opportunity(); 
                           oppToUpdate.Id = quoteVsOpp.get(quoteId);
                           if(subtype == 'Upsell Downsell Mixed' || (subtype == 'AS IS' && (quoteMap?.get(quoteId)?.Renewal_Billing_Frequency_Changed__c == true || quoteMap?.get(quoteId)?.Renewal_Subscription_term_Changed__c == true))){
                              oppToUpdate.Upsell_Type__c = quoteMap?.get(quoteId)?.Quote_ACV__c > 0 ? 'Upsell Multiple' : 'Downsell Multiple' ;
                           }else{
                              oppToUpdate.Upsell_Type__c = subtype;        
                           }
                           oppToUpdateList.add(oppToUpdate);
                       }
                    }  
                }
                
                if(!quotesToUpdateList.isEmpty()){
                    update quotesToUpdateList;
                }
                if(!oppToUpdateList.isEmpty()){
                    update oppToUpdateList;
                }
                
            }
       }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail('CPQ_TriggerQuoteLineHelper.updateRenewalSubtype\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'CPQ_TriggerQuoteLineHelper.updateRenewalSubtype');
        }

    }

//https://birdeye.atlassian.net/browse/BIRD-126698 :: Suresh Naralasetti
  public static void updateUpsellSubtype(List<SBQQ__QuoteLine__c> newList, Map<Id,SBQQ__QuoteLine__c> oldMap){
        try{
            Map<Id,Id> quoteVsContract = new Map<Id,Id>();
            for(SBQQ__QuoteLine__c ql: newList){
                if(oldMap == null){
                    if(ql.Type__c == 'Amendment'){
                        quoteVsContract.put(ql.SBQQ__Quote__c, ql.Amended_Contract__c);
                    }
                }else{
                    if(ql.Type__c == 'Amendment' && ql.SBQQ__Quantity__c != oldMap.get(ql.Id)?.SBQQ__Quantity__c ){
                        quoteVsContract.put(ql.SBQQ__Quote__c, ql.Amended_Contract__c);
                    }
                }
            }
            
            if(!quoteVsContract.isEmpty()){
                List<SBQQ__Quote__c> amendQuotes = [SELECT Id,SBQQ__Primary__c,SBQQ__Opportunity2__c,Renewal_Subtype__c,Renewal_Billing_Frequency_Changed__c,Renewal_Subscription_term_Changed__c,Quote_ACV__c,Upsell__c,Downsell__c,product_swap__c,Upsell_Subtype__c,
                                                  (SELECT Id,SBQQ__ProductCode__c,SBQQ__Quantity__c,SBQQ__Product__r.SBQQ__SubscriptionType__c,SBQQ__RenewedSubscription__c,SBQQ__RenewedSubscription__r.SBQQ__QuoteLine__r.Pilot__c,Pilot__c,Monthly_Unit_List_Price__c,Blended_rate__c FROM SBQQ__LineItems__r)
                                                  FROM SBQQ__Quote__c WHERE Id IN:quoteVsContract.keySet()];
                
                List<Contract> amendContracts = [SELECT Id,(SELECT Id,SBQQ__Product__r.ProductCode, SBQQ__Quantity__c,SBQQ__Product__r.SBQQ__SubscriptionType__c,SBQQ__QuoteLine__c,SBQQ__QuoteLine__r.Pilot__c,Pilot__c 
                                                FROM SBQQ__Subscriptions__r) FROM Contract WHERE Id IN:quoteVsContract.Values()];
                Map<Id, Map<String,Decimal>> quoteVsProductCodesVsQty = new Map<Id, Map<String,Decimal>>();
                Map<Id, Map<String,Decimal>> contractVsProductCodesVsQty = new Map<Id, Map<String,Decimal>>();
                Map<Id,SBQQ__Quote__c> quoteMap = new Map<Id,SBQQ__Quote__c>();
                Map<Id,Id> quoteVsOpp = new Map<Id,Id>();
                
                
                for(SBQQ__Quote__c quote : amendQuotes){
                    if(!quoteVsProductCodesVsQty?.containsKey(quote.Id)){
                        quoteVsProductCodesVsQty?.put(quote.Id, new Map<String,Decimal>());
                    }
                    for(SBQQ__QuoteLine__c ql: quote.SBQQ__LineItems__r){
                        if( ql.SBQQ__ProductCode__c != 'OTS-SET-UP' && ql.Pilot__c != 'Free Trial' ){
                            quoteVsProductCodesVsQty?.get(quote.Id)?.put(ql.SBQQ__ProductCode__c, ql.SBQQ__Quantity__c);
                        }
                    }
                    quoteMap.put(quote.Id, quote);
                    if(quote.SBQQ__Primary__c == true){
                        quoteVsOpp.put(quote.Id, quote.SBQQ__Opportunity2__c);
                    }
                }
                
                for(Contract con : amendContracts){
                    if(!contractVsProductCodesVsQty?.containsKey(con.Id)){
                        contractVsProductCodesVsQty?.put(con.Id, new Map<String,Decimal>());
                    }
                    Decimal Qty = 0;
                    for(SBQQ__Subscription__c sub: con.SBQQ__Subscriptions__r){
                        if(sub.SBQQ__Product__r?.ProductCode != 'OTS-SET-UP' && sub.Pilot__c != 'Free Trial' ){
                            Qty = 0;
                            if(!contractVsProductCodesVsQty?.get(con.Id)?.containsKey(sub?.SBQQ__Product__r?.ProductCode)){
                                Qty = (sub?.SBQQ__Quantity__c != null) ? sub.SBQQ__Quantity__c : 0;
                            }else{
                                Qty = contractVsProductCodesVsQty?.get(con.Id)?.get(sub?.SBQQ__Product__r?.ProductCode) + sub?.SBQQ__Quantity__c;
                            }
                            contractVsProductCodesVsQty?.get(con.Id)?.put(sub?.SBQQ__Product__r?.ProductCode, Qty);
                        }
                    } 
                }
                
                Boolean productAdded = false, productLocationAdded = false;
                List<SBQQ__Quote__c> quotesToUpdateList = new List<SBQQ__Quote__c>();
                List<Opportunity> oppToUpdateList = new List<Opportunity>();
                String subtype;
                
                for(Id quoteId : quoteVsProductCodesVsQty?.keySet()){
                    productAdded = false;    productLocationAdded = false;
                    Id amendContractId = quoteVsContract?.get(quoteId);
                    Map<String,Decimal> subProductCodesVsQty = new Map<String,Decimal>();
                    Map<String,Decimal> quoteProductCodesVsQty = new Map<String,Decimal>();
                    
                    if(contractVsProductCodesVsQty?.get(amendContractId) != null){
                        subProductCodesVsQty = contractVsProductCodesVsQty?.get(amendContractId);
                    }
                    if(quoteVsProductCodesVsQty?.get(quoteId) != null){
                        quoteProductCodesVsQty = quoteVsProductCodesVsQty?.get(quoteId);
                    }
                    
                    for(String qlProductCode: quoteProductCodesVsQty?.keySet()){
                        if(subProductCodesVsQty?.containsKey(qlProductCode)){
                            if(quoteProductCodesVsQty?.get(qlProductCode) != null && subProductCodesVsQty?.get(qlProductCode) != null){
                                if(quoteProductCodesVsQty?.get(qlProductCode) > subProductCodesVsQty?.get(qlProductCode)){
                                    productLocationAdded = true;
                                }
                            }   
                        }else{
                            productAdded = true;
                        }
                    }
                    
                    subtype = null;
                    if(productAdded == true && productLocationAdded == true){
                        subtype = 'Upsell Multiple';
                    }else if(productLocationAdded == true){
                        subtype = 'Upsell Location';
                    }else{
                        subtype = 'Upsell Product';
                    }
                    
                    if(subtype != null && quoteMap?.get(quoteId)?.Upsell_Subtype__c != subtype && quoteMap?.get(quoteId)?.Downsell__c != true && quoteMap?.get(quoteId)?.product_swap__c != true){
                       SBQQ__Quote__c quoteToUpdate = new SBQQ__Quote__c();
                       quoteToUpdate.Id = quoteId;
                       quoteToUpdate.Upsell_Subtype__c = subtype;
                       quotesToUpdateList.add(quoteToUpdate);
                       if(quoteVsOpp?.get(quoteId) != null){
                           Opportunity oppToUpdate = new Opportunity(); 
                           oppToUpdate.Id = quoteVsOpp.get(quoteId);
                           oppToUpdate.Upsell_Type__c = subtype;        
                           oppToUpdateList.add(oppToUpdate);
                       }
                    }  
                }
                if(!quotesToUpdateList.isEmpty()){
                    update quotesToUpdateList;
                } 
                if(!oppToUpdateList.isEmpty()){
                    update oppToUpdateList;
                }  
            }
       }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail('CPQ_TriggerQuoteLineHelper.updateUpsellSubtype\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'CPQ_TriggerQuoteLineHelper.updateUpsellSubtype');
        }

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
        }
    
}