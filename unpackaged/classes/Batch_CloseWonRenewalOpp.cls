public class Batch_CloseWonRenewalOpp implements Database.Batchable<sObject>,Database.Stateful{
    
    string data;
    Set<Id> oppIdSets = new Set<Id>();
    public List<String> exception_List = new List<String>();
    
    public Batch_CloseWonRenewalOpp(){
        this.data = 'Sales Cycle';
    }
    public Batch_CloseWonRenewalOpp(String data, Set<Id> oppIdSets){
        this.data = data;
        this.oppIdSets = oppIdSets;
        system.debug('oppIdSets :: '+oppIdSets);
    }
    
    public List<Opportunity> start(Database.BatchableContext BC){
        if(data == 'Sales Cycle'){
            if(Test.isRunningTest()){
                return [Select Id, Name, Type, Upsell_Type__c, MRR__c, Previous_MRR__c, Term__c,Payment_Status__c,Setup_Fees__c,CPQ_Amount__c,Amount,Forecasted_ACV__c, Conversion_Rate__c, CurrencyIsoCode, IsDeleted, AccountId, RecordTypeId, StageName, CloseDate, NextStep, LeadSource, IsWon, OwnerId, Annual_Revenue__c,Subscription_Plan__c, Owner_Segment__c, Invoice_Billing__c, Contract_Start_Date__c, Contract_End_Date__c,Account_Segment__c, Tradeshow_Name__c,
                MQL_Date_Time__c, Account_Number__c, ACV_Formatted__c,Account_Business_Type__c, Annual_Or_Monthly__c, Auto_Renewal__c,Original_Contract_Start_Date__c, Owner_Name__c, Payment_Mode__c, Payment_Term__c, Plan_Name__c,Qualified_Date__c, Setup_Fees_Charged__c, Special_Terms__c, Subscription_Days__c,
                Subscription_Months__c, TotalDiscount__c, Billing_Frequency__c, Business_Contact__c,Total_Tax__c,Term_in_Months_and_Days__c, ARR__c,  Opportunity_Sales_Segment__c, Professional_Fee__c, Customer_Segment__c, Approval_Type__c, Renewal_Term_Approval__c, Renewal_Term__c, Plan_Name2__c, Account.Customer_Segment__c,Assigned_SDR__c From Opportunity 
                where Account.Current_Contract_End_Date__c <= TODAY and Type = 'Renewal' and IsClosed = false and account.Auto_Renew__c = true];
            }else{
                return [Select Id, Name, Type, Upsell_Type__c, MRR__c, Previous_MRR__c, Term__c,Payment_Status__c,Setup_Fees__c,CPQ_Amount__c,Amount,Forecasted_ACV__c, Conversion_Rate__c, CurrencyIsoCode, IsDeleted, AccountId, RecordTypeId, StageName, CloseDate, NextStep, LeadSource, IsWon, OwnerId, Annual_Revenue__c,Subscription_Plan__c, Owner_Segment__c, Invoice_Billing__c, Contract_Start_Date__c, Contract_End_Date__c,Account_Segment__c, Tradeshow_Name__c,
                MQL_Date_Time__c, Account_Number__c, ACV_Formatted__c,Account_Business_Type__c, Annual_Or_Monthly__c, Auto_Renewal__c,Original_Contract_Start_Date__c, Owner_Name__c, Payment_Mode__c, Payment_Term__c, Plan_Name__c,Qualified_Date__c, Setup_Fees_Charged__c, Special_Terms__c, Subscription_Days__c,
                Subscription_Months__c, TotalDiscount__c, Billing_Frequency__c, Business_Contact__c,Total_Tax__c,Term_in_Months_and_Days__c, ARR__c,  Opportunity_Sales_Segment__c, Professional_Fee__c, Customer_Segment__c, Approval_Type__c, Renewal_Term_Approval__c, Renewal_Term__c, Plan_Name2__c, Account.Customer_Segment__c,Assigned_SDR__c From Opportunity 
                where Account.Current_Contract_End_Date__c <= TODAY and Type = 'Renewal' and IsClosed = false and account.Auto_Renew__c = true and CreatedDate != Today];
            }
        }else{
            return [Select Id,AccountId From Opportunity where Id IN: oppIdSets];
        }
    }
    
    public void execute(Database.BatchableContext BC, List<Opportunity> newOpps){
        system.debug('execute :: '+newOpps.size());
        MAP<Id, Opportunity> accIdToOppMap = new MAP<Id, Opportunity>();
        List<Opportunity> OppToUpdate = new List<Opportunity>();//
        List<Quota_Credit__c> qcToInsert = new List<Quota_Credit__c>();
        Set<Id> accIdSet = new Set<Id>();
        Set<Id> oppIdSet = new Set<Id>();
        List<Contract> contractToUpdate = new List<Contract>();
        List<Contract> contractToUpdate2 = new List<Contract>();
        List<SBQQ__Subscription__c> subscriptionToUpdate = new List<SBQQ__Subscription__c>();
        try{
            for(Opportunity oppRec : newOpps){
                If(data == 'Sales Cycle'){
                    if(oppRec.AccountId != null)accIdSet.add(oppRec.AccountId);
                    oppIdSet.add(oppRec.Id);
                    accIdToOppMap.put(oppRec.AccountId, oppRec);
                }
                else{
                    if(oppRec.AccountId != null)accIdSet.add(oppRec.AccountId);
                }
            }
            
            //this.oppIdSets = oppIdSet;
            if(oppIdSet.size() > 0) this.oppIdSets.addAll(oppIdSet);
            if(accIdSet.size() > 0 && accIdToOppMap.size() > 0){
                for(Contract contractRec: [Select id, AccountId, SBQQ__RenewalForecast__c, SBQQ__RenewalQuoted__c, SBQQ__RenewalOpportunity__c, SBQQ__AmendmentStartDate__c From Contract where AccountId IN : accIdSet and Status__c = 'Activated']){
                    if(accIdToOppMap.containsKey(contractRec.AccountId)){
                        Opportunity tempRec = accIdToOppMap.get(contractRec.AccountId);
                        If(tempRec.Upsell_Type__c != 'AS IS'){
                            tempRec.Upsell_Type__c = 'AS IS';
                        }
                        tempRec.Payment_Status__c = 'Paid';
                        tempRec.StageName = 'Closed Won';
                        tempRec.Setup_Fees__c = 0;
                        tempRec.MRR__c = 0;
                        tempRec.Action_Type__c = 'Skip Product Feature API';
                        integer termValue = (tempRec.Term__c != null && tempRec.Term__c != '') ? integer.valueof(tempRec.Term__c) : 12;
                        if(tempRec.Previous_MRR__c != null){
                            tempRec.CPQ_Amount__c = tempRec.Previous_MRR__c * termValue;
                            //tempRec.Amount = tempRec.Previous_MRR__c * termValue;
                            tempRec.Forecasted_ACV__c = 0;
                        }
                        OppToUpdate.add(tempRec);
                        
                        Decimal convRate = 1.00;
                        if(tempRec.CurrencyIsoCode !='USD'){
                            convRate = (tempRec.Conversion_Rate__c!=null) ? tempRec.Conversion_Rate__c : 1.00;
                        }
                        Quota_Credit__c quotaCredit = new Quota_Credit__c(Account__c = tempRec.AccountId,Opportunity__c = tempRec.Id, CurrencyIsoCode = tempRec.CurrencyIsoCode, Customer_Segment__c = tempRec.Customer_Segment__c, Sales_Segment__c = tempRec.Opportunity_Sales_Segment__c, Type__c = 'AS IS', ACV__c = 0, Quota_Credit__c = 0, OwnerId = tempRec.OwnerId, Renewal_Term__c = tempRec.Renewal_Term__c, Close_date__c = tempRec.CloseDate, Contract_Start_Date__c = tempRec.Contract_Start_Date__c, Quota_Credit_Date__c = Queueable_QuotaCredit.getQuotaCreditDate(tempRec.Contract_Start_Date__c,tempRec.CloseDate), Subscription_Plan__c = tempRec.Subscription_Plan__c, Setup_Fees__c = 0, Assigned_XDR__c=tempRec.Assigned_SDR__c);
                        if(tempRec.Professional_Fee__c != null){
                            quotaCredit.Professional_Fee__c = tempRec.Professional_Fee__c/convRate;
                        }
                        qcToInsert.add(quotaCredit);
                        
                    }
                    contractRec.SBQQ__RenewalForecast__c = false;
                    contractRec.SBQQ__RenewalQuoted__c = false;
                    contractRec.SBQQ__RenewalOpportunity__c = null;
                    contractRec.SBQQ__AmendmentStartDate__c = null;
                    
                    contractToUpdate.add(contractRec);
                }
                
                if(contractToUpdate.size() > 0){
                    update contractToUpdate;
                    TAF_Opportunity_BeforeUpdate.isbatchRun = true;
                    TAF_Opportunity_AfterUpdate.isbatchRun = true;
                    update OppToUpdate;
                    insert qcToInsert;
                }
            }
            
            if(accIdSet.size() > 0 && !(accIdToOppMap.size() > 0)){
                for(Contract contractRec: [Select id, SBQQ__RenewalForecast__c, SBQQ__RenewalQuoted__c, StartDate, EndDate,ContractTerm, (Select id, SBQQ__SubscriptionStartDate__c, SBQQ__SubscriptionEndDate__c,SBQQ__TerminatedDate__c From SBQQ__Subscriptions__r where SBQQ__TerminatedDate__c = null) From Contract where AccountId IN : accIdSet and Status__c = 'Activated']){
                    contractRec.SBQQ__RenewalForecast__c = true;
                    contractRec.SBQQ__RenewalQuoted__c = true;
                    contractToUpdate.add(contractRec);
                    for (SBQQ__Subscription__c sub : contractRec.SBQQ__Subscriptions__r){
                        if(sub.SBQQ__SubscriptionStartDate__c != contractRec.StartDate || sub.SBQQ__SubscriptionEndDate__c != contractRec.EndDate){
                            
                            sub.SBQQ__SubscriptionStartDate__c = contractRec.StartDate;
                            sub.SBQQ__SubscriptionEndDate__c = contractRec.EndDate;
                            subscriptionToUpdate.add(sub);
                        }
                    }
                }
                if(contractToUpdate.size() > 0){
                    TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass = true;
                    TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass = true;
                    update contractToUpdate;
                    if(subscriptionToUpdate.size() > 0) update subscriptionToUpdate;
                }
            }
            
        }catch(exception ex){ System.debug('Error :: '+ex.getMessage());
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString()); Log.get().add(ex, 'Batch_CloseWonRenewalOpp.execute');}
    }
    
    public void finish(Database.BatchableContext BC){
        if(data == 'Sales Cycle'){
            Batch_CloseWonRenewalOpp oppBatch = new Batch_CloseWonRenewalOpp('Average Stage', oppIdSets);
            Database.executeBatch(oppBatch, 10);
        }
    }
}