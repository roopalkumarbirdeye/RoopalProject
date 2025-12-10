public without sharing class Queueable_QuotaCredit implements Queueable {
    LIST<Opportunity> listOpp = new LIST<Opportunity>();
    
    public static MAP<String, Quota_Credit_Rule__c> mapQuotaCreditRule = new MAP<String, Quota_Credit_Rule__c>();
    public static MAP<String, Quota_Credit_Config__c> mapQuotaCreditConfig = new MAP<String, Quota_Credit_Config__c>();
    public Queueable_QuotaCredit( LIST<Opportunity> listOpportunity) {
        this.listOpp = listOpportunity;
        system.debug('this.listOpp---->>>'+this.listOpp.size());
        
    }
    
    public void execute(QueueableContext qc) {  
        try
        {   

            For(Quota_Credit_Rule__c qcr : [Select Id, Name, Code__c, Type__c, Criteria__c, IsActive__c, Segment__c, Result__c from Quota_Credit_Rule__c where IsActive__c=TRUE limit 1000]){
                mapQuotaCreditRule.put(qcr.Segment__c+'_'+qcr.Type__c+'_'+qcr.Code__c,qcr);
            }   
            mapQuotaCreditConfig = Quota_Credit_Config__c.getAll();
            LIST<Quota_Credit__c>  listQCInsert= new LIST<Quota_Credit__c>();
            MAP<String,LIST<Opportunity>> mapSegmentAndListOpp = new MAP<String,LIST<Opportunity>>();
            MAP<String,LIST<Opportunity>> mapSegmentTypeAndListOpp = new MAP<String,LIST<Opportunity>>();
            for(Opportunity opp : listOpp){
                if(!String.isBlank(opp.Opportunity_Sales_Segment__c)){
                     if(mapSegmentAndListOpp.containsKey(opp.Opportunity_Sales_Segment__c)){
                        mapSegmentAndListOpp.get(Opp.Opportunity_Sales_Segment__c).add(opp);
                     }else{
                        mapSegmentAndListOpp.put(Opp.Opportunity_Sales_Segment__c,new LIST<Opportunity>{Opp});
                     }
                    
                    if(!String.isBlank(opp.Type)){
                        if(mapSegmentTypeAndListOpp.containsKey(opp.Opportunity_Sales_Segment__c+'-'+opp.Type)){
                            mapSegmentTypeAndListOpp.get(opp.Opportunity_Sales_Segment__c+'-'+opp.Type).add(opp);
                        }else{
                            mapSegmentTypeAndListOpp.put(opp.Opportunity_Sales_Segment__c+'-'+opp.Type,new LIST<Opportunity>{Opp});
                        }
                    }
                }
            }
            if(mapSegmentAndListOpp.containsKey(QuotaCreditConstant.SMALL_BUSINESS)){
               listQCInsert.addall(quotaCreditForSmallBusiness(QuotaCreditConstant.SMALL_BUSINESS, mapSegmentAndListOpp.get(QuotaCreditConstant.SMALL_BUSINESS) , mapSegmentTypeAndListOpp));
            }
            if(mapSegmentAndListOpp.containsKey(QuotaCreditConstant.MID_MARKET)){
                listQCInsert.addall(quotaCreditForMidMarket(QuotaCreditConstant.MID_MARKET, mapSegmentAndListOpp.get(QuotaCreditConstant.MID_MARKET) , mapSegmentTypeAndListOpp));
            }
            if(mapSegmentAndListOpp.containsKey(QuotaCreditConstant.COMMERCIAL)){
                listQCInsert.addall(quotaCreditForCommercial(QuotaCreditConstant.COMMERCIAL, mapSegmentAndListOpp.get(QuotaCreditConstant.COMMERCIAL) , mapSegmentTypeAndListOpp));
            }
            if(mapSegmentAndListOpp.containsKey(QuotaCreditConstant.ENTERPRISE)){
                listQCInsert.addall(quotaCreditForEnterprise(QuotaCreditConstant.ENTERPRISE, mapSegmentAndListOpp.get(QuotaCreditConstant.ENTERPRISE) , mapSegmentTypeAndListOpp));
            }
            if(mapSegmentAndListOpp.containsKey(QuotaCreditConstant.CHANNEL)){
                listQCInsert.addall(quotaCreditForChannel(QuotaCreditConstant.CHANNEL, mapSegmentAndListOpp.get(QuotaCreditConstant.CHANNEL) , mapSegmentTypeAndListOpp));
            }
            if(listQCInsert.size()>0){
               insert listQCInsert; 
               createQuotaCreditProduct(listQCInsert);
            }
            system.debug('listQCInsert---->>'+listQCInsert);
            Log.get().publish();
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Queueable_QuotaCredit\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Queueable_QuotaCredit.execute'); 
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
    }
    
    private static List<Quota_Credit__c> quotaCreditForSmallBusiness(String customerSegment, List<Opportunity> lstOppotunities, MAP<String,LIST<Opportunity>> mapSegmentTypeAndListOpp){
        LIST<Quota_Credit__c>  listQCInsert = new LIST<Quota_Credit__c>();
        listQCInsert = QuotaCreditRouting(customerSegment,mapSegmentTypeAndListOpp);
        return listQCInsert;        
    }
    private static List<Quota_Credit__c> quotaCreditForMidMarket(String customerSegment, List<Opportunity> lstOppotunities, MAP<String,LIST<Opportunity>> mapSegmentTypeAndListOpp){
        LIST<Quota_Credit__c>  listQCInsert = new LIST<Quota_Credit__c>();
        listQCInsert = QuotaCreditRouting(customerSegment,mapSegmentTypeAndListOpp);
        return listQCInsert;        
    }
    private static List<Quota_Credit__c> quotaCreditForCommercial(String customerSegment, List<Opportunity> lstOppotunities, MAP<String,LIST<Opportunity>> mapSegmentTypeAndListOpp){
        LIST<Quota_Credit__c>  listQCInsert = new LIST<Quota_Credit__c>();
        listQCInsert = QuotaCreditRouting(customerSegment,mapSegmentTypeAndListOpp);
        return listQCInsert;        
    }
    private static List<Quota_Credit__c> quotaCreditForEnterprise(String customerSegment, List<Opportunity> lstOppotunities, MAP<String,LIST<Opportunity>> mapSegmentTypeAndListOpp){
        LIST<Quota_Credit__c>  listQCInsert = new LIST<Quota_Credit__c>();
        listQCInsert = QuotaCreditRouting(customerSegment,mapSegmentTypeAndListOpp);
        return listQCInsert;        
    }
    private static List<Quota_Credit__c> quotaCreditForChannel(String customerSegment, List<Opportunity> lstOppotunities, MAP<String,LIST<Opportunity>> mapSegmentTypeAndListOpp){
        LIST<Quota_Credit__c>  listQCInsert = new LIST<Quota_Credit__c>();
        listQCInsert = QuotaCreditRouting(customerSegment,mapSegmentTypeAndListOpp);
        return listQCInsert;        
    }
    
    private static List<Quota_Credit__c> QuotaCreditRouting(String customerSegment,MAP<String,LIST<Opportunity>> mapSegmentTypeAndListOpp){
        
        LIST<Quota_Credit__c>  listQCInsert = new LIST<Quota_Credit__c>();
        try
        {
            if(mapSegmentTypeAndListOpp.containsKey(customerSegment+'-'+QuotaCreditConstant.NEW_BUSINESS)){
                listQCInsert = Helper_QuotaCredit.quotaRecNewBusinessReactivation(mapSegmentTypeAndListOpp.get(customerSegment+'-'+QuotaCreditConstant.NEW_BUSINESS),mapQuotaCreditRule);
            }
            if(mapSegmentTypeAndListOpp.containsKey(customerSegment+'-'+QuotaCreditConstant.EXISTING_BUSINESS)){
                listQCInsert = quotaCreditForExistingBusiness(customerSegment,mapSegmentTypeAndListOpp.get(customerSegment+'-'+QuotaCreditConstant.EXISTING_BUSINESS));
            }
            if(mapSegmentTypeAndListOpp.containsKey(customerSegment+'-'+QuotaCreditConstant.RENEWAL)){
                listQCInsert = quotaCreditForRenewal(customerSegment,mapSegmentTypeAndListOpp.get(customerSegment+'-'+QuotaCreditConstant.RENEWAL));
            }
            if(mapSegmentTypeAndListOpp.containsKey(customerSegment+'-'+QuotaCreditConstant.REACTIVATION)){
                listQCInsert = Helper_QuotaCredit.quotaRecNewBusinessReactivation(mapSegmentTypeAndListOpp.get(customerSegment+'-'+QuotaCreditConstant.REACTIVATION),mapQuotaCreditRule);
            }
        }catch (Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Queueable_QuotaCredit.QuotaCreditRouting\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Queueable_QuotaCredit.QuotaCreditRouting'); 
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
        system.debug('QuotaCreditRoutinglistQCInsert.size()--->>>'+listQCInsert.size());
        return listQCInsert;
    }

    private static List<Quota_Credit__c> quotaCreditForRenewal(String customerSegment, List<Opportunity> lstOppotunities){
        Quota_Credit_rule__c qcRule =null;
        LIST<Quota_Credit__c>  listQCInsert = new LIST<Quota_Credit__c>();
        try{
            Set<Id> accIds= new Set<Id>();
            for(Opportunity opp: lstOppotunities){
                if(opp.AccountId!=null){
                    accIds.add(opp.AccountId);
                }
            }
			
			Account accData = [SELECT Id,MRR__c,Birdeye_Entity__c, CurrencyIsoCode FROM ACCOUNT WHERE Id=:accIds LIMIT 1];
			Integer noMonths;
			Integer noDaysDebookNew=0;
            Integer noDaysDebookExist=0;
            Quota_Credit_Config__c quotaCreditConfig = new Quota_Credit_Config__c();
            if(mapQuotaCreditConfig!=null && mapQuotaCreditConfig.containsKey(customerSegment+'_'+QuotaCreditConstant.RENEWAL)){
                quotaCreditConfig = mapQuotaCreditConfig.get(customerSegment+'_'+QuotaCreditConstant.RENEWAL);
            }
			if(!String.isBlank(quotaCreditConfig.Debook_Period_By_Entity__c)){
				List<EntityWrap> listEntityWrap = (List<EntityWrap>)System.JSON.deserialize(quotaCreditConfig.Debook_Period_By_Entity__c, List<EntityWrap>.class);
				if(accData!=null){
					accData.Birdeye_Entity__c = (String.isblank(accData.Birdeye_Entity__c)) ? 'Birdeye AU' : accData.Birdeye_Entity__c;
					for(EntityWrap entWrap : listEntityWrap){
						if(accData.Birdeye_Entity__c == 'Birdeye '+entWrap.nm ){		
							for(EntityWrapInner inWrap : entWrap.lwrap){						
								if(inWrap.nm=='New' && inWrap.val!=null){
									noDaysDebookNew = Integer.valueOf(inWrap.val);
								}
								if(inWrap.nm=='Exist' && inWrap.val!=null){
									noDaysDebookExist = Integer.valueOf(inWrap.val);
								}
							}
						}
					}
				}
			}
            
            noMonths = Integer.valueOf(quotaCreditConfig.No_of_Month__c);
            MAP<Id,Account> mapAccOpp = new MAP<Id,Account>();
            MAP<Id,Account> mapAccOppForNoSmallBusiness = new MAP<Id,Account>();
            List<Account> listAccount= database.query(getDynamicQueryDebook(noMonths,accIds,noDaysDebookNew,noDaysDebookExist));
            for(account acc : listAccount){
                mapAccOpp.put(acc.Id,acc);
            }

            MAP<Id,List<Quota_Credit__c>> mapOwnerIdListQC = new MAP<Id,List<Quota_Credit__c>>();
            for(Opportunity opp: lstOppotunities){
                if(opp.AccountId!=null){
                    MAP<Id,Quota_Credit__c> mapOwnerIdQC = new MAP<Id,Quota_Credit__c>();
                    for( Quota_Credit__c qc : mapAccOpp.get(opp.AccountId).Quota_Credits__r){
                        if(qc.OwnerId!=null){   
                            if(mapOwnerIdQC.containsKey(qc.OwnerId)){           
                                mapOwnerIdQC.get(qc.OwnerId).Quota_Credit__c = mapOwnerIdQC.get(qc.OwnerId).Quota_Credit__c + qc.Quota_Credit__c;
                            }else{
                                mapOwnerIdQC.put(qc.OwnerId, qc);
                            }
                        }
                    }
                    mapOwnerIdListQC.put(opp.AccountId, new List<Quota_Credit__c>(mapOwnerIdQC.values()));
                }   
            }
    
            for(Opportunity opp: lstOppotunities){
                if(opp.AccountId!=null){
                   
                    Decimal convRate = 1.00;
                    if(opp.CurrencyIsoCode !='USD'){
                        convRate = (opp.Conversion_Rate__c!=null) ? opp.Conversion_Rate__c : 1.00;
                    }

                    //Decimal previousMRR;
                    /*if(mapAccOpp.get(opp.AccountId).CurrencyIsoCode != 'USD'){
                        previousMRR = mapAccOpp.get(opp.AccountId).MRR__c;
                    }
                    else{
                        previousMRR = (mapAccOpp.get(opp.AccountId).MRR__c==null) ? 0 : mapAccOpp.get(opp.AccountId).MRR__c*convRate;
                    }*/
				
                    Decimal previousMRR =(opp.Previous_MRR__c==null) ? 0 : opp.Previous_MRR__c;	
                   
                    if((opp.ARR__c - previousMRR * 12)<0 && opp.Upsell_Type__c != 'AS IS'){
                        Decimal downsellValue = (previousMRR * 12 - opp.ARR__c)/convRate;
                        for( Quota_Credit__c QC : mapOwnerIdListQC.get(opp.AccountId)){
                            if(downsellValue>0){
                                //opp.OwnerId = QC.OwnerId;
                                qcRule = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey('All_'+QuotaCreditConstant.RENEWAL+'_RNWD-DB')) ? mapQuotaCreditRule.get('All_'+QuotaCreditConstant.RENEWAL+'_RNWD-DB')  : null ;
                                if(downsellValue - QC.Quota_Credit__c>0){
                                    downsellValue = downsellValue - QC.Quota_Credit__c;
                                    listQCInsert.add(quotaCreditRecord(opp,'Downsell',- QC.Quota_Credit__c * convRate,QC.OwnerId,qcRule));
                                }else{
                                    //if(downsellValue!=0){
                                        listQCInsert.add(quotaCreditRecord(opp,'Downsell',-downsellValue * convRate,QC.OwnerId,qcRule));
                                    //}
                                    
                                    downsellValue = downsellValue - QC.Quota_Credit__c; 
                                }
                            }
                        }
                        if(downsellValue>0){
                            // marketing User
                            qcRule = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey('All_'+QuotaCreditConstant.RENEWAL+'_RNWD-NDB_MARKETING')) ? mapQuotaCreditRule.get('All_'+QuotaCreditConstant.RENEWAL+'_RNWD-NDB_MARKETING')  : null ;
                            Id recOwnerId= System.label.Super_Admin_User_Id;
                            listQCInsert.add(quotaCreditRecord(opp,'Downsell',-downsellValue*convRate,recOwnerId,qcRule));
                        }
                    }else{
                        Decimal quotaCreditValue = opp.Annual_Revenue__c;                 
						qcRule = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(quotaCreditConfig.RuleCode2__c)) ? mapQuotaCreditRule.get(quotaCreditConfig.RuleCode2__c)  : null ;
                        if( mapAccOpp.containsKey(opp.AccountId) && mapAccOpp.get(opp.AccountId).Opportunities!=null && mapAccOpp.get(opp.AccountId).Opportunities.size()>0){
                            quotaCreditValue = opp.Annual_Revenue__c;
                            qcRule = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(customerSegment+'_'+QuotaCreditConstant.RENEWAL+'_'+quotaCreditConfig.RuleCode1__c)) ? mapQuotaCreditRule.get(customerSegment+'_'+QuotaCreditConstant.RENEWAL+'_'+quotaCreditConfig.RuleCode1__c)  : null ;

                        }

                        listQCInsert.add(quotaCreditRecord(opp,'Upsell',quotaCreditValue,opp.OwnerId,qcRule));
                    }
                }
            }
        }catch (Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Queueable_QuotaCredit.quotaCreditForRenewal\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Queueable_QuotaCredit.quotaCreditForRenewal'); 
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
        
        return listQCInsert;
    }
    
    @testVisible
    private static Decimal getPreviousTotalACV(LIST<Opportunity> listOpp){
        Decimal totalACV = 0.0;
        for(Opportunity opp : listOpp){
            totalACV += opp.Annual_Revenue__c;
        }
        return totalACV;
    }
    
    
    private static List<Quota_Credit__c> quotaCreditForExistingBusiness(String customerSegment, List<Opportunity> lstOppotunities){
        Quota_Credit_rule__c qcRule =null;
        system.debug('customerSegment------'+customerSegment);
        system.debug('lstOppotunities.Size------'+lstOppotunities.size());
        //mapQuotaCreditRule
        LIST<Quota_Credit__c>  listQCInsert = new LIST<Quota_Credit__c>();
        try{
            Set<Id> accIds= new Set<Id>();
            for(Opportunity opp: lstOppotunities){
                if(opp.AccountId!=null){
                    accIds.add(opp.AccountId);
                }
            }
            Integer noMonths;
            Quota_Credit_Config__c quotaCreditConfig = new Quota_Credit_Config__c();
            system.debug('mapQuotaCreditConfig+---->>'+mapQuotaCreditConfig);
            if(mapQuotaCreditConfig!=null && mapQuotaCreditConfig.containsKey(customerSegment+'_'+QuotaCreditConstant.EXISTING_BUSINESS)){
                quotaCreditConfig = mapQuotaCreditConfig.get(customerSegment+'_'+QuotaCreditConstant.EXISTING_BUSINESS);
            }
            noMonths = Integer.valueOf(quotaCreditConfig.No_of_Month__c);
            
            MAP<Id,Account> mapAccOpp = new MAP<Id,Account>();
            MAP<Id,Account> mapAccOppForNoSmallBusiness = new MAP<Id,Account>();
            List<Account> listAccount= database.query(getDynamicQuery(noMonths,accIds));
            for(account acc : listAccount){
                mapAccOpp.put(acc.Id,acc);
            }
    
           /* List<Account> listAccount2= database.query(getDynamicQuery2(noMonths,accIds));
            for(account acc : listAccount2){
                mapAccOppForNoSmallBusiness.put(acc.Id,acc);
            }*/

            for(Opportunity opp: lstOppotunities){
                Decimal convRate = 1.00;
                    if(opp.CurrencyIsoCode !='USD'){
                        convRate = (opp.Conversion_Rate__c!=null) ? opp.Conversion_Rate__c : 1.00;
                    }
                if(opp.AccountId!=null){
                    Decimal quotaCreditValue = opp.Annual_Revenue__c;
                    //qcRule = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(customerSegment+'_'+QuotaCreditConstant.EXISTING_BUSINESS+'_'+quotaCreditConfig.RuleCode2__c)) ? mapQuotaCreditRule.get(customerSegment+'_'+QuotaCreditConstant.EXISTING_BUSINESS+'_'+quotaCreditConfig.RuleCode2__c)  : null ;
					
					qcRule = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(quotaCreditConfig.RuleCode2__c)) ? mapQuotaCreditRule.get(quotaCreditConfig.RuleCode2__c)  : null ;
                    if(mapAccOpp.containsKey(opp.AccountId) && mapAccOpp.get(opp.AccountId).Opportunities!=null && mapAccOpp.get(opp.AccountId).Opportunities.size()>0){
                            quotaCreditValue = opp.Annual_Revenue__c;
                            qcRule = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(customerSegment+'_'+QuotaCreditConstant.EXISTING_BUSINESS+'_'+quotaCreditConfig.RuleCode1__c)) ? mapQuotaCreditRule.get(customerSegment+'_'+QuotaCreditConstant.EXISTING_BUSINESS+'_'+quotaCreditConfig.RuleCode1__c)  : null ;

                    }
					
					/*else if(customerSegment!= QuotaCreditConstant.SMALL_BUSINESS && mapAccOppForNoSmallBusiness.containsKey(opp.AccountId) && mapAccOppForNoSmallBusiness.get(opp.AccountId).Opportunities!=null && mapAccOppForNoSmallBusiness.get(opp.AccountId).Opportunities.size()>0){
                       // Decimal totalAcv = getPreviousTotalACV(mapAccOppForNoSmallBusiness.get(opp.AccountId).Opportunities);
                       Decimal totalAcv =  opp.Annual_Revenue__c/convRate;
                       system.debug('totalAcvexisting----->'+totalAcv);
                        if(totalAcv>=quotaCreditConfig.ACV_Limit__c){
                            quotaCreditValue = opp.Annual_Revenue__c * quotaCreditConfig.QC_Percent__c;
                            qcRule = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(customerSegment+'_'+QuotaCreditConstant.EXISTING_BUSINESS+'_'+quotaCreditConfig.RuleCode3__c)) ? mapQuotaCreditRule.get(customerSegment+'_'+QuotaCreditConstant.EXISTING_BUSINESS+'_'+quotaCreditConfig.RuleCode3__c)  : null ;

                        }
                    }*/
                    //BIRD-53431
                    if(opp.Upsell_Type__c == 'Downsell Location'|| opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Multiple'){
                        listQCInsert.add(quotaCreditRecord(opp,'Downsell',quotaCreditValue, opp.OwnerId,qcRule));
                    }
                    else{
                        listQCInsert.add(quotaCreditRecord(opp,'Upsell',quotaCreditValue, opp.OwnerId,qcRule));
                    }
                //    listQCInsert.add(quotaCreditRecord(opp,'Upsell',quotaCreditValue, opp.OwnerId,qcRule));
                }
            }
        }catch (Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Queueable_QuotaCredit.quotaCreditForExistingBusiness\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Queueable_QuotaCredit.quotaCreditForExistingBusiness'); 
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
        system.debug('listQCInsert.size()--->>>'+listQCInsert.size());
        return listQCInsert;        
    }
    
    private static String getDynamicQuery(Integer nodays,Set<Id> accIds){
        String accFilter = '(';
        for(Id ids : accIds){
            accFilter+='\''+ids+'\',';
        }
        accFilter = accFilter.substring(0, accFilter.length()-1);
        accFilter += ')';
        String query = 'SELECT Id,MRR__c,Birdeye_Entity__c, CurrencyIsoCode, (SELECT Id,Name,OwnerId,Quota_Credit__c FROM Quota_Credits__r WHERE (Close_date__c=LAST_N_DAYS:'+nodays+' OR Close_date__c=TODAY ) ORDER BY Close_date__c DESC), (SELECT Id,Name,Annual_Revenue__c FROM Opportunities WHERE StageName=\'Closed Won\' AND Type in (\'New Business\',\'Reactivation\') AND (CloseDate=LAST_N_DAYS:'+nodays+' OR CloseDate=TODAY ) ORDER BY CloseDate DESC) FROM Account WHERE Id in '+accFilter+' ';
        return query; 
    }
    
    private static String getDynamicQueryDebook(Integer nodays,Set<Id> accIds,Integer noDaysDebookNew, Integer noDaysDebookExist){
        Integer noDaysCancel = 0;
		String accFilter = '(';
        for(Id ids : accIds){
            accFilter+='\''+ids+'\',';
        }
        accFilter = accFilter.substring(0, accFilter.length()-1);
        accFilter += ')';
		noDaysCancel = noDaysDebookExist;
		if(noDaysDebookNew>noDaysDebookExist){
			noDaysCancel = noDaysDebookNew;
		}
		String innerQuery = ' (SELECT Id,Name,OwnerId,Quota_Credit__c FROM Quota_Credits__r WHERE (((Close_date__c=LAST_N_DAYS:'+noDaysDebookNew+' OR Close_date__c=TODAY) AND Type__c=\'New\') OR  ((Close_date__c=LAST_N_DAYS:'+noDaysDebookExist+' OR Close_date__c=TODAY) AND Type__c = \'Upsell\') OR ((Close_date__c=LAST_N_DAYS:'+noDaysCancel+' OR Close_date__c=TODAY) AND Type__c in (\'Downsell\',\'Cancel\'))) ORDER BY Close_date__c DESC) ';
        String query = 'SELECT Id,MRR__c,Birdeye_Entity__c, CurrencyIsoCode, '+innerQuery+' , (SELECT Id,Name,Annual_Revenue__c FROM Opportunities WHERE StageName=\'Closed Won\' AND Type in (\'New Business\',\'Reactivation\') AND (CloseDate=LAST_N_DAYS:'+nodays+' OR CloseDate=TODAY ) ORDER BY CloseDate DESC) FROM Account WHERE Id in '+accFilter+' ';
        return query; 
    }
    
    private static String getDynamicQuery2(Integer nodays,Set<Id> accIds){
        String accFilter = '(';
        for(Id ids : accIds){
            accFilter+='\''+ids+'\',';
        }
        accFilter = accFilter.substring(0, accFilter.length()-1);
        accFilter += ')';
        String query = 'SELECT Id,MRR__c,CurrencyIsoCode, (SELECT Id,Name,Annual_Revenue__c FROM Opportunities WHERE StageName=\'Closed Won\' AND Type in (\'New Business\',\'Reactivation\') AND CloseDate<LAST_N_DAYS:'+nodays+' ORDER BY CloseDate DESC) FROM Account WHERE Id in '+accFilter+' ';
        return query; 
    }

    private static Quota_Credit__c quotaCreditRecord(Opportunity oppRecord, String creditType, Decimal quotaCreditValue, Id recordOwnerId, Quota_Credit_Rule__c qcRule){
        Decimal convRate = 1.00;
        if(oppRecord.CurrencyIsoCode !='USD'){
            convRate = (oppRecord.Conversion_Rate__c!=null) ? oppRecord.Conversion_Rate__c : 1.00;
        }
        Quota_Credit__c quotaCredit = new Quota_Credit__c();
        quotaCredit.Account__c = oppRecord.AccountId;
        quotaCredit.Opportunity__c = oppRecord.Id;
        quotaCredit.CurrencyIsoCode = 'USD';
        quotaCredit.Quota_Credit_Rule__c = (qcRule!=null) ? qcRule.Id : null;
        quotaCredit.Customer_Segment__c = oppRecord.Customer_Segment__c;
        quotaCredit.Sales_Segment__c = oppRecord.Opportunity_Sales_Segment__c;
        quotaCredit.Type__c = creditType;
        quotaCredit.ACV__c = oppRecord.Annual_Revenue__c!=null?oppRecord.Annual_Revenue__c/convRate:0;
        quotaCredit.Quota_Credit__c = quotaCreditValue/convRate;
        quotaCredit.OwnerId = recordOwnerId;
        quotaCredit.Renewal_Term__c = oppRecord.Renewal_Term__c;
        quotaCredit.Close_date__c = oppRecord.CloseDate;
        quotaCredit.Contract_Start_Date__c = oppRecord.Contract_Start_Date__c;
        quotaCredit.Quota_Credit_Date__c = getQuotaCreditDate(oppRecord.Contract_Start_Date__c,oppRecord.CloseDate);
        quotaCredit.Term__c = oppRecord.Term__c;
        quotaCredit.Subscription_Plan__c = oppRecord.Subscription_Plan__c;
        if(oppRecord.Professional_Fee__c != null){
            quotaCredit.Professional_Fee__c = oppRecord.Professional_Fee__c/convRate;
        }
        if(oppRecord.Setup_Fees__c != null){
            quotaCredit.Setup_Fees__c = oppRecord.Setup_Fees__c/convRate;
        }
        quotaCredit.Assigned_XDR__c=oppRecord.Assigned_SDR__c;
        return quotaCredit;
    }
    @testVisible
    private static String checkNullString(String val){
        return (val==null) ? '' : val;
    }
    @testVisible
    private static Decimal checkNullDecimal(Decimal val){
        return (val==null) ? 0 : val;
    }

    public static Date getQuotaCreditDate(Date dateVal,Date closeDateVal){
        Date qcDate;
        if(dateVal!=null){
            if(dateVal<closeDateVal){
                return closeDateVal;
            }

            if(closeDateVal.month() == dateVal.month() && closeDateVal.year() == dateVal.year()){                
                    qcDate = closeDateVal;
            }else if(dateVal.day()<=15){
                if(dateVal.month()==1){
                    qcDate = date.newInstance(dateVal.year()-1, 12, date.daysInMonth(dateVal.year()-1, 12));
                }else{
                    qcDate = date.newInstance(dateVal.year(), dateVal.month()-1, date.daysInMonth(dateVal.year(), dateVal.month()-1));
                }
            }else{
                qcDate = dateVal;
            }
        }
        return qcDate;
    }

    private static List<Quota_Product__c> createQuotaCreditProduct(List<Quota_Credit__c> listQuotaCreditRecords ){
        List<Quota_Product__c> listQuotaProducts = new List<Quota_Product__c>();
        Set<Id> oppIds = new Set<Id>();
        for(Quota_Credit__c qc: listQuotaCreditRecords){
            if(qc.Opportunity__c!=null){
                oppIds.add(qc.Opportunity__c);
            }
        }
        MAP<Id,Opportunity> mapOpportunity = new MAP<Id,Opportunity>([SELECT Id,Name,CurrencyIsoCode,Conversion_Rate__c,Account.CurrencyIsoCode, (SELECT Id,Name__c,Name,Quantity,UnitPrice,CurrencyIsoCode FROM OpportunityLineItems) FROM Opportunity WHERE Id=:oppIds]);
        for(Quota_Credit__c qc: listQuotaCreditRecords){
            if(qc.Opportunity__c!=null && mapOpportunity.containsKey(qc.Opportunity__c)){
                Decimal convRate = 1.00;
                if(mapOpportunity.containsKey(qc.Opportunity__c) && mapOpportunity.get(qc.Opportunity__c).CurrencyIsoCode!='USD'){
                    convRate = (mapOpportunity.get(qc.Opportunity__c).Conversion_Rate__c==null) ? 1.00 : mapOpportunity.get(qc.Opportunity__c).Conversion_Rate__c;
                }
                for(OpportunityLineItem oppLineItem : mapOpportunity.get(qc.Opportunity__c).OpportunityLineItems){
                    listQuotaProducts.add(
                        new Quota_Product__c(
                            Quota_Credit__c=qc.Id,
                            CurrencyIsoCode = 'USD',
                            Product_Name__c=oppLineItem.Name__c,
                            Quantity__c=oppLineItem.Quantity,
                            Unit_Price__c=oppLineItem.UnitPrice/convRate
                        )
                    );
                }
            }
        }
        if(listQuotaProducts.size()>0){
            insert listQuotaProducts;
        }
        return listQuotaProducts;
    }
    
    public class EntityWrap{
       public String nm{get;set;}
       public LIST<EntityWrapInner> lwrap{get;set;}
    }
    
    public class EntityWrapInner{
       public String nm{get;set;}
       public Integer val{get;set;}
       
    }
    
    /*public static void getData(){
        LIST<EntityWrap> wrapMain = new LIST<EntityWrap>();
        LIST<EntityWrapInner> wrap2 = new LIST<EntityWrapInner>();
        EntityWrapInner enW1= new EntityWrapInner();
        enW1.nm = 'New';
        enW1.val = 0;        
        EntityWrapInner enW2= new EntityWrapInner();
        enW2.nm = 'Exist';
        enW2.val = 0;
        wrap2.add(enW1);
        wrap2.add(enW2);
        
        EntityWrap enwrap = new EntityWrap();
        enwrap.nm='AU';
        enwrap.lwrap = wrap2;
        
        wrapMain.add(enwrap);
        system.debug(json.serialize(wrapMain));
        
    }*/
}