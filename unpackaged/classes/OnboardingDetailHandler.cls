/**
Trigger Handler on Onboarding Detail trigger 
**/
public with sharing class OnboardingDetailHandler {
    public static set<Id> oBCreatedfor=new set<Id>();
    /*
    @Name: Ritesh
    @Change:New
    @User Stroy : BIRDEYE-111182
    @Created Date:- 11/26/2022
    @Description : 
    */
    public static void tagOBtoAccount(List<Onboarding_Detail__c> newList,Map<Id,Onboarding_Detail__c> oldMap){
        Map<Id,Id> mapOfAccountids=new Map<Id,Id>();
        Set<string> setOfAccidsNoOb=new Set<string>();
        Map<Id,Account> updateAcc = new Map<Id,Account>();
        try{//if we delete Ob records it will be automatically de-associated with Account as its lookup
            for(Onboarding_Detail__c Obj:newList){
            if(!oBCreatedfor.contains(Obj.Id)){
                if(oldMap == NULL || (oldMap != NULL && Obj.Account__c!=oldMap.get(Obj.Id).Account__c) ){
                        oBCreatedfor.add(Obj.Id);//Recursion
                        //if Account externalid is deleted
                        if(oldMap != NULL && Obj.Account__c == NULL && oldMap.get(Obj.Id).Account__c != NULL){
                            setOfAccidsNoOb.add(oldMap.get(Obj.Id).Account__c);
                        }else{
                            //if Account externalid is updated or inserted
                            mapOfAccountids.put(Obj.Account__c,Obj.Id);
                            //When update happened with new account, we need to deferece old account with ob
                            if(oldMap != NULL)setOfAccidsNoOb.add(oldMap.get(Obj.Id).Account__c);
                        }
                    }
                }
            }
            if(!setOfAccidsNoOb.isEmpty()){
                for(Account accNoOb : [Select id, Onboarding_Detail__c From Account Where id =:setOfAccidsNoOb]){
                    accNoOb.Onboarding_Detail__c = null;
                    updateAcc.put(accNoOb.id,accNoOb);  
                }
            }
            if(!mapOfAccountids.isEmpty()){
                for(Account accUpdateOb : [Select id, Onboarding_Detail__c From Account Where id =:mapOfAccountids.keyset()]){
                    accUpdateOb.Onboarding_Detail__c = mapOfAccountids.get(accUpdateOb.id);
                    updateAcc.put(accUpdateOb.id,accUpdateOb);
                }
            }
        //one-one mapping is expected for Account and OB records.
        if(!updateAcc.isEmpty())
            update updateAcc.Values();
        }catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('OnboardingDetailHandler.tagOBtoAccount\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OnboardingDetailHandler.tagOBtoAccount');

        }
    }
    
    /*public static void updateAccountCustomerType(List<Onboarding_Detail__c> newList,Map<Id,Onboarding_Detail__c> oldMap){
        try{
            Set<Id> setOfAccids=new Set<Id>();
            for(Onboarding_Detail__c Obj:newList){
                if(obj.google_reviews_since_joining__c != oldMap.get(Obj.id).google_reviews_since_joining__c && oldMap.get(Obj.id).google_reviews_since_joining__c == 0){
                    setOfAccids.add(obj.Account__c);
                }
            }
            
            if(setOfAccids.size() > 0){
                LIST<ACCOUNT> listAccount = new LIST<ACCOUNT>([SELECT Id,Customer_Type__c,Is_Pilot_Account__c, Type,Auto_Renew__c, ACV__c, Months_On_Platform__c, Payment_Status__c, Account_Status__c, Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Customer_Segment__c, Integrated__c, Billing_Frequency__c, Google_Review_Count__c,Onboarding_Detail__c,Onboarding_Detail__r.google_reviews_since_joining__c, Google_URL__c, Website,Subscription_Plan__c,Setup_Fees__c,CreatedDate, Number_of_New_Customers_Month__c,Segment__c, (SELECT Id, dsfs__Envelope_Status__c from R00N80000002eb1GEAQ WHERE dsfs__Envelope_Status__c = 'Completed' ORDER by CREATEDDATE DESC LIMIT 1),(SELECT Id, Payment_Status__c,Terms_Conditions_Accepted_Date_Time__c,Docusign_Status__c from Opportunities WHERE Type='New Business'  ORDER by CloseDate DESC LIMIT 1) FROM ACCOUNT WHERE PARENTID = null AND accountnumber!=null AND id=:setOfAccids]);
                List<Opportunity> listOpp = new LIST<Opportunity>([SELECT Id, AccountId From Opportunity Where isClosed = false and Type = 'Renewal' and AccountId=:setOfAccids]);
                Map<Id, Id> accIdToRenewalOppId = new Map<Id, Id>();
                Map <Id, Account> accRecordsToUpdate = new Map <Id, Account>();
                for(Opportunity opp :listOpp){
                    accIdToRenewalOppId.put(opp.AccountId, opp.Id);
                }
                for(ACCOUNT acc : listAccount){
                    accRecordsToUpdate.put(acc.Id, new Account(Id=acc.Id, Customer_Type__c = AccountTriggerHandler_New.populateCustomerType(acc, accIdToRenewalOppId.get(acc.Id))));                    
                }
                
                if (accRecordsToUpdate.size() > 0){
                    update accRecordsToUpdate.values();
                }
            }
        }
        catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('OnboardingDetailHandler.updateAccountCustomerType\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OnboardingDetailHandler.updateAccountCustomerType');
        }
    }*/
    
    /*public static void updateTimeToValueData(List<Onboarding_Detail__c> newList,Map<Id,Onboarding_Detail__c> oldMap){
        try{
            SET<Id> accIds = new SET<ID>();
            for(Onboarding_Detail__c ob : newList){
                if(ob.Account__c!=null){
                    accIds.add(ob.Account__c);
                }
            }
            if(accIds.size()>0){
                SET<Id> oppIds = new SET<Id>();
                MAP<ID,SET<STRING>> mapOppandLineItem = new MAP<ID,SET<STRING>>();
                MAP<Id,Account> mapAccount = new MAP<Id,Account>([SELECT Id, Birdeye_Entity__c,CRM_Name_Backend__c, (SELECT Id,CloseDate FROM OPPORTUNITIES WHERE CloseDate>2024-03-31 AND type='New Business' AND isWon=true ORDER by CloseDate DESC limit 1), (SELECT ID,Status FROM CASES WHERE CreatedDate>2024-03-31T00:00:00.000+0000 AND Case_Reason_dependent__c='Onboard' AND Modules__c='New Onboard' order by CreatedDate desc LIMIT 1),(Select Id,Name,Product_Name__c from Products__r where (Enabled__c=true OR Purchased__c=true)) FROM ACCOUNT WHERE ID=:accIds AND Customer_Segment__c!='Channel']);
                for(Account acc : mapAccount.values()){
                    if(acc.OPPORTUNITIES.size()>0){
                        oppIds.add(acc.OPPORTUNITIES[0].Id);
                        
                        SET<String> setStr = new SET<String>();
                        for(Product_Detail__c pd : acc.Products__r){
                            setStr.add(pd.Product_Name__c);
                        }
                        mapOppandLineItem.put(acc.OPPORTUNITIES[0].Id,setStr);
                	}
                }
                
                for(OpportunityLineItem opl : [SELECT Id,OPPORTUNITYID,Product2.Name,Included_Products__c FROM OPPORTUNITYLINEITEM WHERE OPPORTUNITYID =:oppIds]){
                
                    if(mapOppandLineItem.containskey(opl.OPPORTUNITYID)){
                        mapOppandLineItem.get(opl.OPPORTUNITYID).add(opl.Product2.Name);
                    }else{
                        mapOppandLineItem.put(opl.OPPORTUNITYID,new set<String>{opl.Product2.Name});
                    }
                    if(opl.Included_Products__c!=null && opl.Included_Products__c!=''){
                        //system.debug(opl.Included_Products__c);
                        LIST<STRING> includedProduct = opl.Included_Products__c.split('\n');
                        mapOppandLineItem.get(opl.OPPORTUNITYID).addAll(includedProduct);
                    }
                    
                }
                for(Onboarding_Detail__c ob : newList){
                    if(ob.Account__c!=null && mapAccount.containskey(ob.Account__c)){
                        Integer noOfDayNewOPPWon = 0;
                        Decimal cmpVal = 0;
                        Integer caseCount = 0;
                        Integer NAValue = 999999;
                        Opportunity opp = null;
                        Account acc = mapAccount.get(ob.Account__c);
                        if(mapAccount.containskey(ob.Account__c) && mapAccount.get(ob.Account__c).OPPORTUNITIES.size()>0){
                            opp = mapAccount.get(ob.Account__c).OPPORTUNITIES[0];
                            if(opp!=null && opp.CloseDate!=null){
                                noOfDayNewOPPWon =  (Date.valueOf(opp.CloseDate)).daysBetween(system.today()); 
                            }
                        }
                        
                        if(mapAccount.containskey(ob.Account__c) && mapAccount.get(ob.Account__c).CASES.size()>0){
                            Case cas = mapAccount.get(ob.Account__c).CASES[0];
                            if(cas!=null && (cas.status=='Closed - Failed OB' || cas.status=='Closed')){
                                caseCount=1;
                            }else{
                                caseCount=0;
                            }
                           
                        }
                        if(opp!=null){
                            if(caseCount==0){
                                
                                Onboarding_Detail__c oldOb = null;
                                if(oldMap!=null){
                                    oldOb= oldMap.get(ob.Id);
                                }
                                
                                
                                if((oldMap==null || (oldOb.Google_Integrated__c!=ob.Google_Integrated__c)) && ob.Google_Integrated__c=='Yes'){
                                    ob.Google_connected__c = (ob.Google_connected__c==null || ob.Google_connected__c==0) ? noOfDayNewOPPWon : ob.Google_connected__c;
                                    
                                }
                                
                                if(!(mapOppandLineItem.get(opp.Id).contains('Reviews AI') || mapOppandLineItem.get(opp.Id).contains('Reviews Core AI'))){
                                    ob.X20_Review_Request_Sent__c = NAValue;
                                }else if(oldMap==null || (oldOb.Review_Requests_Sent__c!=ob.Review_Requests_Sent__c)){
                                    Decimal requestAll = (ob.Review_Requests_Sent__c==null) ? 0 : Ob.Review_Requests_Sent__c;                            
                                    if(requestAll>19){
                                        ob.X20_Review_Request_Sent__c = (ob.X20_Review_Request_Sent__c==null || ob.X20_Review_Request_Sent__c==0 || ob.X20_Review_Request_Sent__c == NAValue) ? noOfDayNewOPPWon : ob.X20_Review_Request_Sent__c;
                                    }
                                    
                                }
                                
                                if(oldMap==null || (oldOb.Mins_Spent_on_Web_All_Time__c!=ob.Mins_Spent_on_Web_All_Time__c || oldOb.Mins_Spent_on_Mobile_All_Time__c!=ob.Mins_Spent_on_Mobile_All_Time__c)){
                                    
                                    Decimal mobileAll = (ob.Mins_Spent_on_Mobile_All_Time__c==null) ? 0 : Ob.Mins_Spent_on_Mobile_All_Time__c;
                                    Decimal webAll = (ob.Mins_Spent_on_Web_All_Time__c==null) ? 0 : Ob.Mins_Spent_on_Web_All_Time__c;
                                    if((mobileAll+webAll)>9){
                                        ob.X10mins_usage__c = (ob.X10mins_usage__c==null || ob.X10mins_usage__c==0 || ob.X10mins_usage__c == NAValue) ? noOfDayNewOPPWon : ob.X10mins_usage__c;
                                    }
                                }
                                
                                
                                if(!mapOppandLineItem.get(opp.Id).contains('Social AI')){
                                    ob.X1st_post__c = NAValue;
                                }else if(oldMap==null || (oldOb.Instagram_Posts_Last_30_days__c!=ob.Instagram_Posts_Last_30_days__c || oldOb.Google_Posts_Last_30_days__c!=ob.Google_Posts_Last_30_days__c || oldOb.LinkedIn_Posts_Last_30_days__c!=ob.LinkedIn_Posts_Last_30_days__c || oldOb.Twitter_Posts_Last_30_days__c!=ob.Twitter_Posts_Last_30_days__c || oldOb.Facebook_Posts_Last_30_days__c!=ob.Facebook_Posts_Last_30_days__c)){
                                    
                                    Decimal Twitter = (ob.Twitter_Posts_Last_30_days__c==null) ? 0 : Ob.Twitter_Posts_Last_30_days__c;
                                    Decimal Facebook = (ob.Facebook_Posts_Last_30_days__c==null) ? 0 : Ob.Facebook_Posts_Last_30_days__c;
                                    Decimal Instagram = (ob.Instagram_Posts_Last_30_days__c==null) ? 0 : Ob.Instagram_Posts_Last_30_days__c;
                                    Decimal Google = (ob.Google_Posts_Last_30_days__c==null) ? 0 : Ob.Google_Posts_Last_30_days__c;
                                    Decimal LinkedIn = (ob.LinkedIn_Posts_Last_30_days__c==null) ? 0 : Ob.LinkedIn_Posts_Last_30_days__c;
                                    if((Twitter+Facebook+Instagram+Google+LinkedIn)>0){
                                        ob.X1st_post__c = (ob.X1st_post__c==null || ob.X1st_post__c==0 || ob.X1st_post__c == NAValue) ? noOfDayNewOPPWon : ob.X1st_post__c;
                                    }
                                    
                                }
                                
                                if(!mapOppandLineItem.get(opp.Id).contains('Chatbot AI')){
                                    ob.Webchat_installed__c = NAValue;
                                }else if((oldMap==null || (oldOb.Webchat_Installed_Website__c!=ob.Webchat_Installed_Website__c)) && ob.Webchat_Installed_Website__c=='Yes'){
                                    ob.Webchat_installed__c = (ob.Webchat_installed__c==null || ob.Webchat_installed__c==0 || ob.Webchat_installed__c == NAValue) ? noOfDayNewOPPWon : ob.Webchat_installed__c;
                                    
                                }
                                
                                if(!mapOppandLineItem.get(opp.Id).contains('Referrals')){
                                    ob.X10_referral_requests_sent__c = NAValue;
                                }else if(oldMap==null || (oldOb.Referral_Requests_Sent__c!=ob.Referral_Requests_Sent__c)){
                                    Decimal refrequestAll = (ob.Referral_Requests_Sent__c==null) ? 0 : ob.Referral_Requests_Sent__c;                            
                                    if(refrequestAll>9){
                                        ob.X10_referral_requests_sent__c = (ob.X10_referral_requests_sent__c==null || ob.X10_referral_requests_sent__c==0 || ob.X10_referral_requests_sent__c == NAValue) ? noOfDayNewOPPWon : ob.X10_referral_requests_sent__c;
                                    }
                                    
                                }
                                
                                
                                if(!mapOppandLineItem.get(opp.Id).contains('Listings AI')){
                                    ob.Listing_Fixed__c = NAValue;
                                }else if( (oldMap==null || (oldOb.Presence_Fixed__c!=ob.Presence_Fixed__c )) && ob.Presence_Fixed__c=='Yes'){
                                    ob.Listing_Fixed__c = (ob.Listing_Fixed__c==null || ob.Listing_Fixed__c==0 || ob.Listing_Fixed__c == NAValue) ? noOfDayNewOPPWon : ob.Listing_Fixed__c;
                                    
                                }
                                
                                if(!mapOppandLineItem.get(opp.Id).contains('Surveys AI')){
                                    ob.Survey_created__c = NAValue;
                                }else if( (oldMap==null || (oldOb.Survey_Running__c!=ob.Survey_Running__c)) && ob.Survey_Running__c=='Yes'){
                                    ob.Survey_created__c = (ob.Survey_created__c==null || ob.Survey_created__c==0 || ob.Survey_created__c == NAValue) ? noOfDayNewOPPWon : ob.Survey_created__c;
                                    
                                }
                                
                                if(!mapOppandLineItem.get(opp.Id).contains('Reviews AI')){
                                    ob.Texting_Registered__c = NAValue;
                                }else if(oldMap==null || ((oldOb.DLC_Registration_status__c!=ob.DLC_Registration_status__c) || (oldOb.Texting_Number_Assigned__c!=ob.Texting_Number_Assigned__c))){
                                    if(((ob.DLC_Registration_status__c=='Submitted' || ob.DLC_Registration_status__c=='Completed' || ob.DLC_Registration_status__c=='Failed') && acc.Birdeye_Entity__c=='Birdeye US') 
                                       || (ob.Texting_Number_Assigned__c=='Yes' && (acc.Birdeye_Entity__c=='Birdeye AU' || acc.Birdeye_Entity__c=='Birdeye UK'))){
                                           
                                           ob.Texting_Registered__c  = (ob.Texting_Registered__c==null || ob.Texting_Registered__c==0 || ob.Texting_Registered__c == NAValue) ? noOfDayNewOPPWon : ob.Texting_Registered__c;
                                           
                                       }
                                }
                                
                                if(acc.CRM_Name_Backend__c=='Others'){
                                    ob.CRM_Integrated__c = NAValue;
                                }else if( (oldMap==null || (oldOb.Integration_Status__c!=ob.Integration_Status__c)) && ob.Integration_Status__c=='Working'){
                                    ob.CRM_Integrated__c = (ob.CRM_Integrated__c==null || ob.CRM_Integrated__c==0 || ob.CRM_Integrated__c == NAValue) ? noOfDayNewOPPWon : ob.CRM_Integrated__c;
                                    
                                }
                                
                                if((oldMap==null || (oldOb.Last_Customer_Activity_Mobile__c!=ob.Last_Customer_Activity_Mobile__c && oldOb.Last_Customer_Activity_Mobile__c==null)) && ob.Last_Customer_Activity_Mobile__c!=null){
                                    ob.Mobile_App_login__c = (ob.Mobile_App_login__c==null || ob.Mobile_App_login__c==0) ? noOfDayNewOPPWon : ob.Mobile_App_login__c;
                                    
                                }
                                
                                if((oldMap==null || (oldOb.Latest_Log_In_Time__c!=ob.Latest_Log_In_Time__c && oldOb.Latest_Log_In_Time__c==null)) && ob.Latest_Log_In_Time__c!=null){
                                    ob.Web_application_login__c = (ob.Web_application_login__c==null || ob.Web_application_login__c==0) ? noOfDayNewOPPWon : ob.Web_application_login__c;
                                    
                                }
                                if(!mapOppandLineItem.get(opp.Id).contains('Reviews AI')){
                                    ob.X1st_Google_Review__c = NAValue;
                                }else if((oldMap==null || (oldOb.google_reviews_since_joining__c!=ob.google_reviews_since_joining__c )) && ob.google_reviews_since_joining__c!=null && ob.google_reviews_since_joining__c>0){
                                    ob.X1st_Google_Review__c = (ob.X1st_Google_Review__c==null || ob.X1st_Google_Review__c==0 || ob.X1st_Google_Review__c == NAValue) ? noOfDayNewOPPWon : ob.X1st_Google_Review__c;
                                    
                                }
                                
                                
                                
                                if( ob.Google_connected__c >=0
                                   && ob.CRM_Integrated__c >=0  
                                   && ob.X20_Review_Request_Sent__c >=0                                
                                   && ob.X10mins_usage__c >=0  
                                   && ob.X1st_post__c >=0  
                                   && ob.Listing_Fixed__c >=0 
                                   && ob.X10_referral_requests_sent__c >=0  
                                   && ob.Survey_created__c >=0 
                                   && ob.Webchat_installed__c >=0 
                                   && ob.X1st_Google_Review__c >=0  
                                   && ob.Texting_Registered__c >=0 ){
                                       
                                       
                                       updateMaxTimeToVal(ob,cmpVal,NAValue);
                                   }
                            }
                            
                            if(caseCount>0){
                                updateMaxTimeToVal(ob,cmpVal,NAValue);
                                //updateValuesAfterCaseClose(ob,cmpVal,NAValue);
                            }
                    	}
                    }
                }
            }
        }catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('OnboardingDetailHandler.updateTimeToValueData\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OnboardingDetailHandler.updateTimeToValueData');
        }
        
    }*/
	
	public static void updateValuesAfterCaseClose(Onboarding_Detail__c ob, Decimal cmpVal, Integer NAValue){
		/*try{
			
			if(ob.Google_connected__c==null){ ob.Google_connected__c=NAValue; }
			if(ob.CRM_Integrated__c==null){ ob.CRM_Integrated__c=NAValue; }
			if(ob.X20_Review_Request_Sent__c==null){ ob.X20_Review_Request_Sent__c=NAValue; }                                  
			if(ob.X10mins_usage__c==null){ ob.X10mins_usage__c=NAValue; }
			if(ob.X1st_post__c==null){ ob.X1st_post__c=NAValue; }
			if(ob.Listing_Fixed__c==null){ ob.Listing_Fixed__c=NAValue; }
			if(ob.Survey_created__c==null){ ob.Survey_created__c=NAValue; }
			if(ob.Texting_Registered__c==null){ ob.Texting_Registered__c=NAValue; }
			if(ob.X1st_Google_Review__c==null){ ob.X1st_Google_Review__c=NAValue; }
			if(ob.X10_referral_requests_sent__c==null){ ob.X10_referral_requests_sent__c=NAValue; }
			if(ob.Webchat_installed__c==null){ ob.Webchat_installed__c=NAValue; }
			
			if(ob.Mobile_App_login__c==null){ ob.Mobile_App_login__c=NAValue; }
			if(ob.Web_application_login__c==null){ ob.Web_application_login__c=NAValue; }
			
			updateMaxTimeToVal(ob, cmpVal, NAValue);
			
		}catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('OnboardingDetailHandler.updateValuesAfterCaseClose\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OnboardingDetailHandler.updateTimeToValueData');
        }*/
		
	}
	
	/*public static void updateMaxTimeToVal(Onboarding_Detail__c ob, Decimal cmpVal, Integer NAValue){
		try{
			if(ob.Google_connected__c!=null && cmpVal<ob.Google_connected__c && ob.Google_connected__c < NAValue){ cmpVal=ob.Google_connected__c; }
			if(ob.CRM_Integrated__c!=null && cmpVal<ob.CRM_Integrated__c && ob.CRM_Integrated__c < NAValue){ cmpVal=ob.CRM_Integrated__c; }
			if(ob.X20_Review_Request_Sent__c!=null && cmpVal<ob.X20_Review_Request_Sent__c && ob.X20_Review_Request_Sent__c <NAValue ){ cmpVal=ob.X20_Review_Request_Sent__c; }                                  
			if(ob.X10mins_usage__c!=null && cmpVal<ob.X10mins_usage__c && ob.X10mins_usage__c <NAValue){ cmpVal=ob.X10mins_usage__c; }
			if(ob.X1st_post__c!=null && cmpVal<ob.X1st_post__c && ob.X1st_post__c <NAValue){ cmpVal=ob.X1st_post__c; }
			if(ob.Listing_Fixed__c!=null && cmpVal<ob.Listing_Fixed__c && ob.Listing_Fixed__c <NAValue ){ cmpVal=ob.Listing_Fixed__c; }
			if(ob.Survey_created__c!=null && cmpVal<ob.Survey_created__c && ob.Survey_created__c <NAValue ){ cmpVal=ob.Survey_created__c; }
			if(ob.Texting_Registered__c!=null && cmpVal<ob.Texting_Registered__c && ob.Texting_Registered__c <NAValue){ cmpVal=ob.Texting_Registered__c; }
			if(ob.X1st_Google_Review__c!=null && cmpVal<ob.X1st_Google_Review__c && ob.X1st_Google_Review__c <NAValue){ cmpVal=ob.X1st_Google_Review__c; }
			if(ob.X10_referral_requests_sent__c!=null && cmpVal<ob.X10_referral_requests_sent__c && ob.X10_referral_requests_sent__c <NAValue){ cmpVal=ob.X10_referral_requests_sent__c; }
			if(ob.Webchat_installed__c!=null && cmpVal<ob.Webchat_installed__c && ob.Webchat_installed__c <NAValue){ cmpVal=ob.Webchat_installed__c; }

			ob.Time_To_Value__c = (ob.Time_To_Value__c==null) ? 0 : ob.Time_To_Value__c;
			if(ob.Time_To_Value__c < cmpVal){
				ob.Time_To_Value__c = cmpVal;
			}
		}catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('OnboardingDetailHandler.updateMaxTimeToVal\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OnboardingDetailHandler.updateTimeToValueData');
        }
	}*/
    
    @InvocableMethod(label='Reset Onboard Data' description='Reset Onboard Data after new business Close-Won.')
    public static void resetTimeToValue(LIST<ID> onboardIds){
        try{
            LIST<Onboarding_Detail__c> listOB = new LIST<Onboarding_Detail__c>();
            for(ID ids : onboardIds){            
                Onboarding_Detail__c ob = new Onboarding_Detail__c();
                ob.Id = ids;
                ob.Google_Integrated__c = null;
                //ob.Google_connected__c =null;
                ob.Review_Requests_Sent__c =null;
                //ob.X20_Review_Request_Sent__c =null;
                ob.Mins_Spent_on_Web_All_Time__c =null;
                ob.Mins_Spent_on_Mobile_All_Time__c =null;
                //ob.X10mins_usage__c =null;
                //ob.Twitter_Posts_Last_30_days__c = null;
                ob.Facebook_Posts_Last_30_days__c = null;
                ob.Instagram_Posts_Last_30_days__c = null;
                ob.Google_Posts_Last_30_days__c = null;
                ob.LinkedIn_Posts_Last_30_days__c = null;
                //ob.X1st_post__c =null;
                ob.Webchat_Installed_Website__c =null;
                //ob.Webchat_installed__c =null;
                ob.Referral_Requests_Sent__c =null;
                //ob.X10_referral_requests_sent__c =null;
                ob.Presence_Fixed__c =null;
                //ob.Listing_Fixed__c =null;
                ob.Survey_Running__c =null;
                //ob.Survey_created__c =null;
                ob.DLC_Registration_status__c =null;
                ob.Texting_Number_Assigned__c =null;
                //ob.Texting_Registered__c =null;
                ob.Integration_Status__c =null;
                //ob.CRM_Integrated__c =null;
                ob.Last_Customer_Activity_Mobile__c =null;
                ob.Mobile_App_login__c =null;
                ob.Latest_Log_In_Time__c =null;
                ob.Web_application_login__c =null;
                //ob.Time_To_Value__c = null;
                ob.google_reviews_since_joining__c = null;
                //ob.X1st_Google_Review__c = null;
                listOB.add(ob);           
            }
            update listOB;
        }catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('OnboardingDetailHandler.resetTimeToValue\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OnboardingDetailHandler.resetTimeToValue');
        }
    }
    
    public static void accountScoreUpdate(List<Onboarding_Detail__c> newList, Map<Id,Onboarding_Detail__c> oldMap){
        try{
            SET<ID> accIds = new SET<ID>();
            LIST<STRING> accListScore = new LIST<STRING>{'CRMIntegrated__c','Reviews_Responded_Last_30_Days__c','Facebook_Integrated__c','Google_Integrated__c','Auto_Social_Post_30_Days__c','Presence_Fixed__c','Review_Widget_Installed_Website__c','Webchat_Installed_Website__c','Mass_Texting_Enabled__c','Chargeback_Case_Created__c','Reviews_Total_30_days__c','Referral_Lead_30_Days__c','Referrals_shared__c','Reviews_Social_Post_30_Days__c','Survey_Response_Last_30_Days__c','Review_Request_30_Days__c','Manual_Social_Post_30_Days__c','Messages_Replied__c','Referral_Request_30_Days__c','Survey_Request_30_Days__c','Support_Cases_180_Days__c','Active_Visitor_Count__c','Mobile_Visit_Time_30_Days__c','Web_Visit_Time_30_Days__c'};
                for(Onboarding_Detail__c oBD : newList){
                    for(STRING strVal : accListScore){
                        if(oldMap == null || (oBD.get(strVal)!= oldMap.get(oBD.id).get(strVal))){
                            accIds.add(oBD.Account__c);
                        }
                    }
                }
            if(accIds.size()>0){
                AccountScoreClass.accountScoreUpdateByTrigger(accIds);
            }
        }catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('OnboardingDetailHandler.accountScoreUpdate\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OnboardingDetailHandler.accountScoreUpdate');
        }
    }
    //BIRD-81901
    public static void createAdoptionCase(List<Onboarding_Detail__c> newList,Map<Id,Onboarding_Detail__c> oldMap){
        
        List<String> accountIds = new List<String>();
        boolean webchatCaseOpen;
        boolean reviewWidgetCaseOpen;
        String caseDescription;
        String previousAdoptionPlan;
        
        List<Case> caseToInsert = new List<Case>();
        Map<String, Onboarding_Detail__c> newMapOnboarding = new Map<String, Onboarding_Detail__c>();
        
        try{
            for(Onboarding_Detail__c Obj:newList){
               
                if( (Obj.Webchat_Installed_Website__c == 'No' || Obj.Review_Widget_Installed_Website__c == 'No') && (oldMap==null || (oldMap != null && ((oldMap.get(Obj.Id).Webchat_Installed_Website__c != Obj.Webchat_Installed_Website__c && oldMap.get(Obj.Id).Webchat_Installed_Website__c == 'Yes') || 
                                     (oldMap.get(Obj.Id).Review_Widget_Installed_Website__c != Obj.Review_Widget_Installed_Website__c && oldMap.get(Obj.Id).Review_Widget_Installed_Website__c == 'Yes'))) )  ){
                    newMapOnboarding.put(Obj.Id, Obj);    
                    accountIds.add(Obj.Account__c);
                }
                
            }
       
        	if(accountIds.size() > 0 ){
                 
            	Map<String, Account> accountMaps = new Map<String, Account>([Select id, Birdeye_Entity__c, Health_Score__c, Health_Plan__c, Name, Onboarding_Detail__c, Onboard_Status__c, Customer_Segment__c, Onboard_Rep__c , Onboard_Rep__r.IsActive, Onboard_Rep__r.Name, CC_Rep__c, CC_Rep__r.IsActive, CC_Rep__r.Name, (Select Id, Modules__c from cases where Isclosed = false AND Modules__c != null AND Modules__c IN ('Review Widget', 'Web Chat') AND Type = 'Adoption' AND Case_Reason_dependent__c = 'Adoption') from Account where Id In : accountIds AND Customer_Segment__c != 'Channel']);
                
                for(Onboarding_Detail__c Obj : newMapOnboarding.values()){
                    
                    if(accountMaps.containsKey(Obj.Account__c)){
                        webchatCaseOpen = false;
                        reviewWidgetCaseOpen = false;
                        Account acc = accountMaps.get(Obj.Account__c);
                        if(acc.cases.size() > 0){
                            for(Case c : acc.cases){
                                if(c.Modules__c == 'Web Chat'){
                                    webchatCaseOpen = true;
                                }
                                else if(c.Modules__c == 'Review Widget'){
                                    reviewWidgetCaseOpen = true;
                                }
                            }
                        }
                        Onboarding_Detail__c detailsOld = oldMap != null ? oldMap.get(Obj.Id) : null;
                        if(!webchatCaseOpen && Obj.Webchat_Installed_Website__c == 'No' && (detailsOld == null || (Obj.Webchat_Installed_Website__c != detailsOld.Webchat_Installed_Website__c))){
                            Case newCase = new Case();
                            caseDescription = '';
                            previousAdoptionPlan = '';
                            newCase.AccountId = acc.Id;
                            newCase.Type = 'Adoption';
                            newCase.Case_Reason_dependent__c = 'Adoption';
                            newCase.Modules__c =  'Web Chat';
                            newCase.Origin = 'System generated';
                            newCase.Subject = 'Webchat Uninstalled for - '+ acc.Name;
                            if(acc.Health_Score__c != null){
                                caseDescription = 'Adoption score of previous day: '+ OnboardingDetailHandler.removeHtmlTags(acc.Health_Score__c) + '\n\n';
                            }
                            if(acc.Health_Plan__c != null){
                            	previousAdoptionPlan = OnboardingDetailHandler.removeHtmlTags(acc.Health_Plan__c);
                                Integer index = previousAdoptionPlan.IndexOf('Account Setup');
                                if(index != -1){
                                    previousAdoptionPlan =  previousAdoptionPlan.Substring(index);
                                }
                                caseDescription = caseDescription +'Adoption plan of previous day:\n'+ previousAdoptionPlan; 
                                
                            }
                            newCase.Description = caseDescription;
                            String caseOwnerId = OnboardingDetailHandler.getOwnerId(acc) ;
                            newCase.OwnerId = caseOwnerId != null ? caseOwnerId : UserInfo.getUserId();
                            caseToInsert.add(newCase);
                            
                        }
                        if(!reviewWidgetCaseOpen && Obj.Review_Widget_Installed_Website__c == 'No' && (detailsOld == null || (Obj.Review_Widget_Installed_Website__c != detailsOld.Review_Widget_Installed_Website__c))){
                            Case newCase = new Case();
                            caseDescription = '';
                            previousAdoptionPlan = '';
                            newCase.AccountId = acc.Id;
                            newCase.Type = 'Adoption';
                            newCase.Case_Reason_dependent__c = 'Adoption';
                            newCase.Modules__c = 'Review Widget';
                            newCase.Origin = 'System generated';
                            newCase.Subject = 'Review Widget Uninstalled for - '+acc.Name;
                            if(acc.Health_Score__c != null){
                                caseDescription = 'Adoption score of previous day: '+ OnboardingDetailHandler.removeHtmlTags(acc.Health_Score__c) + '\n\n';
                            }
                            if(acc.Health_Plan__c != null){
                            	previousAdoptionPlan = OnboardingDetailHandler.removeHtmlTags(acc.Health_Plan__c);
                                Integer index = previousAdoptionPlan.IndexOf('Account Setup');
                                if(index != -1){
                                    previousAdoptionPlan =  previousAdoptionPlan.Substring(index);
                                }
                                caseDescription = caseDescription +'Adoption plan of previous day:\n'+ previousAdoptionPlan;
                            }
                            newCase.Description = caseDescription;
                            String caseOwnerId = OnboardingDetailHandler.getOwnerId(acc) ;
                            newCase.OwnerId = caseOwnerId != null ? caseOwnerId : UserInfo.getUserId();
                            caseToInsert.add(newCase);
                        }
                        
                    }
                    
                }
      
               
                if(caseToInsert.size() > 0){
                    
                    insert caseToInsert;
                }
                
            }
             
        
    	}
        catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('OnboardingDetailHandler.createAdoptionCase\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OnboardingDetailHandler.createAdoptionCase');

        }
    }
    
    //BIRD-81901
    public static void closeAdoptionCase(List<Onboarding_Detail__c> newList,Map<Id,Onboarding_Detail__c> oldMap){
        
        List<String> accountIds = new List<String>();
        boolean webchatCaseOpen;
        boolean reviewWidgetCaseOpen;
        
        List<Case> caseToUpdate = new List<Case>();
        Map<String, Onboarding_Detail__c> newMapOnboarding = new Map<String, Onboarding_Detail__c>();
        try{
            for(Onboarding_Detail__c Obj:newList){
                if( (Obj.Webchat_Installed_Website__c == 'Yes' || Obj.Review_Widget_Installed_Website__c == 'Yes') && (oldMap==null || (oldMap != null && ((oldMap.get(Obj.Id).Webchat_Installed_Website__c != Obj.Webchat_Installed_Website__c) || 
                                     (oldMap.get(Obj.Id).Review_Widget_Installed_Website__c != Obj.Review_Widget_Installed_Website__c))) )  ){
                    
                    newMapOnboarding.put(Obj.Id, Obj);   
                    accountIds.add(Obj.Account__c);
                }
                
            }
        
        
            if(accountIds.size() > 0 ){
            	Map<String, Account> accountMaps = new Map<String, Account>([Select id, Name, Onboarding_Detail__c,(Select Id, Modules__c from cases where Isclosed = false AND Modules__c != null AND Modules__c IN ('Review Widget', 'Web Chat') AND Type = 'Adoption' AND Case_Reason_dependent__c = 'Adoption') from Account where Id In : accountIds AND Customer_Segment__c != 'Channel']);
                
                for(Onboarding_Detail__c Obj : newMapOnboarding.values()){
                    if(accountMaps.containsKey(Obj.Account__c)){
                        webchatCaseOpen = false;
                        reviewWidgetCaseOpen = false;
                        Account acc = accountMaps.get(Obj.Account__c);
                        if(acc.cases.size() > 0){
                            for(Case c : acc.cases){
                                if(c.Modules__c == 'Web Chat'){
                                    Onboarding_Detail__c detailsOld = oldMap != null ? oldMap.get(Obj.Id) : null;
                                    if(Obj.Webchat_Installed_Website__c == 'Yes' && (detailsOld == null || (Obj.Webchat_Installed_Website__c != detailsOld.Webchat_Installed_Website__c))){ 
                                        c.Status = 'Closed';
                                        c.Sub_module__c = 'Webchat Reinstalled';
                                        caseToUpdate.add(c);
                                    }
                            	}
                                else if(c.Modules__c == 'Review Widget'){
                                    Onboarding_Detail__c detailsOld = oldMap != null ? oldMap.get(Obj.Id) : null;
                                    if(Obj.Review_Widget_Installed_Website__c == 'Yes' && (detailsOld == null || (Obj.Review_Widget_Installed_Website__c != detailsOld.Review_Widget_Installed_Website__c))){
                                        c.Status = 'Closed';
                                        c.Sub_module__c = 'Widget Reinstalled';
                                        caseToUpdate.add(c);
                                    }
                                }
                            }
                        }
                    }
                    
                }
              
                if(caseToUpdate.size() > 0){
                    update caseToUpdate;
                }
                
            }
        
    	}
        catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('OnboardingDetailHandler.closeAdoptionCase\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OnboardingDetailHandler.closeAdoptionCase');

        }
        
    }
    
    public static String removeHtmlTags(String htmlString){
        if(htmlString != null && !String.isEmpty(htmlString)){
            htmlString = htmlString.replaceAll('<br\\s*/?>', '\n') // Replace <br> tags with new lines
            																		.replaceAll('<a[^>]*>', '') // Remove opening <a> tag
        																			.replaceAll('</a>', '')    // Remove closing </a> tag
                                       												.replaceAll('<p[\\s/]*>', '\n') // Replace <p> tags with new lines
                                       												.replaceAll('</p>', '\n') // Replace </p> closing tags with new lines
            																		.replaceAll('<br>', '\n') // Replace </p> closing tags with new lines
                                       												.replaceAll('<[^>]+>', '\n') // Remove other HTML tags;
            																		.replaceAll('(\n{2,})', '\n');
        }
        return htmlString ;
    }
    public static String getOwnerId(Account acc){
        String ownerId ;
        Set<String> onboardStatus = new Set<String>();
        onboardStatus.add('In progress');
        onboardStatus.add('Pending');
        onboardStatus.add('Rescheduled');
        onboardStatus.add('Scheduled');
        onboardStatus.add('Reassigned to Sales');
        if(acc.Onboard_Status__c != null && onboardStatus.contains(acc.Onboard_Status__c)){
            if(acc.Customer_Segment__c == 'Small Business'){
                if(acc.Onboard_Rep__c!= null && acc.Onboard_Rep__r.IsActive == true){
                    ownerId = acc.Onboard_Rep__c;
                }
                else{
                //    ownerId = '0055b00000O6yV5AAJ';
               //     ownerId = '00536000008GnbrAAC';
                 ownerId= System.Label.AdoptionDropCaseSMBOwner;
                }
                
            }
            else if(acc.Customer_Segment__c == 'Mid Market' || acc.Customer_Segment__c == 'Commercial' || acc.Customer_Segment__c == 'Enterprise'){
                if(acc.Onboard_Rep__c!= null && acc.Onboard_Rep__r.IsActive == true){
                    ownerId = acc.Onboard_Rep__c;
                }
                else{
                //    ownerId = '00536000001zPd8AAE';
                	//ownerId = '00536000009vUFGAA2';
                    ownerId= System.Label.AdoptionDropCaseUpmarketOwner;

                }
            }
            
        }
        else{
            if(acc.Customer_Segment__c == 'Small Business'){
                if(acc.CC_Rep__c!= null && acc.CC_Rep__r.IsActive == true && acc.CC_Rep__r.Name != 'Marketing User' && acc.CC_Rep__r.Name != 'Tanmay Mathur'){
                    ownerId = acc.CC_Rep__c;
                }
                else{
                    //on the basis of birdeye Entity
                    if(acc.Birdeye_Entity__c == 'Birdeye US'){
                        ownerId = System.Label.BEConnector_SB_Queue_US;
                    }
                    else if(acc.Birdeye_Entity__c == 'Birdeye UK'){
                        ownerId = System.Label.BEConnector_SB_Queue_UK;
                    }
                    else if(acc.Birdeye_Entity__c == 'Birdeye AU'){
                        ownerId = System.Label.BEConnector_SB_Queue_AU;
                    }
                }
                
            }
            else if(acc.Customer_Segment__c == 'Mid Market' || acc.Customer_Segment__c == 'Commercial' || acc.Customer_Segment__c == 'Enterprise'){
                if(acc.CC_Rep__c!= null && acc.CC_Rep__r.IsActive == true){
                    ownerId = acc.CC_Rep__c;
                }
                else{
                    if(acc.Customer_Segment__c == 'Mid Market' || acc.Customer_Segment__c == 'Commercial'){
                        ownerId = '0051Q00000GLowjQAD';
                    }
                    else if(acc.Customer_Segment__c == 'Enterprise'){
                        ownerId = '00536000001zPd8AAE';
                    }
                }
            }
        }
        return ownerId ;
    }

}