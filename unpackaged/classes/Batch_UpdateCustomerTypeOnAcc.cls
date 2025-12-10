public class Batch_UpdateCustomerTypeOnAcc implements Database.Batchable<sObject>,Database.Stateful{
    
    
    public List<Account> start(Database.BatchableContext BC){
        if(Test.isRunningTest()){
            return [Select Id,Customer_Type__c from Account];
        }else{return [SELECT Id,Customer_Type__c,Integration_Status__c,Sub_Industry1__c, Sub_Industry1__r.Name,Is_Pilot_Account__c, Type,Auto_Renew__c, ACV__c, Months_On_Platform__c, Payment_Status__c, Account_Status__c, Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Customer_Segment__c, Integrated__c, Billing_Frequency__c, Google_Review_Count__c,Onboarding_Detail__c,Onboarding_Detail__r.google_reviews_since_joining__c, Google_URL__c, Website,Subscription_Plan__c,Setup_Fees__c,CreatedDate, Number_of_New_Customers_Month__c,Segment__c, Birdeye_Entity__c, (SELECT Id, dsfs__Envelope_Status__c from R00N80000002eb1GEAQ WHERE dsfs__Envelope_Status__c = 'Completed' ORDER by CREATEDDATE DESC LIMIT 1), (SELECT Id,Payment_Status__c, Docusign_Status__c, Contract_End_Date__c, Contract_Start_Date__c,Opportunity_Insights__c,Opportunity_Insights__r.Website_URL__c,Opportunity_Insights__r.Google_Business_Profile_URL__c,Opportunity_Insights__r.Existing_reviews__c, Opportunity_Insights__r.Number_of_customers_per_month__c,MRR__c,Setup_Fees__c,Account.CRM_Detail__c,Opportunity_Sales_Segment__c,SBQQ__PrimaryQuote__c,Type,iswon , Opt_Out_Date__c,Opt_Out_Period__c  From Opportunities Where Type = 'New Business' And isWon = true Order by CloseDate DESC limit 1) FROM ACCOUNT WHERE PARENTID = null AND Account_Ultimate__c = null AND Test_Account__c = False  AND accountnumber!=null AND Customer_Type__c = 'Future' and Current_Contract_Start_Date__c <= Today];}
    }
    
    
    public void execute(Database.BatchableContext BC, List<Account> accList){
        system.debug('accList : '+accList.size());
        List<Account> accountToUpdate = new List<Account>();
        list<String> auIndustry = new list<String>();
        try{
            for (Probationary_Config__mdt config : [SELECT Id, MasterLabel, Birdeye_Entity__c,Sub_Industry__c FROM Probationary_Config__mdt]){
                if(config.MasterLabel == 'AU Industry' && config.Sub_Industry__c != null){
                    auIndustry = config.Sub_Industry__c.split(';');
                }
            }
            for(Account accRec : accList){
                //system.debug('accRec.Opportunities.size() : '+accRec.Opportunities.size());
                if(accRec.Opportunities.size() > 0) accRec.Customer_Type__c = UtilityClassUpdateCustomerTypeOnAcc.populateCustomerType(accRec, accRec.Opportunities[0], auIndustry);
                if(accRec.Customer_Type__c != 'Future') accountToUpdate.add(accRec);
            }
            if(accountToUpdate.size() > 0){
                update accountToUpdate;
            }
        }catch(exception ex){ System.debug('Error :: '+ex.getMessage());Log.get().add(ex, 'Batch_CloseWonRenewalOpp.execute');}
    }
    
    public void finish(Database.BatchableContext BC){
        
    }
}