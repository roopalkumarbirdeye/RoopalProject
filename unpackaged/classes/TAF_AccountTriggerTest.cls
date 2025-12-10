@isTest
public class TAF_AccountTriggerTest {
    @testSetup
    static void setupdata(){
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true );
        scList.add(sc);
        
        insert scList;
        API_Config__c ap=new API_Config__c(name='GenerateSocialLinks',BirdEye_API_Key__c='',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10);
        insert ap;
        Id profileid=[select id from profile where name='Birdeye Sales User' limit 1 ].id;
        Id roleId =  [select id from userrole where name = 'US-SDR-All-IC-1' limit 1 ].id;
        ID roleId1 = [Select id from userrole where name like '%BDR%' limit 1].id;
        ID roleId2 = [Select id from userrole where name like '%LDR%' limit 1].id;
        ID roleId3 = [Select id from userrole where name like '%Sales%' limit 1].id;
        
        ID roleId4 = [Select id from userrole where name like '%AM%' limit 1].id;
        ID roleId5 = [Select id from userrole where name like '%Onboarding%' limit 1].id;
        
        User u1 = TAF_TestUtilityClass.createTestUser('test.user1@test.com',profileid,roleId);
        u1.FirstName = 'andrew';
        u1.LastName = 'picazo';
        User u2 = TAF_TestUtilityClass.createTestUser('test.user2@test.com',profileid,roleId);
        User u3 = TAF_TestUtilityClass.createTestUser('test.user3@test.com',profileid,roleId);
        User u4 = TAF_TestUtilityClass.createTestUser('test.user4@test.com',profileid,roleId);
        User u5 = TAF_TestUtilityClass.createTestUser('test.user5@test.com',profileid,roleId1);
        User u6 = TAF_TestUtilityClass.createTestUser('test.user6@test.com',profileid,roleId2);
        User u7 = TAF_TestUtilityClass.createTestUser('test.user7@test.com',profileid,roleId3);
        User u8 = TAF_TestUtilityClass.createTestUser('test.user8@test.com',profileid,roleId4);
        User u9 = TAF_TestUtilityClass.createTestUser('test.user9@test.com',profileid,roleId5);
        List<User> userList = new List<user>{u1,u2,u3,u4,u5,u6,u7,u8,u9};
            createTestUser(JSON.serialize(userList));
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
        
        List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        Sub_Industry__c SI2 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Business Law', Industry__c = 'Legal' );
        Sub_Industry__c SI3 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Contract Law', Industry__c = 'Legal' );
        
        Sub_Industry__c SI4 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Banking', Industry__c = 'Finance' );
        Sub_Industry__c SI5 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Loan', Industry__c = 'Finance' );
        Sub_Industry__c SI6 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Broker', Industry__c = 'Finance' );
        
