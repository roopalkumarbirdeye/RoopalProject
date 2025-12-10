public without sharing class Helper_QuotaCredit {
    public static set<Id> setOfQuotaCredits;
    static Map<Id,recurly_v2__Recurly_Subscription__c> recurlyAccountMap = new Map<Id,recurly_v2__Recurly_Subscription__c>();
    public Helper_QuotaCredit() {
        
    }
    
    public class WrapHelperQuotaCredit {
        public double quotaAmount;
        public Id qcRuleId;
        public WrapHelperQuotaCredit(){
            quotaAmount=0;
            qcRuleId=null;
        }
    }
    
    public  static List<Quota_Credit__c> quotaRecNewBusinessReactivation(List<Opportunity> lstOppotunities,MAP<String, Quota_Credit_Rule__c> mapQuotaCreditRule){
        List<Quota_Credit__c>  lstQCToInsert=new list<Quota_Credit__c>();
        set<Id> accountIds = new set<Id>();
        try{
            Quota_Credit__c quotaRec;
            Set<Id> oppsOwnerIds=new Set<Id>();
            Set<Id> oppsProds=new Set<Id>();
            set<Id> setOfIds=new Set<Id>();
            Map<Id,Product2> mapIdToProducts=new Map<Id,Product2>();
            for(Opportunity opp: lstOppotunities){
                oppsOwnerIds.add(opp.OwnerId);
                setOfIds.add(opp.Id);
                accountIds.add(opp.AccountId);
                if(opp.Plan_Name__c!=null){
                    oppsProds.add(opp.Plan_Name__c);
                }
            }
            
            mapIdToProducts=new Map<Id,Product2>([Select Id,Name,ProductCode FROM Product2 WHERE ID IN :oppsProds] );
            if(!accountIds.isEmpty()){
                for(recurly_v2__Recurly_Subscription__c rec:[SELECT Id,recurly_v2__Account__c,recurly_v2__Expired_At__c,
                                                                    recurly_v2__Subscription_Status__c from recurly_v2__Recurly_Subscription__c 
                                                              WHERE recurly_v2__Subscription_Status__c = 'Expired' 
                                                                AND recurly_v2__Account__c in : accountIds
                                                                AND recurly_v2__Expired_At__c != null ]){
                    
                    If(recurlyAccountMap.containsKey(rec.recurly_v2__Account__c)){
                        if(rec.recurly_v2__Expired_At__c > recurlyAccountMap.get(rec.recurly_v2__Account__c).recurly_v2__Expired_At__c){
                            recurlyAccountMap.put(rec.recurly_v2__Account__c,rec);        
                        }
                    }else{
                        recurlyAccountMap.put(rec.recurly_v2__Account__c,rec);
                    } 
                     
                }
                /*
                for(recurly_v2__Recurly_Account__c rec:[Select Id,recurly_v2__Account__c,recurly_v2__Updated_At__c from recurly_v2__Recurly_Account__c where recurly_v2__Status__c = 'Inactive' and recurly_v2__Account__c in : accountIds ]){
                    recurlyAccountMap.put(rec.recurly_v2__Account__c,rec);
                }*/
            }
            for(Opportunity opp: [SELECT Id,Name,OwnerRole__c,AccountId,Billing_Frequency__c,Account.Birdeye_Entity__c,ACV_USD__c,Renewal_Term__c,Term__c,Subscription_Plan__c,Professional_Fee__c,Setup_Fees__c,Account.Subscription_Expiration_Date__c,Plan_Name__c,Subscription_Months__c,Difference_Of_Days__c,Customer_Segment__c,Account_Segment__c,Type, Upsell_Type__c,Annual_Revenue__c,OwnerId,CloseDate,Contract_Start_Date__c,Opportunity_Sales_Segment__c,Assigned_SDR__c,CurrencyIsoCode,Conversion_Rate__c FROM OPPORTUNITY WHERE id IN :setOfIds]){
                Decimal convRate = 1.00;
                if(opp.CurrencyIsoCode !='USD'){
                    convRate = (opp.Conversion_Rate__c!=null) ? opp.Conversion_Rate__c : 1.00;
                }
                quotaRec=new Quota_Credit__c();
                WrapHelperQuotaCredit qcwrap = calculatequotaRecValue(opp,mapIdToProducts,mapQuotaCreditRule);                
                quotaRec.Assigned_XDR__c = opp.Assigned_SDR__c;
                quotaRec.CurrencyIsoCode ='USD';
                quotaRec.Quota_Credit__c = qcwrap.quotaAmount/convRate;
                quotaRec.Quota_Credit_Rule__c = qcwrap.qcRuleId;
                quotaRec.Account__c = opp.AccountId;
                quotaRec.Opportunity__c = opp.Id;
                quotaRec.Customer_Segment__c = opp.Customer_Segment__c;
                quotaRec.Sales_Segment__c = opp.Opportunity_Sales_Segment__c;
                quotaRec.Type__c = 'New';
                quotaRec.ACV__c = opp.Annual_Revenue__c!=null?opp.Annual_Revenue__c/convRate:0;
                quotaRec.OwnerId = opp.OwnerId;
                quotaRec.Owner_Role__c = opp.OwnerRole__c;
                quotaRec.Close_date__c = opp.CloseDate;
                quotaRec.Contract_Start_Date__c = opp.Contract_Start_Date__c;
                quotaRec.Term__c = opp.Term__c;
                quotaRec.Subscription_Plan__c = opp.Subscription_Plan__c;
                
                if(opp.Professional_Fee__c != null){
                	quotaRec.Professional_Fee__c = opp.Professional_Fee__c/convRate;
                }
                if(opp.Setup_Fees__c != null){
                	quotaRec.Setup_Fees__c = opp.Setup_Fees__c/convRate;
                }
                quotaRec.Renewal_Term__c = opp.Renewal_Term__c;
                quotaRec.Quota_Credit_Date__c = Queueable_QuotaCredit.getQuotaCreditDate(opp.Contract_Start_Date__c,opp.CloseDate);
                
                lstQCToInsert.add(quotaRec);
                
            }
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Helper_QuotaCredit.quotaRecNewBusinessReactivation\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Helper_QuotaCredit.quotaRecNewBusinessReactivation');
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
        return lstQCToInsert;
    }
    
    private static WrapHelperQuotaCredit calculatequotaRecValue(Opportunity opp,Map<Id,Product2> mapIdToProducts,MAP<String, Quota_Credit_Rule__c> mapQuotaCreditRule){
        WrapHelperQuotaCredit qcwrap = new WrapHelperQuotaCredit();
        //double quotaAmount=0;
        try {
            Integer freeMonth = 0;
            if(opp.Difference_Of_Days__c!=null){
                freeMonth = Integer.valueOf(opp.Difference_Of_Days__c)/28;
            }
            /* to fix QC Amount 0 bug #BIRDEYE-116759 */
            string upsellType = (Opp.Type=='New Business' && Opp.Upsell_Type__c=='Reactivation')?Opp.Upsell_Type__c:Opp.Type; 
            String key = Opp.Opportunity_Sales_Segment__c+'_'+upsellType;
            if(Opp.Type!=null && Opp.Type=='New Business' && Opp.Upsell_Type__c!='Reactivation'){
                
                
                if( Opp.Opportunity_Sales_Segment__c=='Small Business'){
                    //&& Opp.ACV_USD__c <= 5000
                    if(Opp.OwnerRole__c== QuotaCreditConstant.TRADESHOW_SALES_MANAGER){
                        qcwrap.quotaAmount = 1 *Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SMB-NB-AnnLT5-TRDSO')) ? mapQuotaCreditRule.get(key+'_'+'SMB-NB-AnnLT5-TRDSO').Id  : null ;
                        if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                            qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                            qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SMB-NB-M2M')) ? mapQuotaCreditRule.get(key+'_'+'SMB-NB-M2M').Id  : null ;
                        }
                    }
                    else{
                        if(Opp.ACV_USD__c!=null && ((opp.Billing_Frequency__c=='Annual') || (Opp.Plan_Name__c!=null && mapIdToProducts.get(Opp.Plan_Name__c)!=null && mapIdToProducts.get(Opp.Plan_Name__c).ProductCode.containsIgnoreCase('_annual'))) ){
                            qcwrap.quotaAmount = 1.25 *Opp.Annual_Revenue__c;
                            qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SMB-NB-Annual')) ? mapQuotaCreditRule.get(key+'_'+'SMB-NB-Annual').Id  : null ;
                        }else if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                            qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                            qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SMB-NB-M2M')) ? mapQuotaCreditRule.get(key+'_'+'SMB-NB-M2M').Id  : null ;
                        }else if(Opp.Account.Birdeye_Entity__c=='Birdeye US' && Opp.Billing_Frequency__c=='Monthly'){
                            qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                            qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SMB-NB-M2M')) ? mapQuotaCreditRule.get(key+'_'+'SMB-NB-M2M').Id  : null ;
                        }
                        else{
                            qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                            qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SB-NB-AnnGT5OrNAnn')) ? mapQuotaCreditRule.get(key+'_'+'SB-NB-AnnGT5OrNAnn').Id  : null ;
                            
                        }
                    }
                }
                else if(Opp.Opportunity_Sales_Segment__c=='Mid Market'){
                    if(opp.Billing_Frequency__c=='Annual' && opp.Account.Birdeye_Entity__c == 'Birdeye AU'){
                        qcwrap.quotaAmount = 1.25 *Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'MM-NB-Annual-AUS')) ? mapQuotaCreditRule.get(key+'_'+'MM-NB-Annual-AUS').Id  : null;
                    }
                    else if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                        qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'MM-NB-M2M')) ? mapQuotaCreditRule.get(key+'_'+'MM-NB-M2M').Id  : null ;
                        
                    }
                    else{
                        qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'MM-NB-NM2M')) ? mapQuotaCreditRule.get(key+'_'+'MM-NB-NM2M').Id  : null ;
                    }
                }
                else if(Opp.Opportunity_Sales_Segment__c=='Commercial'){
                    if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                        qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'COM-NB-M2M')) ? mapQuotaCreditRule.get(key+'_'+'COM-NB-M2M').Id  : null ;
                    }
                    else{
                        qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'COM-NB-NM2M')) ? mapQuotaCreditRule.get(key+'_'+'COM-NB-NM2M').Id  : null ;
                    }
                }
                else if(Opp.Opportunity_Sales_Segment__c=='Enterprise'){
                    if(Opp.Plan_Name__c!=null && ((opp.Billing_Frequency__c=='Monthly') || (mapIdToProducts.get(Opp.Plan_Name__c)!=null && mapIdToProducts.get(Opp.Plan_Name__c).ProductCode.containsIgnoreCase('_monthly')))  ){
                        qcwrap.quotaAmount = ((.90)) *Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'ENT-NB-Ann')) ? mapQuotaCreditRule.get(key+'_'+'ENT-NB-Ann').Id  : null ;
                    }
                    else if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                        qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'ENT-NB-M2M')) ? mapQuotaCreditRule.get(key+'_'+'ENT-NB-M2M').Id  : null ;
                    }
                    else{
                        qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'ENT-NB-NMonNM2M')) ? mapQuotaCreditRule.get(key+'_'+'ENT-NB-NMonNM2M').Id  : null ;
                        
                    }
                }
                else if(Opp.Opportunity_Sales_Segment__c!=null && Opp.Opportunity_Sales_Segment__c=='Channel'){
                    if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                        qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'CH-NB-M2M')) ? mapQuotaCreditRule.get(key+'_'+'CH-NB-M2M').Id  : null ;
                        
                    }
                    else{
                        qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'CH-NB-NM2M')) ? mapQuotaCreditRule.get(key+'_'+'CH-NB-NM2M').Id  : null ;
                        
                    }
                }
            }
            else if(Opp.Type!=null && Opp.Type == 'New Business' && Opp.Upsell_Type__c=='Reactivation'){
                if( Opp.Opportunity_Sales_Segment__c=='Small Business'){
                    
                    if( recurlyAccountMap.containskey(opp.AccountId) && recurlyAccountMap.get(opp.AccountId).recurly_v2__Expired_At__c != null && (recurlyAccountMap.get(opp.AccountId).recurly_v2__Expired_At__c.date().DaysBetween(Date.today())) < 90 ){
                        qcwrap.quotaAmount =0;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SB-RA-Subexp<90D')) ? mapQuotaCreditRule.get(key+'_'+'SB-RA-Subexp<90D').Id  : null ;
                        
                    }
                    else if(Opp.ACV_USD__c!=null &&  ((opp.Billing_Frequency__c=='Annual') || ( Opp.Plan_Name__c!=null && mapIdToProducts.get(Opp.Plan_Name__c)!=null && mapIdToProducts.get(Opp.Plan_Name__c).ProductCode.containsIgnoreCase('_annual'))) ){
                        qcwrap.quotaAmount = 1.25 *Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SB-RA-AnnLT5')) ? mapQuotaCreditRule.get(key+'_'+'SB-RA-AnnLT5').Id  : null ;
                        
                    }
                    else if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                        qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SB-RA-M2M')) ? mapQuotaCreditRule.get(key+'_'+'SB-RA-M2M').Id  : null ;
                        
                    }else if(Opp.Account.Birdeye_Entity__c=='Birdeye US' && Opp.Billing_Frequency__c=='Monthly'){
                        qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SB-RA-M2M')) ? mapQuotaCreditRule.get(key+'_'+'SB-RA-M2M').Id  : null ;

                    }else{
                        qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'SB-RA-AnnGT5OrNAnn')) ? mapQuotaCreditRule.get(key+'_'+'SB-RA-AnnGT5OrNAnn').Id  : null ;
                        
                    }
                }
                else if( Opp.Opportunity_Sales_Segment__c=='Mid Market'){
                    if(Opp.Account.Birdeye_Entity__c=='Birdeye AU' && Opp.Billing_Frequency__c=='Annual'){
                        qcwrap.quotaAmount = 1.25 *Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'MM-RA-AnnualAus')) ? mapQuotaCreditRule.get(key+'_'+'MM-RA-AnnualAus').Id  : null ;
                    }
                    else if(recurlyAccountMap.containskey(opp.AccountId) && recurlyAccountMap.get(opp.AccountId).recurly_v2__Expired_At__c != null && (recurlyAccountMap.get(opp.AccountId).recurly_v2__Expired_At__c.date().DaysBetween(Date.today())) < 90 ){
                        qcwrap.quotaAmount =0;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'MM-RA-Subexp<90D')) ? mapQuotaCreditRule.get(key+'_'+'MM-RA-Subexp<90D').Id  : null ;
                        
                    }
                    else if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                        qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'MM-RA-M2M')) ? mapQuotaCreditRule.get(key+'_'+'MM-RA-M2M').Id  : null ;
                        
                    }
                    else{
                        qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'MM-RA-NM2M')) ? mapQuotaCreditRule.get(key+'_'+'MM-RA-NM2M').Id  : null ;
                        
                    }
                }
                else if( Opp.Opportunity_Sales_Segment__c=='Commercial'){
                    if(recurlyAccountMap.containskey(opp.AccountId) && recurlyAccountMap.get(opp.AccountId).recurly_v2__Expired_At__c != null && (recurlyAccountMap.get(opp.AccountId).recurly_v2__Expired_At__c.date().DaysBetween(Date.today())) < 90 ){
                        qcwrap.quotaAmount =0;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'COM-RA-Subexp<90D')) ? mapQuotaCreditRule.get(key+'_'+'COM-RA-Subexp<90D').Id  : null ;
                        
                    }
                    else if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                        qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'COM-RA-M2M')) ? mapQuotaCreditRule.get(key+'_'+'COM-RA-M2M').Id  : null ;
                        
                    }
                    else{
                        qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'COM-RA-NM2M')) ? mapQuotaCreditRule.get(key+'_'+'COM-RA-NM2M').Id  : null ;
                        
                    }
                }
                else if( Opp.Opportunity_Sales_Segment__c=='Enterprise'){
                    if(recurlyAccountMap.containskey(opp.AccountId) && recurlyAccountMap.get(opp.AccountId).recurly_v2__Expired_At__c != null && (recurlyAccountMap.get(opp.AccountId).recurly_v2__Expired_At__c.date().DaysBetween(Date.today())) < 90 ){
                        qcwrap.quotaAmount =0;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'ENT-RA-Subexp<90D')) ? mapQuotaCreditRule.get(key+'_'+'ENT-RA-Subexp<90D').Id  : null ;
                        
                    }
                    else if(Opp.Plan_Name__c!=null && ((opp.Billing_Frequency__c=='Monthly') || (mapIdToProducts.get(Opp.Plan_Name__c)!=null && mapIdToProducts.get(Opp.Plan_Name__c).ProductCode.containsIgnorecase('monthly'))) ){
                        qcwrap.quotaAmount = ((.90)) *Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'ENT-RA-Mon')) ? mapQuotaCreditRule.get(key+'_'+'ENT-RA-Mon').Id  : null ;
                        
                    }
                    else if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                        qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'ENT-RA-M2M')) ? mapQuotaCreditRule.get(key+'_'+'ENT-RA-M2M').Id  : null ;
                        
                    }
                    else{
                        qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'ENT-NMonNM2M')) ? mapQuotaCreditRule.get(key+'_'+'ENT-NMonNM2M').Id  : null ;
                        
                    }
                }
                else if( Opp.Opportunity_Sales_Segment__c=='Channel'){
                    if(recurlyAccountMap.containskey(opp.AccountId) && recurlyAccountMap.get(opp.AccountId).recurly_v2__Expired_At__c != null && (recurlyAccountMap.get(opp.AccountId).recurly_v2__Expired_At__c.date().DaysBetween(Date.today())) < 90 ){
                        qcwrap.quotaAmount =0;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'CH-RA-Subexp<90D')) ? mapQuotaCreditRule.get(key+'_'+'CH-RA-Subexp<90D').Id  : null ;
                        
                    }
                    
                    else if(Opp.Subscription_Months__c!=null && (Opp.Subscription_Months__c+freeMonth) < 12){
                        qcwrap.quotaAmount = (0.5)*Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'CH-RA-M2M')) ? mapQuotaCreditRule.get(key+'_'+'CH-RA-M2M').Id  : null ;
                        
                    }
                    else{
                        qcwrap.quotaAmount = Opp.Annual_Revenue__c;
                        qcwrap.qcRuleId = (mapQuotaCreditRule!=null && mapQuotaCreditRule.containsKey(key+'_'+'CH-RA-NM2M')) ? mapQuotaCreditRule.get(key+'_'+'CH-RA-NM2M').Id  : null ;
                        
                    }
                }
            }
        } catch (Exception e) {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Helper_QuotaCredit.calculatequotaRecValue\n',e.getmessage()+'\n'+e.getStackTraceString());
            System.debug('The following exception has occurred: ' + e.getMessage()); 
            Log.get().publish(e, 'Helper_QuotaCredit.calculatequotaRecValue');
        }
        return qcwrap;
    }
    
    public static void quotaQCDatechange(List<Quota_Credit__c> lstQuotaCredit,Map<id,Quota_Credit__c> mapoldQuotaCredit){
        for(Quota_Credit__c qc : lstQuotaCredit){
            if(qc.Quota_Credit_Date__c !=null && qc.Quota_Credit_Date__c !=mapoldQuotaCredit.get(qc.id).Quota_Credit_Date__c ){
                qc.Quota_Period__c = getQuotaPeriod(qc.Quota_Credit_Date__c);
                getQuotaPeriodDummy(qc.Quota_Credit_Date__c);
                qc.Rule_Applied__c = QuotaCreditConstant.RULE_URL;
            }
            
        }
    }
    
    
    public static void quotaCreditOwnerDataSetup(List<Quota_Credit__c> lstQuotaCredit){
        try{
            Set<Id> ownerIds = new Set<Id>();
            Set<Id> oppIds = new Set<Id>();
            Set<Id> accIds = new Set<Id>();
            MAP<Id,User> mapUser = new MAP<Id,User>();
            for(Quota_Credit__c qc : lstQuotaCredit){
                if(qc.OwnerId!=null){
                    ownerIds.add(qc.OwnerId);
                }  
                if(qc.Opportunity__c!=null){
                    oppIds.add(qc.Opportunity__c);
                }  
                if(qc.Account__c!=null){
                    accIds.add(qc.Account__c);
                }  
            }
            MAP<Id,LIST<Quota_Credit__c>> mapOldQC = new MAP<Id,LIST<Quota_Credit__c>>();
            for(Account acc : [SELECT Id,(SELECT Id,Owner_Manager_Email__c,Owner_Managers_Manager_Email__c,Owner_Manager__c FROM Quota_Credits__r WHERE Quota_Credit__c>0 ORDER BY CreatedDate DESC Limit 1) FROM Account Where Id=:accIds]){
                mapOldQC.put(acc.Id,acc.Quota_Credits__r);
            }
            if(ownerIds.size()>0){
                mapUser = new MAP<Id,User>([SELECT Id,Department,Email,UserRole.DeveloperName,Manager.Name,Manager.Email,Manager.Manager.Email FROM User WHERE Id=:ownerIds]);
            }
            if(trigger.isInsert){
                setOnboardRepCSM(lstQuotaCredit,oppIds);
            }
            for(Quota_Credit__c qc : lstQuotaCredit){
                if(trigger.isInsert){
                    qc.Quota_Period__c = getQuotaPeriod(qc.Quota_Credit_Date__c);
                    getQuotaPeriodDummy(qc.Quota_Credit_Date__c);
                    qc.Rule_Applied__c = QuotaCreditConstant.RULE_URL;
                }
                
                if(qc.OwnerId!=null && mapUser!=null && mapUser.containsKey(qc.OwnerId)){
                    qc.Owner_Department__c = mapUser.get(qc.OwnerId).Department;
                    qc.Owner_Email__c = mapUser.get(qc.OwnerId).Email;
                    if(mapUser.get(qc.OwnerId).UserRole!=null){
                        qc.Owner_Role__c = mapUser.get(qc.OwnerId).UserRole.DeveloperName;
                    }
                    if(mapUser.get(qc.OwnerId).Manager!=null){
                        qc.Owner_Manager__c = mapUser.get(qc.OwnerId).Manager.Name;
                        qc.Owner_Manager_Email__c = mapUser.get(qc.OwnerId).Manager.Email;
                        if(mapUser.get(qc.OwnerId).Manager.Manager!=null){
                            qc.Owner_Managers_Manager_Email__c = mapUser.get(qc.OwnerId).Manager.Manager.Email;
                        }
                        if((qc.Type__c=='Cancel' || qc.Type__c=='Downsell') && trigger.isInsert && qc.Account__c!=null && mapOldQC.containsKey(qc.Account__c) && mapOldQC.get(qc.Account__c).size()>0){
                            Quota_Credit__c oldQC = mapOldQC.get(qc.Account__c)[0];
                            if(oldQC.Owner_Manager_Email__c!=null && oldQC.Owner_Manager_Email__c != qc.Owner_Manager_Email__c){
                                qc.Owner_Manager__c = oldQC.Owner_Manager__c;
                                qc.Owner_Manager_Email__c = oldQC.Owner_Manager_Email__c;
                            }
                            if(oldQC.Owner_Managers_Manager_Email__c!=null && oldQC.Owner_Managers_Manager_Email__c != qc.Owner_Managers_Manager_Email__c){
                                qc.Owner_Managers_Manager_Email__c = oldQC.Owner_Managers_Manager_Email__c;
                            }
                        }
                        
                    }
                }       
            }
        }catch (DMLException e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Helper_QuotaCredit.quotaCreditOwnerDataSetup\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Helper_QuotaCredit.quotaCreditOwnerDataSetup');
            System.debug('The following exception has occurred: ' + e.getMessage());
        }
    }
    
    private static void setOnboardRepCSM(List<Quota_Credit__c> lstQuotaCredit, Set<Id> oppIds){
        try{
        	MAP<Id,Opportunity> mapOpportunity = new MAP<Id,Opportunity>();
            if(oppIds.size()>0){
                mapOpportunity = new MAP<Id,Opportunity>([SELECT Id,CSM__c,Account.Onboard_Rep__c,Account.Onboard_status__c,Solution_Engineer__c,Days_since_original_sale__c FROM Opportunity WHERE Id=:oppIds]);
                for(Quota_Credit__c qc : lstQuotaCredit){
                    if(mapOpportunity!=null && mapOpportunity.containsKey(qc.Opportunity__c)){
                        qc.CSM__c = mapOpportunity.get(qc.Opportunity__c).CSM__c;
                        qc.Onboarding_Rep__c = mapOpportunity.get(qc.Opportunity__c).Account.Onboard_Rep__c;
                        qc.Days_since_original_sale__c = mapOpportunity.get(qc.Opportunity__c).Days_since_original_sale__c;
                        qc.Solution_Engineer__c = mapOpportunity.get(qc.Opportunity__c).Solution_Engineer__c;
                        qc.Onboard_status__c = mapOpportunity.get(qc.Opportunity__c).Account.Onboard_status__c;
                    }
                    
                }
            }
        } catch (Exception e) {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Helper_QuotaCredit.setOnboardRepCSM\n',e.getmessage()+'\n'+e.getStackTraceString());
            System.debug('The following exception has occurred: ' + e.getMessage()); 
            Log.get().publish(e, 'Helper_QuotaCredit.setOnboardRepCSM');
        }
    }
    
    private static String getQuotaPeriod(Date dateVal){
        String quotaPeriod = '';
        MAP<Integer,String>  mapIntStr= new MAP<Integer,String>();
        mapIntStr.put(1,'Q1');
        mapIntStr.put(2,'Q1');
        mapIntStr.put(3,'Q1');
        mapIntStr.put(4,'Q2');
        mapIntStr.put(5,'Q2');
        mapIntStr.put(6,'Q2');
        mapIntStr.put(7,'Q3');
        mapIntStr.put(8,'Q3');
        mapIntStr.put(9,'Q3');
        mapIntStr.put(10,'Q4');
        mapIntStr.put(11,'Q4');
        mapIntStr.put(12,'Q4');
        if(dateVal!=null){
            if(mapIntStr.get(dateVal.month())!=null){
                quotaPeriod = mapIntStr.get(dateVal.month())+'-'+ String.valueOf(dateVal.year());
            }
            
        }
        return quotaPeriod;
    }
    
    /*
    Name:Om Shankar
    Date:02-12-2021
    Userstory:BIRDEYE-92103
    Change:after update
    Description: After opportunity closed won, create Quota Credit Record for closed opportunity
    */    
    public static void CreateQuotaCreditRecords(List<Opportunity> newList,Map<Id,Opportunity> oldMap){
        List<Opportunity> listClosedWonOpp = new List<Opportunity>();
        if(setOfQuotaCredits==null){
            setOfQuotaCredits=new set<Id>(); 
        }
        for(Opportunity opp : newList){
            if( opp.StageName=='Closed Won' && oldmap.get(opp.Id).StageName != opp.StageName && opp.IsWon && !setOfQuotaCredits.contains(opp.Id) && (opp.LastmodifiedbyId != Label.Integration_User || (opp.LastmodifiedbyId == Label.Integration_User && opp.type == 'Renewal' && opp.Upsell_Type__c == 'AS IS'&& opp.OwnerId == label.MarketingUser)) &&
             (opp.Is_Organic__c == false || ( opp.Is_Organic__c == true && ((opp.createdById == Label.Integration_User && opp.Type == 'Renewal') || (opp.Type == 'Existing Business' && (opp.Upsell_Type__c == 'Upsell Product' || opp.Upsell_Type__c == 'Upsell Multiple') && opp.Opportunity_Sales_Segment__c!='Channel'))) ) ){
                
                listClosedWonOpp.add(opp);
                setOfQuotaCredits.add(opp.Id);
            }
        }
        if(!listClosedWonOpp.isEmpty() && !System.isQueueable()) {
            System.enqueueJob(new Queueable_QuotaCredit(listClosedWonOpp));
        }
    }
    
    public static void opportunityOnboardRepCSM(List<Opportunity> newOppList, Map<Id,Opportunity> mapOldOpportunity){
        try
        {
            Set<Id> accIds= new Set<Id>();
            for(Opportunity newOpp : newOppList){
                if(newOpp.AccountId!=null && newOpp.StageName =='Closed Won' && (mapOldOpportunity==null || newOpp.StageName != mapOldOpportunity.get(newOpp.Id).StageName)){
                    accIds.add(newOpp.AccountId);
                }
            }
            MAP<Id,Account> mapAccount = new MAP<Id,Account>();
            if(accIds.size()>0){
                mapAccount = new MAP<Id,Account>([SELECT Id,CC_Rep__c,Onboard_Rep__c, (SELECT Id,Name,CloseDate,Days_since_original_sale__c FROM Opportunities WHERE StageName='Closed Won' AND Type in ('New Business','Reactivation') ORDER BY CloseDate DESC LIMIT 1) FROM Account WHERE Id =:accIds]);
            }
            for(Opportunity newOpp : newOppList){
                if(newOpp.AccountId!=null && newOpp.StageName =='Closed Won' &&  (mapOldOpportunity==null || newOpp.StageName != mapOldOpportunity.get(newOpp.Id).StageName)){
                    newOpp.CSM__c = mapAccount.get(newOpp.AccountId).CC_Rep__c;
               		//newOpp.Onboarding_Rep__c = mapAccount.get(newOpp.AccountId).Onboard_Rep__c;
                    for(Opportunity oppVal : mapAccount.get(newOpp.AccountId).Opportunities){
                 		newOpp.Days_since_original_sale__c = oppVal.CloseDate.DaysBetween(Date.today());
                    }
                }
            }
        }Catch(Exception ex)
        {
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.opportunityOnboardRepCSM\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Helper_QuotaCredit.opportunityOnboardRepCSM');
            system.debug(ex.getmessage());
        }
    }
    
    private static String getQuotaPeriodDummy(Date dateVal){
        String quotaPeriod = '';
        MAP<Integer,String>  mapIntStr= new MAP<Integer,String>();
        mapIntStr.put(1,'Q1');
        mapIntStr.put(2,'Q1');
        mapIntStr.put(3,'Q1');
        mapIntStr.put(4,'Q2');
        mapIntStr.put(5,'Q2');
        mapIntStr.put(6,'Q2');
        mapIntStr.put(7,'Q3');
        mapIntStr.put(8,'Q3');
        mapIntStr.put(9,'Q3');
        mapIntStr.put(10,'Q4');
        mapIntStr.put(11,'Q4');
        mapIntStr.put(12,'Q4');
        if(dateVal!=null){
            if(mapIntStr.get(dateVal.month())!=null){
                quotaPeriod = mapIntStr.get(dateVal.month())+'-'+ String.valueOf(dateVal.year());
            }
            
        }
        return quotaPeriod;
    }
    
    @AuraEnabled
    public static QCSplitResultWrapper splitQCRecord(String qcId, String userId, Decimal splitPercent){
        QCSplitResultWrapper splitResultWrap = new QCSplitResultWrapper();
        splitResultWrap.status='';
        try{
            String fieldSelect = '';                
            Schema.DescribeSObjectResult objectDescribe  = Quota_Credit__c.SObjectType.getDescribe();
            Map<String, Schema.SObjectField> fieldMap = objectDescribe.fields.getMap();
            for( String fieldName : fieldMap.keySet() ) {
                Schema.SObjectField field = fieldMap.get( fieldName );
                Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
                fieldSelect += ','+fieldDescribe.getName();
            }
            fieldSelect = fieldSelect.substring(1, fieldSelect.length());
            List<Quota_Credit__c> listQC = Database.query('SELECT '+fieldSelect+' FROM Quota_Credit__c WHERE Id=\''+qcId+'\' limit 1');
            
            if(listQC!=null && listQC.size()>0){
                Quota_Credit__c quotaCredit = listQC[0]; 
                Quota_Credit__c qcClone = quotaCredit.clone(true, true);
                if(!String.isBlank(userId)){
                    qcClone.ownerId = userId; 
                }else{
                    qcClone.ownerId = userInfo.getUserId();
                }
                qcClone.Original_QC_Record__c = quotaCredit.Id;
                qcClone.Quota_Credit__c = qcClone.Quota_Credit__c * (splitPercent/100);
                if(qcClone.Setup_Fees__c!=null){
                    qcClone.Setup_Fees__c = qcClone.Setup_Fees__c * (splitPercent/100);
                    quotaCredit.Setup_Fees__c = quotaCredit.Setup_Fees__c - qcClone.Setup_Fees__c;
                }
                if(qcClone.Professional_Fee__c!=null){
                    qcClone.Professional_Fee__c = qcClone.Professional_Fee__c * (splitPercent/100);
                    quotaCredit.Professional_Fee__c = quotaCredit.Professional_Fee__c - qcClone.Professional_Fee__c;
                }
                qcClone.is_Split__c =true;
                qcClone.Id = null;
                quotaCredit.Quota_Credit__c = quotaCredit.Quota_Credit__c - qcClone.Quota_Credit__c;
                
                insert qcClone;
                update quotaCredit;
                splitResultWrap.status='success';
                splitResultWrap.recId=qcClone.Id;
                splitResultWrap.message='';
            }
        }catch(Exception e){
            splitResultWrap.status='error';
            splitResultWrap.recId='';
            splitResultWrap.message=e.getmessage();
            batchProcessUtil.sendErrorNotificationEmail ('Helper_QuotaCredit.splitQCRecord\n',e.getmessage()+'\n'+e.getStackTraceString() ); 
            Log.get().publish(e, 'Helper_QuotaCredit.splitQCRecord');
        }
        return splitResultWrap;
    }
    
    public class QCSplitResultWrapper{
        @AuraEnabled public String status {get;set;}
        @AuraEnabled public String recId{get;set;}
        @AuraEnabled public String message{get;set;}
    }
    
    @AuraEnabled
    public static String checkQuotaCreditRecord(String qcId){
        String message='No Restriction For Split';
        try{
            //List<Profile> profileList = [SELECT Id, Name FROM Profile WHERE Id=:userinfo.getProfileId() LIMIT 1];
            Quota_Credit__c quotaCredit = [SELECT Id,Name, Owner.Name,OwnerId FROM Quota_Credit__c WHERE Id=:qcId LIMIT 1];
            if(quotaCredit!=null && quotaCredit.OwnerId!=null){
                User mUser = [SELECT Id,ManagerId FROM User WHERE Id=:quotaCredit.OwnerId LIMIT 1];
                if(mUser!=null){
                    if(mUser.Id==System.label.Super_Admin_User_Id){
                        message='Marketing User';
                    }else if(QuotaCreditConstant.SPLIT_PROFILE_PERMISSION.contains(userinfo.getProfileId())){
                        message='No Restriction For Split';
                    }else{
                        message='Owner Mismatch';
                    }
                }
            }
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Helper_QuotaCredit.checkQuotaCreditRecord\n',e.getmessage()+'\n'+e.getStackTraceString() ); 
            Log.get().publish(e, 'Helper_QuotaCredit.checkQuotaCreditRecord');
            system.debug(e.getmessage());
            message=e.getMessage();
        }
        
        return message;
    }

    public static void updateConversionRate(List<Quota_Credit__c> lstQuotaCredit){
        try{
            //Quota_Credit_Date__c
            LIST<DatedConversionRate> listCurrencyType = new LIST<DatedConversionRate>();
            Date dateVal = null;
            MAP<Id,ACCOUNT> mapAcc = new MAP<Id,ACCOUNT>();
            MAP<Id,Opportunity> mapOpp = new MAP<Id,Opportunity>();
            SET<Id> opIds= new SET<Id>();
            SET<Id> acIds= new SET<Id>();
            for(Quota_Credit__c qc : lstQuotaCredit){
                if(qc.Conversion_Rate__c==null){
                    if(qc.Opportunity__c!=null){
                        opIds.add(qc.Opportunity__c);
                    }else if(qc.Account__c!=null){
                        acIds.add(qc.Account__c);
                    }
                }
                dateVal = (dateVal==null) ? qc.Quota_Credit_Date__c : dateVal;
                if(dateVal > qc.Quota_Credit_Date__c){
                    dateVal = qc.Quota_Credit_Date__c;
                }
                
            }
            if(opIds.size()>0){
                mapOpp = new MAP<Id,Opportunity>([SELECT Id,Conversion_Rate__c FROM OPPORTUNITY WHERE Id=:opIds]);
            }
            if(acIds.size()>0){
                mapAcc = new MAP<Id,ACCOUNT>([SELECT Id,Birdeye_entity__c,Currency_Name__c FROM ACCOUNT WHERE Id=:acIds]);
                listCurrencyType = new LIST<DatedConversionRate>([select Id, IsoCode, StartDate, NextStartDate, ConversionRate from DatedConversionRate where NextStartDate >:dateVal order by NextStartDate ASC]);
            }
            
            for(Quota_Credit__c qc : lstQuotaCredit){
                if(qc.Conversion_Rate__c==null){
                    if(qc.Opportunity__c!=null){
                        qc.Conversion_Rate__c = (mapOpp.containskey(qc.Opportunity__c)) ? mapOpp.get(qc.Opportunity__c).Conversion_Rate__c : null;
                    }else if(qc.Account__c!=null){
                        
                        if(mapAcc.containskey(qc.Account__c)){
                            if(mapAcc.get(qc.Account__c).Birdeye_entity__c=='Birdeye AU'){
                                qc.Conversion_Rate__c = getConversionRate(listCurrencyType, 'AUD' ,qc.Quota_Credit_Date__c );
                            }else if(mapAcc.get(qc.Account__c).Birdeye_entity__c=='Birdeye UK'){
                                qc.Conversion_Rate__c = getConversionRate(listCurrencyType, 'GBP' ,qc.Quota_Credit_Date__c );
                            }else{
                                qc.Conversion_Rate__c = getConversionRate(listCurrencyType, mapAcc.get(qc.Account__c).Currency_Name__c ,qc.Quota_Credit_Date__c );
                            }
                        
                        }
                        
                    }
                }
                
            }
            
            
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Helper_QuotaCredit.updateConversionRate\n',e.getmessage()+'\n'+e.getStackTraceString() );
        }
    }

    public static double getConversionRate( LIST<DatedConversionRate> listCurrencyType, String currISOCode, Date quotaCreditDate ){
        double conversionRate =1;
        for( DatedConversionRate dcr : listCurrencyType ){
            if(quotaCreditDate!=null && currISOCode == dcr.IsoCode && quotaCreditDate >= dcr.StartDate && quotaCreditDate < dcr.NextStartDate){
                conversionRate = dcr.ConversionRate;
                break;
            }
        }
        return conversionRate;
    }
    
}