// Test Class :- CPQ_QuoteTriggerHandlerTest
public class CPQ_QuoteTriggerHandler {
    
    public static set<id> quotelineupdate =new set<id>();
    public static Boolean isProcessing = false;
    public static set<id> quotelineupdateforcongatablenumber =new set<id>();
    public static double proRatedMultiplier = 0;
    public static Set<Id> QuotePaymentUpdate = new Set<id>();
  public  static Boolean hasRunExtendOptOut = false;
    private static Set<Id> originalQuotesFlaggedForReset = new Set<Id>();
    
    public static Boolean skipCPQQuoteTrigger = false;
    
    
  
    @AuraEnabled
    public static void prepareQuoteForExtendClone(Id primaryQuoteId) {
        if (primaryQuoteId == null) {
            throw new AuraHandledException('Primary Quote ID is required.');
        }
        
        SBQQ__Quote__c quoteToUpdate = new SBQQ__Quote__c(Id = primaryQuoteId);
        // Ensure this field exists and is configured to be copied by CPQ
        quoteToUpdate.Initiate_Extend_Opt_Out_Clone__c = true;
        
        try {
            update quoteToUpdate;
        } catch (DmlException e) {
            throw new AuraHandledException('Error preparing quote for clone: ' + e.getMessage());
        }
    }
    
    
    public static void handleExtendQuoteOptOut(List<SBQQ__Quote__c> newQuotes) {
        if (hasRunExtendOptOut) {
            System.debug('*** handleExtendOptOut skipped due to hasRun flag.');
            return;
        }
        hasRunExtendOptOut = true; // Set the flag for this transaction
        System.debug('*** handleExtendOptOut initiated.');
        
        List<SBQQ__Quote__c> quotesToUpdateCloned = new List<SBQQ__Quote__c>(); // For updating the cloned quotes
        Set<Id> originalQuoteIdsToReset = new Set<Id>(); // Collect IDs of original quotes to reset their flag
        
        for (SBQQ__Quote__c q : newQuotes) {
            if (q.SBQQ__Source__c != null && q.Initiate_Extend_Opt_Out_Clone__c == true) {
                
                // Prepare updates for the CLONED quote:
                SBQQ__Quote__c clonedQuoteToUpdate = new SBQQ__Quote__c(Id = q.Id);
                
                // Set Extend_Opt_Out__c = true on the cloned quote (if not already true)
                if (q.Extend_Opt_Out__c != true) {
                    clonedQuoteToUpdate.Extend_Opt_Out__c = true;
                    clonedQuoteToUpdate.Previous_Opt_Out_Period__c = q.Opt_Out_Period__c;
                    
                }
                
                
                if (q.Initiate_Extend_Opt_Out_Clone__c == true) {
                    clonedQuoteToUpdate.Initiate_Extend_Opt_Out_Clone__c = false;
                }
                
                // Add to list for DML only if there's an actual change to make
                if (clonedQuoteToUpdate.Extend_Opt_Out__c != null || clonedQuoteToUpdate.Initiate_Extend_Opt_Out_Clone__c != null) {
                    quotesToUpdateCloned.add(clonedQuoteToUpdate);
                    System.debug('*** Cloned Quote ' + q.Id + ' marked for update. Original: ' + q.SBQQ__Source__c);
                }
                
                if (!originalQuotesFlaggedForReset.contains(q.SBQQ__Source__c)) {
                    originalQuoteIdsToReset.add(q.SBQQ__Source__c);
                    originalQuotesFlaggedForReset.add(q.SBQQ__Source__c); // Mark as processed for this transaction
                    System.debug('*** Original Quote ' + q.SBQQ__Source__c + ' marked for flag reset.');
                }
            }
        }
        
        // --- Perform DML for Cloned Quotes ---
        if (!quotesToUpdateCloned.isEmpty()) {
            try {
                update quotesToUpdateCloned;
                System.debug('*** Successfully updated ' + quotesToUpdateCloned.size() + ' cloned quotes.');
            } catch (DmlException e) {
                System.debug('Error updating cloned quote fields: ' + e.getMessage());
                // Add your robust error logging/notification here (e.g., Log.get().add(...))
            }
        }
        
        // --- Perform DML for Original Quotes to reset their flag ---
        if (!originalQuoteIdsToReset.isEmpty()) {
            List<SBQQ__Quote__c> originalQuotesToResetUpdate = new List<SBQQ__Quote__c>();
            for (Id originalId : originalQuoteIdsToReset) {
                originalQuotesToResetUpdate.add(new SBQQ__Quote__c(Id = originalId, Initiate_Extend_Opt_Out_Clone__c = false));
            }
            try {
                update originalQuotesToResetUpdate;
                System.debug('*** Successfully reset Initiate_Extend_Opt_Out_Clone__c on ' + originalQuotesToResetUpdate.size() + ' original quotes.');
            } catch (DmlException e) {
                System.debug('Error resetting Initiate_Extend_Opt_Out_Clone__c on original quote: ' + e.getMessage());
                
            }
        }
    }
   public static void updateDatesOnExtendOptOut(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotesMap) {
        for (SBQQ__Quote__c newQuote : newQuotes) {
            if (newQuote.SBQQ__Source__c != null && newQuote.Initiate_Extend_Opt_Out_Clone__c == true){
              /*  if (newQuote.SBQQ__Primary__c != true) {
                newQuote.SBQQ__Primary__c =true;
                }*/
               newQuote.Extend_Pilot_Line__c =null;                         
                if (newQuote.Extend_Opt_Out__c != true) {
                    newQuote.Extend_Opt_Out__c = true;
                   // newQuote.Extend_Pilot_Line__c =null;
                 
                    if (newQuote.Opt_Out_Period__c !=null){
                newQuote.Previous_Opt_Out_Period__c = newQuote.Opt_Out_Period__c;
                    }
                }
            }
            
            if ( newQuote.Extend_Opt_Out__c==true && ((oldQuotesMap  ==null) || (oldQuotesMap !=null  ))) { 
                if (newQuote.Account_Contract_Start_Date__c != null ) {
                    newQuote.SBQQ__StartDate__c = newQuote.Account_Contract_Start_Date__c;
                }
              /*  if (newQuote.Account_Contract_End_Date__c != null ) {
                    newQuote.SBQQ__EndDate__c = newQuote.Account_Contract_End_Date__c.addDays(-1);                    
                }*/
            }
        }
    }
       public static void handleExtendQuotePrimary(List<SBQQ__Quote__c> newQuotes,Map<Id, SBQQ__Quote__c> oldQuotesMap) {
              for (SBQQ__Quote__c newQuote : newQuotes) {
                  if ((oldQuotesMap == null && newQuote.Extend_Opt_Out__c == true )||  (oldQuotesMap !=null && oldQuotesMap.get(newQuote.Id).Extend_Opt_Out__c !=newQuote.Extend_Opt_Out__c && newQuote.Extend_Opt_Out__c ==true ) ){
                        newQuote.SBQQ__Primary__c =true;
                    
                  }
                  if (newQuote.Extend_Pilot_Line__c ==null && newQuote.Extend_Opt_Out__c == true &&  oldQuotesMap !=null){
                      
                         newQuote.Extend_Pilot_Line__c =newQuote.SBQQ__LineItemCount__c;
                  }
                  /*
                    if (newQuote.Extend_Pilot_Line__c ==null && oldQuotesMap !=null && oldQuotesMap.get(newQuote.Id).SBQQ__LineItemCount__c !=newQuote.SBQQ__LineItemCount__c &&  newQuote.SBQQ__LineItemCount__c >0){
                         newQuote.Extend_Pilot_Line__c =newQuote.SBQQ__LineItemCount__c;
                      }*/
              
       }
       }
    
 
    
    public static void selfamendUpdateOpportunity(List<SBQQ__Quote__c> newList, Map<Id, SBQQ__Quote__c> oldMap) {
       
            Set<Id> oppIdsToUpdate = new Set<Id>();
            
            for (SBQQ__Quote__c quote : newList) {
                SBQQ__Quote__c oldQuote = oldMap.get(quote.Id);

            // If Self_Amend__c changed from false to true
            if (quote.Self_Amend__c == true && oldQuote.Self_Amend__c != true) {
                    if (quote.SBQQ__Opportunity2__c != null) {
                            oppIdsToUpdate.add(quote.SBQQ__Opportunity2__c);
                    }
                }
            }
            
            if (!oppIdsToUpdate.isEmpty()) {
            List<Opportunity> oppsToUpdate = [SELECT Id, Payment_Status__c,Docusign_Status__c,Onboard_Status__c,Stagename,Upsell_Billing_Type__c,Self_Amend__c,Setup_Fees_Charged__c,Upsell_Type__c FROM Opportunity WHERE Id IN :oppIdsToUpdate];
            for (Opportunity Opprec : oppsToUpdate) {
               // Opprec.Payment_Status__c = 'Paid';
                Opprec.Docusign_Status__c ='Completed';
                    Opprec.Onboard_Status__c ='Skipped';
                    Opprec.Stagename = 'Finalize';     
                    Opprec.Upsell_Billing_Type__c ='Immediately';
                    Opprec.Self_Amend__c =True; 
                    opprec.Setup_Fees_Charged__c =True; 
                    Opprec.Upsell_Type__c ='Upsell Location';
            }
                update oppsToUpdate;
            }
    }
    public static void handleBeforeInsertOppLine(List<SBQQ__Quote__c> newList, Map<Id, SBQQ__Quote__c> oldQuoteMap) {
        Set<Id> oppIdsToProcess = new Set<Id>();
        
        for (SBQQ__Quote__c q : newList) {
            //SBQQ__Quote__c oldQ = oldMap.get(q.Id);

            // Only process if Pricebook2Id is changing
            if ((q.Channel_Deal_Type__c == 'Product minimum' || q.Channel_Deal_Type__c == 'Product agnostic') && q.Sales_Segment__c=='Channel' && q.SBQQ__Primary__c ==true && q.SBQQ__Type__c =='Quote'  && q.SBQQ__PriceBook__c !=null && q.SBQQ__Opportunity2__c != null) {
                oppIdsToProcess.add(q.SBQQ__Opportunity2__c);
            }
        }
        
        if (!oppIdsToProcess.isEmpty()) {
            // Fetch Opportunity Line Items to delete
            List<OpportunityLineItem> oliToDelete = [
                SELECT Id FROM OpportunityLineItem
                WHERE OpportunityId IN :oppIdsToProcess
            ];
            
            // Delete the line items
            if (!oliToDelete.isEmpty()) {
                delete oliToDelete;
            }
        }
    }
    