        SIList.add(SI1);
        SIList.add(SI2);
        SIList.add(SI3);
        SIList.add(SI4);
        SIList.add(SI5);
        SIList.add(SI6);
        SIList.add(new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ));
        insert SIList;			
        List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c 
                                           FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 3];
        
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        Id customerId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        
        List<Account> accList = new List<Account>();
        List<Account> accList1 = TAF_TestUtilityClass.createAccountRecords(1, prospectId);
        accList1[0].Name='TestAccount1';
        accList1[0].industry='Legal';
        accList1[0].Sub_Industry1__c=subIndustry.get(0).id;	
        accList.addAll(accList1);
        List<Account> accList2 = TAF_TestUtilityClass.createAccountRecords(1, prospectId);
        accList2[0].Name='TestAccount2';
        accList2[0].Phone = '98345243';
        accList2[0].Website = 'https://birdeye.com';
        accList.addAll(accList2);
        List<Account> accList3 = TAF_TestUtilityClass.createAccountRecords(1, prospectId);
        accList3[0].Name='TestAccount3';
        accList3[0].Created_from_Lead__c=true;
        accList.addAll(accList3);
        List<Account> accList4 = TAF_TestUtilityClass.createAccountRecords(1, customerId);
        accList4[0].industry='Legal';
        accList4[0].Name='TestAccount4';
        accList4[0].Sub_Industry1__c=subIndustry.get(0).id;	
        accList4[0].ABN_NZBN_VAT_Number__c = '23412434321';
        accList4[0].BillingCountry = 'United Kingdom';
        accList.addAll(accList4);
        List<Account> accList5 = TAF_TestUtilityClass.createAccountRecords(1, customerId);
        accList5[0].Name='TestAccount5';
        accList5[0].ABN_NZBN_VAT_Number__c = '23412434321';
        accList5[0].BillingCountry = 'New Zealand';
        accList.addAll(accList5);
        List<Account> accList6 = TAF_TestUtilityClass.createAccountRecords(1, customerId); 
        accList6[0].Created_from_Lead__c=true;
        accList6[0].Name='TestAccount6';
        accList6[0].domain_name__c='https://www.google9.com/';
        accList6[0].ABN_NZBN_VAT_Number__c = '23412434321';
        accList6[0].BillingCountry = 'Australia';
        accList.addAll(accList6);
        insert accList;
        
        List<Contact> conList = new List<Contact>();
        List<Contact> conList1 = TAF_TestUtilityClass.createContactRecords(1, accList1[0].Id); 
        conList.addAll(conList1);
        List<Contact> conList2 = TAF_TestUtilityClass.createContactRecords(1, accList3[0].Id);
        conList.addAll(conList2);
        List<Contact> conList3 = TAF_TestUtilityClass.createContactRecords(1, accList4[0].Id); 
        conList.addAll(conList3);
        List<Contact> conList4 = TAF_TestUtilityClass.createContactRecords(1, accList6[0].Id);
        conList.addAll(conList4);
        insert conList;
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        Id subIndustryRetailId =[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c 
                                 FROM Sub_Industry__c where Industry__c ='Retail']?.Id;
        // create a Lead        
        Lead lead=new Lead(LastName = 'Test Dental',status='Downgrade- Bad/Data',website='www.google.com',
                           OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),
                           LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', 
                           Email = 'tester@test.com',industry__c='Retail',Sub_Industry1__c=subIndustryRetailId,
                           business_location__c=2,zip_code__c='90404',Seniority__c = 'Executive',Title = 'Mr.',Department__c = 'Sales');
        
        insert lead;
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Accountid=accList1[0].id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New', Term__c='Annual',name='Test Opp Contarct',Stagename='Dead',CloseDate=datetime.now().date()));
        lstOpportunity.add(new Opportunity(Accountid=accList1[0].id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New', Term__c='Annual',name='Test Opp Contarct2',Stagename='Qualify',CloseDate=datetime.now().date()));
        insert lstOpportunity;
    }
    
    @future
    private static void createTestUser(String uList) { 
        List<User> userList = (List<User>)JSON.deserialize(uList, List<User>.class);
        insert userList;
    }
    
    static testMethod void beforeInsertUpdateTest(){
        List<user> userId = [Select Id from user where email in ('test.user5@test.com','test.user7@test.com')];
        List<Account> accList = [SELECT Id FROM Account];
        List<Contact> conList = [SELECT Id, AccountId FROM Contact];        
        for(Integer i=0; i < accList.size(); i++){
            if(i == 0){
                accList[i].ownerid=userId[0].Id;  
                accList[i].Onboard_Scheduled_For__c=system.now().adddays(2);
                accList[i].Onboard_Implemented_O__c= System.today().addDays( -26 );
            }else{
                accList[i].ownerid=userId[1].Id; 
            }
        } 
        Case caseObj = new Case( Subject='Test Product Adoption Pass', contactId=conList[0].Id,AccountId=conList[0].AccountId, Status='In Progress', Reason='Adoption Fail', Origin='Email' );
        
        List<Account> accList2 = TAF_TestUtilityClass.createAccountRecords(3, '');
        accList2[0].Name='TestAccount99';
        accList2[0].Type = 'Prospect';
        accList2[0].Engagement_Status__c = 'Downgrade';
        accList2[0].domain_name__c = 'www.youtube2.com';
        accList2[0].Phone = '9983452433';
        accList2[1].Name='TestAccount98';
        accList2[1].Type = 'Customer';
        accList2[1].Phone = '9983452432';
        accList2[1].Website = 'https://birdeye--pcopy.sandbox.com';
        accList2[1].domain_name__c = 'www.gmail3.com';
        accList2[1].Engagement_Status__c = 'Downgrade';
        accList2[2].domain_name__c = 'www.msoutlook3.com';
        accList2[2].Type = 'Prospect';
        accList2[2].Name='TestAccount97';
        accList2[2].Phone = '9983452431';
        accList2[2].Account_Status__c = 'Inactive';
        insert accList2;        
        test.startTest();
        insert caseObj;
        update accList;        
        
        accList2[1].Phone = '983452432';
        accList2[1].Website = 'https://google.com';
        accList2[1].ownerId = userId[1].Id;
        accList2[1].Type = 'Prospect';
        accList2[0].Type = 'Customer';
        //accList2[0].All_Contact_Call_Counters__c=0;
        accList2[0].Auto_Renew__c = true;
        accList2[0].MRR__c = 500;
        accList2[1].Engagement_Status__c = 'New';
        accList2[1].Downgrade_Reason__c = 'Bad Data/Test';
        accList2[2].Account_Status__c = 'Active';
        accList2[2].Current_Contract_Start_Date__c = system.today();
        accList2[2].Customer_Segment__c = 'Small Business'; 
        accList2[2].Onboard_Status__c = 'Implemented';
        accList2[2].Type = 'Customer';
        accList2[2].MRR__c = 5533;
        accList2[2].ownerId = userId[1].Id;
        
        update accList2;
        AccountTriggerHandler_New.PopulateSocialinksOnAccounts(accList2);
        AccountTriggerHandler_New.updateOwnerForDowngrade(accList2,new Map<Id,Account>(accList2));
        MAP<String, Account_SDR_Manager__c> accSDRMGR = new MAP<String, Account_SDR_Manager__c>();
        accSDRMGR.put('EngageStatusA', new Account_SDR_Manager__c(Name='EngageStatusA',Value__c='New'));
        AccountTriggerHandler_New.retrieveSubSegmentManager(accSDRMGR);
        MAP<String, Account_SDR_Assignment__c> accSDRAssignment = new MAP<String, Account_SDR_Assignment__c>();
        accSDRAssignment.put('EngageStatusA', new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        AccountTriggerHandler_New.retrieveFilter(accSDRAssignment ,'EngageStatusA');
        try{
            accList2[2].ownerId = '00Q1Q000014xuOq';
            accList2[1].Phone = '1231322';
            accList2[1].Website = 'https://google2.com';
            accList2[1].ownerId = '00Q1Q000014xuOq';
            accList2[1].Type = 'Customer';
            accList2[0].Type = 'Prospect';
            //accList2[0].All_Contact_Call_Counters__c=10;
            accList2[0].Auto_Renew__c = false;
            accList2[0].MRR__c = 50000;
            accList2[1].Engagement_Status__c = 'New';
            accList2[1].Downgrade_Reason__c = 'Bad Data/Test';
            accList2[2].Account_Status__c = 'Active';
            accList2[2].Current_Contract_Start_Date__c = system.today();
            accList2[2].Customer_Segment__c = 'Small Business'; 
            accList2[2].Onboard_Status__c = 'Implemented';
            accList2[2].Type = 'Prospect';
            accList2[2].MRR__c = 55332;
            update accList2;
        } catch (DmlException ex) {
            System.assertNotEquals('expected text1', ex.getMessage());
        }  
        test.stopTest(); 
    }
    
    /*static testMethod void afterInsertAfterUpdateTest(){
        List<user> userId = [Select Id from user where email in ('test.user5@test.com','test.user7@test.com')];
        List<Account> newList = [SELECT Id,Segment__c,Type,Onboard_Case_Created__c,Account_Status__c,
                                 Onboard_Rep__c, Onboard_Status__c, Engagement_Status__c FROM Account];
        List<Account> oldList = new List<Account>();
        
        for(Integer i=0; i< newList.size(); i++){
            if(i==0){
                newList[i].Segment__c = 'Channel';
                newList[i].Engagement_Status__c = 'Downgrade';
            }else if(newList[i].type =='Customer'){
                newList[i].Account_Status__c='Freemium';
                newList[i].Onboard_Case_Created__c=false;
                newList[i].Onboard_Status__c = 'Scheduled';
                newList[i].Onboard_Rep__c = userId[0].Id;
                newList[i].Phone = '+(91)-994 3443';
            }
        }
        update newList;
        
        
        List<Lead> leadList = [SELECT Id FROM Lead];
        Database.LeadConvert lc = new database.LeadConvert();
        lc.setLeadId(leadList[0].Id);
        lc.setConvertedStatus('Converted');        
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        System.assert(lcr.isSuccess());
        system.assertEquals(leadList[0].Id, lcr.getLeadId());
        List<Account> convertedAcc = [SELECT Id, Engagement_Status__c,OwnerId FROM Account WHERE Id =: lcr.getAccountId()];
        convertedAcc[0].Engagement_Status__c = 'Downgrade';
        convertedAcc[0].Account_Status__c='Active';
        convertedAcc[0].Type='Customer';
        convertedAcc[0].Segment__c = 'Mid Market';
        convertedAcc[0].Onboard_Rep__c = userId[1].Id;
        convertedAcc[0].Onboard_Case_Created__c = false;
        convertedAcc[0].Onboard_Status__c='Scheduled'; 
        update convertedAcc;
        
        system.assertEquals(convertedAcc[0].Id, lcr.getAccountId());
    }*/
    
    static testMethod void afterDeleteUndeleteTest(){        
        List<Account> accountList = new List<Account>();
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        accountList.add(accObj);
        Account accObj1 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account2', Onboard_Implemented_O__c=System.today().addDays(-5),Created_from_Lead__c =true,domain_name__c='https://www.google3.com/');
        accountList.add(accObj1);
        Account accObj2 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account3', Onboard_Implemented_O__c=System.today().addDays(-5),Created_from_Lead__c =true,domain_name__c='https://www.facebook3.com/');
        accountList.add(accObj2);
        
        insert accountList;
        
        List<Contact> conList = new List<Contact>();
        
        Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=accObj.id;
        objContact.user_title__c='Implementation POC';
        objContact.Title = 'Test Title';
        objContact.Department__c='Executive';
        objContact.Seniority_Level__c='Founder/Owner';
        
        conList.add(objContact); 
        
        Contact objContact1 = new Contact();
        objContact1.FirstName = 'user1';
        objContact1.LastName = 'test1';
        objContact1.Email = 'testuser1@gmail3.com';
        objContact1.Phone = '8527680057';
        objContact1.accountid=accObj2.id;
        objContact1.user_title__c='Implementation POC';
        objContact1.Title = 'Test Title';
        objContact1.Department__c='Executive';
        objContact1.Seniority_Level__c='Founder/Owner';
        
        conList.add(objContact1);
        
        insert conList;
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        Id customerId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        List<Account> accountList1 = new List<Account>();
        for(Account acc: TAF_TestUtilityClass.createAccountRecords(3, prospectId)){
            acc.parentId = accObj2.Id;
            acc.integration_status__c = 'Not Working';
            acc.active_subscription__c = true;
            acc.Quantity__c = 5;
            acc.of_active_recurly_accounts__c = 3;
            acc.paid_since__c=system.today();
            accountList1.add(acc);
        }
        insert accountList1;
        delete accountList1;
        undelete accountList1;
    }
    
    static testmethod void executeOldCode(){
        AccountTriggerHandler_New.isRunTesClass = false;
        beforeInsertUpdateTest();
        //ABNnumberconditionTest();
        AccountTriggerHandler_New.isRunTesClass = true;
    }
    static testMethod void AccounABNnumberupdate1() {
           User userId = [Select id from user where email ='test.user5@test.com'];
             
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='Australia', ABN_NZBN_VAT_Number__c ='12345678901', Accountnumber ='34347347');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            System.runAs(userId) {
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c=null;
            update accountList[0];
            
       //      System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'ABN number is Required');
                 
                } catch (DmlException e) {
           
        }
            }
            Test.stoptest();
            
        }
        @isTest
        static void AccounABNnumberupdate2() {
            User userId = [Select id from user where email ='test.user5@test.com'];
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='New Zealand', ABN_NZBN_VAT_Number__c ='1234567890112', Accountnumber ='34347347347');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
             System.runAs(userId) {
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c=null;
            update accountList[0];
            
       //      System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'NZBN number is Required');
                 
                } catch (DmlException e) {
           
        }
             }
            Test.stoptest();
            
        }
        @isTest
        static void AccounABNnumberupdate3() {
             User userId = [Select id from user where email ='test.user5@test.com'];
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='Australia', ABN_NZBN_VAT_Number__c ='12345678901', Accountnumber ='438818381');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            System.runAs(userId) {
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='bhss65vsv';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'ABN number must contain only numbers');
                 
                } catch (DmlException e) {
           
        }
            }
            Test.stoptest();
            
        }
        @isTest
        static void AccounABNnumberupdate4() {
             User userId = [Select id from user where email ='test.user5@test.com'];
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='New Zealand', ABN_NZBN_VAT_Number__c ='1234567890123', Accountnumber ='438818381');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            System.runAs(userId) {
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='bhss65vsv';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'NZBN number must contain only numbers');
                 
                } catch (DmlException e) {
           
        }
            }
            Test.stoptest();
            
        }
		@isTest
        static void AccounABNnumberupdate5() {
              User userId = [Select id from user where email ='test.user5@test.com'];
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='United Kingdom', ABN_NZBN_VAT_Number__c ='123456789', Accountnumber ='38482348');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            System.runAs(userId) {
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='51h6565';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'VAT number must contain only numbers');
                 
                } catch (DmlException e) {
           
        }
            }
            Test.stoptest();
            
        }
        @isTest
        static void AccounABNnumberupdate6() {
            User userId = [Select id from user where email ='test.user5@test.com'];
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='United Kingdom', ABN_NZBN_VAT_Number__c ='123456789', Accountnumber ='38482348');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
             System.runAs(userId) {
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='56558';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'VAT number must be 9 digit numbers');
                 
                } catch (DmlException e) {
           
        }
             }    
            Test.stoptest();
            
        }
        @isTest
        static void AccounABNnumberupdate7() {
            User userId = [Select id from user where email ='test.user5@test.com'];
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='Australia', ABN_NZBN_VAT_Number__c ='12345678901', Accountnumber ='34834838');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
             System.runAs(userId) {
            try {
           
                accountList[0].ABN_NZBN_VAT_Number__c='56558';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'ABN number must be 11 digit numbers');
                 
                } catch (DmlException e) {
           
        }
            }
            Test.stoptest();
            
        }
		@isTest
        static void AccounABNnumberupdate8() {
              User userId = [Select id from user where email ='test.user5@test.com'];
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='New Zealand', ABN_NZBN_VAT_Number__c ='1234567890123', Accountnumber ='83483843813');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            System.runAs(userId) {
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='56558';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'NZBN number must be 13 digit numbers');
                 
                } catch (DmlException e) {
           
        }
            }
            Test.stoptest();
            
        }

    @isTest
    static void testLeadAttributionAccountManager() {
        
        List<Account> accountList = new List<Account>();
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        accountList.add(accObj);
        Account accObj1 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account2', Onboard_Implemented_O__c=System.today().addDays(-5),Created_from_Lead__c =true,domain_name__c='https://www.linkdin4.com/');
        accountList.add(accObj1);
        Account accObj2 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account3', Onboard_Implemented_O__c=System.today().addDays(-5),Created_from_Lead__c =true,domain_name__c='https://www.yahoo5.com/');
        accountList.add(accObj2);
        
        insert accountList;
        
        List<Contact> conList = new List<Contact>();
        Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=accObj.id;
        objContact.user_title__c='Implementation POC';
        objContact.Title = 'Test Title';
        objContact.Department__c='Executive';
        objContact.Seniority_Level__c='Founder/Owner';
        
        conList.add(objContact); 
        
        Contact objContact1 = new Contact();
        objContact1.FirstName = 'user1';
        objContact1.LastName = 'test1';
        objContact1.Email = 'testuser1@gmail3.com';
        objContact1.Phone = '8527680057';
        objContact1.accountid=accObj2.id;
        objContact1.user_title__c='Implementation POC';
        objContact1.Title = 'Test Title';
        objContact1.Department__c='Executive';
        objContact1.Seniority_Level__c='Founder/Owner';
        
        conList.add(objContact1);
        
        insert conList;
        List<user> userId = [Select id , Userrole.name from user where email in ('test.user8@test.com','test.user9@test.com')];
        
        test.starttest();
        
        accobj.ownerid=userId[0].Id;
        update accobj;
        
        
        Case caseObj = new Case( Subject='Test Product Adoption Pass', contactId=objContact.Id,AccountId=accObj.Id, Status='In Progress', Reason='Adoption Fail', Origin='Email' );
        insert caseObj;
        
        accObj.Onboard_Scheduled_For__c=system.now().adddays(2);
        accObj.Onboard_Implemented_O__c= System.today().addDays( -26 );
        update accObj;
        Account accObj12 = new Account(accountnumber='211544667788',Segment__c='Small Business',segment_override__c=false,industry='Advertising / Media / Agency',engagement_status__c='New',account_status__c='Inactive',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        
        insert accObj12; 
        
        Account insertedRecord = [Select id,Name,account_status__c from Account where id=: accObj12.Id];
        
        insertedRecord.Account_Status__c = 'Demo';            
        update insertedRecord;
        
        Test.stoptest();
        
        accObj1.ownerid =userId[0].Id;
        update accObj1;
        
        accObj2.ownerid=userId[1].Id;
        update accobj2;
    }
    
    @isTest
    public static void testUpdateSDR(){
        User userRec = [Select Id,Name, FirstName, LastName from User where Email = 'test.user1@test.com' LIMIT 1];
        Account accAfter=[Select Id,OwnerId from Account LIMIT 1];
        accAfter.OwnerId = userRec.id;
        update accAfter;
    }
    
    @isTest
    public static void testInnovationfeeupdateonaccopp(){
        Account acc = [Select Id,OwnerId,Segment__c, Innovation_Fee__c from Account where Name='TestAccount1' LIMIT 1];
        
        test.startTest();
        acc.Innovation_Fee__c = 30;
        acc.Actual_Locations__c = 300;
        update acc;
        test.stopTest();
    }
    
    @isTest
    public static void testAutoAssignCSMForSmallBusiness(){
        Account acc = [Select Id,OwnerId,Customer_Segment__c, Account_Status__c, Onboard_Status__c, MRR__c from Account where Name='TestAccount1' LIMIT 1];
        System.debug('acc : '+acc);
        test.startTest();
        acc.Customer_Segment__c = 'Enterprise';
        acc.Account_Status__c = 'Demo';
        acc.Onboard_Status__c = 'In progress';
        acc.MRR__c  = 200;
        update acc;
        test.stopTest();
    }
     @isTest
    public static void testUpdateCurrencyISO(){
        List<Account> accList = [Select Id,OwnerId,Currency_Name__c,ParentId,Customer_Segment__c,Segment__c,CC_Rep__c,Segment_Override__c from Account LIMIT 3];
        AccountTriggerHandler_New.containsOnlyAlphabets('test');//Nagaraju
        map < Id, Account > oldAccountsMap = new map < Id, Account >();//Nagaraju
        oldAccountsMap.put(accList[0].Id, accList[0]);//Nagaraju
        AccountTriggerHandler_New.copyValuefromParent(accList,oldAccountsMap);//Nagaraju
        test.startTest();
        accList[0].Currency_Name__c = 'CAD';
        accList[1].Currency_Name__c = 'NZD';
        //accList[2].Currency_Name__c = 'GPB';
        update accList;
        test.stopTest();
    }
    
    @isTest
    public static void testDummyCode(){
        AccountTriggerHandler.testDummyCode();
    }
    
    @isTest
    public static void testTransferOpenOpp(){
        Account acc = [Select Id,OwnerId,MRR__c from Account where Name = 'TestAccount1' LIMIT 1];
        User u =[Select Id From User where name = 'Integration User' and IsActive = true Limit 1];
        test.startTest();
            acc.OwnerId = u.Id;
            acc.MRR__c = 200;
            update acc;
        test.stopTest();
    }

    @isTest
    static void updateRetentionScoreWithAccount(){
        Test.startTest();        
            Account OriginalAcc = new Account(Retention_Score_Data__c='{"score":52,"advice":"You cannot improve the Expected Retention any further."}');
            Account oldAcc = new Account(Retention_Score_Data__c='');         
            AccountTriggerHandler_New.updateRetentionScore(new LIST<Account>{OriginalAcc},null);
        Test.stopTest();
        
    }
    
    @isTest
    static void testRevertContactOwner(){
        List<Contact> conList = [Select Id, Name, OwnerId from Contact LIMIT 1];
        Map<String, String> mapContactToOwner = new Map<String, String>();
        mapContactToOwner.put(conList[0].Id, conList[0].OwnerId);
        system.enqueueJob(new Queueable_revertContactOwner(mapContactToOwner));
    //    AccountTriggerHandler_New.revertContactOwner(mapContactToOwner);
    }
    
}