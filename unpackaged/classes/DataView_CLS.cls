public class DataView_CLS {
    
    @auraEnabled
    public static List<sObject> viewData(String wrapObject){
        List<sObject> sobjList = new List<sObject>();
        DataView_WrapClass listSAL_WrapClass = (DataView_WrapClass) JSON.deserialize(wrapObject,DataView_WrapClass.class);
        system.debug(listSAL_WrapClass.recIds);
        String ids = '';
        for(Id recId : listSAL_WrapClass.recIds){
            ids+='\''+recId+'\',';
        }
        if(listSAL_WrapClass.recIds.size()>0){
            ids = ids.substring(0,ids.length()-1);
            sobjList = Database.query('SELECT Id,Name FROM '+listSAL_WrapClass.objectAPIName+' WHERE Id in ('+ids+')');
            system.debug(sobjList);
            return sobjList;
        }
        
        return sobjList;
    }
    
    //Active Contract start Date Matches, Active Contract End date Matches, Contract Amount Mismatch
    @AuraEnabled
    public static LIST<DataView_WrapClass> getAccountDataMisMatchVSContract(){
        LIST<DataView_WrapClass> strArray = new LIST<DataView_WrapClass>();       
        strArray.add(getRenewalOppMiss());
        strArray.add(getDataMisMatchVSContract());        
        strArray.add(getContractStartDateEndDateNull());        
        strArray.add(getContractMissingDataOnAccount());
        strArray.addall(getQuotaCreditMissed());
        strArray.add(getSalesSegementPlanMisMatch());
        
        return  strArray;
    }
    
    
    @AuraEnabled
    public static DataView_WrapClass getDataMisMatchVSContract(){
        SET<Id> Ids = new SET<Id>();
        DataView_WrapClass dWrap = new DataView_WrapClass();
        dWrap.displaylabel = 'Contract Start/End Date Mis-Match';
        dWrap.displayKey = 'Contract Start/End Date Mis-Match';
        LIST<CONTRACT> listContract = new LIST<Contract>([SELECT ID,StartDate, EndDate, Account.Current_Contract_Start_Date__c, Account.Current_Contract_End_Date__c,(SELECT ID FROM SBQQ__Subscriptions__r) FROM CONTRACT WHERE account.Test_Account__c =false AND Status__c='Activated' AND DatesMisMatch__c='NoMatch' ]);
        dWrap.dataCount = listContract.size();
        dWrap.objectAPIName ='CONTRACT';      
        for(CONTRACT con : listContract){

            Ids.add(con.ID);
        }
        dWrap.recIds = Ids;

        
        return  dWrap;
    }
    
    @AuraEnabled
    public static DataView_WrapClass getContractStartDateEndDateNull(){
        SET<Id> Ids = new SET<Id>();
        DataView_WrapClass dWrap = new DataView_WrapClass();
        dWrap.displaylabel = 'Contract Start/End Blank';
        dWrap.displayKey = 'Contract Start/End Blank';
        LIST<CONTRACT> listContract = new LIST<Contract>([Select Id,Name,StartDate, EndDate from contract where account.Test_Account__c =false AND (EndDate =null OR StartDate =null) LIMIT 100 ]);
        dWrap.dataCount = listContract.size();
        dWrap.objectAPIName ='CONTRACT';      
        for(CONTRACT con : listContract){           
            Ids.add(con.ID);
        }
        dWrap.recIds = Ids;
        return  dWrap;
    }
    
    

    @AuraEnabled
    public static DataView_WrapClass getContractMissingDataOnAccount(){
        SET<Id> Ids = new SET<Id>();
        DataView_WrapClass dWrap = new DataView_WrapClass();
        dWrap.displaylabel = 'Active Contract Missing in Last 7 Day of Close Won Opportunity';
        dWrap.displayKey = 'Active Contract Missing in Last 7 Day of Close Won Opportunity';
        dWrap.objectAPIName ='ACCOUNT';
        SET<Id> accIds = new SET<Id>();
        for(Opportunity opp: [SELECT ID,Account.Name,AccountId FROM OPPORTUNITY WHERE account.Test_Account__c =false AND CloseDate =LAST_N_DAYS:7 AND IsWon =true]){
            if(opp.AccountId!=null){
                accIds.add(opp.AccountId);
            } 
        }
        if(accIds.size()>0){
            Integer i=0;
            for(Account acc: [SELECT ID,(SELECT ID from CONTRACTS WHERE Status__c='Activated' limit 1 ) FROM ACCOUNT WHERE Id=:accIds]){
                if(acc.CONTRACTS.size()==0){
                    Ids.add(acc.ID);
                    i++;
                } 
        	}
            dWrap.recIds = Ids;
            dWrap.dataCount = i;
        }
      
        return  dWrap;
    }
    
    @AuraEnabled
    public static String getOnboardCaseMissed(){
        return '';
    }
    
    @AuraEnabled
    public static DataView_WrapClass getSalesSegementPlanMisMatch(){
        SET<Id> Ids = new SET<Id>();
        DataView_WrapClass dWrap = new DataView_WrapClass();
        dWrap.displaylabel = 'Account Sales Segment and Contract Plan MisMatch';
        dWrap.displayKey = 'Account Sales Segment and Contract Plan MisMatch';
        dWrap.objectAPIName ='Account';
       
        Integer i=0;
        for(SBQQ__Subscription__c subs: [Select Id,SBQQ__Contract__r.AccountId,SBQQ__Contract__r.Account.IS_CPQ_Recurly_Migrated__c,SBQQ__Contract__r.account.Segment__c,SBQQ__Product__r.Name from SBQQ__Subscription__c WHERE SBQQ__Contract__r.account.Test_Account__c =false AND SBQQ__Product__r.ProductType__c ='Bundle' and ((SBQQ__Contract__r.account.Segment__c in ('Channel','Small Business') AND SBQQ__Product__r.Name='Enterprise') OR (SBQQ__Contract__r.account.Segment__c not in ('Channel','Small Business') AND SBQQ__Product__r.Name!='Enterprise')) and SBQQ__Contract__r.Status__c ='Activated']){
            Ids.add(subs.SBQQ__Contract__r.AccountId);
            i++;            
        }
        dWrap.recIds = Ids;
        dWrap.dataCount = i;
    	return dWrap;
    }
    
    
    
    
    
    
    @AuraEnabled
    public static LIST<DataView_WrapClass> getQuotaCreditMissed(){
        SET<Id> Ids = new SET<Id>();
        SET<STRING> OppIds = new SET<STRING>();
        LIST<DataView_WrapClass> listdWrap = new LIST<DataView_WrapClass>();
        DataView_WrapClass dWrap = new DataView_WrapClass();
        dWrap.displaylabel = 'Quota Credit Missing in Last 7 Day of Close Won Opportunity';
        dWrap.displayKey = 'Quota Credit Missing in Last 7 Day of Close Won Opportunity';
        dWrap.objectAPIName ='OPPORTUNITY';
        String dataIds = '';
        Integer i=0;
        LIST<OPPORTUNITY> listOpportunity= new LIST<OPPORTUNITY>([SELECT ID,Upsell_Type__c,Is_Organic__c,HasOpportunityLineItem,Owner_Name__c,Account.Name,AccountId,(SELECT ID from QuotaCredits__r limit 1 ) FROM OPPORTUNITY WHERE account.Test_Account__c =false AND CloseDate =LAST_N_DAYS:7 AND IsWon =true]);
        If(listOpportunity.size()>0){
            for(Opportunity opp: listOpportunity){
                if(!(opp.Upsell_Type__c=='AS IS' || opp.Upsell_Type__c=='Upsell Innovation Fee') && opp.Is_Organic__c==false && opp.HasOpportunityLineItem==true){
                    OppIds.add(opp.ID);
                }
                if(opp.QuotaCredits__r.size()==0){
                    Ids.add(opp.ID);
                    i++;
                } 
            }
            
        }
        
        dWrap.dataCount = i;
        dWrap.recIds = Ids;
        listdWrap.add(dWrap);
        listdWrap.add(getUpdateFeatureAPIMiss(OppIds));
        
        
        return listdWrap ;
    }
    

    public static DataView_WrapClass getUpdateFeatureAPIMiss(SET<STRING> OppIds){
        SET<Id> Ids = new SET<Id>();
        SET<STRING> OppAPICalled = new SET<STRING>();
        DataView_WrapClass dWrap = new DataView_WrapClass();
        dWrap.displaylabel = 'Update Feature API Missed';
        dWrap.displayKey = 'Update Feature API Missed';
        dWrap.objectAPIName ='OPPORTUNITY';
       
        Integer i=0;
        for(Log__c subs : [Select Id,Log_Type__c, Message__c, Parent_Id__c, Quiddity__c, Request_Id__c, User_Id__c from Log__c where Name ='CPQ_FeatureCalloutClass.updateFeatureCallout' AND Parent_Id__c =:OppIds  limit 1000]){
            if(subs.Message__c.contains('Status code : 200')){
               OppAPICalled.add(subs.Parent_Id__c); 
            }  
        }
        for(STRING strId : OppIds){           
            if(!OppAPICalled.contains(strId)){
                Ids.add(strId);
                i++;
            }
		}
        dWrap.recIds = Ids;
        dWrap.dataCount = i;
    	return dWrap;
    }
    
    public static DataView_WrapClass getRenewalOppMiss(){
        
        SET<Id> Ids = new SET<Id>();
        SET<STRING> OppAPICalled = new SET<STRING>();
        DataView_WrapClass dWrap = new DataView_WrapClass();
        dWrap.displaylabel = 'Active Customer Accounts with No Open Renewal Opps';
        dWrap.displayKey = 'Active Customer Accounts with No Open Renewal Opps';
        //LIST<CONTRACT> listContract = new LIST<Contract>([SELECT ID,AccountId,account.account_status__c from CONTRACT where SBQQ__RenewalOpportunity__c =null and Status__c in ('Activated','Inactive') and account.Test_Account__c =false and account.account_status__c='active' and SBQQ__RenewalOpportunity__r.IsClosed =false limit 1000]);
        List<Account> accountsWithOpps = [
            SELECT Id, Name, Subscription_Plan__c,
            (SELECT Id, StageName, Type, Account_Update__c, CloseDate
             FROM Opportunities
             WHERE IsClosed = true
             ORDER BY CloseDate DESC LIMIT 1)
            FROM Account
            WHERE (NOT Subscription_Plan__c LIKE '%Pilot%') 
            AND Account_Status__c = 'Active'
            AND Type = 'Customer'
            AND Renewal_Opportunity_Count__c = 0
            AND Parent_Account_Number__c = null
            AND Is_CPQ_Account__c = true
            AND Test_Account__c = false
            AND Id IN (SELECT AccountId FROM Contract)
        ];
        
        List<Account> finalAccountIds = new List<Account>();
        
        for (Account acc : accountsWithOpps) {
            
            if (acc.Opportunities != null && !acc.Opportunities.isEmpty()) {
                Opportunity mostRecentOpp = acc.Opportunities[0];
                if (mostRecentOpp.Type == 'Renewal' && mostRecentOpp.StageName == 'Closed Lost' && mostRecentOpp.Account_Update__c != null) {
                    // Do nothing, this account will not be added to the final list.
                } else {
                    finalAccountIds.add(acc);
                }
            } else {
                finalAccountIds.add(acc);
            }
        }
        
        dWrap.dataCount = finalAccountIds.size();
        dWrap.objectAPIName ='Account';      
        for(Account acc : finalAccountIds){
            Ids.add(acc.ID);
        }
        dWrap.recIds = Ids;
        return dWrap;  
    }
    
    

   public class DataView_WrapClass{
        @auraEnabled
        public String displaylabel {get; set;}
        @auraEnabled
        public String displayKey {get; set;}
        @auraEnabled
        public Integer dataCount {get; set;}
        @auraEnabled
        public SET<ID> recIds {get; set;}       
        @auraEnabled
        public String objectAPIName {get; set;}
        @auraEnabled
        public String fieldValue {get; set;}
        @auraEnabled
        public String remarks {get; set;}
        
        
    }

}