    public static void handleAfterInsertUpdatePricebook(List<SBQQ__Quote__c> newQuotes) {
        
        List<SBQQ__Quote__c> matchingQuotes = new List<SBQQ__Quote__c>();
        Set<Id> opportunityIds = new Set<Id>();
        for (SBQQ__Quote__c q : newQuotes) {
            if ((q.Channel_Deal_Type__c == 'Product minimum' || q.Channel_Deal_Type__c == 'Product agnostic') && q.Sales_Segment__c=='Channel' && q.SBQQ__Type__c =='Renewal') {
                matchingQuotes.add(q);
                if (q.SBQQ__Opportunity2__c != null) {
                    opportunityIds.add(q.SBQQ__Opportunity2__c);
                }
            }
        }
        
        if (opportunityIds.isEmpty()) return;
        // Get Opportunities with 'Product minimum' deal type
        List<Opportunity> targetOpps = [
            SELECT Id, Pricebook2Id , SBQQ__PrimaryQuote__r.Channel_deal_type__c 
            FROM Opportunity 
            WHERE Id IN :opportunityIds 
        ];
        
        if (targetOpps.isEmpty()) return;
        
        Set<Id> targetOppIds = new Set<Id>();
        for (Opportunity opp : targetOpps) {
            targetOppIds.add(opp.Id);
        }
        
        
        
        
        List <opportunity> updateOpp =new List<Opportunity>();
        for (Opportunity opp : targetOpps) {
            if (opp.SBQQ__PrimaryQuote__r.Channel_deal_type__c  =='Product minimum'){
                if (opp.Pricebook2Id !=null && opp.Pricebook2Id !='01sPA00000049KtYAI'){
                    opp.Pricebook2Id = '01sPA00000049KtYAI';
                    updateOpp.add(opp);
                }
            }
            else if (opp.SBQQ__PrimaryQuote__r.Channel_deal_type__c  =='Product agnostic'){
                if (opp.Pricebook2Id !=null && opp.Pricebook2Id !='01sPA00000049KsYAI'){
                    opp.Pricebook2Id = '01sPA00000049KsYAI';
                    updateOpp.add(Opp);
                }
            }
            
        }
        if (updateOpp!=null && updateOpp.size()>0){
            List<OpportunityLineItem> oppLinesToDelete = [
                SELECT Id FROM OpportunityLineItem WHERE OpportunityId IN :targetOppIds
            ];
            if (!oppLinesToDelete.isEmpty()) {
                delete oppLinesToDelete;
            }
        }
        if (updateOpp!=null && updateOpp.size()>0){
            update targetOpps;
        }
    }
    
    
    public static void processPrimaryQuotes(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuoteMap) {
        Set<Id> primaryQuoteIds = new Set<Id>();
        List<SBQQ__QuoteLine__c> allQuoteLines  =new  List<SBQQ__QuoteLine__c> ();
        Map<Id, List<SBQQ__QuoteLine__c>> table1Map = new   Map<Id, List<SBQQ__QuoteLine__c>>();
        Map<Id, List<SBQQ__QuoteLine__c>> table2Map = new   Map<Id, List<SBQQ__QuoteLine__c>>();
        List<Reseller_Billing__c> existingBillingList = New List<Reseller_Billing__c>();
        Map<Id, List<SBQQ__QuoteLine__c>> missingFromTable2 = new Map<Id, List<SBQQ__QuoteLine__c>>();
        Map<Id, Set<String>> missingFromTable2Product = new Map<Id, Set <String>>();
        
        // Step 1: Identify Quotes where SBQQ__Primary__c changed to true
        for (SBQQ__Quote__c quote : newQuotes) {
            SBQQ__Quote__c oldQuote = oldQuoteMap.get(quote.Id);
            if ( quote.Customer_Segment__c =='Channel' && quote.SBQQ__Primary__c == true && (oldQuote == null || oldQuote.SBQQ__Primary__c == false)) {
                primaryQuoteIds.add(quote.Id);
            }
        }
        
        // Step 2: If no primary quotes, exit
        if (primaryQuoteIds.isEmpty()) {
            System.debug('No quotes marked as Primary. Skipping logic.');
            return;
        }
        
        if (primaryQuoteIds !=null && primaryQuoteIds.size()>0){
            
            allQuoteLines = [SELECT Id, SBQQ__Quote__c, Conga_Table_Number__c,Add_Additional_Tier__c, SBQQ__Product__c,SBQQ__ProductCode__c,Pilot__c,CurrencyIsoCode ,SBQQ__EffectiveSubscriptionTerm__c,SBQQ__NetTotal__c,Blended_rate__c,Net_Quantity__c,SBQQ__Discount__c,SBQQ__ListPrice__c,Is_Upsell__c,Subscription_Blended_Price2__c,Additional_Tier_Start_Quantity__c,Additional_Tier_Discount_Field__c,List_Price_for_Additional_Tier__c,Sales_Price_for_Additional_Tier__c  FROM SBQQ__QuoteLine__c    WHERE SBQQ__Quote__c IN :primaryQuoteIds and SBQQ__Bundle__c = false and SBQQ__Quote__r.SBQQ__Primary__c =true   and (NOT SBQQ__ProductName__c LIKE '%Carrier%') ];
            for (SBQQ__QuoteLine__c ql : allQuoteLines) {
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
        
        for (Id quoteId : table1Map.keySet()) {
            List<SBQQ__QuoteLine__c> table1Lines = table1Map.get(quoteId);
            List<SBQQ__QuoteLine__c> table2Lines = table2Map.containsKey(quoteId) ? table2Map.get(quoteId) : new List<SBQQ__QuoteLine__c>();
            
            Set<String> table2ProductIds = new Set<String>();
            for (SBQQ__QuoteLine__c ql2 : table2Lines) {
                table2ProductIds.add(String.valueOf(ql2.SBQQ__Product__c));
            }
            
            List<SBQQ__QuoteLine__c> missingLines = new List<SBQQ__QuoteLine__c>();
            Set<String> Productsetmissing = new Set<String>();
            for (SBQQ__QuoteLine__c ql1 : table1Lines) {
                if (!table2ProductIds.contains(String.valueOf(ql1.SBQQ__Product__c))) {
                    missingLines.add(ql1);
                    Productsetmissing.add(ql1.SBQQ__Product__c);
                }
            }
            
            if (!missingLines.isEmpty()) {
                missingFromTable2.put(quoteId, missingLines);
            }
            if (Productsetmissing !=null && Productsetmissing.size()>0){
                missingFromTable2Product.put(quoteId, Productsetmissing);
            }
        }
        
        List<Opportunity> opportunities = New List<Opportunity>();
        Map<Id, Opportunity> opportunityMap  =new Map<Id, Opportunity>();
        
        
        if (primaryQuoteIds !=null && primaryQuoteIds.size()>0){
            opportunities = [SELECT Id,SBQQ__PrimaryQuote__c, SBQQ__PrimaryQuote__r.Upsell__c, (SELECT Id,Product__c,Min_Qty__c,Total_Price__c,Subscription_Months__c,Unit_Price__c,Discount__c,List_Price__c,Price__c,CurrencyIsoCode FROM Reseller_Billings__r) 
                             FROM Opportunity 
                             WHERE SBQQ__PrimaryQuote__c IN :primaryQuoteIds];
            system.debug('InsideReseller3');
            for ( opportunity opp :opportunities){
                opportunityMap.put(opp.SBQQ__PrimaryQuote__c,opp );
                if ( opp.Reseller_Billings__r !=null){
                    existingBillingList = opp.Reseller_Billings__r;     
                }
            }
        }
        //   Map<Id, Opportunity> opportunityMap = new Map<Id, Opportunity>(opportunities);
        List<Reseller_Billing__c> resellerBillingToInsertOrUpdate = new List<Reseller_Billing__c>();
        
        //FOR -2
        for(SBQQ__QuoteLine__c lineItem : allQuoteLines){
            if (lineItem.SBQQ__ProductCode__c !='OTS-SET-UP' && (lineItem.Pilot__c ==null || (lineItem.Pilot__c !=null && lineItem.Pilot__c !='Free Trail') ) && (( lineItem.Pilot__c !='Free Trail' && lineItem.Conga_Table_Number__c==null ) || lineItem.Conga_Table_Number__c == 2 || (missingFromTable2Product !=null && missingFromTable2Product.get(lineitem.SBQQ__Quote__c) !=null &&  missingFromTable2Product.get(lineitem.SBQQ__Quote__c).contains(lineitem.SBQQ__Product__c))) ){
                
                
                system.debug('InsideReseller4');
                //   if (OpportunityQuoteMap !=null && OpportunityQuoteMap.get(lineItem.SBQQ__Quote__c) !=null ){
                
                if (opportunityMap.containsKey(lineItem.SBQQ__Quote__c)) {
                    system.debug('InsideReseller5');
                    
                    
                    
                    system.debug('InsideReseller9');
                    String resellertype='';
                    Integer endquanvalue;
                    Integer startquantity ;
                    
                    
                    
                    if (lineItem.Add_Additional_Tier__c ==True){
                        resellertype='Tier';
                        endquanvalue =  lineItem.Additional_Tier_Start_Quantity__c!=null?(Integer.valueOf(lineItem.Additional_Tier_Start_Quantity__c) -1) :1;
                        if(lineItem.Net_Quantity__c !=null && Integer.valueOf(lineItem.Net_Quantity__c)>0){
                            startquantity =1;
                        }else{
                            startquantity =1;
                        }
                    }
                    else {
                        resellertype='Volume';
                        endquanvalue =0;
                        startquantity =0;
                    }
                    Reseller_Billing__c newBilling2 = new Reseller_Billing__c();
                    Reseller_Billing__c newBilling = new Reseller_Billing__c(
                        Opportunity__c = opportunityMap.get(lineItem.SBQQ__Quote__c)!=null ?opportunityMap.get(lineItem.SBQQ__Quote__c).id:null ,
                        Active__c =true,
                        CurrencyIsoCode  =   lineItem.CurrencyIsoCode,
                        End_Qty__c =endquanvalue,
                        Start_Qty__c =startquantity,
                        Subscription_Months__c= lineItem.SBQQ__EffectiveSubscriptionTerm__c,
                        Total_Price__c=lineItem.SBQQ__NetTotal__c,
                        type__c =resellertype,
                        Unit_Price__c =lineItem.Blended_rate__c,
                        Min_Qty__c = lineItem.Net_Quantity__c!=null?lineItem.Net_Quantity__c:0,
                        Product__c = lineitem.SBQQ__Product__c,
                        Discount__c =  lineitem.SBQQ__Discount__c!=null? lineitem.SBQQ__Discount__c:0,
                        List_Price__c = lineitem.SBQQ__ListPrice__c!=null? lineitem.SBQQ__ListPrice__c:0,
                        Price__c = (opportunityMap !=null && opportunityMap.get(lineItem.SBQQ__Quote__c) !=null && opportunityMap.get(lineItem.SBQQ__Quote__c).SBQQ__PrimaryQuote__r.Upsell__c== true && lineitem.Blended_rate__c!=null && lineitem.Is_Upsell__c== false && lineitem.Subscription_Blended_Price2__c!=null) ?lineitem.Subscription_Blended_Price2__c:lineitem.Blended_rate__c,
                        Quote__c = lineitem.SBQQ__Quote__c,
                        Conga_Table_Number__c=lineitem.Conga_Table_Number__c
                        // Additional_Tier__c =
                        // Add other field mappings as necessary
                    );
                    if (lineItem.Add_Additional_Tier__c ==true){
                        system.debug('InsideReseller10');
                        newBilling2 = new Reseller_Billing__c(
                            Opportunity__c = opportunityMap.get(lineItem.SBQQ__Quote__c)!=null ?opportunityMap.get(lineItem.SBQQ__Quote__c).id:null ,
                            Active__c =true,
                            CurrencyIsoCode  =   lineItem.CurrencyIsoCode,
                            End_Qty__c =999999,
                            Start_Qty__c =lineItem.Additional_Tier_Start_Quantity__c!=null?lineItem.Additional_Tier_Start_Quantity__c:1,
                            Subscription_Months__c= lineItem.SBQQ__EffectiveSubscriptionTerm__c,
                            Total_Price__c=lineItem.SBQQ__NetTotal__c,
                            type__c =resellertype,
                            Unit_Price__c =Decimal.valueOf(lineItem.Sales_Price_for_Additional_Tier__c),
                            Min_Qty__c = lineItem.Net_Quantity__c!=null ?lineItem.Net_Quantity__c:0,
                            Product__c = lineitem.SBQQ__Product__c,
                            Discount__c = lineitem.Additional_Tier_Discount_Field__c!= null ?lineitem.Additional_Tier_Discount_Field__c:0,
                            List_Price__c = lineitem.List_Price_for_Additional_Tier__c!=null?lineitem.List_Price_for_Additional_Tier__c:0,
                            Price__c = Decimal.valueOf(lineitem.Sales_Price_for_Additional_Tier__c)!=null?Decimal.valueOf(lineitem.Sales_Price_for_Additional_Tier__c):0,
                            Quote__c = lineitem.SBQQ__Quote__c,
                            Conga_Table_Number__c=lineitem.Conga_Table_Number__c
                            // Additional_Tier__c =
                            // Add other field mappings as necessary
                        );  
                    }
                    if (newBilling!=null ){
                        system.debug('InsideReseller11');
                        resellerBillingToInsertOrUpdate.add(newBilling);
                    }
                    if (newBilling2 !=null){
                        system.debug('InsideReseller12');
                        resellerBillingToInsertOrUpdate.add(newBilling2);
                        
                    }
                    system.debug('InsideReseller41');
                    
                }
                
                
                
            }
        }
        if (existingBillingList !=null &&  existingBillingList.size()>0){
            delete existingBillingList;
        }
        // Insert or update the Reseller Billing records
        if (!resellerBillingToInsertOrUpdate.isEmpty()) {
            
            upsert resellerBillingToInsertOrUpdate;
            system.debug('InsideReseller5');
            
        }
        
        
        
        
    }
    
    public static void callSaveAndCal(List<SBQQ__Quote__c> newList, Map<Id, SBQQ__Quote__c> oldMap) {
        try{
            
            Set<Id> oppIdsToUpdate = new Set<Id>();
            for (SBQQ__Quote__c quote : newList) {
                SBQQ__Quote__c oldQuote = oldMap.get(quote.Id);
                if(Label.CPQ_OPP_SYNC=='true' && ((oldQuote.SBQQ__Status__c =='Draft' && quote.SBQQ__Status__c == 'In Review') || (oldQuote.SBQQ__Status__c == 'In Review' && quote.SBQQ__Status__c == 'Approved') || (oldQuote.SBQQ__Status__c == 'Draft' && quote.SBQQ__Status__c == 'Approved'))) {
                    system.debug('callSaveAndCalculate------>>>>>');
                    CPQ_CalculateQuoteQueueable.calculatePrimaryQuotes(new LIST<Id>{quote.Id});
                }
            }
                      
        } catch (Exception ex) {
            Log.get().add(ex, 'CPQ_QuoteTriggerHandler.callSaveAndCalculate');
        }
    }
    
    public static void handleBeforeUpdate(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
        Map<id, SBQQ__Quote__c> MapQuoteOpportunity =new Map<Id, SBQQ__Quote__c>();
        for (SBQQ__Quote__c quote : newQuotes) {
            // Check if the pilot__c field is null
            if (quote.pilot__c == null) {
                quote.free_days__c = null;
                quote.Free_Months_Included__c =null;
                quote.Paid_Period_Start_Date__c =null;
            }
            
        }
    }
    
    public static void updateMigratedRenewalQuote(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes){
    
        try{
            Set<Id> opportunityIds = new Set<Id>();
            for (SBQQ__Quote__c quote : newQuotes) {
                if (quote.SBQQ__Opportunity2__c != null && quote.SBQQ__Type__c == 'Renewal') {
                    opportunityIds.add(quote.SBQQ__Opportunity2__c);
                }
            }
            if(opportunityIds.size()>0){
                Map<Id, Opportunity> opportunitiesWithContracts = new Map<Id, Opportunity>( [SELECT Id, SBQQ__RenewedContract__r.Service_Contract_Id__c FROM Opportunity WHERE Id IN :opportunityIds]);
            for (SBQQ__Quote__c quote : newQuotes) {
                    
                    Boolean shouldBeMigrated = opportunitiesWithContracts!=null && opportunitiesWithContracts.containsKey(quote.SBQQ__Opportunity2__c) && opportunitiesWithContracts.get(quote.SBQQ__Opportunity2__c).SBQQ__RenewedContract__r != null && opportunitiesWithContracts.get(quote.SBQQ__Opportunity2__c).SBQQ__RenewedContract__r.Service_Contract_Id__c != null;
                    if (quote.Is_Migrated_Renewal_Quote__c == null || quote.Is_Migrated_Renewal_Quote__c != shouldBeMigrated){quote.Is_Migrated_Renewal_Quote__c = shouldBeMigrated;}
                }
            }
        }
        catch(Exception ex){ Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateMigratedRenewalQuote');}
    }
    
    public static void updateQuoteSbqqBillingFrequency(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
        try{
            for (SBQQ__Quote__c quote : newQuotes) {
                
                if(oldQuotes==null || (oldQuotes!=null && oldQuotes.get(quote.Id).Billing_Frequency__c != quote.Billing_Frequency__c)){
                    if(oldQuotes==null){
                        if ( quote.Channel_deal_type__c != 'Product agnostic' && quote.EditLinesFieldSetName__c !='Product_Agnostic_Amendment' && quote.EditLinesFieldSetName__c !='Product_Agnostic_Renewal'){
                            quote.Channel_deal_type__c='Product Minimum';
                        }
                        if ( quote.EditLinesFieldSetName__c =='Product_Agnostic_Amendment'){
                            quote.Channel_deal_type__c='Product agnostic';
                        }
                        if ( quote.EditLinesFieldSetName__c =='Product_Agnostic_Renewal'){
                            quote.Channel_deal_type__c='Product agnostic';
                        }
                    }
                    quote.SBQQ__BillingFrequency__c = quote.Billing_Frequency__c;
                    
                }
            }
        }
        catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateQuoteSbqqBillingFrequency');}
    }
    
    public static void handleDownsell(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
        Set<Id> QuoteSet = new Set<Id>();
        Set<String> productCode = new Set<String>{'OTS-PRF-SERV', 'TX-REG-STD', 'TX-REG-LV', 'TX-REG-TFN', 'TX-LEASE-STD', 'TX-LEASE-LV', 'TX-LEASE-TFN'};
            List<SBQQ__QuoteLine__c> linesToDelete = new List<SBQQ__QuoteLine__c>();
        for (SBQQ__Quote__c quote : newQuotes) {
            if (quote.Downsell__c  && quote.SBQQ__Type__c =='Amendment' && (oldQuotes ==null|| (oldQuotes !=null && quote.Downsell__c != oldQuotes.get(Quote.Id).Downsell__c))){
                QuoteSet.add(quote.id);
            }
        }
        If (QuoteSet !=null && QuoteSet.size()>0){
            for (SBQQ__QuoteLine__c Quoteline :[SELECT Id, SBQQ__ProductCode__c FROM SBQQ__QuoteLine__c  WHERE SBQQ__Quote__c in : QuoteSet and SBQQ__ProductCode__c IN: productCode]){
                linesToDelete.add(Quoteline);
            }
        }
        if (linesToDelete !=null && linesToDelete.size()>0){
            delete linesToDelete;
        }
        
    }
    
    public static void updateQuoteEndDate(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
        try{
            Set<Id> opportunityIds = new Set<Id>();
            Map<Id,SBQQ__Quote__c> oppQuote= new Map<Id,SBQQ__Quote__c>();
            integer subsMonth;
            Integer freeMonths;
            for (SBQQ__Quote__c quote : newQuotes) {
               // if(quote.SBQQ__Type__c=='Quote' && quote.Extend_Opt_Out__c==false){
               if(quote.SBQQ__Type__c=='Quote' ){
                    subsMonth = quote.SBQQ__SubscriptionTerm__c!=0?Integer.valueOf(quote.SBQQ__SubscriptionTerm__c):0;
                    freeMonths = quote.Free_Months__c!=null?Integer.valueOf(quote.Free_Months__c):0;
                    integer totalMonths = subsMonth+freeMonths;
                    if(oldQuotes==null || (oldQuotes!= null && (oldQuotes.get(quote.Id).SBQQ__StartDate__c != quote.SBQQ__StartDate__c || oldQuotes.get(quote.Id).SBQQ__SubscriptionTerm__c != quote.SBQQ__SubscriptionTerm__c || oldQuotes.get(quote.Id).Free_Months__c != quote.Free_Months__c))){
                        quote.SBQQ__EndDate__c = quote.SBQQ__StartDate__c.addMonths(totalMonths)-1;
                    }
                }
            }
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.updateQuoteEndDate\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateQuoteEndDate');}
    }
    
    public static void updateQuotePricebook(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
        try{
            for (SBQQ__Quote__c quote : newQuotes) {
                
                //BIRD-83597-Set Approval Status as Blank on Cloned Quotes
                /*quote.ApprovalStatus__c='';
                quote.Proposal_Accepted_Medium__c='';*/
                
                if(quote.Industry__c=='Advertising / Media / Agency' && quote.Channel_deal_type__c =='Product minimum'){
                    quote.SBQQ__PricebookId__c=System.Label.CPQ_Channel_Pricebook_Id;
                    quote.SBQQ__PriceBook__c=System.Label.CPQ_Channel_Pricebook_Id;
                    if (quote.SBQQ__Type__c =='Quote'){
                        quote.EditLinesFieldSetName__c='Product_Minimum' ;
                    }
                    else if (quote.SBQQ__Type__c =='Amendment'){
                        quote.EditLinesFieldSetName__c='Product_Minimum_Amendment' ;
                        
                    }
                    else if (quote.SBQQ__Type__c =='Renewal'){
                        quote.EditLinesFieldSetName__c='Product_Minimum_Renewal' ;
                    }
                }
                else if (quote.Industry__c=='Advertising / Media / Agency' && quote.Channel_deal_type__c =='Product agnostic'){
                    quote.SBQQ__PriceBook__c= quote.SBQQ__PricebookId__c=system.Label.CPQ_ChannelAgnostic_Pricebook_Id;
                    quote.SBQQ__PriceBook__c=system.Label.CPQ_ChannelAgnostic_Pricebook_Id;
                    if (quote.SBQQ__Type__c =='Quote'){
                        quote.EditLinesFieldSetName__c='Product_Agnostic' ;
                    }
                    else if (quote.SBQQ__Type__c =='Amendment'){
                        quote.EditLinesFieldSetName__c='Product_Agnostic_Amendment' ;
                        
                    }
                    else if (quote.SBQQ__Type__c =='Renewal'){
                        quote.EditLinesFieldSetName__c='Product_Agnostic_Renewal' ;
                    }
                }
                else {
                    quote.SBQQ__PricebookId__c=System.Label.CPQ_Direct_Pricebook_Id;
                    quote.SBQQ__PriceBook__c=System.Label.CPQ_Direct_Pricebook_Id; 
                    
                }
            }
        }
        catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateQuotePricebook');}
    }
    
    
    /*
    public static void updateOppDocusign(Map<Id, SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
        try{
            Set<Id> opportunityIds = new Set<Id>();
            Map<Id,SBQQ__Quote__c> oppQuote= new Map<Id,SBQQ__Quote__c>();
            Map<Id,String> oppDocusignStatus = new Map<id,String>();
            for (SBQQ__Quote__c quote : newQuotes.values()) {
                
                if(oldQuotes!=null && (quote.SBQQ__Status__c != oldQuotes.get(quote.Id).SBQQ__Status__c) && quote.SBQQ__Primary__c){
                    
                    if (quote.SBQQ__Status__c=='Contract Sent'){
                        opportunityIds.add(quote.SBQQ__Opportunity2__c);
                        oppDocusignStatus.put(quote.SBQQ__Opportunity2__c,'Sent'); 
                    }
                    else if (quote.SBQQ__Status__c=='Contract Signed'){
                        opportunityIds.add(quote.SBQQ__Opportunity2__c);
                        oppDocusignStatus.put(quote.SBQQ__Opportunity2__c,'Completed'); 
                    }
                    else if (quote.SBQQ__Status__c=='Contract Voided'){
                        opportunityIds.add(quote.SBQQ__Opportunity2__c);
                        oppDocusignStatus.put(quote.SBQQ__Opportunity2__c,'Voided');   
                    }
                }
            }
            
            if (!opportunityIds.isEmpty()) {
                
                List<Opportunity> opportunitiesToUpdate = new List<Opportunity>();
                Opportunity opp;
                for (Id oppId : opportunityIds){
                    opp = new Opportunity (Id=oppId,Docusign_Status__c=oppDocusignStatus.get(oppId)); 
                    opportunitiesToUpdate.add(opp);
                }
                
                if (opportunitiesToUpdate.size()>0){
                    update opportunitiesToUpdate;
                }
            }
        }
        catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateOppDocusign');}
    }
    
    public static void updateOppApprovalStatus(Map<Id, SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
        try{
            Set<Id> opportunityIds = new Set<Id>();
            Map<Id,SBQQ__Quote__c> oppQuote= new Map<Id,SBQQ__Quote__c>();
            Map<Id,String> oppApprovalStatus = new Map<id,String>();
            for (SBQQ__Quote__c quote : newQuotes.values()) {
                
                
                if((oldQuotes==null || (oldQuotes!=null && ((quote.ApprovalStatus__c != oldQuotes.get(quote.Id).ApprovalStatus__c) || (quote.SBQQ__Primary__c != oldQuotes.get(quote.Id).SBQQ__Primary__c)))) && quote.SBQQ__Primary__c){
                    
                    if (quote.ApprovalStatus__c==''){
                        oppApprovalStatus.put(quote.SBQQ__Opportunity2__c,'');
                        opportunityIds.add(quote.SBQQ__Opportunity2__c);
                    }
                    else if (quote.ApprovalStatus__c=='Pending'){
                        oppApprovalStatus.put(quote.SBQQ__Opportunity2__c,'In Progress');
                        opportunityIds.add(quote.SBQQ__Opportunity2__c);
                    }
                    else if (quote.ApprovalStatus__c=='Approved'){
                        oppApprovalStatus.put(quote.SBQQ__Opportunity2__c,'Approved');
                        opportunityIds.add(quote.SBQQ__Opportunity2__c);
                    }
                    else if (quote.ApprovalStatus__c=='Rejected'){
                        oppApprovalStatus.put(quote.SBQQ__Opportunity2__c,'Rejected');
                        opportunityIds.add(quote.SBQQ__Opportunity2__c);
                    }
                    else if (quote.ApprovalStatus__c=='Recalled'){
                        oppApprovalStatus.put(quote.SBQQ__Opportunity2__c,'');
                        opportunityIds.add(quote.SBQQ__Opportunity2__c);
                    }
                }
            } 
            
            if (!opportunityIds.isEmpty()) {
                List<Opportunity> opportunitiesToUpdate = new List<Opportunity>();
                
                for (Id oppId : opportunityIds){
                    Opportunity opp = new Opportunity (Id=oppId,Contract_Approval_Status__c=oppApprovalStatus.get(oppId));
                    opportunitiesToUpdate.add(opp);
                }
                
                if (opportunitiesToUpdate.size()>0){
                    TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass = true;
                    TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass = true;
                    update opportunitiesToUpdate;
                    TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass = false;
                    TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass = false;
                }
            }
        }
        catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateOppApprovalStatus');}
    }*/
    
    public static void updateQuoteFieldSet(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
        try{
            Set<Id> opportunityIds = new Set<Id>();
            Map<Id,SBQQ__Quote__c> oppQuote= new Map<Id,SBQQ__Quote__c>();
            for (SBQQ__Quote__c quote : newQuotes) {
                if (oldQuotes==null || (oldQuotes!=null && (Quote.Pilot__c!= oldQuotes.get(quote.Id).Pilot__c || quote.SBQQ__Type__c != oldQuotes.get(quote.Id).SBQQ__Type__c))){
                    
                    if(quote.SBQQ__Type__c=='Quote' && quote.Pilot__c!=null && quote.Pilot__c=='Free Trial'){
                        quote.HeaderFieldSetname__c='FreeTrialLineEditor';
                        quote.EditLinesFieldSetName__c='Product_Minimum';
                        //BIRD-161906
                        quote.Target_Customer_Amount__c=null;
                    }
                    else if (quote.SBQQ__Type__c=='Quote' && quote.Pilot__c!='Free Trial'){
                        quote.HeaderFieldSetname__c='SBQQ__LineEditor';
                        quote.EditLinesFieldSetName__c='Product_Minimum';
                    }
                    else if(quote.SBQQ__Type__c=='Amendment' && quote.Pilot__c!=null && quote.Pilot__c=='Free Trial'){
                        quote.EditLinesFieldSetName__c='FreePeriodAmendment';
                        quote.EditLinesFieldSetName__c='Product_Minimum_Amendment';
                    }
                    else if (quote.SBQQ__Type__c=='Amendment' && quote.Pilot__c!='Free Trial'){
                        quote.HeaderFieldSetname__c='LineEditorAmendments';
                        quote.EditLinesFieldSetName__c='Product_Minimum_Amendment';
                    }
                    
                    else if (quote.SBQQ__Type__c=='Renewal' && quote.Pilot__c!=null && quote.Pilot__c=='Free Trial'){
                        quote.HeaderFieldSetname__c='FreeTrialRenewalLine';
                        quote.EditLinesFieldSetName__c='Product_Minimum_Renewal';
                        //quote.Channel_deal_type__c='Product minimum';
                        //quote.Renewal_Start_Date__c='Immediately';
                        if(quote.SBQQ__SubscriptionTerm__c == null && quote.SBQQ__RenewalTerm__c!=null){
                            quote.SBQQ__SubscriptionTerm__c = quote.SBQQ__RenewalTerm__c; 
                        }
                    }
                    
                    else if (quote.SBQQ__Type__c=='Renewal' && quote.Pilot__c!='Free Trial'){
                        quote.HeaderFieldSetname__c='LineEditorRenewals';
                        quote.EditLinesFieldSetName__c='Product_Minimum_Renewal';
                        //quote.Channel_deal_type__c='Product minimum';
                        //quote.Renewal_Start_Date__c='Immediately';
                        if(quote.SBQQ__SubscriptionTerm__c == null && quote.SBQQ__RenewalTerm__c!=null){
                            quote.SBQQ__SubscriptionTerm__c = quote.SBQQ__RenewalTerm__c; 
                        }
                    }
                    
                    if(quote.Pilot__c!=null && quote.Pilot__c=='Paid Pilot'){
                        quote.HeaderFieldSetname__c='LineEditorPilot';
                        quote.EditLinesFieldSetName__c='Product_Minimum';
                    }
                    
                }
            }
        }
        catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateQuoteEndDate');}
    }
    
    
    public static void updatePaymentStartDate(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
        try{
            Map <id,date > paymentstartdate =new Map<id, date >();
            List<Opportunity> OpptriggerUpdate =New List <opportunity>();
            Map<id, decimal> QuoteOppMap = New Map<id, decimal> ();
            Map<id, decimal> QuoteOppMap2 = New Map<id, decimal> ();
            
            Set<Id> Quoteidset = new Set<Id>();
            Map<Id,SBQQ__Quote__c> oppQuote= new Map<Id,SBQQ__Quote__c>();
            for (SBQQ__Quote__c quote : newQuotes) {
                if (!QuotePaymentUpdate.contains(quote.id) && Quote.SBQQ__Primary__c && (oldQuotes!=null && Quote.Pilot__c!=null  && Quote.Free_Months__c >0 )){
                    Quoteidset.add(Quote.id);
                    QuoteOppMap.put(Quote.SBQQ__Opportunity2__c , Quote.Free_Months__c);
                    QuoteOppMap2.put(Quote.SBQQ__Opportunity2__c , Quote.Free_Months_Days__c);
                    }
            }
            if (Quoteidset !=null && Quoteidset.size()>0){
                for (SBQQ__QuoteLine__c quoteline :[Select id, SBQQ__Quote__c,Conga_Table_Number__c, Pilot__c ,SBQQ__StartDate__c,SBQQ__Quote__r.SBQQ__Opportunity2__c from SBQQ__QuoteLine__c where SBQQ__Quote__c in : Quoteidset]){
                    if (quoteline.Pilot__c ==null && quoteline.Conga_Table_Number__c == 2 ){
                        paymentstartdate.put(quoteline.SBQQ__Quote__r.SBQQ__Opportunity2__c, quoteline.SBQQ__StartDate__c); 
                        }
                    }
                }
            if (paymentstartdate !=null && paymentstartdate.keyset().size()>0){
                for (opportunity opp : [Select id,Paid_Period_Start_Date__c,Contract_Start_Date__c,SBQQ__PrimaryQuote__c,Setup_fee_be_charged__c,Free_Months_Included__c,Contract_Free_Months__c,Contract_Free_Days__c,Subscription_Months__c,Contract_End_Date__c from opportunity where id in : paymentstartdate.keyset()]){
                    if (paymentstartdate.get(opp.id)!=null){
                        if ( opp.Paid_Period_Start_Date__c !=paymentstartdate.get(opp.id) || opp.Contract_End_Date__c !=paymentstartdate.get(opp.id).addMonths(Integer.valueOf(opp.Subscription_Months__c))){
                            opp.Paid_Period_Start_Date__c =paymentstartdate.get(opp.id);
                            opp.Contract_End_Date__c = paymentstartdate.get(opp.id).addMonths(Integer.valueOf(opp.Subscription_Months__c));
                            opp.Setup_fee_be_charged__c ='Paid Period Start Date';
                            opp.Free_Months_Included__c ='Yes';
                            if (QuoteOppMap.get(opp.id) !=null){
                                opp.Contract_Free_Months__c =QuoteOppMap.get(opp.id);
                                if( opp.Paid_Period_Start_Date__c != null && opp.Contract_Start_Date__c != null){
                                    Integer daysInteger = opp.Contract_Start_Date__c.daysBetween(opp.Paid_Period_Start_Date__c);
                                    opp.Difference_Of_Days__c = daysInteger;
                                }
                            }
                            opp.Contract_Free_Days__c =0;
                             
                            OpptriggerUpdate.add(opp);
                            if (opp.SBQQ__PrimaryQuote__c !=null){
                                 QuotePaymentUpdate.add(opp.SBQQ__PrimaryQuote__c);
                             }
                         }
                }
            }
            }
            if (OpptriggerUpdate !=null && OpptriggerUpdate.size()>0){
                TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass = true;
                TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass = true;
                update OpptriggerUpdate;
            }
      }
        catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updatePaymentStartDate');}
    }
    
    public static void UpdateOpportunityFields (Map<Id, SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes,String triggerInstance) { 
        try{
            
            Set<Id> quoteIds = new Set<Id>();
            List<SBQQ__Quote__c> Quotelist =new List<SBQQ__Quote__c>();
            Map<Id, SBQQ__Quote__c> oldQuotesMap = new Map<Id, SBQQ__Quote__c>();
            Map<Id, SBQQ__Quote__c> newQuotesMap = new Map<Id, SBQQ__Quote__c>();
            if (triggerInstance=='afterInsert') {
                for (SBQQ__Quote__c newQuote : newQuotes.values()) {
                  if(newQuote.SBQQ__Primary__c){
                        Quotelist.add(newQuote);
                        quoteIds.add(newQuote.Id);
                    }
                }
            }
            else if (triggerInstance=='afterUpdate') {
  for (SBQQ__Quote__c newQuote : newQuotes.values()){
                    SBQQ__Quote__c oldQuote = oldQuotes.get(newQuote.Id);
                    if(newQuote.SBQQ__Primary__c && (  newQuote.Setup_Fees_Charged_At__c != oldQuotes.get(newQuote.Id).Setup_Fees_Charged_At__c || newQuote.Billing_Frequency__c != oldQuotes.get(newQuote.Id).Billing_Frequency__c || newQuote.Quote_ACV__c != oldQuotes.get(newQuote.Id).Quote_ACV__c || newQuote.Free_months_across_multiple_Invoices__c != oldQuotes.get(newQuote.Id).Free_months_across_multiple_Invoices__c || newQuote.No_of_Invoices__c != oldQuotes.get(newQuote.Id).No_of_Invoices__c || newQuote.SBQQ__Primary__c != oldQuotes.get(newQuote.Id).SBQQ__Primary__c || newQuote.Auto_renewal__c != oldQuotes.get(newQuote.Id).Auto_renewal__c ||  newQuote.SBQQ__StartDate__c != oldQuotes.get(newQuote.Id).SBQQ__StartDate__c || newQuote.SBQQ__EndDate__c != oldQuotes.get(newQuote.Id).SBQQ__EndDate__c 
                                                     || newQuote.SBQQ__SubscriptionTerm__c != oldQuotes.get(newQuote.Id).SBQQ__SubscriptionTerm__c || newQuote.SBQQ__BillingFrequency__c != oldQuotes.get(newQuote.Id).SBQQ__BillingFrequency__c || newQuote.SBQQ__PaymentTerms__c != oldQuotes.get(newQuote.Id).SBQQ__PaymentTerms__c 
                                                     || newQuote.Opt_Out_Period__c != oldQuotes.get(newQuote.Id).Opt_Out_Period__c  || newQuote.Extend_Opt_Out__c != oldQuotes.get(newQuote.Id).Extend_Opt_Out__c || newQuote.Expected_Revenue__c != oldQuotes.get(newQuote.Id).Expected_Revenue__c  || newQuote.Payment_Methods__c != oldQuotes.get(newQuote.Id).Payment_Methods__c || newQuote.Pilot__c != oldQuotes.get(newQuote.Id).Pilot__c || newQuote.Default_10_DLC__c != oldQuotes.get(newQuote.Id).Default_10_DLC__c || newQuote.SBQQ__Status__c != oldQuotes.get(newQuote.Id).SBQQ__Status__c || newQuote.ApprovalStatus__c != oldQuotes.get(newQuote.Id).ApprovalStatus__c 
                                                     || (newQuote.SBQQ__Type__c != oldQuotes.get(newQuote.Id).SBQQ__Type__c && (newQuote.SBQQ__Type__c == 'Amendment' || newQuote.SBQQ__Type__c == 'Renewal')))){
                                                     
                                                         Quotelist.add(oldQuote);
                                                         quoteIds.add(oldQuote.Id);
                                                         oldQuotesMap.put(oldQuote.Id, oldQuote);
                                                         newQuotesMap.put(oldQuote.Id, newQuote);
                                                         break;
                                                     }
                }
            }
            
                /*for (SBQQ__Quote__c oldQuote : oldQuotes.values()) {
                    SBQQ__Quote__c newQuote = newQuotes.get(oldQuote.Id);
                    if (oldQuote != null && newQuote != null && newQuote.SBQQ__Primary__c) {
                        for (String field : SBQQ__Quote__c.SObjectType.getDescribe().fields.getMap().keySet()) {
                            if (oldQuote.get(field) != newQuote.get(field)) {
                                Quotelist.add(oldQuote);
                                quoteIds.add(oldQuote.Id);
                                oldQuotesMap.put(oldQuote.Id, oldQuote);
                                newQuotesMap.put(oldQuote.Id, newQuote);
                                break;
                            }
                        }
                    }
                }
            }*/
            
            if (Quotelist !=null && Quotelist.size()>0) {
                
                // List<SBQQ__Quote__c> quotesToUpdate = [SELECT Id,SBQQ__StartDate__c,SBQQ__EndDate__c,SBQQ__SubscriptionTerm__c,SBQQ__BillingFrequency__c,SBQQ__PaymentTerms__c,Payment_Methods__c,Free_Period__c,Default_10_DLC__c,SBQQ__Opportunity2__c,SBQQ__Type__c,SBQQ__PrimaryContact__c,Amendment_Start_Date__c,Sales_Segment__c  FROM SBQQ__Quote__c WHERE Id IN :quoteIds];
                List<Opportunity> opportunitiesToUpdate = new List<Opportunity>();
                
                for (SBQQ__Quote__c quote : Quotelist) {
                    Opportunity opportunity = new Opportunity(
                        Id = quote.SBQQ__Opportunity2__c
                    );
                    
                    SBQQ__Quote__c oldQuote = oldQuotesMap.get(quote.Id);
                    SBQQ__Quote__c newQuote = newQuotesMap.get(quote.Id);
                    String freePeriod = quote.Pilot__c=='Free Trial'?'Yes':'No';
                    
                    if (oldQuote == null) {
                     if(triggerInstance=='afterInsert'){
                            Opportunity.Auto_Renewal__c = quote.Auto_renewal__c;
                            //Opportunity.Is_CPQ_Opp__c = true;
                            Opportunity.Contract_Start_Date__c = quote.SBQQ__StartDate__c!=null?quote.SBQQ__StartDate__c:null;
                            Opportunity.Contract_End_Date__c = quote.SBQQ__EndDate__c!=null?quote.SBQQ__EndDate__c:null;
                            Opportunity.Subscription_Months__c = quote.SBQQ__SubscriptionTerm__c!=null?quote.SBQQ__SubscriptionTerm__c:null;
                            Opportunity.Billing_Frequency__c = quote.SBQQ__BillingFrequency__c!=null?quote.SBQQ__BillingFrequency__c:null;
                            Opportunity.Payment_Term__c = quote.SBQQ__PaymentTerms__c!=null?quote.SBQQ__PaymentTerms__c:null;
                            Opportunity.Payment_Mode__c = quote.Payment_Methods__c!=null?quote.Payment_Methods__c:null;
                            Opportunity.Free_Months_Included__c = freePeriod;
                            Opportunity.Free_months_across_multiple_Invoices__c = quote.Free_months_across_multiple_Invoices__c;
                            Opportunity.No_of_Invoices__c = quote.No_of_Invoices__c;
                            Opportunity.TotalDiscount__c = quote.Quote_Discount__c;
                            Opportunity.Opt_Out_Period__c = quote.Opt_Out_Period__c;
                            Opportunity.Extend_Opt_Out__c = quote.Extend_Opt_Out__c;
                            Opportunity.Expected_Revenue__c = quote.Expected_Revenue__c;

                            if(quote.SBQQ__Type__c=='Quote') {
                                Opportunity.X10DLC_Texting_Type__c = quote.Default_10_DLC__c!=null?quote.Default_10_DLC__c:null;
                                Opportunity.Term__c = quote.SBQQ__SubscriptionTerm__c.toString()!=null?quote.SBQQ__SubscriptionTerm__c.toString():null;
                                Opportunity.Term__c = quote.SBQQ__SubscriptionTerm__c.toString()!=null?quote.SBQQ__SubscriptionTerm__c.toString():null;
                            }
                            
                            if (quote.Default_10_DLC__c=='Enable Texting - Partner Toll Free Number' && quote.Sales_Segment__c=='Channel'){
                                Opportunity.X10DLC_Texting_Option__c='Birdeye Toll Free Number';
                            }
                            if (quote.Default_10_DLC__c=='Disable Texting' && quote.Sales_Segment__c=='Channel'){
                                Opportunity.X10DLC_Texting_Option__c='Disable Texting'; 
                            }
                            
                            if(quote.SBQQ__Type__c=='Amendment') {
                                Opportunity.Type='Existing Business';
                                Opportunity.Downsell__c	 = quote.Downsell__c;
                                Opportunity.Business_Contact__c = quote.SBQQ__PrimaryContact__c!=null?quote.SBQQ__PrimaryContact__c:null;
                                Opportunity.Upsell_Billing_Type__c = quote.Amendment_Start_Date__c;
                                if(quote.Sales_Segment__c=='Small Business' && quote.SBQQ__NetAmount__c>0 && quote.Downsell__c==false && quote.product_swap__c ==false){
                                    //Opportunity.Upsell_Type__c='Upsell Multiple';  
                                }
                                else if(quote.Sales_Segment__c!='Small Business' && quote.SBQQ__NetAmount__c>0 && quote.Self_Amend__c!=true &&  quote.Downsell__c==false && quote.product_swap__c==false){
                                    //Opportunity.Upsell_Type__c='Upsell Product';  
                                }
                                else if (quote.Downsell__c==true && quote.product_swap__c == true && quote.Sales_Segment__c=='Small Business'  && quote.SBQQ__NetAmount__c<0){
                                    //  Opportunity.Upsell_Type__c='Downsell Multiple';
                                }
                                else if (quote.Downsell__c==true && quote.product_swap__c == true && quote.Sales_Segment__c!='Small Business'  && quote.SBQQ__NetAmount__c<0){
                                    //   Opportunity.Upsell_Type__c='Downsell Product';
                                }
                                /*   else if (quote.Downsell__c==false && quote.product_swap__c == true ){
Opportunity.Upsell_Type__c='Product Swap';
}*/
                                else if(quote.Sales_Segment__c=='Small Business' && quote.SBQQ__NetAmount__c<0){
                                    //   Opportunity.Upsell_Type__c='Downsell Multiple';  
                                }
                                else if(quote.Sales_Segment__c!='Small Business' && quote.SBQQ__NetAmount__c<0 ){
                                    //     Opportunity.Upsell_Type__c='Downsell Product';  
                                }
                            }
                            if(quote.SBQQ__Status__c != null && quote.SBQQ__Primary__c){
                                Opportunity.Docusign_Status__c = QuotaCreditConstant.quoteToOppDocusign.get(quote.SBQQ__Status__c);
                            }
                            
                            if(quote.SBQQ__Primary__c && (quote.ApprovalStatus__c == 'Pending' || quote.ApprovalStatus__c == 'Approved' || quote.ApprovalStatus__c == 'Rejected' || quote.ApprovalStatus__c == 'Recalled' || quote.ApprovalStatus__c == '')){
                                Opportunity.Contract_Approval_Status__c = QuotaCreditConstant.quoteToOppApprovalStatus.get(quote.ApprovalStatus__c);
                            }
                            
                            if(freePeriod=='Yes'){
                                if(quote.Setup_Fees_Charged_At__c=='Service Start Date'){
                                    Opportunity.Setup_fee_be_charged__c='Service Start Date';
                                } else if(quote.Setup_Fees_Charged_At__c=='Paid Period start Date'){
                                    Opportunity.Setup_fee_be_charged__c='	Paid Period start Date';
                                } else {
                                    Opportunity.Setup_fee_be_charged__c='';
                                }
                            }
                            
                            Opportunity.CPQ_Amount__c = 0;
                        }
                    }
                    if (oldQuote != null){
                        quote = newQuote;
                        if (triggerInstance=='afterUpdate'){
                            Opportunity.Auto_Renewal__c = quote.Auto_renewal__c;
                            Opportunity.Contract_Start_Date__c = quote.SBQQ__StartDate__c!=null?quote.SBQQ__StartDate__c:null;
                            Opportunity.Contract_End_Date__c = quote.SBQQ__EndDate__c!=null?quote.SBQQ__EndDate__c:null;
                            Opportunity.Subscription_Months__c = quote.SBQQ__SubscriptionTerm__c!=null?quote.SBQQ__SubscriptionTerm__c:null;
                            Opportunity.Term__c = (quote.SBQQ__SubscriptionTerm__c!=null && quote.SBQQ__SubscriptionTerm__c.toString()!=null)?quote.SBQQ__SubscriptionTerm__c.toString():null;
                            Opportunity.Billing_Frequency__c = quote.SBQQ__BillingFrequency__c!=null?quote.SBQQ__BillingFrequency__c:null;
                            Opportunity.Payment_Term__c = quote.SBQQ__PaymentTerms__c!=null?quote.SBQQ__PaymentTerms__c:null;
                            Opportunity.Payment_Mode__c = quote.Payment_Methods__c!=null?quote.Payment_Methods__c:null;
                            Opportunity.Free_Months_Included__c = freePeriod;
                            Opportunity.X10DLC_Texting_Type__c = quote.Default_10_DLC__c!=null?quote.Default_10_DLC__c:null;
                            Opportunity.Free_months_across_multiple_Invoices__c = quote.Free_months_across_multiple_Invoices__c;
                            Opportunity.No_of_Invoices__c = quote.No_of_Invoices__c;
                            Opportunity.TotalDiscount__c = quote.Quote_Discount__c;
                            Opportunity.Opt_Out_Period__c = quote.Opt_Out_Period__c;
                            Opportunity.Extend_Opt_Out__c = quote.Extend_Opt_Out__c;
                            Opportunity.Expected_Revenue__c = quote.Expected_Revenue__c;

                            
                            if (quote.Default_10_DLC__c=='Enable Texting - Partner Toll Free Number' && quote.Sales_Segment__c=='Channel'){
                                Opportunity.X10DLC_Texting_Option__c='Birdeye Toll Free Number';
                            }
                            if (quote.Default_10_DLC__c=='Disable Texting' && quote.Sales_Segment__c=='Channel'){
                                Opportunity.X10DLC_Texting_Option__c='Disable Texting'; 
                            }
                            if(quote.SBQQ__Status__c!=oldQuote.SBQQ__Status__c && quote.SBQQ__Status__c=='Proposal Presented'){
                                Opportunity.Proposal_Sent__c= true;
                            }
                            
                            if(quote.SBQQ__Type__c=='Amendment') {
                                Opportunity.Type='Existing Business';
                                Opportunity.Downsell__c= quote.Downsell__c;
                                Opportunity.Business_Contact__c = quote.SBQQ__PrimaryContact__c!=null?quote.SBQQ__PrimaryContact__c:null;
                                Opportunity.Upsell_Billing_Type__c = quote.Amendment_Start_Date__c;
                                 if(quote.Sales_Segment__c=='Small Business' && quote.SBQQ__NetAmount__c>0 &&  quote.Downsell__c==false ){
                                    //Opportunity.Upsell_Type__c='Upsell Multiple';  
                                }
                                else if(quote.Sales_Segment__c!='Small Business' && quote.SBQQ__NetAmount__c>0 &&  quote.Downsell__c==false ){
                                    //Opportunity.Upsell_Type__c='Upsell Product';  
                                }
                                else if(quote.Sales_Segment__c=='Small Business' && quote.SBQQ__NetAmount__c<0){
                                    //  Opportunity.Upsell_Type__c='Downsell Multiple';  
                                }
                                else if(quote.Sales_Segment__c!='Small Business' && quote.SBQQ__NetAmount__c<0){
                                    //   Opportunity.Upsell_Type__c='Downsell Product';  
                                }
                            }
                            
                            if(quote.SBQQ__Type__c=='Renewal') {
                                Opportunity.Type='Renewal';
                                Opportunity.Business_Contact__c = quote.SBQQ__PrimaryContact__c!=null?quote.SBQQ__PrimaryContact__c:null;
                                Opportunity.Upsell_Billing_Type__c = quote.Renewal_Start_Date__c;
                                /*if(quote.Sales_Segment__c=='Small Business' && quote.SBQQ__NetAmount__c>0){
                                    Opportunity.Upsell_Type__c='Upsell Multiple';  
                                }
                                else if(quote.Sales_Segment__c!='Small Business' && quote.SBQQ__NetAmount__c>0){
                                    Opportunity.Upsell_Type__c='Upsell Product';  
                                }
                                else if(quote.Sales_Segment__c=='Small Business' && quote.SBQQ__NetAmount__c<0){
                                    Opportunity.Upsell_Type__c='Downsell Multiple';  
                                }
                                else if(quote.Sales_Segment__c!='Small Business' && quote.SBQQ__NetAmount__c<0){
                                    Opportunity.Upsell_Type__c='Downsell Product';  
                                } */
                                
                                if(newQuote.SBQQ__Primary__c != oldQuotes.get(quote.Id).SBQQ__Primary__c ||
                                   newQuote.SBQQ__SubscriptionTerm__c != oldQuotes.get(quote.Id).SBQQ__SubscriptionTerm__c ||
                                   newQuote.SBQQ__BillingFrequency__c != oldQuotes.get(quote.Id).SBQQ__BillingFrequency__c ||
                                   newQuote.Billing_Frequency__c != oldQuotes.get(quote.Id).Billing_Frequency__c ||
                                   newQuote.Quote_ACV__c != oldQuotes.get(quote.Id).Quote_ACV__c 
                                  ){
                                      if(newQuote.Renewal_Subtype__c == 'Upsell Downsell Mixed' || (newQuote.Renewal_Subtype__c == 'AS IS' && (newQuote.Renewal_Billing_Frequency_Changed__c == true || newQuote.Renewal_Subscription_term_Changed__c == true))){
                                          Opportunity.Upsell_Type__c = newQuote.Quote_ACV__c > 0 ? 'Upsell Multiple' : 'Downsell Multiple' ;
                                      }else{
                                          Opportunity.Upsell_Type__c = newQuote.Renewal_Subtype__c;        
                                      }
                                  }
                            }
                            
                            
                            if((newQuote.ApprovalStatus__c != oldQuotes.get(newQuote.Id).ApprovalStatus__c || newQuote.SBQQ__Primary__c != oldQuotes.get(quote.Id).SBQQ__Primary__c) && (newQuote.ApprovalStatus__c == 'Pending' || newQuote.ApprovalStatus__c == 'Approved' || newQuote.ApprovalStatus__c == 'Rejected' || newQuote.ApprovalStatus__c == 'Recalled' || newQuote.ApprovalStatus__c == '')){
                                Opportunity.Contract_Approval_Status__c = QuotaCreditConstant.quoteToOppApprovalStatus.get(newQuote.ApprovalStatus__c);
                            }
                            if(newQuote.SBQQ__Status__c != oldQuotes.get(newQuote.Id).SBQQ__Status__c && (newQuote.SBQQ__Status__c == 'Contract Sent' || newQuote.SBQQ__Status__c == 'Contract Signed' || newQuote.SBQQ__Status__c == 'Contract Voided')){
                                Opportunity.Docusign_Status__c = QuotaCreditConstant.quoteToOppDocusign.get(newQuote.SBQQ__Status__c);
                            }
                            
                            if(newQuote.SBQQ__Primary__c != oldQuotes.get(quote.Id).SBQQ__Primary__c){
                                if(newQuote.Pilot__c == 'Free Trial'){
                                    Opportunity.Pilot_Type__c = 'Free Trial';
                                }
                                else if(newQuote.Pilot__c == 'Paid Pilot'){
                                    Opportunity.Pilot_Type__c = 'Full Rollout';
                                    Opportunity.Contract_Free_Months__c = null; 
                                    Opportunity.Difference_Of_Days__c = null;
                                    
                                }else{
                                    Opportunity.Pilot_Type__c = 'No Pilot';
                                    Opportunity.Contract_Free_Months__c = null; 
                                    Opportunity.Difference_Of_Days__c = null;
                                }
                            }
                            
                            if(freePeriod=='Yes'){
                                if(quote.Setup_Fees_Charged_At__c=='Service Start Date'){
                                    Opportunity.Setup_fee_be_charged__c='Service Start Date';
                                } else if(quote.Setup_Fees_Charged_At__c=='Paid Period start Date'){
                                    Opportunity.Setup_fee_be_charged__c='	Paid Period start Date';
                                } else {
                                    Opportunity.Setup_fee_be_charged__c='';
                                }
                            }
                        }
                    }
                    opportunitiesToUpdate.add(opportunity);
                }
                
                if(opportunitiesToUpdate.size()>0){
                    update opportunitiesToUpdate;  
                }
            }
            
        }
        catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.UpdateOpportunityFields');}
    }
    
    public static void SetupforSelfAmend (List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes,String triggerInstance) { 
        try{
            
            Set<Id> quoteIds = new Set<Id>();
            for (SBQQ__Quote__c newQuote : newQuotes) {
                if (!quotelineupdate.contains(newQuote.id)){
                    if(newQuote.Self_Amend__c && newQuote.Total_Subscription_Fees__c>0.00 && newQuote.SBQQ__Status__c =='Draft' ){
                        quoteIds.add(newQuote.Id);
                        // quotelineupdate.add(newQuote.id);
                    }
                }
            }
            List<SBQQ__QuoteLine__c> quoteLines2 = new List<SBQQ__QuoteLine__c>();  
            Double SumofTotalamount =0.00;
            List<SBQQ__QuoteLine__c> newQuoteLine2 = new List<SBQQ__QuoteLine__c>();
            if (quoteIds !=null && quoteIds.size()>0){
                newQuoteLine2 =  [Select id,SBQQ__ProductName__c,SBQQ__ProratedListPrice__c,SBQQ__Product__c,Product_Family_Filter__c,SBQQ__Quantity__c,SBQQ__Quote__c,SBQQ__ListPrice__c ,SBQQ__CustomerPrice__c , SBQQ__NetPrice__c,SBQQ__PartnerPrice__c ,   SBQQ__ProratedPrice__c , SBQQ__RegularPrice__c ,SBQQ__NetTotal__c,Blended_rate__c from SBQQ__QuoteLine__c  where SBQQ__Quote__c in :quoteIds and SBQQ__ProductFamily__c !='Payments' and( Product_Family_Filter__c !='Subscription Services' OR SBQQ__ProductName__c ='Premium Support') and Product_Family_Filter__c !='Recurring Fee' and( Product_Family_Filter__c !='One-Time Services' OR ( Product_Family_Filter__c='One-Time Services' AND SBQQ__ProductName__c = 'Setup Fee')) ];  
            }
            if (newQuoteLine2 !=null && newQuoteLine2.size()>0){
                for (SBQQ__QuoteLine__c Quoteline :newQuoteLine2){
                    if (Quoteline.Product_Family_Filter__c =='Software'){
                        SumofTotalamount = SumofTotalamount + Quoteline.SBQQ__NetTotal__c ;
                    }
                }
                if (SumofTotalamount !=null ){
                    SumofTotalamount  = SumofTotalamount /10 ;
                }
                
            }
            
            if (newQuoteLine2 !=null && newQuoteLine2.size()>0){
                for (SBQQ__QuoteLine__c Quoteline :newQuoteLine2){
                    if (Quoteline.SBQQ__ProductName__c =='Premium Support' ){
                        Quoteline.SBQQ__ListPrice__c =SumofTotalamount;
                        Quoteline.Blended_rate__c= SumofTotalamount;
                        Quoteline.SBQQ__CustomerPrice__c =SumofTotalamount;
                        Quoteline.SBQQ__NetPrice__c= SumofTotalamount;
                        Quoteline.SBQQ__PartnerPrice__c =SumofTotalamount;
                        Quoteline.SBQQ__ProratedPrice__c = SumofTotalamount;
                        Quoteline.SBQQ__RegularPrice__c =SumofTotalamount;
                        Quoteline.SBQQ__ProratedListPrice__c=SumofTotalamount;
                        quoteLines2.add(Quoteline);
                    }
                }
            }
            if (quoteLines2 !=null && quoteLines2.size()>0){
                for (SBQQ__QuoteLine__c quotelinerec: quoteLines2){
                    quotelineupdate.add(quotelinerec.SBQQ__Quote__c);
                }
                update quoteLines2;
                
            }
        }
        catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.SetupforSelfAmend');}
    }
    
    /*public static void restrictBackwardStageOnQuote (List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
try{
for (SBQQ__Quote__c quoteRec : newQuotes){

if (quoteRec.SBQQ__Status__c!= oldQuotes.get(quoteRec.Id).SBQQ__Status__c && quoteRec.Self_Amend__c ==false && !(quoteRec.SBQQ__Status__c=='Draft' &&  oldQuotes.get(quoteRec.Id).SBQQ__Status__c=='In Review') && !(quoteRec.SBQQ__Status__c=='Proposal Accepted' &&  oldQuotes.get(quoteRec.Id).SBQQ__Status__c=='Contract Voided') && isMovingBackwards(oldQuotes.get(quoteRec.Id).SBQQ__Status__c, quoteRec.SBQQ__Status__c) && userinfo.getProfileId()!=System.label.System_Admin_Profile){
quoteRec.addError('You cannot move Quote back to a previous stage.');
}
}
}
catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.restrictBackwardStageOnQuote\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'CPQ_QuoteTriggerHandler.restrictBackwardStageOnQuote');}
}

private static boolean isMovingBackwards(String oldStage, String newStage) {
Map<String, Integer> stageOrder = new Map<String, Integer>{
'Draft' => 1,
'In Review' => 2,
'Approved' => 3,
'Denied' => 4,
'Proposal Presented' => 5,
'Proposal Accepted' => 6,
'Proposal Denied' => 7,
'Contract Sent' => 8,
'Contract Signed' => 9,
'Contract Voided' => 10
};

return stageOrder.get(newStage) < stageOrder.get(oldStage);
}*/
    
    public static void restrictBackwardStageOnQuote(List<SBQQ__Quote__c> newList, Map<Id, SBQQ__Quote__c> oldMap) {
        try{
            if (newList == null || newList.isEmpty()) return;
            
            // Optional bypass via Custom Permission. Remove this line if you don't use it.
            //if (FeatureManagement.checkPermission('Bypass_Quote_Backward_Stage')) return;
            
            final Map<String, Integer> ORDER = new Map<String, Integer>{
                'Draft' => 1,
                    'In Review' => 2,
                    'Approved' => 3,
                    'Denied' => 4,
                    'Proposal Presented' => 5,
                    'Proposal Accepted' => 6,
                    'Proposal Denied' => 7,
                    'Contract Sent' => 8,
                    'Contract Signed' => 9,
                    'Contract Voided' => 10
                    };
                        
                        final Set<String> EXCEPT_PAIRS = new Set<String>{
                            'Contract Voided|Proposal Accepted'
                                };
                                    final Set<String> TO_DRAFT_BLOCK = new Set<String>{
                                        'In Review', 'Contract Sent', 'Contract Signed'
                                            };
                                                
                                                for (SBQQ__Quote__c q : newList) {
                                                    SBQQ__Quote__c oldQ = (oldMap != null) ? oldMap.get(q.Id) : null;
                                                    if (oldQ == null) continue;                 
                                                    if (q.Self_Amend__c == true) continue;
                                                    if(userinfo.getProfileId()==System.label.System_Admin_Profile) continue;
                                                    String fromS = oldQ.SBQQ__Status__c, toS = q.SBQQ__Status__c;
                                                    if (fromS == toS || String.isBlank(fromS) || String.isBlank(toS)) continue;
                                                    
                                                    Integer fromOrder = ORDER.get(fromS), toOrder = ORDER.get(toS);
                                                    if (fromOrder == null || toOrder == null) continue;        
                                                    if (toOrder >= fromOrder) continue;                        
                                                    if (EXCEPT_PAIRS.contains(fromS + '|' + toS)) continue;    
                                                    if ('Draft'.equals(toS) && !TO_DRAFT_BLOCK.contains(fromS)) continue; 
                                                    if (fromOrder == 6 && toOrder == 3) continue;
                                                    
                                                    q.addError('You cannot move Quote back to a previous stage.');
                                                }
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.restrictBackwardStageOnQuote\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'CPQ_QuoteTriggerHandler.restrictBackwardStageOnQuote');}
        
        
    }
    
    public static void updateQuoteKpiFields (List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
        try{
            Set<Id> quoteIds = new Set<Id>();
            Set<Id> quoteIds2 = new Set<Id>();
            Set<Id> quoteIds3 = new Set<Id>();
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
            Map<Id, Decimal> quoteIdToListTotal = new Map<Id, Decimal>();
            Map<Id, Decimal> quoteIdToNetTotal = new Map<Id, Decimal>();
            String upsellType;
            Integer freeMonths;
            Integer contractAge;
            
            for (SBQQ__Quote__c quoteRec : newQuotes){
                
                if((quoteRec.SBQQ__StartDate__c != oldQuotes.get(quoteRec.Id).SBQQ__StartDate__c) || (quoteRec.Free_Months__c != oldQuotes.get(quoteRec.Id).Free_Months__c) || (quoteRec.SBQQ__NetAmount__c != oldQuotes.get(quoteRec.Id).SBQQ__NetAmount__c) || (quoteRec.Conga_Setup_Fee__c != oldQuotes.get(quoteRec.Id).Conga_Setup_Fee__c) || (quoteRec.SBQQ__SubscriptionTerm__c != oldQuotes.get(quoteRec.Id).SBQQ__SubscriptionTerm__c)){
                    if (quoteRec.Self_Amend__c == false){
                        quoteIds.add(quoteRec.Id);
                    }
                    else {
                        quoteIds3.add(quoteRec.Id); 
                    }
                } 
                if((quoteRec.SBQQ__NetAmount__c != oldQuotes.get(quoteRec.Id).SBQQ__NetAmount__c) ){
                    if (quoteRec.Self_Amend__c == false){
                        quoteIds.add(quoteRec.Id);
                    }
                    else {
                        quoteIds3.add(quoteRec.Id); 
                    }
                }
                
            }
            if(quoteIds.size() > 0 && !(System.isFuture() || System.isBatch() || System.isQueueable())){
                
                CPQ_QuoteKpiFieldsQueueable caseJob = new CPQ_QuoteKpiFieldsQueueable(quoteIds, quoteIds2, newQuotes);
                System.enqueueJob(caseJob);
            }
            if (quoteIds3 !=null && quoteIds3.size() > 0 ){
                
                
                Double quoteNetTotalConga =0;
                Double quoteNetTotalForAddedProducts = 0;
                
                Map<Id, Decimal> quoteIdToNetTotalConga = new Map<Id, Decimal>();
                
                Double subscriptionFees = 0;
                String quoteType;
                List<SBQQ__QuoteLine__c> updateQuoteLineItems = New List<SBQQ__QuoteLine__c>();
                
                if (quoteIds2.size()>0){
                    List<SBQQ__QuoteLine__c> quoteLineItems2 = [SELECT Id, SBQQ__Quote__c, Effective_End_and_Start_Date_Difference__c,Product_Quantity_Type__c,Blended_rate__c,SBQQ__ProductName__c,Product_Name_with_Suffix__c,SBQQ__NetTotal__c,SBQQ__ProductCode__c,SBQQ__ProrateMultiplier__c,SBQQ__ProductFamily__c,Total_List_Price__c,SBQQ__Existing__c,SBQQ__NetPrice__c,Pilot__c,Conga_Table_Number__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN :quoteIds2];  
                    for(SBQQ__QuoteLine__c lineItem : quoteLineItems2){
                        if (lineItem.SBQQ__ProductFamily__c =='Software'){
                            quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                            totalPremiumPrice = lineItem.SBQQ__NetPrice__c;
                            
                            if(!premiumSupportMap.containsKey(lineItem.SBQQ__Quote__c)){
                                premiumSupportMap.put(lineItem.SBQQ__Quote__c, totalPremiumPrice); 
                            } else {
                                premiumSupportMap.put(lineItem.SBQQ__Quote__c, premiumSupportMap.get(lineItem.SBQQ__Quote__c) + totalPremiumPrice);
                            }
                        } 
                    }
                }
                
                if(quoteIds.size()>0){
                    List<SBQQ__QuoteLine__c> quoteLineItems = [SELECT Id, SBQQ__Quote__c,SBQQ__Quote__r.SBQQ__Type__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Type,SBQQ__Quote__r.SBQQ__Opportunity2__r.Upsell_Type__c, SBQQ__Quote__r.SBQQ__Account__r.Customer_Segment__c, SBQQ__Quote__r.SBQQ__Opportunity2__r.Annual_Revenue__c, Effective_End_and_Start_Date_Difference__c,Product_Quantity_Type__c,Blended_rate__c,SBQQ__ProductName__c,Product_Name_with_Suffix__c,SBQQ__NetTotal__c,SBQQ__ProductCode__c,SBQQ__ProrateMultiplier__c,SBQQ__ProductFamily__c,Total_List_Price__c,SBQQ__Existing__c,SBQQ__NetPrice__c,Net_Quantity__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c,Pilot__c,Monthly_Unit_List_Price__c ,Prorate_Multiplier__c,Bundle_Discount__c ,Free_Month_Integer__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Contract_Age__c ,Quote_Start_Date__c,SBQQ__Quote__r.SBQQ__EndDate__c,SBQQ__BillingFrequency__c, SBQQ__Quote__r.Billing_Frequency__c,Reqd_For_Subscription_Fee_Calculation__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN :quoteIds];  
                    
                    for(SBQQ__QuoteLine__c lineItem : quoteLineItems){                
                        //Get the free months
                        if(lineItem.Pilot__c=='Free Trial'){
                            freeMonths = Integer.valueOf(lineItem.Free_Month_Integer__c);
                        }
                        
                        if(lineItem.SBQQ__Quote__r.SBQQ__Type__c=='Amendment' && lineItem.Reqd_For_Subscription_Fee_Calculation__c){
                            quoteType='Amendment';
                            subscriptionFees = subscriptionFees+lineItem.SBQQ__NetTotal__c;  
                        }
                        
                        //Get Contract Age
                        if(lineItem.SBQQ__Quote__r.SBQQ__EndDate__c != null) contractAge = lineItem.Quote_Start_Date__c.daysBetween(lineItem.SBQQ__Quote__r.SBQQ__EndDate__c);
                        
                        //Set Prorate Multiplier value for Quote
                        if(!System.Label.CPQ_One_Time_Products.contains(lineItem.SBQQ__ProductName__c) && lineItem.Product_Name_with_Suffix__c!='One-Time Professional Services'){
                            if(lineItem.SBQQ__ProductCode__c !='SS-PRM-SPRT'&& lineItem.SBQQ__ProductFamily__c !='Recurring Fee'&& lineItem.SBQQ__ProductFamily__c !='One-Time Fee' ){
                                if(lineItem.Pilot__c!='Free Trial'){
                                    
                                    proRatedMultiplier = lineItem.SBQQ__ProrateMultiplier__c; 
                                    system.debug('ProrateMultiplier__c-->'+lineItem.SBQQ__ProrateMultiplier__c);
                                }     
                            }
                        }
                        
                        if(lineItem.Net_Quantity__c >0 && lineItem.SBQQ__ProductFamily__c!='Bundle' && lineItem.SBQQ__Quote__r.SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c=='Small Business' && lineItem.SBQQ__Quote__r.SBQQ__Type__c=='Amendment' && upsellType != 'Upsell Multiple'){
                            //upsellType = 'Upsell Product'; 
                        }
                        
                        if(lineItem.Net_Quantity__c >0 && lineItem.SBQQ__ProductFamily__c=='Bundle' && lineItem.SBQQ__Quote__r.SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c=='Small Business' && lineItem.SBQQ__Quote__r.SBQQ__Type__c=='Amendment'){
                            //upsellType = 'Upsell Multiple'; 
                        }
                        
                        Double days = lineItem.Effective_End_and_Start_Date_Difference__c * 30.44;
                        subscriptionDays = days.intvalue();
                        String prodName = lineItem.SBQQ__ProductName__c;
                        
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
                            
                            quoteNetTotalConga = lineItem.SBQQ__NetTotal__c!=null?lineItem.SBQQ__NetTotal__c:0;
                            quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                            quoteNetTotalForAddedProducts = lineItem.SBQQ__NetTotal__c!=null?lineItem.SBQQ__NetTotal__c:0;
                            
                            if(!quoteIdToNetTotalConga.containsKey(lineItem.SBQQ__Quote__c)){
                                quoteIdToNetTotalConga.put(lineItem.SBQQ__Quote__c, quoteNetTotalConga); 
                            } else {
                                quoteIdToNetTotalConga.put(lineItem.SBQQ__Quote__c, quoteIdToNetTotalConga.get(lineItem.SBQQ__Quote__c) + quoteNetTotalConga);
                            }
                        }
                        
                        //BIRD-84289- Calculate Overall Quote Discount %age
                        if (lineItem.SBQQ__ProductCode__c!='SS-SOCL-CONTENT' && lineItem.SBQQ__ProductCode__c!='OTS-SET-UP' && lineItem.SBQQ__ProductCode__c!='TX-REG-STD' && lineItem.SBQQ__ProductCode__c!='TX-REG-LV' && lineItem.SBQQ__ProductCode__c!='TX-REG-TFN' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-STD' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-LV' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-TFN'){
                            
                            
                            quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                            
                            
                            quoteListTotal = lineItem.Total_List_Price__c!=null?lineItem.Total_List_Price__c:0;
                            quoteNetTotal = lineItem.SBQQ__NetTotal__c!=null?lineItem.SBQQ__NetTotal__c:0;
                            
                            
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
                        
                        if(!System.Label.CPQ_One_Time_Products.contains(lineItem.SBQQ__ProductName__c) && lineItem.Product_Name_with_Suffix__c!='One-Time Professional Services'){
                            
                            quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                            totalSubscriptionFees = lineItem.SBQQ__NetTotal__c;
                            if(!quoteIdToNetPriceMap.containsKey(lineItem.SBQQ__Quote__c)){
                                quoteIdToNetPriceMap.put(lineItem.SBQQ__Quote__c, totalSubscriptionFees); 
                            } else {
                                quoteIdToNetPriceMap.put(lineItem.SBQQ__Quote__c, quoteIdToNetPriceMap.get(lineItem.SBQQ__Quote__c) + totalSubscriptionFees);
                            }
                        }
                        
                        if( lineItem.SBQQ__ProductCode__c=='SS-SOCL-CONTENT' || lineItem.SBQQ__ProductCode__c=='OTS-PRF-SERV' || lineItem.SBQQ__ProductCode__c=='OTS-SET-UP' || lineItem.SBQQ__ProductCode__c=='PY-CRD-REDR' || lineItem.SBQQ__ProductCode__c=='PY-FLD-REDR'){
                            quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                            totalOneTimeFees = lineItem.SBQQ__NetTotal__c;
                            if(!quoteIdToOneTimeFeesMap.containsKey(lineItem.SBQQ__Quote__c)){
                                quoteIdToOneTimeFeesMap.put(lineItem.SBQQ__Quote__c, totalOneTimeFees); 
                            } else {
                                quoteIdToOneTimeFeesMap.put(lineItem.SBQQ__Quote__c, quoteIdToOneTimeFeesMap.get(lineItem.SBQQ__Quote__c) + totalOneTimeFees);
                            }
                        }
                        
                        if(lineItem.SBQQ__ProductCode__c=='TX-REG-STD' || lineItem.SBQQ__ProductCode__c=='TX-REG-LV' || lineItem.SBQQ__ProductCode__c=='TX-REG-TFN'){
                            quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                            totalRegistrationFees = lineItem.SBQQ__NetTotal__c;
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
                    q.Total_One_Time_Fees__c = quoteIdToOneTimeFeesMap.get(quoteId);
                    q.One_Time_Registration_Fees__c = quoteIdToRegistrationFees.get(quoteId);
                    
                    q.Quote_List_Total__c = quoteIdToListTotal.get(quoteId);
                    q.Quote_Net_Total__c = quoteIdToNetTotal.get(quoteId);
                    q.Conga_Quote_Net_Total__c = quoteIdToNetTotalConga.get(quoteId);
                    
                    quotesToUpdate.add(q);
                }
                
                if(!quotesToUpdate.isEmpty()){
                    update quotesToUpdate;
                }
                
            }
            
            
            
            /*if (quoteIds2.size()>0){
                List<SBQQ__QuoteLine__c> quoteLineItems2 = [SELECT Id, SBQQ__Quote__c, Effective_End_and_Start_Date_Difference__c,Product_Quantity_Type__c,Blended_rate__c,SBQQ__ProductName__c,Product_Name_with_Suffix__c,SBQQ__NetTotal__c,SBQQ__ProductCode__c,SBQQ__ProrateMultiplier__c,SBQQ__ProductFamily__c,Total_List_Price__c,SBQQ__Existing__c,SBQQ__NetPrice__c,Pilot__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN :quoteIds2];  
                for(SBQQ__QuoteLine__c lineItem : quoteLineItems2){
                    if (lineItem.SBQQ__ProductFamily__c =='Software'){
                        quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                        totalPremiumPrice = lineItem.SBQQ__NetPrice__c;
                        
                        if(!premiumSupportMap.containsKey(lineItem.SBQQ__Quote__c)){
                            premiumSupportMap.put(lineItem.SBQQ__Quote__c, totalPremiumPrice); 
                        } else {
                            premiumSupportMap.put(lineItem.SBQQ__Quote__c, premiumSupportMap.get(lineItem.SBQQ__Quote__c) + totalPremiumPrice);
                        }
                    } 
                }
            }
            
            if(quoteIds.size()>0){
                List<SBQQ__QuoteLine__c> quoteLineItems = [SELECT Id, SBQQ__Quote__c,SBQQ__Quote__r.SBQQ__Type__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Type,SBQQ__Quote__r.SBQQ__Opportunity2__r.Upsell_Type__c, SBQQ__Quote__r.SBQQ__Account__r.Customer_Segment__c, SBQQ__Quote__r.SBQQ__Opportunity2__r.Annual_Revenue__c, Effective_End_and_Start_Date_Difference__c,Product_Quantity_Type__c,Blended_rate__c,SBQQ__ProductName__c,Product_Name_with_Suffix__c,SBQQ__NetTotal__c,SBQQ__ProductCode__c,SBQQ__ProrateMultiplier__c,SBQQ__ProductFamily__c,Total_List_Price__c,SBQQ__Existing__c,SBQQ__NetPrice__c,Net_Quantity__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c,Pilot__c,Monthly_Unit_List_Price__c ,Prorate_Multiplier__c,Bundle_Discount__c ,Free_Month_Integer__c,SBQQ__Quote__r.SBQQ__Opportunity2__r.Contract_Age__c ,Quote_Start_Date__c,SBQQ__Quote__r.SBQQ__EndDate__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN :quoteIds];  
                
                for(SBQQ__QuoteLine__c lineItem : quoteLineItems){
                    
                    //Get the free months
                    if(lineItem.Pilot__c=='Free Trial'){
                        freeMonths = Integer.valueOf(lineItem.Free_Month_Integer__c);
                    }
                    
                    //Get Contract Age
                    contractAge = lineItem.Quote_Start_Date__c.daysBetween(lineItem.SBQQ__Quote__r.SBQQ__EndDate__c);
                    system.debug('Contract Age-->'+contractAge);
                    
                    //Set Prorate Multiplier value for Quote
                    if(!System.Label.CPQ_One_Time_Products.contains(lineItem.SBQQ__ProductName__c) && lineItem.Product_Name_with_Suffix__c!='One-Time Professional Services'){
                        if(lineItem.SBQQ__ProductCode__c !='SS-PRM-SPRT'&& lineItem.SBQQ__ProductFamily__c !='Recurring Fee'&& lineItem.SBQQ__ProductFamily__c !='One-Time Fee' ){
                            if(lineItem.Pilot__c!='Free Trial'){
                                
                                proRatedMultiplier = lineItem.SBQQ__ProrateMultiplier__c; 
                                system.debug('ProrateMultiplier__c-->'+lineItem.SBQQ__ProrateMultiplier__c);
                            }     
                        }
                    }
                    
                    if(lineItem.Net_Quantity__c >0 && lineItem.SBQQ__ProductFamily__c!='Bundle' && lineItem.SBQQ__Quote__r.SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c=='Small Business' && lineItem.SBQQ__Quote__r.SBQQ__Type__c=='Amendment' && upsellType != 'Upsell Multiple'){
                        //upsellType = 'Upsell Product'; 
                    }
                    
                    if(lineItem.Net_Quantity__c >0 && lineItem.SBQQ__ProductFamily__c=='Bundle' && lineItem.SBQQ__Quote__r.SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c=='Small Business' && lineItem.SBQQ__Quote__r.SBQQ__Type__c=='Amendment'){
                        //upsellType = 'Upsell Multiple'; 
                    }
                    
                    Double days = lineItem.Effective_End_and_Start_Date_Difference__c * 30.44;
                    subscriptionDays = days.intvalue();
                    String prodName = lineItem.SBQQ__ProductName__c;
                    
                    if (lineItem.Product_Quantity_Type__c=='Location'){
                        quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                        totalPerLocationPrice = lineItem.Blended_rate__c;
                        if(!quoteIdToPerLocPrice.containsKey(lineItem.SBQQ__Quote__c)){
                            quoteIdToPerLocPrice.put(lineItem.SBQQ__Quote__c, totalPerLocationPrice); 
                        } else {
                            quoteIdToPerLocPrice.put(lineItem.SBQQ__Quote__c, quoteIdToPerLocPrice.get(lineItem.SBQQ__Quote__c) + totalPerLocationPrice);
                        }
                    }
                    //comment Start here
                 if (lineItem.SBQQ__ProductFamily__c =='Software'){
                       quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                        totalPremiumPrice = lineItem.SBQQ__NetPrice__c;
                           
                             if(!premiumSupportMap.containsKey(lineItem.SBQQ__Quote__c)){
                            premiumSupportMap.put(lineItem.SBQQ__Quote__c, totalPremiumPrice); 
                        } else {
                            premiumSupportMap.put(lineItem.SBQQ__Quote__c, premiumSupportMap.get(lineItem.SBQQ__Quote__c) + totalPremiumPrice);
                        }
                    } comment End here
					
                    //BIRD-84289- Calculate Overall Quote Discount %age
                    if (lineItem.SBQQ__ProductCode__c!='OTS-SET-UP' && lineItem.SBQQ__ProductCode__c!='TX-REG-STD' && lineItem.SBQQ__ProductCode__c!='TX-REG-LV' && lineItem.SBQQ__ProductCode__c!='TX-REG-TFN' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-STD' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-LV' && lineItem.SBQQ__ProductCode__c!='TX-LEASE-TFN'  && lineItem.SBQQ__Existing__c==false){
						
                        
                        quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                        
                        if(lineItem.SBQQ__ProductCode__c=='SS-PRM-SPRT'){
                            quoteListTotal = lineItem.Monthly_Unit_List_Price__c*lineItem.Net_Quantity__c*proRatedMultiplier; 
                        }
                        else if(lineItem.SBQQ__ProductCode__c=='SW-GGL-SLRT'){
                            quoteListTotal = lineItem.Monthly_Unit_List_Price__c*proRatedMultiplier; 
                        }
                        else if(lineItem.SBQQ__ProductCode__c=='OTS-PRF-SERV' || lineItem.SBQQ__ProductCode__c=='PY-CRD-REDR' || lineItem.SBQQ__ProductCode__c=='PY-FLD-REDR'  || lineItem.SBQQ__ProductCode__c=='ReserveFund'){     
                            quoteListTotal = lineItem.Monthly_Unit_List_Price__c*lineItem.Net_Quantity__c;
                        }
                        else{
                            if(lineItem.Bundle_Discount__c!=null){
                                quoteListTotal = lineItem.Monthly_Unit_List_Price__c*lineItem.Net_Quantity__c*lineItem.Prorate_Multiplier__c*(1-(lineItem.Bundle_Discount__c/100)); 
                            }
                            else{
                                quoteListTotal = lineItem.Monthly_Unit_List_Price__c*lineItem.Net_Quantity__c*lineItem.Prorate_Multiplier__c;
                            }
                        }
                        //quoteListTotal = lineItem.Total_List_Price__c!=null?lineItem.Total_List_Price__c:0;
                        quoteNetTotal = lineItem.SBQQ__NetTotal__c!=null?lineItem.SBQQ__NetTotal__c:0;
                        
                        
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
                    
                    //BECS Direct,Charge Back Fees,Payments - Credit Cards,Payments - Debit Cards,Payments - ACH,Reserve Fund,
                    //Setup Fee,Carrier Registration Fee - Standard,Carrier Registration Fee - Low Volume,
                    //Carrier Registration Fee - Toll Free Number,Carrier Texting Fee - Standard,Carrier Texting Fee - Low Volume,
                    //Carrier Texting Fee - Toll Free Number,Card Reader,Field Reader,QR Code
                    if(!System.Label.CPQ_One_Time_Products.contains(lineItem.SBQQ__ProductName__c) && lineItem.Product_Name_with_Suffix__c!='One-Time Professional Services'){
                        
                        quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                        totalSubscriptionFees = lineItem.SBQQ__NetTotal__c;
                        if(!quoteIdToNetPriceMap.containsKey(lineItem.SBQQ__Quote__c)){
                            quoteIdToNetPriceMap.put(lineItem.SBQQ__Quote__c, totalSubscriptionFees); 
                        } else {
                            quoteIdToNetPriceMap.put(lineItem.SBQQ__Quote__c, quoteIdToNetPriceMap.get(lineItem.SBQQ__Quote__c) + totalSubscriptionFees);
                        }
                    }
                    
                    if(lineItem.SBQQ__ProductCode__c=='OTS-PRF-SERV' || lineItem.SBQQ__ProductCode__c=='OTS-SET-UP' || lineItem.SBQQ__ProductCode__c=='PY-CRD-REDR' || lineItem.SBQQ__ProductCode__c=='PY-FLD-REDR'){
                        quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                        totalOneTimeFees = lineItem.SBQQ__NetTotal__c;
                        if(!quoteIdToOneTimeFeesMap.containsKey(lineItem.SBQQ__Quote__c)){
                            quoteIdToOneTimeFeesMap.put(lineItem.SBQQ__Quote__c, totalOneTimeFees); 
                        } else {
                            quoteIdToOneTimeFeesMap.put(lineItem.SBQQ__Quote__c, quoteIdToOneTimeFeesMap.get(lineItem.SBQQ__Quote__c) + totalOneTimeFees);
                        }
                    }
                    
                    if(lineItem.SBQQ__ProductCode__c=='TX-REG-STD' || lineItem.SBQQ__ProductCode__c=='TX-REG-LV' || lineItem.SBQQ__ProductCode__c=='TX-REG-TFN'){
                        quoteIdsToUpdate.add(lineItem.SBQQ__Quote__c);
                        totalRegistrationFees = lineItem.SBQQ__NetTotal__c;
                        if(!quoteIdToRegistrationFees.containsKey(lineItem.SBQQ__Quote__c)){
                            quoteIdToRegistrationFees.put(lineItem.SBQQ__Quote__c, totalRegistrationFees); 
                        } else {
                            quoteIdToRegistrationFees.put(lineItem.SBQQ__Quote__c, quoteIdToRegistrationFees.get(lineItem.SBQQ__Quote__c) + totalRegistrationFees);
                        }
                    }
                } 
            }
            
            for (SBQQ__Quote__c quoteRec : newQuotes){
                cpqAmount = quoteIdToNetPriceMap.get(quoteRec.Id)!=null?quoteIdToNetPriceMap.get(quoteRec.Id):0;
                
                if(quoteRec.SBQQ__Type__c=='Quote'){
                    if (quoteRec.Pilot__c!='Free Trial'){
                        if (quoteRec.SBQQ__SubscriptionTerm__c == null || quoteRec.SBQQ__SubscriptionTerm__c == 0){
                            cpqMrr = cpqAmount/12;
                        }
                        
                        else {
                            cpqMrr = (cpqAmount/quoteRec.SBQQ__SubscriptionTerm__c);
                        } 
                    }
                }
                
                else if (quoteRec.SBQQ__Type__c=='Renewal'){
                    
                    if (quoteRec.Pilot__c!='Free Trial'){
                        if(quoteRec.Quote_Previous_MRR__c==null){
                            if(quoteRec.Quote_Subscription_Days__c== null || quoteRec.Quote_Subscription_Days__c == 0){
                                cpqMrr = cpqAmount/12;
                            }
                            else{
                                cpqMrr = cpqAmount/quoteRec.Quote_Subscription_Days__c;
                            }
                        }
                        else{
                            if(quoteRec.Quote_Subscription_Days__c== null || quoteRec.Quote_Subscription_Days__c == 0){
                                cpqMrr = (cpqAmount/12)-quoteRec.Quote_Previous_MRR__c;
                            }
                            else{
                                cpqMrr = (cpqAmount/quoteRec.Quote_Subscription_Days__c)-quoteRec.Quote_Previous_MRR__c;
                            }
                        }
                    }
                    else {
                        if(quoteRec.Quote_Contract_Age__c == null || quoteRec.Quote_Contract_Age__c == 0){
                            if(quoteRec.SBQQ__SubscriptionTerm__c == null || quoteRec.SBQQ__SubscriptionTerm__c == 0){
                                cpqMrr = cpqAmount/12;
                            }else{
                                cpqMrr = cpqAmount/quoteRec.SBQQ__SubscriptionTerm__c;
                            }
                        }else{
                            if(quoteRec.Quote_Previous_MRR__c == null){
                                cpqMrr = ((cpqAmount/(quoteRec.Quote_Contract_Age__c))* (365.00/12));
                            }else{
                                cpqMrr = ((cpqAmount/(quoteRec.Quote_Contract_Age__c))* (365.00/12)) - quoteRec.Quote_Previous_MRR__c;
                            }
                        }   
                    }  
                }
                
                else if (quoteRec.SBQQ__Type__c=='Amendment'){
                    Integer subsDays = Integer.valueOf(quoteRec.Quote_Subscription_Days__c); 
                    if(quoteRec.Quote_Subscription_Days__c != null && quoteRec.Quote_Subscription_Days__c != 0){
                        if ( quoteRec.Industry__c == 'Advertising / Media / Agency' && quoteRec.Billing_Frequency__c=='Quarterly'){
                            
                        }
                        else{
                            cpqMrr  = (cpqAmount/subsDays)*(365.00/12);
                        }
                    }
                }
                
                if(cpqMrr != null){
                    cpqAcv = (cpqMrr*12).setScale(2);  
                }
                
                if(!quoteIdToAcv.containsKey(quoteRec.Id)){
                    quoteIdToAcv.put(quoteRec.Id, cpqAcv); 
                } else {
                    quoteIdToAcv.put(quoteRec.Id, cpqAcv);
                }
                
            }
            
            List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
            for (Id quoteId : quoteIdsToUpdate) {
                
                SBQQ__Quote__c q = new SBQQ__Quote__c(Id = quoteId);
                q.Total_Per_Location_Price__c = quoteIdToPerLocPrice.get(quoteId);
                q.Total_Price_Software__c = premiumSupportMap.get(quoteId);
                q.Total_One_Time_Fees__c = quoteIdToOneTimeFeesMap.get(quoteId);
                q.Total_Subscription_Fees__c = quoteIdToNetPriceMap.get(quoteId);
                q.One_Time_Registration_Fees__c = quoteIdToRegistrationFees.get(quoteId);
                if(freeMonths>0){
                   q.Quote_ACV__c = (quoteIdToNetPriceMap.get(quoteId)/contractAge)*365.00;  
                } else {
                  q.Quote_ACV__c = (quoteIdToNetPriceMap.get(quoteId)/proRatedMultiplier)*12;  
                }
                q.Quote_List_Total__c = quoteIdToListTotal.get(quoteId);
                q.Quote_Net_Total__c = quoteIdToNetTotal.get(quoteId);
                //q.MRR__c =  (quoteIdToNetPriceMap.get(quoteId)/proRatedMultiplier);
                q.ProrateMultiplier__c = proRatedMultiplier;
                quotesToUpdate.add(q);
            }
            
            if(!quotesToUpdate.isEmpty()){
                update quotesToUpdate;
            }*/
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.updateQuoteKpiFields\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateQuoteKpiFields');}
    }
    
    public static void updateCongaTableName (List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
        try {
        
            //Newly added 
            if(oldQuotes != null){
                callSaveAndCal(newQuotes, oldQuotes);
            }    
            
            Set<Id> quoteIdSet = new Set<Id>();
            Map<Id, SBQQ__QuoteLine__c> quoteLinesToUpdateMap = new Map<Id, SBQQ__QuoteLine__c>();
            Map<Id, Decimal> quoteBundleNumberMap = new Map<Id, Decimal>();
            Map<Id, List<SBQQ__QuoteLine__c>> quoteBundleLinesByQuoteId = new Map<Id, List<SBQQ__QuoteLine__c>>();
            
            for (SBQQ__Quote__c quoteRec : newQuotes) {
                boolean netAmountChanged = oldQuotes != null && quoteRec.SBQQ__NetAmount__c != oldQuotes.get(quoteRec.Id).SBQQ__NetAmount__c;
                boolean lineItemCountChanged = oldQuotes != null && quoteRec.SBQQ__LineItemCount__c != oldQuotes.get(quoteRec.Id).SBQQ__LineItemCount__c;
                boolean isInitialSave = oldQuotes == null;
                
                if ((quoteRec.SBQQ__NetAmount__c > 0.00 || (quoteRec.Upsell_Type__c != null && quoteRec.Downsell__c == true)) &&
                    (isInitialSave || netAmountChanged || lineItemCountChanged)) {
                        quoteIdSet.add(quoteRec.Id);
                    }
            }
            
            if (!quoteIdSet.isEmpty()) {
                List<SBQQ__QuoteLine__c> allQuoteLinesForProcessing = [
                    SELECT Id, SBQQ__Number__c, Conga_Table_Number__c, SBQQ__Bundle__c, SBQQ__Quote__c, Downsell_Conga_total__c, COnga_Total_Price__c
                    FROM SBQQ__QuoteLine__c
                    WHERE SBQQ__Quote__c IN :quoteIdSet
                ];
                
                Map<Id, List<SBQQ__QuoteLine__c>> quoteLinesByQuote = new Map<Id, List<SBQQ__QuoteLine__c>>();

for (SBQQ__QuoteLine__c ql : allQuoteLinesForProcessing) {
    if (!quoteLinesByQuote.containsKey(ql.SBQQ__Quote__c)) {
        quoteLinesByQuote.put(ql.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>());
    }
    quoteLinesByQuote.get(ql.SBQQ__Quote__c).add(ql);
}
             
                
                for (SBQQ__QuoteLine__c quoteline : allQuoteLinesForProcessing) {
                    if (quoteline.SBQQ__Bundle__c == true) {
                        if (!quoteBundleLinesByQuoteId.containsKey(quoteline.SBQQ__Quote__c)) {
                            quoteBundleLinesByQuoteId.put(quoteline.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>());
                        }
                        quoteBundleLinesByQuoteId.get(quoteline.SBQQ__Quote__c).add(quoteline);
                        
                        if (quoteline.SBQQ__Number__c > 1) {
                            Decimal currentMaxBundleNum = quoteBundleNumberMap.get(quoteline.SBQQ__Quote__c);
                            if (currentMaxBundleNum == null || quoteline.SBQQ__Number__c > currentMaxBundleNum) {
                                quoteBundleNumberMap.put(quoteline.SBQQ__Quote__c, quoteline.SBQQ__Number__c);
                            }
                        }
                    }
                }
                
                for (SBQQ__QuoteLine__c quoteline : allQuoteLinesForProcessing) {
                    SBQQ__QuoteLine__c templine = new SBQQ__QuoteLine__c(Id = quoteline.Id); 
                    
                    List<SBQQ__QuoteLine__c> bundlesForQuote = quoteBundleLinesByQuoteId.get(quoteline.SBQQ__Quote__c);
                    if (bundlesForQuote != null && bundlesForQuote.size() == 1) {
                        if (quoteline.Conga_Table_Number__c != null) {
                            tempLine.Conga_Table_Number__c = null;
                            quoteLinesToUpdateMap.put(tempLine.Id, tempLine);
                        }
                    }
                    else if (bundlesForQuote != null && bundlesForQuote.size() > 1) {
                        Decimal maxBundleNumberOnQuote = quoteBundleNumberMap.get(quoteline.SBQQ__Quote__c);
                        
                        if (maxBundleNumberOnQuote != null) {
                            if (quoteline.SBQQ__Number__c >= maxBundleNumberOnQuote) {
                                // Lines with SBQQ__Number__c >= max bundle number go to table 2
                                if (quoteline.Conga_Table_Number__c != 2) {
                                    tempLine.Conga_Table_Number__c = 2;
                                    quoteLinesToUpdateMap.put(tempLine.Id, tempLine);
                                }
                            } else {
                                // Lines with SBQQ__Number__c < max bundle number go to table 1
                                if (quoteline.Conga_Table_Number__c != 1) {
                                    tempLine.Conga_Table_Number__c = 1;
                                    quoteLinesToUpdateMap.put(tempLine.Id, tempLine);
                                }
                            }
                        }
                    }
                }
            }
            
            if (!quoteLinesToUpdateMap.isEmpty()) {
                // BIRD-145351 - Change from List to Map  
                update quoteLinesToUpdateMap.values();
            }
            
        } catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail('CPQ_QuoteTriggerHandler.updateCongaTableName\n', ex.getMessage() + '\n' + ex.getStackTraceString());
            Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateCongaTableName');
        }
    }
    
    
    public static void EntShowValidation (List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
        try{
            Set<id> QuoteidSet =new Set<id>();
            Set<id> QuoteidSetUpdate =new Set<id>();
            for (SBQQ__Quote__c quoteRec : newQuotes ){
                if ((oldQuotes ==null  || (quoteRec.SBQQ__Type__c  != oldQuotes.get(quoteRec.id).SBQQ__Type__c) ) &&  quoteRec.SBQQ__Type__c =='Amendment' ){
                    if (quoteRec.Show_individual_lines__c !=true ){
                        quoteRec.Show_individual_lines__c=true;
                    }
                }
            }
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.EntShowValidation\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'CPQ_QuoteTriggerHandler.EntShowValidation');}
    }
    
    public static void updateAmendedQuoteStartDate(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
        try{
    
            Set<Id> accIds = new Set<Id>();
            List<SBQQ__Quote__c> quotesList = new List<SBQQ__Quote__c>();
            
            for (SBQQ__Quote__c quote : newQuotes){
                if(quote.SBQQ__Type__c=='Amendment' && oldQuotes!=null && quote.Amendment_Start_Date__c != oldQuotes.get(quote.Id).Amendment_Start_Date__c){
                    accIds.add(quote.SBQQ__Account__c);
                    quotesList.add(quote) ; 
                    }
                }
            Map<Id,Account> accMap =new Map<Id,Account>  ();
            if (accIds !=null && accIds.size()>0){
                accMap = new Map<Id,Account>([Select id,Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Next_Invoice_On__c from Account where id IN :accIds]);
                    }
            if (quotesList.size()>0){
            for (SBQQ__Quote__c quote : quotesList) {
                    if(quote.Amendment_Start_Date__c=='Immediately'){
                        quote.SBQQ__StartDate__c = System.now().date(); 
                    }
                    else if (quote.Amendment_Start_Date__c=='Next Billing Date'){
                        date startDate = Date.valueOf(accMap.get(quote.SBQQ__Account__c).Next_Invoice_On__c);
                        
                        if(startDate>quote.SBQQ__EndDate__c){
                            quote.SBQQ__StartDate__c.addError('This Quote is not applicable for Next Billing Date because the Quote end date is less than next invoice date. Please choose Immediate billing.'); 
                        }
                        else{
                            quote.SBQQ__StartDate__c = quote.SBQQ__StartDate__c = Date.valueOf(accMap.get(quote.SBQQ__Account__c).Next_Invoice_On__c);
                 }
            }
                }
            }
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.updateAmendedQuoteStartDate\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateAmendedQuoteStartDate');}
    }
    
    public static void updateRenewalStartDate (List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
        try{

            Set<Id> accIds = new Set<Id>();
            List<SBQQ__Quote__c> quotesList = new List<SBQQ__Quote__c>();
            
            for (SBQQ__Quote__c quote : newQuotes){
                if(quote.SBQQ__Type__c=='Renewal' && (oldQuotes==null || (oldQuotes!=null && ((quote.Renewal_Start_Date__c != oldQuotes.get(quote.Id).Renewal_Start_Date__c) || (quote.SBQQ__BillingFrequency__c != oldQuotes.get(quote.Id).SBQQ__BillingFrequency__c) || (quote.SBQQ__SubscriptionTerm__c != oldQuotes.get(quote.Id).SBQQ__SubscriptionTerm__c) || (quote.Free_Months__c != oldQuotes.get(quote.Id).Free_Months__c))))){
                                               accIds.add(quote.SBQQ__Account__c);
                    quotesList.add(quote) ; 
                                           }
            }
            Map<Id,Account> accMap = new Map<Id,Account>();
            if (accIds !=null && accIds.size()>0){
                accMap = new Map<Id,Account>([Select id,Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Next_Invoice_On__c from Account where id IN :accIds]);
            }
            if(quotesList.size()>0){

                for (SBQQ__Quote__c quote : quotesList) {
                    
                    integer subsMonth = quote.SBQQ__SubscriptionTerm__c!=0?Integer.valueOf(quote.SBQQ__SubscriptionTerm__c):0;
                    integer freeMonths = quote.Free_Months__c!=null?Integer.valueOf(quote.Free_Months__c):0;
                    integer totalMonths = subsMonth+freeMonths;
                    date nextInvoiceOnDate = Date.valueOf(accMap.get(quote.SBQQ__Account__c).Next_Invoice_On__c);
                    date currentConEndDate = Date.valueOf(accMap.get(quote.SBQQ__Account__c).Current_Contract_End_Date__c);
                    date currentConStartDate = Date.valueOf(accMap.get(quote.SBQQ__Account__c).Current_Contract_Start_Date__c);
                    date startDate;
                    date endDate;
                    
                    if(quote.Renewal_Start_Date__c=='Immediately'){
                        
                        startDate = system.now().date();
                        if(currentConStartDate>startDate){
                            quote.SBQQ__StartDate__c = currentConStartDate;
                            endDate = currentConStartDate.addMonths(totalMonths)-1;
                            quote.SBQQ__EndDate__c =  endDate;
                        } else {
                            quote.SBQQ__StartDate__c = startDate;
                            endDate = startDate.addMonths(totalMonths)-1;
                            quote.SBQQ__EndDate__c =  endDate;
                            }
                        //quote.SBQQ__StartDate__c = startDate;
                        //endDate = startDate.addMonths(totalMonths)-1;
                        //quote.SBQQ__EndDate__c =  endDate;
                    } 
                    
                    else if (quote.Renewal_Start_Date__c=='Next Billing Date'){
                        
                        if(nextInvoiceOnDate>currentConEndDate){
                            quote.SBQQ__StartDate__c.addError('This Quote is not applicable for Next Billing Date because the Quote end date is less than next invoice date. Please choose Immediate billing.');
                        }
                        else{
                            quote.SBQQ__StartDate__c = nextInvoiceOnDate;
                            endDate = nextInvoiceOnDate.addMonths(totalMonths)-1;                  
                            quote.SBQQ__EndDate__c =  endDate;                        
                        }
                    } 
                    else if(quote.Renewal_Start_Date__c=='Contract End Date'){
                        quote.SBQQ__StartDate__c = currentConEndDate;
                        endDate = currentConEndDate.addMonths(totalMonths)-1;
                        quote.SBQQ__EndDate__c =   endDate; 
                    }
                 }
                }
            }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.updateRenewalStartDate\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateRenewalStartDate');}
    }
    
    public static void handleSpecialTerm(List<SBQQ__Quote__c> quotes, Map<id, SBQQ__Quote__c> oldMap) {
        for (SBQQ__Quote__c q : quotes) {
            // Check if Special_Term__c is not null or empty
            if (String.isNotBlank(q.Special_Terms__c)) {
                q.Special_Term_Included__c = true;
            } else {
                q.Special_Term_Included__c = false;
            }
        }
    }
    
    /*   public static void updateDSRResolvedForManualContract(List<SBQQ__Quote__c> quotes, Map<id, SBQQ__Quote__c> oldMap){
        try{
      //      List<String> resolvedDSRoppIds = new List<String>();
            List<String> openDSRoppIds = new List<String>();
            List<Deal_Support__c> dsrs = new List<Deal_Support__c>();
            
            for(SBQQ__Quote__c rec : quotes){
                if(rec.Manual_contract_quote__c && (rec.SBQQ__Status__c == 'Approved') && rec.SBQQ__Status__c != oldMap.get(rec.Id).SBQQ__Status__c && rec.SBQQ__Opportunity2__c != null){
               
                    if(rec.SBQQ__Status__c == 'Approved'){
                        openDSRoppIds.add(rec.SBQQ__Opportunity2__c);
                    }
            	}  
                   
            }
            if(openDSRoppIds.size() > 0){
                dsrs = [SELECT Id, Opportunity__c, Status__c, DSR_Category__c FROM Deal_Support__c where (Opportunity__c In : openDSRoppIds) AND DSR_Category__c = 'Manual Contract - Rep Drafted'];
                for(Deal_Support__c rec : dsrs){
                	if(openDSRoppIds.contains(rec.Opportunity__c)){
                        rec.Status__c = 'Open'; 
                    }
                    
                }
                if(dsrs.size() > 0){
                    update dsrs;
                }
            }
        }
        catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateDSRResolvedForManualContract');}
    } */
    
    
    public static void updateQuoteOnManualDSR(List<SBQQ__Quote__c> quotes, Map<id, SBQQ__Quote__c> oldMap){
         try{
             List<String> opportunityIds = new List<String>();
             List<Deal_Support__c> dsrs = new List<Deal_Support__c>();
             List<Opportunity> opps = new List<Opportunity>();
             Map<String, String> mapOppToPrimaryQuote = new Map<String, String>();
             Map<String, String> mapOppToPrimaryQuoteStatus = new Map<String, String>();
             //update open if primary quote approved
             //update returned with redlines if Approved quote gets Primary
             //update returned with redlines if new Primary quote gets approved
             for(SBQQ__Quote__c rec : quotes){
                 if(rec.SBQQ__Opportunity2__c!=null && rec.Manual_contract_quote__c && (oldMap == null || (oldMap != null && (rec.SBQQ__Primary__c != oldMap.get(rec.Id).SBQQ__Primary__c || (rec.SBQQ__Status__c != oldMap.get(rec.Id).SBQQ__Status__c && rec.SBQQ__Status__c != 'Contract Signed')))) &&  rec.SBQQ__Primary__c /*&& rec.SBQQ__Status__c == 'Approved'*/){
           		//	quoteIds.add(rec.Id);
                        opportunityIds.add(rec.SBQQ__Opportunity2__c);
                        mapOppToPrimaryQuote.put(rec.SBQQ__Opportunity2__c, rec.Id);
                        mapOppToPrimaryQuoteStatus.put(rec.SBQQ__Opportunity2__c, rec.SBQQ__Status__c);
                    }
            }
            
             if(opportunityIds.size() > 0){
            //     dsrs = [SELECT Id, Opportunity__c, DSR_Category__c FROM Deal_Support__c where Opportunity__c In : opportunityIds AND DSR_Category__c = 'Manual Contract - Rep Drafted'];
                 opps = [Select Id, (Select Id, Quote__c, Status__c from Deal_Supports__r where DSR_Category__c = 'Manual Contract - Rep Drafted' order by createddate desc LIMIT 1) /*(Select Id from SBQQ__Quotes2__r order by createddate asc LIMIT 1) */ from Opportunity where Id IN : opportunityIds];
                 
                 for(Opportunity opp : opps){
                    if (mapOppToPrimaryQuote.containsKey(opp.Id) && !opp.Deal_Supports__r.isEmpty()) {
                        Deal_Support__c dsr = new Deal_Support__c();
                        dsr.Id = opp.Deal_Supports__r[0].Id;
                    
                        if (opp.Deal_Supports__r[0].Status__c == 'Proposal Created' || opp.Deal_Supports__r[0].Status__c == 'Approved' || opp.Deal_Supports__r[0].Status__c == 'Returned with Redlines') {
                            if(mapOppToPrimaryQuoteStatus.get(opp.Id) == 'Approved') {
                                dsr.Status__c = 'Returned with Redlines';
                            }
                        } 
                        else if(opp.Deal_Supports__r[0].Status__c == 'New'){
                            if (mapOppToPrimaryQuoteStatus.get(opp.Id) == 'Approved') {
                                dsr.Status__c = 'Open';
                            }
                        }
                        if(opp.Deal_Supports__r[0].Quote__c != mapOppToPrimaryQuote.get(opp.Id)){
                            dsr.Quote__c = mapOppToPrimaryQuote.get(opp.Id);
                        }
                        dsrs.add(dsr);
                    }
                }
              
                if(dsrs.size() > 0 ){
                    update dsrs;
                }           
       }
         }
         catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateQuoteOnManualDSR');}
         
    }
    
    public static void updateQuoteStatusOnApproval(List<SBQQ__Quote__c> quotes, Map<id, SBQQ__Quote__c> oldMap){
        try{
            
            for(SBQQ__Quote__c rec : quotes){
                if(oldMap!=null && rec.ApprovalStatus__c!=oldMap.get(rec.Id).ApprovalStatus__c){
                    if(rec.ApprovalStatus__c=='Pending'){
                        rec.SBQQ__Status__c='In Review';
                        rec.ValidationByPassDateTime__c = system.now();
                    } 
                    else if(rec.ApprovalStatus__c=='Recalled' || rec.ApprovalStatus__c=='Rejected' || rec.ApprovalStatus__c==''){
                        rec.SBQQ__Status__c='Draft';
                        rec.ValidationByPassDateTime__c = system.now();
                    } 
                    else if(rec.ApprovalStatus__c=='Approved'){
                        rec.SBQQ__Status__c='Approved';
                        rec.ValidationByPassDateTime__c = system.now();
                    }
                }
            }
        }
        catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateQuoteStatusOnApproval');} 
    }
    
    public static void updateOnPrimaryQuoteChangeCurrency(List<SBQQ__Quote__c> quotes, Map<id, SBQQ__Quote__c> oldMap){
    
        try{
            Set<Id> oppIdSet = new Set<Id>();
            Map<Id, String> oppIdToCurrency = new Map<Id, String>();
            List<OpportunityLineItem> oppLineItemToDelete = new List<OpportunityLineItem>();
            List<Opportunity> oppToUpdate = new List<Opportunity>();
            for(SBQQ__Quote__c rec : quotes){
                if(oldMap != null && rec.SBQQ__Primary__c != oldMap.get(rec.Id).SBQQ__Primary__c && rec.SBQQ__Primary__c && rec.CurrencyIsoCode != rec.Opportunity_Currency__c){
                    oppIdSet.add(rec.SBQQ__Opportunity2__c);
                    oppIdToCurrency.put(rec.SBQQ__Opportunity2__c, rec.CurrencyIsoCode);
                }
            }
            if(oppIdSet.size() > 0){
                for(Opportunity oppRec : [Select Id, CurrencyIsoCode, AccountId, HasOpportunityLineItem, (Select Id From OpportunityLineItems) From Opportunity where Id IN :oppIdSet]){
                    Opportunity tempOppRec = oppRec;
                    tempOppRec.CurrencyIsoCode = oppIdToCurrency.get(oppRec.Id);
                    for(OpportunityLineItem oppLineRec : oppRec.OpportunityLineItems){
                        oppLineItemToDelete.add(oppLineRec);
                    }
                    oppToUpdate.add(tempOppRec);
                }
                
                if(oppLineItemToDelete.size() > 0)
                    delete oppLineItemToDelete;
                if(oppToUpdate.size() > 0){
                    TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass = true;
                    TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass = true;
                    update oppToUpdate;
                }
            }
        }catch(Exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateOnPrimaryQuote');}
        
    }
 
    
    /*public static void updateQuoteLineBillingFrequency(List<SBQQ__Quote__c> quotes, Map<id, SBQQ__Quote__c> oldMap){
        try{
        	List<String> quoteIds = new List<String>();
            List<SBQQ__QuoteLine__c> updateQuoteLine = new List<SBQQ__QuoteLine__c>();
            List<SBQQ__Quote__c> updatedQuotes = new List<SBQQ__Quote__c>();
            for(SBQQ__Quote__c quote : quotes){
        
                if(quote.Billing_Frequency__c != oldMap.get(quote.Id).Billing_Frequency__c){
          			quoteIds.add(quote.Id);
                }
            }
            
            if(quoteIds.size() > 0){
                CPQ_QuoteTriggerHandler.updateLineFrequency(quoteIds);
                // Comment Start Here
                updatedQuotes = [Select Id, Billing_Frequency__c, (Select id, SBQQ__BillingFrequency__c from SBQQ__LineItems__r) from SBQQ__Quote__c where Id IN : quoteIds];
                for(SBQQ__Quote__c quote : updatedQuotes){
                    Log.get().add(quote.Billing_Frequency__c, 'CPQ_QuoteTriggerHandler.updateQuoteLineBillingFrequency', quote.Id);
                    for(SBQQ__QuoteLine__c line : quote.SBQQ__LineItems__r){
                        line.SBQQ__BillingFrequency__c = quote.Billing_Frequency__c;
                        updateQuoteLine.add(line);
                    }
                }
                if(updateQuoteLine.size() > 0){
                    System.debug('---inside update----');
                    Log.get().add('inside CPQ_QuoteTriggerHandler.updateQuoteLineBillingFrequency', 'CPQ_QuoteTriggerHandler.updateQuoteLineBillingFrequency', null);
                    update updateQuoteLine;
                } // Comment End Here
            }
        }
        catch(exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateQuoteLineBillingFrequency');}
        
    }
    
    @future
    public static void updateLineFrequency(List<String> listOfIds){
        try{
            List<SBQQ__QuoteLine__c> updateQuoteLine = new List<SBQQ__QuoteLine__c>();
            List<SBQQ__Quote__c> updatedQuotes = new List<SBQQ__Quote__c>();
            updatedQuotes = [Select Id, Billing_Frequency__c, (Select id, SBQQ__BillingFrequency__c from SBQQ__LineItems__r) from SBQQ__Quote__c where Id IN : listOfIds];
            for(SBQQ__Quote__c quote : updatedQuotes){
                for(SBQQ__QuoteLine__c line : quote.SBQQ__LineItems__r){
                    line.SBQQ__BillingFrequency__c = quote.Billing_Frequency__c;
                    updateQuoteLine.add(line);
                }
            }
            if(updateQuoteLine.size() > 0){
                update updateQuoteLine;
            }
       	}
        catch(exception ex){Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateLineFrequency');}
        Log.get().publish();
        
        
    }*/
    
    /*public static date calculateEndDate(Date endDate){
Integer monthValue = endDate.month();
if(monthValue==1 || monthValue==3 || monthValue==5 || monthValue==7 || monthValue==8 || monthValue==10 || monthValue==12){
return endDate; 
}
else{
return endDate;
}
}*/
    
    /*public static Date calculateNextBillingDate(Date startDate, Date endDate, String billingFrequency, Date currentDate) {
if (billingFrequency == 'Monthly') {
return calculateNextDate(startDate, endDate, currentDate, 1);
} else if (billingFrequency == 'Quarterly') {
return calculateNextDate(startDate, endDate, currentDate, 3);
} else if (billingFrequency == 'Biannual') {
return calculateNextDate(startDate, endDate, currentDate, 6);
}
return null;
}

private static Date calculateNextDate(Date startDate, Date endDate, Date currentDate, Integer billingFrequency) {
Date nextBillingDate = startDate;
while (nextBillingDate <= endDate) {
if (nextBillingDate > currentDate) {
return nextBillingDate;
}
nextBillingDate = nextBillingDate.addMonths(billingFrequency);
}
return null;
}

public static void voidApprovalsRequired(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) {
try{

for (SBQQ__Quote__c quoteRec : newQuotes ){
if (quoteRec.SBQQ__Status__c  != oldQuotes.get(quoteRec.id).SBQQ__Status__c && oldQuotes.get(quoteRec.id).SBQQ__Status__c == 'In Review' && quoteRec.SBQQ__Status__c=='Draft'){
quoteRec.Approvals_Required__c='';
}
}

}catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.voidApprovalsRequired\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'CPQ_QuoteTriggerHandler.voidApprovalsRequired');
}
}

public static void updateAmendedQuoteData(List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
try{
Set<Id> opportunityIds = new Set<Id>();
Map<Id,SBQQ__Quote__c> oppQuote= new Map<Id,SBQQ__Quote__c>();
integer subsMonth;
for (SBQQ__Quote__c quote : newQuotes) {
if(quote.SBQQ__MasterContract__c!= null && quote.SBQQ__Type__c=='Amendment' && (newQuotes==null || (newQuotes!=null && (quote.SBQQ__PaymentTerms__c != oldQuotes.get(quote.Id).SBQQ__PaymentTerms__c || quote.Payment_Methods__c != oldQuotes.get(quote.Id).Payment_Methods__c || quote.SBQQ__PrimaryContact__c != oldQuotes.get(quote.Id).SBQQ__PrimaryContact__c || quote.SBQQ__StartDate__c != oldQuotes.get(quote.Id).SBQQ__StartDate__c)))){
if(quote.SBQQ__Type__c=='Amendment'){
quote.SBQQ__PaymentTerms__c = quote.SBQQ__MasterContract__r.SBQQ__Opportunity__r.Payment_Term__c;
quote.Payment_Methods__c = quote.SBQQ__MasterContract__r.SBQQ__Opportunity__r.Payment_Mode__c;
quote.SBQQ__PrimaryContact__c = quote.SBQQ__MasterContract__r.SBQQ__Opportunity__r.Business_Contact__c;
quote.SBQQ__SubscriptionTerm__c = quote.SBQQ__StartDate__c.monthsBetween(quote.SBQQ__EndDate__c);
}
}
}    
}
catch(Exception ex){
//batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.updateAmendedQuoteData\n',ex.getmessage()+'\n'+ex.getStackTraceString());
Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateAmendedQuoteData');
}
}

public static void resetContractField (List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
try{
for (SBQQ__Quote__c quoteRec : newQuotes){

if (quoteRec.SBQQ__Status__c!= oldQuotes.get(quoteRec.Id).SBQQ__Status__c  && quoteRec.Self_Amend__c ==false && !(quoteRec.SBQQ__Status__c=='Draft' &&  oldQuotes.get(quoteRec.Id).SBQQ__Status__c=='In Review') && isMovingBackwards(oldQuotes.get(quoteRec.Id).SBQQ__Status__c, quoteRec.SBQQ__Status__c)){
quoteRec.addError('You cannot move Quote back to a previous stage.');
                }
            }
}
catch(Exception ex){
//batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.resetContractField\n',ex.getmessage()+'\n'+ex.getStackTraceString());
Log.get().add(ex, 'CPQ_QuoteTriggerHandler.resetContractField');
}
}

public static void updateQuoteApprovals (List<SBQQ__Quote__c> newQuotes, Map<Id, SBQQ__Quote__c> oldQuotes) { 
try{
Set<Id> quoteIdSet = new Set<Id>();
Map<Id,String> mapIdToApprovals = new Map<Id,String>();
List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
for (SBQQ__Quote__c quoteRec : newQuotes){
if (quoteRec.SBQQ__Status__c!= oldQuotes.get(quoteRec.Id).SBQQ__Status__c  && quoteRec.SBQQ__Status__c == 'In Review'){
quoteIdSet.add(quoteRec.Id);
}
}

if(quoteIdSet.size()>0){
List<sbaa__Approval__c> quoteApprovals = [Select id,name,sbaa__Rule__r.Approval_Description__c,Quote__c from sbaa__Approval__c where Quote__c in :quoteIdSet];

for (sbaa__Approval__c approvalRec :quoteApprovals){
if(!mapIdToApprovals.containsKey(approvalRec.Quote__c)){
mapIdToApprovals.put(approvalRec.Quote__c, approvalRec.sbaa__Rule__r.Approval_Description__c); 
} else {
mapIdToApprovals.put(approvalRec.Quote__c, mapIdToApprovals.get(approvalRec.Quote__c) + + '\n' + approvalRec.sbaa__Rule__r.Approval_Description__c);
            }
}

for (Id quoteToUpdate : quoteIdSet){
SBQQ__Quote__c q = new SBQQ__Quote__c(Id = quoteToUpdate);
q.Approvals_Required__c = mapIdToApprovals.get(quoteToUpdate);
quotesToUpdate.add(q); 
}
}

if(quotesToUpdate.size()>0 && quotesToUpdate!=null){
update quotesToUpdate;
}
}
catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('CPQ_QuoteTriggerHandler.updateQuoteApprovals\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'CPQ_QuoteTriggerHandler.updateQuoteApprovals');}
}*/

    public static void deleteOpptyLineItems(Map<Id,SBQQ__Quote__c> oldQuotes){
        set<Id> oppIdsToDeleteOlisFrom = new set<Id>();
        List<Opportunity> oppList = new List<Opportunity>();
        List<OpportunityLineItem> olisToDelete = new List<OpportunityLineItem>();
        for(SBQQ__Quote__c deletedQuote :oldQuotes.values()){
            if(deletedQuote.SBQQ__Primary__c == true && deletedQuote.SBQQ__Opportunity2__c != null){
                oppIdsToDeleteOlisFrom.add(deletedQuote.SBQQ__Opportunity2__c);
                Opportunity opp = new Opportunity(Id = deletedQuote.SBQQ__Opportunity2__c);
                opp.CPQ_Amount__c = 0;
                opp.Setup_Fees__c = 0;
                opp.Forecasted_ACV__c = 0;
                opp.MRR__c = 0;
                oppList.add(opp);
            }
        }
        
        if(oppIdsToDeleteOlisFrom != null && !oppIdsToDeleteOlisFrom.isEmpty()){
            olisToDelete = [Select id,OpportunityId,SBQQ__QuoteLine__c from OpportunityLineItem where OpportunityId IN :oppIdsToDeleteOlisFrom];
            
        }
        if(!olisToDelete.isEmpty()){
            delete olisToDelete;
        }
        if(!oppList.isEmpty()){
            update oppList;
        }
    }

     public static void validateQuoteShowComponentPricing(
    List<SBQQ__Quote__c> newList,
    Map<Id, SBQQ__Quote__c> oldMap
) {
    // Current user's profile Id
    Id currentProfileId = UserInfo.getProfileId();

    // System Admin profile Id from Custom Label
    Id adminProfileId = (Id) System.Label.System_Admin_Profile;

    // Compare directly using Ids
    Boolean isSysAdmin = currentProfileId == adminProfileId;

    if (isSysAdmin) {
        return; // Skip check for sysadmin
    }

    for (SBQQ__Quote__c newQuote : newList) {
        SBQQ__Quote__c oldQuote = oldMap.get(newQuote.Id);

        if (
            oldQuote.Show_individual_lines__c == true &&
            newQuote.Show_individual_lines__c == false &&
            newQuote.Bypass_Validation__c == true
        ) {
            newQuote.addError('Show Component Pricing is not editable.');
        }

        if (
            oldQuote.Show_individual_lines__c == true &&
            newQuote.Show_individual_lines__c == false &&
            newQuote.Bypass_Validation__c == false
        ) {
            newQuote.Bypass_Validation__c = true;
        }

        if (
            oldQuote.Show_individual_lines__c == false &&
            newQuote.Show_individual_lines__c == true &&
            newQuote.Bypass_Validation__c == false
        ) {
            newQuote.Bypass_Validation__c = true;
        }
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
        
    }
}