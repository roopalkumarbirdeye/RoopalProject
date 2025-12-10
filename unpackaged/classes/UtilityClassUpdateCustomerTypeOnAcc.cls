/*  
@Class:UtilityClassUpdateCustomerTypeOnAcc
@Name:Yash Sharma
@Change:New
@Created Date:- Yash Sharma on 25 Sep 2024 as part of BIRDEYE-71245
@modified by 
@modified by 
@Description :UtilityClass for Update Customer Type on Account
*/
public class UtilityClassUpdateCustomerTypeOnAcc {
    
    public static string populateCustomerType(Account acc, Opportunity Opp, list<String> auIndustry){
        String customerType='';
        try{
            Double contractTerm;
            acc.Customer_Type__c = '';
            boolean paymentStatus = false;
            boolean docusignStatus = false;
            
            if(acc.R00N80000002eb1GEAQ.size()>0 || Opp.Docusign_Status__c == 'Completed' || Opp.Docusign_Status__c == 'Pilot Completed')
                docusignStatus = true;
            
            if(acc.Payment_Status__c=='Paid' || Opp.Payment_Status__c=='Paid' || Opp.Payment_Status__c=='Paid Pilot')
                paymentStatus = true;
            
            
            if(Opp.Contract_Start_Date__c != null && Opp.Contract_End_Date__c != null)
                contractTerm = ((Double) (Opp.Contract_Start_Date__c.daysBetween(Opp.Contract_End_Date__c) + 1))/365.00;
            
            
            // Recurring
            if( docusignStatus &&  contractTerm != null && contractTerm >= 1 && paymentStatus && (acc.ACV__c > 0 || Opp.MRR__c > 0)){
                acc.Customer_Type__c = 'Recurring';
            }
            
            // Probationary
            if(contractTerm != null && paymentStatus && docusignStatus && isProbationary(acc,contractTerm,opp, auIndustry)){
                acc.Customer_Type__c = 'Probationary';                
            }
            
            // Pilot
            if( docusignStatus ){
                if((contractTerm != null && acc.Subscription_Plan__c != null && (acc.Subscription_Plan__c.contains('Pilot')  || acc.Is_Pilot_Account__c ==True)) || (Opp.MRR__c ==0 && acc.Account_Status__c=='Freemium')){
                    acc.Customer_Type__c = 'Pilot';
                }
                Datetime nowDt = System.now();
                if(contractTerm != null && acc.Subscription_Plan__c != null  && opp.Opt_Out_Period__c !=null && opp.Opt_Out_Date__c !=null && opp.Opt_Out_Date__c>nowDt && !opp.IsWon){
                       acc.Customer_Type__c = 'Pilot';
                    
                }
            }
            // Future
            if(docusignStatus && contractTerm != null && contractTerm >= 1 && acc.Payment_Status__c=='Future' ){
                acc.Customer_Type__c = 'Future';
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('UtilityClassUpdateCustomerTypeOnAcc.populateCustomerType\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'UtilityClassUpdateCustomerTypeOnAcc.populateCustomerType');}
        return acc.Customer_Type__c;
    }
    
    public static boolean isProbationary( Account acc, Double contractTerm, Opportunity Opp, list<String> auIndustry){
        boolean isProb = false;
        try{
            
            if( (acc.Birdeye_Entity__c == 'Birdeye AU' && (acc.ACV__c > 0 || Opp.MRR__c > 0) && ((Opp.Opportunity_Sales_Segment__c == 'Small Business' && ( (acc.Sub_Industry1__c!= null && !auIndustry.contains(acc.Sub_Industry1__r.Name)) || acc.Integration_Status__c != 'Working' || contractTerm < 1 || (Opp.Opportunity_Insights__c != null && (String.isBlank(Opp.Opportunity_Insights__r.Website_URL__c) || String.isBlank(Opp.Opportunity_Insights__r.Google_Business_Profile_URL__c) || Opp.Opportunity_Insights__r.Existing_reviews__c <= 0 || Opp.Opportunity_Insights__r.Number_of_customers_per_month__c < 20)))) 
                                                           || (Opp.Opportunity_Sales_Segment__c == 'Channel' && Opp.Contract_Start_Date__c >= Date.valueof(label.Account_Old_Probationary_Date)) )) 
               || (acc.Birdeye_Entity__c != 'Birdeye AU' && ((acc.ACV__c > 0 || Opp.MRR__c > 0) && ((acc.Segment__c != null && contractTerm < 1) || (acc.Segment__c == 'Small Business' && ((Opp.Opportunity_Insights__c != null && (String.isBlank(Opp.Opportunity_Insights__r.Website_URL__c) || String.isBlank(Opp.Opportunity_Insights__r.Google_Business_Profile_URL__c) || Opp.Opportunity_Insights__r.Existing_reviews__c <= 0 || Opp.Opportunity_Insights__r.Number_of_customers_per_month__c < 20)))))))){
                   isProb = true;
               }
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail('UtilityClassUpdateCustomerTypeOnAcc.isProbationary\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'UtilityClassUpdateCustomerTypeOnAcc.isProbationary');
        }
        return isProb;
    }
}