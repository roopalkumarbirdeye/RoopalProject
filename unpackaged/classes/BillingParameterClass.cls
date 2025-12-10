/*  
@Class:BillingParameterClass
@Name:Faisal Khan
@Change:New
@Created Date:- 2nd Feb 2020
@Modified Date- 11th Oct 2022 by Ritesh Konduru as part of BIRDEYE-108872
@Description :Class for Updating Account Object
*/


public class  BillingParameterClass{
    @future
    public static void updateParameters(Set<Id> setOfOppId){
        
        Set<Account> accSet=new Set<Account>();
        
        System.debug(':: oppId oppId :: '+setOfOppId);
        try{ //BIRDEYE-107167 / BIRDEYE-108872 for Account Auto Renew true           
            List<Opportunity> oppList=[SELECT Id,Pilot_Type__c,SBQQ__PrimaryQuote__c,SBQQ__PrimaryQuote__r.Renewal_Notice_Period_Days__c,Account.Renewal_Notification_Period_Days__c,Account.Birdeye_Entity__c,Auto_Renewal__c,Max_survey_per_year__c,Contract_End_Date__c,Type,Contract_Start_Date_Datetime__c,
                                              Opportunity_Sales_Segment__c,True_up_Frequency__c, Account.True_up_Frequency__c,Contract_Start_Date__c,Setup_Fees__c,Accountid,Account.AccountNumber,Account.Current_Contract_End_Date__c,
                                              Account.Auto_Renew__c,business_contact__c,Account.Current_Contract_Start_Date__c,Upsell_Billing_Type__c,
                                              (Select id,Max_survey_per_year__c, Name,OpportunityId,UnitPrice,Hours__c,Quantity,Domain__c,
                                              Subscription_Months__c,Product2.Name,Product2.producttype__c,Product2.Description,
                                              Product2.ProductCode FROM opportunityLineitems) 
                                         FROM Opportunity where Id IN:setOfOppId];
            
            Map<Opportunity,List<opportunityLineitem>> mapOfOppWithLineItems=new  Map<Opportunity,List<opportunityLineitem>>();
            Map<Id,Account> mapOfAccountIdWithAccount=new  Map<Id,Account>();
            
            for(Opportunity opp:oppList){
                
                If(!mapOfAccountIdWithAccount.containsKey(opp.AccountId)){
                    mapOfAccountIdWithAccount.put(opp.AccountId,opp.Account); 
                }
            }
            
            for(Opportunity opp:oppList){
                
                if(opp.type=='New Business' || opp.Type=='Renewal'){
                    //BIRD-22625
                    Date contractStartPST;
                    Date contractEndPST;
                    if(opp.Contract_Start_Date__c != null && opp.Contract_End_Date__c != null && opp.Contract_Start_Date_Datetime__c != null){
                        Integer daysBetween = opp.Contract_Start_Date__c.daysBetween(opp.Contract_End_Date__c);
                        Datetime dt = opp.Contract_Start_Date_Datetime__c;
                          String dtPST ='';
                        if (opp.Account.Birdeye_Entity__c =='Birdeye US'){    dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'America/Los_Angeles');}
                        if (opp.Account.Birdeye_Entity__c =='Birdeye UK'){ dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'Europe/London'); }
                        if (opp.Account.Birdeye_Entity__c =='Birdeye AU'){ dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'Australia/Sydney'); }
                        DateTime d2= DateTime.valueOf(dtPST);
                        contractStartPST = d2.date();
                        contractEndPST = contractStartPST.addDays(daysBetween);
                    }
                    if(contractStartPST == null){contractStartPST = opp.Contract_Start_Date__c;  contractEndPST = opp.Contract_End_Date__c;}
                    mapOfAccountIdWithAccount.get(opp.AccountId);
                    //BIRDEYE-107167 / BIRDEYE-108872 for Account Auto Renew true
                    mapOfAccountIdWithAccount.get(opp.AccountId).Auto_Renew__c=opp.Auto_Renewal__c;                                        
               //     mapOfAccountIdWithAccount.get(opp.AccountId).Last_Contract_Signed_Date__c = opp.Contract_Start_Date__c;
                    mapOfAccountIdWithAccount.get(opp.AccountId).Last_Contract_Signed_Date__c = contractStartPST;
                    if(opp.Type!='Renewal'){   mapOfAccountIdWithAccount.get(opp.AccountId).Original_Contract_Start_Date__c=contractStartPST; }                                        

                
                if(opp.type=='New Business' || (opp.Type=='Renewal' && opp.Upsell_Billing_Type__c == 'Immediately'  )){
                //    mapOfAccountIdWithAccount.get(opp.AccountId).Current_Contract_Start_Date__c=opp.Contract_Start_Date__c;
                    mapOfAccountIdWithAccount.get(opp.AccountId).Current_Contract_Start_Date__c=contractStartPST;
                //    mapOfAccountIdWithAccount.get(opp.AccountId).Current_Contract_End_Date__c=opp.Contract_End_Date__c;        
                    mapOfAccountIdWithAccount.get(opp.AccountId).Current_Contract_End_Date__c=contractEndPST;
                }
                
                mapOfAccountIdWithAccount.get(opp.AccountId).No_of_Surveys_Annually__c=opp.Max_survey_per_year__c;
                
                If(!mapOfOppWithLineItems.containsKey(opp)){  mapOfOppWithLineItems.put(opp,opp.OpportunityLineItems);  }
                
                // accSet.add(opp.AccountId);
                
               	if((opp.Pilot_Type__c == null || opp.Pilot_Type__c == 'No Pilot' || opp.Pilot_Type__c == 'Free Trial') && opp.SBQQ__PrimaryQuote__c != null && opp.SBQQ__PrimaryQuote__r.Renewal_Notice_Period_Days__c != null && opp.Auto_Renewal__c){
                        mapOfAccountIdWithAccount.get(opp.AccountId).Renewal_Notification_Period_Days__c = opp.SBQQ__PrimaryQuote__r.Renewal_Notice_Period_Days__c;
                    }
                    if(opp.True_up_Frequency__c != null && opp.Opportunity_Sales_Segment__c == 'Channel'){
                        mapOfAccountIdWithAccount.get(opp.AccountId).True_up_Frequency__c = opp.True_up_Frequency__c;
                    }
            }        
            
