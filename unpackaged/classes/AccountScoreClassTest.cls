@IsTest
public class AccountScoreClassTest {
    
	@testSetup
     static void setupdata(){
        
         List<Master_Config__c> customSet1=new List<Master_Config__c>();
         customSet1.add(new Master_Config__c(Name='ChannelVACaseOwner',FieldValue__c=userinfo.getUserId()));
         customSet1.add(new Master_Config__c(Name='ChannelOnboardCaseOwner',FieldValue__c=userinfo.getUserId()));
         insert customSet1;
         Id prospectRT = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
         
         List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
         customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c=userinfo.getUserId()));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
         customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
         customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c=prospectRT));
         insert customSet;
         
         List<Master_Config__c> msList =new List<Master_Config__c>();
         msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
         msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
         insert msList;
         
         Account accObj2 = new Account(Customer_Segment__c='Small Business', Name = 'Account',quantity__c=1,Total_Past_Due__c=1);
         insert accObj2;
         
         Onboarding_Detail__c insertPD = new Onboarding_Detail__c(Account__c =(string)accObj2.id, google_reviews_since_joining__c = 1,
                                                                 Google_Integrated__c='Yes',Mins_Spent_on_Web_All_Time__c=11,
                                                                 Webchat_Installed_Website__c='Yes',Presence_Fixed__c='Yes',
                                                                 CRMIntegrated__c='Yes',Survey_Running__c='Yes', DLC_Registration_status__c='Submitted',
                                                                 Integration_Status__c='Working',LinkedIn_Posts_Last_30_days__c=1,Review_Requests_Sent__c=20,
                                                                 Support_Cases_180_Days__c=0,Reviews_Total_30_days__c=0);
         insert  insertPD;
         
         LIST<Product_Detail__c> listProdDetail = new LIST<Product_Detail__c>();
         
         for(String str : new List<String>{'Reviews AI', 'Surveys AI', 'Referrals','Social AI','Listings AI','Chatbot AI','Mass Texting'}){
         	listProdDetail.add(new Product_Detail__c(Account__c= accObj2.id, Name= str, Purchased__c=true));
         }
		 insert listProdDetail;
    }

    
    @isTest
    static void triggerTest2(){
        Onboarding_Detail__c ob = [SELECT id,Account__c,google_reviews_since_joining__c From Onboarding_Detail__c Limit 1];
        Test.startTest();
        	AccountScoreClass.accountScore(ob.Account__c);
        AccountScoreClass.accountScoreUpdateByTrigger(New SET<Id>{ob.Account__c});
        Test.StopTest(); 
    }
    
    @isTest
    static void triggerTest3(){
        Onboarding_Detail__c ob = [SELECT id,Account__c,google_reviews_since_joining__c From Onboarding_Detail__c Limit 1];
        Onboarding_Detail__c insertPD = new Onboarding_Detail__c(Id=ob.Id, google_reviews_since_joining__c = 1,
                                                                 Google_Integrated__c='No',Mins_Spent_on_Web_All_Time__c=11,
                                                                 Webchat_Installed_Website__c='No',Presence_Fixed__c='No',
                                                                 CRMIntegrated__c='No',Survey_Running__c='No', DLC_Registration_status__c='Submitted',
                                                                 Integration_Status__c='Working',LinkedIn_Posts_Last_30_days__c=1,Review_Requests_Sent__c=20,
                                                                 Support_Cases_180_Days__c=2,Reviews_Total_30_days__c=1,Survey_Request_30_Days__c=2,
                                                                 Referral_Request_30_Days__c=2,Messages_Replied__c=2,Manual_Social_Post_30_Days__c=2,
                                                                 Review_Request_30_Days__c=1,Reviews_Responded_Last_30_Days__c=1,Survey_Response_Last_30_Days__c=2,
                                                                 Reviews_Social_Post_30_Days__c=1,Referrals_shared__c=1,Referral_Lead_30_Days__c=1,
                                                                 Facebook_Integrated__c='Yes',Auto_Social_Post_30_Days__c=1,
                                                                 Review_Widget_Installed_Website__c='Yes',Mass_Texting_Enabled__c='Yes',Chargeback_Case_Created__c='Yes');
         update  insertPD;
        Test.startTest();
        	AccountScoreClass.accountScore(ob.Account__c);
        Test.StopTest(); 
    }

 @isTest
    static void dummy(){
        
        Test.startTest();
        	AccountScoreClass.dumnny();
       
        Test.StopTest(); 
    }
    
    
    
}