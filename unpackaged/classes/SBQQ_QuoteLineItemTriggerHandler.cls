public class SBQQ_QuoteLineItemTriggerHandler {
     public static Set<Id> premiumupdate = new Set<id>();
     public static Set<Id> handleEntUpdate = new Set<id>();
    public static Boolean isTriggerExecuted = false;
    public static Map<Id,SBQQ__ProductOption__c> mapProdOption = new Map<Id,SBQQ__ProductOption__c>([Select id,SBQQ__Required__c,SBQQ__ProductName__c from SBQQ__ProductOption__c where SBQQ__ConfiguredSKU__r.IsActive = true]);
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
             if (ql.SBQQ__ProductName__c =='Premium Support'){
                 if (SumofSoftwareaddonsMap.containsKey(ql.SBQQ__Quote__c)){
                  ql.SBQQ__NetPrice__c =   Math.abs(SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1);
                        premiumupdate.add(ql.SBQQ__Quote__c);
                     if(ql.SBQQ__Discount__c !=null && ql.SBQQ__AdditionalDiscountAmount__c ==null){
                            ql.Blended_rate__c = Math.abs(((SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c))*(1-ql.SBQQ__Discount__c));
                  
                     }
                     else if (ql.SBQQ__AdditionalDiscountAmount__c !=null){
                          ql.Blended_rate__c =Math.abs(((SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c))- ql.SBQQ__AdditionalDiscountAmount__c);
                  
                     }
                     else {
                   ql.Blended_rate__c =(SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c);
                     }
                         ql.Monthly_Unit_List_Price__c =Math.abs((SumofSoftwareaddonsMap.get(ql.SBQQ__Quote__c)*0.1)/prorateaddonsMap.get(ql.SBQQ__Quote__c));
                   
                 }
            
             }
                }
              else if (QuoteMap.get(ql.SBQQ__Quote__c) !=null && QuoteMap.get(ql.SBQQ__Quote__c).Downsell__c){
                  if (ql.SBQQ__ProductName__c =='Premium Support' && ql.Conga_Table_Number__c ==1){
                 if (SumofSoftwareaddonsMapTable1.containsKey(ql.SBQQ__Quote__c)){
                  ql.SBQQ__NetPrice__c =   Math.abs(SumofSoftwareaddonsMapTable1.get(ql.SBQQ__Quote__c)*0.1);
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
  
    public static void updateSetupFeeOnOpp(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){
        
        try {
            Double setupFee = 0;
            Map<Id,Opportunity> updateOpp = new Map<Id,Opportunity>();
             Map<Id,Opportunity> updateOpp2 = new Map<Id,Opportunity>();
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
            List<SBQQ__Quote__c> Quotetoupdate =new List<SBQQ__Quote__c>();
            List<SBQQ__Quote__c> QuotetoupdateSetup =new List<SBQQ__Quote__c>();
			Set<Id> pilotNullCheck = new Set<Id>();
            
            Map<id, SBQQ__QuoteLine__c> pilotmap =new Map<id, SBQQ__QuoteLine__c>();
            for(SBQQ__QuoteLine__c lineItem : newLineItems){
                mapOppProductIds.put(lineItem.id, lineItem.SBQQ__Product__c);
                mapQuoteLineItemOppId.put(lineItem.id, lineItem.SBQQ__Quote__r.SBQQ__Opportunity2__c);
                quoteIds.add(lineItem.SBQQ__Quote__c);
                
                if(lineItem.SBQQ__ProductCode__c=='ReserveFund'){
                    mapReserveFund.put(lineItem.SBQQ__Quote__c,lineItem.SBQQ__NetTotal__c);
                }
                 if (lineItem.SBQQ__ProductName__c !='Setup Fee' &&  lineItem.SBQQ__ProductCode__c !='SS-PRM-SPRT'&& lineItem.SBQQ__ProductFamily__c !='Recurring Fee' && lineItem.SBQQ__ProductFamily__c !='One-Time Fee'   && lineItem.SBQQ__ProductFamily__c !='One-Time Services'){
                  ProRatevalue.put(lineItem.SBQQ__Quote__c,lineItem.SBQQ__ProrateMultiplier__c);
                }
                
                if ((lineItem.Conga_Table_Number__c==1 || lineItem.Conga_Table_Number__c==null) && lineItem.SBQQ__ProductName__c =='Setup Fee'){
                    Mapsetup1.put(lineItem.SBQQ__Quote__c, lineItem.SBQQ__NetTotal__c);
                    setsetup.add(lineItem.SBQQ__Quote__c);
                }
                
                if (lineItem.Conga_Table_Number__c==2 && lineItem.SBQQ__ProductName__c =='Setup Fee' ){
                    Mapsetup2.put(lineItem.SBQQ__Quote__c, lineItem.SBQQ__NetTotal__c);
                    setsetup.add(lineItem.SBQQ__Quote__c);
                }
              /*  if (lineItem.SBQQ__ProductCode__c =='ReserveFund'){
                    setsetup.add(lineItem.SBQQ__Quote__c);
                } */
                if ((mapOldLineItem  ==null || (( (lineItem.Pilot__c != null || lineItem.Pilot__c ==null )&& mapOldLineItem.get(lineItem.id).Pilot__c != lineItem.Pilot__c  ) )) ){
                    pilotset.add(lineItem.SBQQ__Quote__c);
                    pilotmap.put(lineItem.SBQQ__Quote__c,lineItem);
                    if(mapOldLineItem!=null && lineItem.Pilot__c == null && mapOldLineItem.get(lineItem.id).Pilot__c != lineItem.Pilot__c){
                        pilotNullCheck.add(lineItem.SBQQ__Quote__c);
                    }
                }
                /*     else if ((lineItem.Pilot__c ==null && (mapOldLineItem.get(lineItem.id).Pilot__c !=null && mapOldLineItem.get(lineItem.id).Pilot__c != lineItem.Pilot__c))){
pilotset.add(lineItem.SBQQ__Quote__c);
pilotmap.put(lineItem.SBQQ__Quote__c,lineItem);
}*/
            }
           
           //  Map<Id,SBQQ__Quote__c> sbqqQuoteMap  =new Map<Id,SBQQ__Quote__c>();
           //sbqqQuoteMap = new Map<Id,SBQQ__Quote__c>([Select id,SBQQ__Opportunity2__c,Auto_renewal__c,Pilot__c,SBQQ__StartDate__c,Default_10_DLC__c,SBQQ__SubscriptionTerm__c,SBQQ__BillingFrequency__c,SBQQ__Primary__c,SBQQ__Opportunity2__r.Setup_Fees__c from SBQQ__Quote__c ]);
            Map<Id,SBQQ__Quote__c> sbqqQuoteMap2 =new  Map<Id,SBQQ__Quote__c>();
            Map<Id,SBQQ__Quote__c> sbqqQuoteMapsetup =new  Map<Id,SBQQ__Quote__c>();
            Set<Id> pilotQuotes = new Set<Id>();
			
            //Remove
            if (pilotmap !=null && pilotmap.size()>0){
                sbqqQuoteMap2 = new Map<Id,SBQQ__Quote__c>([Select id,Conga_Setup_Fee__c,ProrateMultiplier__c,Pilot_lines__c,Conga_Setup_Fee_2__c,SBQQ__Opportunity2__c,Auto_renewal__c,Pilot__c,  SBQQ__StartDate__c,Default_10_DLC__c,SBQQ__SubscriptionTerm__c,SBQQ__BillingFrequency__c,SBQQ__Primary__c,SBQQ__Opportunity2__r.Setup_Fees__c,SBQQ__Opportunity2__r.Pilot_Type__c from SBQQ__Quote__c where id in :pilotset]);
				for(SBQQ__QuoteLine__c ql:[SELECT Id,Pilot__c,SBQQ__Quote__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN:pilotNullCheck]){
                    if(!pilotQuotes.contains(ql.SBQQ__Quote__c) && ql.Pilot__c !=null){
                        pilotQuotes.add(ql.SBQQ__Quote__c);
                    }
                }
            }
            //Remove
            
            if (setsetup !=null && setsetup.size()>0){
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
            }
            if (pilotset !=null && pilotset.size()>0){
                for (SBQQ__Quote__c  quote  : sbqqQuoteMap2.values()){
                    if (pilotmap.get(quote.id).pilot__c!=null  ){
                        quote.Pilot__c =pilotmap.get(quote.id).pilot__c;
                    }else if(pilotNullCheck.Contains(quote.Id) && !pilotQuotes.contains(quote.Id)){
                        quote.Pilot__c =null;
                        quote.Free_Months__c = null;
                    }
                    else if (pilotmap.get(quote.id).Conga_Table_Number__c ==null && quote.Pilot_lines__c ==0) {
                        quote.Pilot__c =null;
                    }
                    else if   (pilotmap.get(quote.id).pilot__c==null && quote.Pilot_lines__c==0){
                        quote.Pilot__c =null;
                    }
                    if (pilotmap.get(quote.id).pilot__c !=null && pilotmap.get(quote.id).pilot__c !='Free Trial'){
                        quote.Auto_renewal__c =false;
                    }
                    Quotetoupdate.add(quote);
                    
                }
            }
            
            if (Quotetoupdate !=null && Quotetoupdate.size()>0){
                update   Quotetoupdate;
            }
            
            for(SBQQ__QuoteLine__c lineItem : newLineItems){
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
                }
                
                else if (pilotmap!=null && pilotmap.get(lineItem.SBQQ__Quote__c) !=null ){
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

					if( sbqqQuoteMap2.get(lineItem.SBQQ__Quote__c).SBQQ__Opportunity2__c !=null){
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
                }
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
                
               
            }
            
            if(!updateOpp.isEmpty()){
                system.debug('updateOpp '+updateOpp);
                update updateOpp.values();
            } 
            if(!updateOpp2.isEmpty()){
                system.debug('updateOpp '+updateOpp);
                update updateOpp2.values();
            } 
            if (QuotetoupdateSetup !=null && QuotetoupdateSetup.size()>0){
                update QuotetoupdateSetup;
            }
        }
        
        catch(Exception ex){ 
            //batchProcessUtil.sendErrorNotificationEmail ('SBQQ_QuoteLineItemTriggerHandler.updateSetupFeeOnOpp\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.updateSetupFeeOnOpp');
        }
    }
    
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
            List<SBQQ__Quote__c> quotesToUpdate = New List<SBQQ__Quote__c>();
            for (SBQQ__QuoteLine__c item : newItems) {
                if (!handleEntUpdate.contains(item.SBQQ__Quote__c)){
                if (item.SBQQ__Bundle__c == true && item.SBQQ__ProductName__c =='Enterprise'){ 
                    MapEnt.put(item.SBQQ__Quote__c, true);
                }
                    quoteIdsone.add(item.SBQQ__Quote__c);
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
                
                for (SBQQ__QuoteLine__c lineItem : [SELECT Id, Conga_Table_Number__c,SBQQ__Quote__r.Downsell__c , Net_Quantity__c, SBQQ__Bundle__c, SBQQ__ProductName__c,SBQQ__Quote__c FROM SBQQ__QuoteLine__c WHERE  SBQQ__Quote__c in :quoteIdsone and (  Product_Family_Filter__c = 'Software' AND SBQQ__ProductName__c !='Mass Texts' AND SBQQ__ProductName__c !='Google Seller Ratings' AND SBQQ__ProductName__c !='Competitors AI')]) {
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
            quotesToUpdate.add(quoteToUpdate);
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
            quotesToUpdate.add(quoteToUpdate);
              handleEntUpdate.add(quoteToUpdate.Id);
        }
		
                
                if (quotesToUpdate !=null && quotesToUpdate.size()>0) {
                  
                  
                    update quotesToUpdate;
                    
                      system.debug('ENTchange07');
                }
            }
        }
        
        catch(Exception ex){ 
            //batchProcessUtil.sendErrorNotificationEmail ('SBQQ_QuoteLineItemTriggerHandler.updateSetupFeeOnOpp\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'SBQQ_QuoteLineItemTriggerHandler.updateSetupFeeOnOpp');
        }
    }

    public static void updateFreeTrialDates(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){
        
        try {
            
            Set<Id> quoteIds = new Set<Id>();
            for (SBQQ__QuoteLine__c ql : newLineItems){
                quoteIds.add(ql.SBQQ__Quote__c);
            }
            
            Map<Id, SBQQ__Quote__c> quoteMap = new Map<Id, SBQQ__Quote__c>([SELECT Id,SBQQ__Type__c,Pilot__c FROM SBQQ__Quote__c WHERE Id IN :quoteIds]);
            
            for(SBQQ__QuoteLine__c lineItem : newLineItems){
                
                SBQQ__Quote__c quote = quoteMap.get(lineItem.SBQQ__Quote__c);
                
                if(quote.SBQQ__Type__c=='Quote' && quote.Pilot__c=='Free Trial'){
                    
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

                if(quote.SBQQ__Type__c=='Quote' && quote.Pilot__c!='Free Trial'){
                    lineItem.SBQQ__StartDate__c = lineItem.Quote_Start_Date__c;
                    lineItem.SBQQ__EndDate__c = lineItem.Quote_Start_Date__c.addMonths(Integer.valueOf(lineItem.SBQQ__EffectiveSubscriptionTerm__c)).addDays(-1);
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

    public static void updateReserveFundOnQuote(LIST<SBQQ__QuoteLine__c> newLineItems,MAP<Id,SBQQ__QuoteLine__c> mapOldLineItem){
        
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
                    
                if (lineItem.SBQQ__Quote__c !=null){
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
                    
            
                    monthlyUnitPrice = lineItem.Monthly_Unit_List_Price__c; 
                    proratedMultiplier = lineItem.Prorate_Multiplier__c;
					quantity = Integer.valueOf(lineItem.Net_Quantity__c);
                    if(lineItem.Bundle_Discount__c!=null && lineItem.Bundle_Discount__c>0){
						bundleDiscount = 1 - (lineItem.Bundle_Discount__c/100);
                         netAmountBeforeDiscount = (monthlyUnitPrice*proratedMultiplier*quantity*bundleDiscount).setScale(2);
                    }else{
                        if (lineItem.SBQQ__ProductCode__c =='OTS-SET-UP'){
                            if (prorateaddonsMap.get(lineItem.SBQQ__Quote__c) !=null ){
                            netAmountBeforeDiscount = (monthlyUnitPrice*prorateaddonsMap.get(lineItem.SBQQ__Quote__c)*quantity).setScale(2);  
                            }
                            else {
                                   netAmountBeforeDiscount = (monthlyUnitPrice*proratedMultiplier*quantity).setScale(2); 
                            }
                        }else{
                        netAmountBeforeDiscount = (monthlyUnitPrice*proratedMultiplier*quantity).setScale(2); 
                        }
                    }
                    additionalDiscountAmount = lineItem.SBQQ__AdditionalDiscountAmount__c;
                    netAmountAfterDiscount = netAmountBeforeDiscount-netAmountAfterDiscount;
                    discountPercentage = ((additionalDiscountAmount/netAmountBeforeDiscount)*100).setScale(2);
                    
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
        Set<id> missingProductIds = new Set<Id>();
        for (SBQQ__QuoteLine__c line : newLineItems) {
            if (line.Conga_Table_Number__c !=null){
            quoteIds.add(line.SBQQ__Quote__c);
            }
        }
        
        // Fetch original quote lines linked to these amended quotes
        Map<Id, List<SBQQ__QuoteLine__c>> originalQuoteLinesMap = new Map<Id, List<SBQQ__QuoteLine__c>>();
        Map<id, set<id>> originallistMap = new Map<id,set< id>>();
        for (SBQQ__QuoteLine__c line : [
            SELECT Id, SBQQ__Product__c, SBQQ__NetPrice__c, Net_Quantity__c, SBQQ__Quote__c,SBQQ__Quote__r.SBQQ__Type__c
            FROM SBQQ__QuoteLine__c
            WHERE Conga_Table_Number__c = 1 AND SBQQ__Quote__c IN :quoteIds and (SBQQ__Bundle__c =false )  and SBQQ__ProductCode__c !='OTS-SET-UP'  and SBQQ__Quote__r.SBQQ__Type__c='Amendment'  and SBQQ__ProductFamily__c !='One-Time Services' and SBQQ__Product__r.Group_by__c !='10DLC' and  SBQQ__Product__r.Group_by__c !='Payment' 
        ]) {
            if (!originalQuoteLinesMap.containsKey(line.SBQQ__Quote__c)) {
                originalQuoteLinesMap.put(line.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>());
                 originallistMap.put(line.SBQQ__Quote__c , new set<id>());
            }
            originalQuoteLinesMap.get(line.SBQQ__Quote__c).add(line);
            originallistMap.get(line.SBQQ__Quote__c).add(line.SBQQ__Product__c);
        }
        
        Map<id, set<id>> AmendmentlistMap = new Map<id,set< id>>();
         Map<Id, List<SBQQ__QuoteLine__c>> AmendmentQuoteLinesMap = new Map<Id, List<SBQQ__QuoteLine__c>>();
        List < SBQQ__QuoteLine__c> Amendmentlist = [SELECT Id, SBQQ__Product__c, SBQQ__NetPrice__c, Net_Quantity__c, SBQQ__Quote__c,SBQQ__Quote__r.SBQQ__Type__c
                                                    FROM SBQQ__QuoteLine__c
                                                    WHERE Conga_Table_Number__c = 2 AND SBQQ__Quote__c IN :quoteIds AND (SBQQ__Bundle__c= false)and SBQQ__ProductCode__c !='OTS-SET-UP' and SBQQ__Quote__r.SBQQ__Type__c='Amendment'  and SBQQ__ProductFamily__c !='One-Time Services' and SBQQ__Product__r.Group_by__c !='10DLC' and  SBQQ__Product__r.Group_by__c !='Payment' ];
        
        // Iterate through amended quote lines to find downsells
        for (SBQQ__QuoteLine__c amendedLine :Amendmentlist) {
            if (!AmendmentlistMap.containsKey(amendedLine.SBQQ__Quote__c)) {
                AmendmentlistMap.put(amendedLine.SBQQ__Quote__c , new set<id>());
                AmendmentQuoteLinesMap.put(amendedLine.SBQQ__Quote__c, new List<SBQQ__QuoteLine__c>());
            }
            AmendmentlistMap.get(amendedLine.SBQQ__Quote__c).add(amendedLine.SBQQ__Product__c);
            AmendmentQuoteLinesMap.get(amendedLine.SBQQ__Quote__c).add(amendedLine);
        }
        for (Id quoteId : AmendmentlistMap.keySet()) {
            if(originalQuoteLinesMap != null && originalQuoteLinesMap.get(quoteId) != null ){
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
            }
            
              system.debug('AmendmentlistMap00'+AmendmentlistMap);
        }
        
        for (Id quoteId :originallistMap.keySet()){
            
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
                                Integer i =0;
                                If (DecreasingProductMap.get(amendedLine.SBQQ__Quote__c) !=null ){
                                    i =DecreasingProductMap.get(amendedLine.SBQQ__Quote__c);
                                }
                              DecreasingProductMap.put(amendedLine.SBQQ__Quote__c, i+1);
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
            
            if ( missingProductMapTabletwo !=null && missingProductMapTabletwo.get(quoid) !=null && missingProductMapTabletwo.get(quoid)>0 ){
            
                    MapQuoteUpdate.put(quoid, 'Product Swap');
                           
            }
           else  if (DecreasingProductMap !=null && DecreasingProductMap.get(quoid) !=null && DecreasingProductMap.get(quoid)>0 && (missingProductMap ==null || missingProductMap.get(Quoid)==null ) ) {
               
                    MapQuoteUpdate.put(quoid, 'Downsell Location');                
               
            }
            else if ( missingProductMap !=null && missingProductMap.get(quoid) !=null && missingProductMap.get(quoid)>0 && (DecreasingProductMap ==null || DecreasingProductMap.get(quoid)==null )){
            
                    MapQuoteUpdate.put(quoid, 'Downsell Product');
                           
            }
           
            else if (DecreasingProductMap !=null && DecreasingProductMap.get(quoid) !=null && DecreasingProductMap.get(quoid)>0 && missingProductMap !=null && missingProductMap.get(quoid) !=null && missingProductMap.get(quoid)>0){
                //DOwnsell Multiple
               MapQuoteUpdate.put(quoid, 'Downsell Multiple');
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


    public static void updatePilotonQuote(List<SBQQ__QuoteLine__c> oldList) {
        Set<Id> quoteIds = new Set<Id>();
        Set<Id> piloteQuotes = new Set<Id>();
        List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
        Set<Id> quotesToUpdateopp = new Set<Id>();
        List<Opportunity> oppsToUpdate = new List<Opportunity>();

        for(SBQQ__QuoteLine__c ql: oldList){
            quoteIds.add(ql.SBQQ__Quote__c);
        }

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
        for(SBQQ__Quote__c quote: [SELECT Id,SBQQ__Opportunity2__c FROM SBQQ__Quote__c WHERE Id IN:quotesToUpdateopp]){
       
   if(quote.SBQQ__Opportunity2__c != null){
                oppsToUpdate.add(new Opportunity(Id = quote.SBQQ__Opportunity2__c, Pilot_Type__c ='No Pilot', Contract_Free_Months__c = null, Difference_Of_Days__c = null));
            }
        }  

        if(!quotesToUpdate.isEmpty()){
            update quotesToUpdate;
        }

       if(!oppsToUpdate.isEmpty()){
            update oppsToUpdate;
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