            List<opportunityLineitem> lstOpp =[Select id,Opportunity.Account.Survey_Fees__c,Opportunity.Account.Benchmarking_Fees__c,Opportunity.Account.No_of_Competitor_Location__c,Opportunity.Account.GSR_Unit_per_Price__c,Opportunity.Account.No_of_Domains_GSR__c,Max_survey_per_year__c, Name, OpportunityId,UnitPrice,Hours__c,Quantity,Domain__c,Subscription_Months__c,Product2.Name, Product2.producttype__c,Product2.Description,Product2.ProductCode from opportunityLineitem where OpportunityId IN:setOfOppId];
            for(opportunityLineitem opplineObj:lstOpp){
                
                if(opplineObj.Product2.Name=='Google Seller Ratings'){
                    
                    mapOfAccountIdWithAccount.get(opplineObj.Opportunity.AccountId).No_of_Domains_GSR__c= opplineObj.Quantity;
                    mapOfAccountIdWithAccount.get(opplineObj.Opportunity.AccountId).GSR_Unit_per_Price__c=opplineObj.UnitPrice;
                    
                }                
                else if(opplineObj.Product2.Name=='Benchmarking'){  
                    mapOfAccountIdWithAccount.get(opplineObj.Opportunity.AccountId).No_of_Competitor_Location__c= opplineObj.Quantity;
                    mapOfAccountIdWithAccount.get(opplineObj.Opportunity.AccountId).Benchmarking_Fees__c= opplineObj.UnitPrice;
                    
                }else if(opplineObj.Product2.Name=='Surveys AI'){ 
                    mapOfAccountIdWithAccount.get(opplineObj.Opportunity.AccountId).Survey_Fees__c= opplineObj.UnitPrice;
                    
                }
                //BIRDEYE-118078
                /*else if(opplineObj.Product2.Name=='Professional Services'){  
                    mapOfAccountIdWithAccount.get(opplineObj.Opportunity.AccountId).Professional_Services_Fee__c= opplineObj.UnitPrice;
                    mapOfAccountIdWithAccount.get(opplineObj.Opportunity.AccountId).Professional_Services_Hours__c=opplineObj.Hours__c;
                    
                } */
                
            //    mapOfAccountIdWithAccount.get(opplineObj.Opportunity.AccountId).Core_Platform_Fee__c=0;
                //accSet.add(opplineObj.Opportunity.AccountId);
                
            }
            System.debug('Set of Account'+accSet);
            
            // List<Account> accList=[Select Id from Account where Id IN:accSet];
            update mapOfAccountIdWithAccount.values();
        }           
        
        }
        catch(Exception ex){
            System.debug('Some Error occured'+ex.getmessage());
            Log.get().publish(ex, 'BillingParameterClass.updateParameters');
        }
    }
}