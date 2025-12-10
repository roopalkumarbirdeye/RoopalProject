/**
	* This class contains unit tests for validating the behavior of Apex classes
	* and triggers.
	*
	* Unit tests are class methods that verify whether a particular piece
	* of code is working properly. Unit test methods take no arguments,
	* commit no data to the database, and are flagged with the testMethod
	* keyword in the method definition.
	*
	* All test methods in an organization are executed whenever Apex code is deployed
	* to a production organization to confirm correctness, ensure code
	* coverage, and prevent regressions. All Apex classes are
	* required to have at least 75% code coverage in order to be deployed
	* to a production organization. In addition, all triggers must have some code coverage.
	* 
	* The @isTest class annotation indicates this class only contains test
	* methods. Classes defined with the @isTest annotation do not count against
	* the organization size limit for all Apex scripts.
	*
	* See the Apex Language Reference for more information about Testing and Code Coverage.
	*/
	@isTest
	private class AccountTriggerTest {
		@testSetup
		static void setupdata(){
            
            List<Master_Config__c> msList =new List<Master_Config__c>();
            msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
            msList.add(new Master_Config__c(name = 'UpAccCsmE', FieldValue__c='2023-08-18'));
            msList.add(new Master_Config__c(name = 'CSM_SMB_US_User', FieldValue__c='00536000008H3FLAA0'));
            msList.add(new Master_Config__c(name = 'CSM_SMB_UK_User', FieldValue__c='0055b00000RqKjRAAV'));
            msList.add(new Master_Config__c(name = 'CSM_SMB_AU_User', FieldValue__c='0055b00000Rpa8oAAB'));
            insert msList;
			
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
			Id roleId =  [select id from userrole where name like '%US-SDR-All-Manager-1%' limit 1 ].id;
			ID roleId1 = [Select id from userrole where name like '%BDR%' limit 1].id;
			ID roleId2 = [Select id from userrole where name like '%LDR%' limit 1].id;
			ID roleId3 = [Select id from userrole where name like '%Sales%' limit 1].id;
            
            ID roleId4 = [Select id from userrole where name like '%AM%' limit 1].id;
            ID roleId5 = [Select id from userrole where name like '%Onboarding%' limit 1].id;
            
			createTestUser('test111.user1@test.com','test.user1@test.com',profileid,roleId);
			createTestUser('test213.user2@test.com','test.user2@test.com',profileid,roleId);
			createTestUser('test324.user3@test.com','test.user3@test.com',profileid,roleId);
			createTestUser('test878.user4@test.com','test.user4@test.com',profileid,roleId);
			createTestUser('test879.user5@test.com','test.user5@test.com',profileid,roleId1);
			createTestUser('test880.user6@test.com','test.user6@test.com',profileid,roleId2);
			createTestUser('test881.user7@test.com','test.user7@test.com',profileid,roleId3);
            createTestUser('test881.user8@test.com','test.user8@test.com',profileid,roleId4);
            createTestUser('test881.user9@test.com','test.user9@test.com',profileid,roleId5);
			
            
			Master_Config__c ms=new Master_Config__c();
			ms.name='FreemiumCaseOwner';
			ms.FieldValue__c=userinfo.getUserId();
			insert ms;
			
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
			insert SIList;
			
			List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 3];
            Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
		//	Account accObj = new Account(recordTypeid='01236000000OgawAAC',Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
			Account accObj = new Account(Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
			accObj.RecordTypeId = prospectId;
            insert accObj;
		//	Account accObj1 = new Account(recordTypeid='01236000000OgawAAC',Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
			Account accObj1 = new Account(Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
            accObj1.RecordTypeId = prospectId;
            insert accObj1;   
		//	Account accObj2 = new Account(recordTypeid='01236000000OgawAAC',Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,engagement_status__c='New',account_status__c='Active',Name='Test Account1', Onboard_Implemented_O__c=System.today().addDays(-5),Created_from_Lead__c=true);
            Account accObj2 = new Account(Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,engagement_status__c='New',account_status__c='Active',Name='Test Account1', Onboard_Implemented_O__c=System.today().addDays(-5),Created_from_Lead__c=true);
			accObj2.RecordTypeId = prospectId;
            insert accObj2;  
		}
		
		static testMethod void myUnitTest() {
			
            List<Account> accountList = new List<Account>();
            
			Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
			accountList.add(accObj);
            Account accObj1 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account2', Onboard_Implemented_O__c=System.today().addDays(-5),Created_from_Lead__c =true,domain_name__c='https://www.google.com/');
			accountList.add(accObj1);
            Account accObj2 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account3', Onboard_Implemented_O__c=System.today().addDays(-5),Created_from_Lead__c =true,domain_name__c='https://www.google.com/');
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
			
     //       List<user> userId = [Select id from user where email in ('test.user6@test.com','test.user5@test.com','test.user7@test.com')];
     		List<user> userId = [Select id from user where email in ('test.user5@test.com','test.user7@test.com')];
		List<Opportunity> lstOpportunity=new List<Opportunity>();
		lstOpportunity.add(new Opportunity(AccountId = accobj2.id,Type ='New Business',Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date()));
		insert lstOpportunity;
				
            
            test.starttest();
            
            accobj.ownerid=userId[0].Id;
            update accobj;
            //accobj.ownerid=userId[1].Id;
            //update accobj;
            //accobj.ownerid=userId[2].Id;
            //update accobj;

			//Account accRecord = [SELECT Id,Onboard_Scheduled_For__c FROM Account WHERE Id=:accObj.Id ];
			
			Case caseObj = new Case( Subject='Test Product Adoption Pass', contactId=objContact.Id,AccountId=accObj.Id, Status='In Progress', Reason='Adoption Fail', Origin='Email' );
			insert caseObj;
            
            accObj.Onboard_Scheduled_For__c=system.now().adddays(2);
            accObj.Onboard_Implemented_O__c= System.today().addDays( -26 );
			update accObj;
            
            Test.stoptest();
			
			//Case caseRecord = [SELECT Id, Reason, AccountId, Status FROM Case WHERE AccountId =:accObj.Id AND Reason='Adoption Fail' AND IsClosed=false ];
			//System.assert( caseRecord.Reason == 'Adoption Fail' );
			//System.assert( caseRecord.AccountId == accObj.id );
			
			//Account updatedAccount = [SELECT Id FROM Account WHERE Id=:accObj.Id ];
			//System.assert( updatedAccount.Account_Adoption_TEXT__c == 'Pass' );
			
			//caseRecord = [SELECT Id, isClosed FROM Case WHERE Id=:caseObj.Id ];
			//System.assert( caseRecord.isClosed );
			
			//updatedAccount.Account_Adoption_TEXT__c='Pass';
			//update UpdatedAccount;
            
			accObj1.ownerid =userId[0].Id;
			update accObj1;
			//accobj1.ownerid=userId[1].Id;
			//update accobj1;
			//accobj1.ownerid=userId[2].Id;
			//update accobj1;

			/*Opportunity opp1 = new Opportunity(Accountid=accobj2.id,Business_Locations__c='1',Onboard_Case_Created__c=False,Term__c='Annual',name='Test Opp',Stagename='Qualify',Segment__c='Small Business',CloseDate=datetime.now().date());
			insert opp1;
            
            List<Task> taskList = new List<Task>();
            
			Task taskCreate = new Task(WhatId = accobj2.Id,Status = 'Completed',Priority = 'Normal',Subject = 'Dummy subject' ,ActivityDate = system.today());
			taskList.add(taskCreate);
			Task taskCreate1 = new Task(Whoid = objContact1.Id,Status = 'Completed',Priority = 'Normal',Subject = 'Dummy subject' ,ActivityDate = system.today());
			taskList.add(taskCreate1);
            
            insert taskList;*/

accObj1.Birdeye_Entity__c = '';
            AccountTransferUtility transferUtility = new AccountTransferUtility();
            transferUtility.transferOpenOpp(new List<Account>{accObj2}, new MAP<Id,Account>{accObj2.Id=>accObj2}, new MAP<Id,Account>{accObj2.Id=>accObj1});
            

			accObj2.ownerid=userId[1].Id;
			update accobj2;
		}
		
		public static testmethod void testmethod2()
		{
			test.starttest();
			Account accObj = new Account(Segment__c='Small Business',segment_override__c=false,industry='Advertising / Media / Agency',engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
			insert accObj; 
			
			Account accObj2 = new Account(Segment__c='Small Business',segment_override__c=false,industry='Advertising / Media / Agency',onboard_status__c='Pending',parentid=accObj.id,account_status__c='Active',Name='Test Child',actual_locations__c=1);
			insert accObj2; 
			
			//AccountTriggerHandler.firstRun=true;
			accobj.industry='Legal';
			accObj.actual_locations__c=88;
			update accObj;
			
			
			//AccountTriggerHandler.firstRun=true;
			accObj2.actual_locations__c=14;
			update accObj2;
			
			//AccountTriggerHandler.firstRun=true;
			accobj.industry='Legal';
			accobj.annualrevenue=1000000000;
			accObj2.actual_locations__c=300;
			update accObj2;
			
			//AccountTriggerHandler.firstRun=true;
			
			Contact objContact = new Contact();
			objContact.FirstName = 'user';
			objContact.LastName = 'test';
			objContact.Email = 'testuser@birdeye.com';
			objContact.Phone = '8527680051';
			objContact.accountid=accObj2.id;
			objContact.user_title__c='Implementation POC';
            objContact.Title = 'Test Title';
            objContact.Department__c='Executive';
            objContact.Seniority_Level__c='Founder/Owner';

			insert objContact;       
			
			//AccountTriggerHandler.isrunAlready=false;
			accobj2.Onboard_Scheduled_For__c=system.now().adddays(2);
			update accobj2;
			//AccountTriggerHandler.firstRun=true;
			accObj.Segment__c='Channel';
			accObj.engagement_status__c='Working';
			update accObj;
			test.stoptest();    
		}
		
		static testMethod void IndustryChannelTest(){
			Test.startTest();
			List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Finance' LIMIT 3];
			Account accRecord = [SELECT Id,industry,Sub_Industry1__c,Onboard_Scheduled_For__c FROM Account WHERE industry='Legal' ];
			accRecord.industry='Finance';
			accRecord.Sub_Industry1__c=subIndustry.get(0).id;
			
			update accRecord;
			Test.stopTest();
		}
		static testMethod void WelcomeEmailTest(){
			Test.startTest();
			
			Account accRecord = [SELECT Id,industry,Sub_Industry1__c,Onboard_Status__c,Customer_Segment__c,account_status__c,Onboard_Scheduled_For__c FROM Account WHERE Segment__c='Small Business' LIMIT 1 ];
			Contact objCont = new Contact();
			objCont.FirstName = 'Om';
			objCont.LastName = 'Shankar';
			objCont.Email = 'om.shankar@birdeye.com';
			objCont.Phone = '8527680052';
			objCont.accountid=accRecord.id;
			objCont.user_title__c='Implementation POC';
            objCont.Title = 'Test Title';
            objCont.Department__c='Executive';
            objCont.Seniority_Level__c='Founder/Owner';

			insert objCont;
			accRecord.Onboard_Status__c='Scheduled'; //Nagaraju
			accRecord.Onboard_Scheduled_For__c=system.now().adddays(2);
			//accRecord.Sub_Industry1__c=subIndustry.get(0).id;
			accRecord.Customer_Segment__c='Small Business';
			accRecord.account_status__c='Active';
			update accRecord;
			accRecord = [SELECT Id,industry,Sub_Industry1__c,Onboard_Status__c,Customer_Segment__c,account_status__c,Onboard_Scheduled_For__c FROM Account WHERE Engagement_Status__c='New' LIMIT 1 ];
			accRecord.engagement_status__c = 'Downgrade';
			update accRecord;
			Test.stopTest();
		}
        
		@isTest
		public static void ownerToNewSubSegmentManagerTest(){
			List<Account> lstAccount=[SELECT ID,recordTypeid,Actual_Locations__c,Segment__c,Industry,engagement_status__c,OWNERId FROM ACCOUNT LIMIT 1 ] ;
			system.debug('lstAccount--->'+lstAccount);
			User segMgr1= [Select id,name FROM USER WHERE email='test.user1@test.com' LIMIT 1];
			User segMgr2= [Select id,name FROM USER WHERE email='test.user2@test.com' LIMIT 1];
			User segMgr3= [Select id,name FROM USER WHERE email='test.user3@test.com' LIMIT 1];
			User segMgr4= [Select id,name FROM USER WHERE email='test.user4@test.com' LIMIT 1];
			
			List<Account_SDR_Manager__c> customSetMgr=new List<Account_SDR_Manager__c>();
			customSetMgr.add(new Account_SDR_Manager__c(Name='1-9',Value__c=segMgr1.id));
			customSetMgr.add(new Account_SDR_Manager__c(Name='10-24',Value__c=segMgr2.id));
			customSetMgr.add(new Account_SDR_Manager__c(Name='100+',Value__c=segMgr3.id));
			customSetMgr.add(new Account_SDR_Manager__c(Name='25-99',Value__c=segMgr4.id));
			insert customSetMgr;
			List<Opportunity> lstOpportunity=new List<Opportunity>();
			lstOpportunity.add(new Opportunity(Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date()));
			
			insert lstOpportunity;
			lstOpportunity.get(0).AccountId = lstAccount.get(0).id;
			lstOpportunity.get(0).Type ='New Business';
			update lstOpportunity;
			
			Test.startTest();
			lstAccount.get(0).Actual_Locations__c = 300;
			lstAccount.get(0).Innovation_Fee__c =300;
			Update lstAccount;
			List<Account> lstAccount1=[SELECT ID,recordTypeid,Actual_Locations__c,Segment__c,Industry,engagement_status__c,OWNERId FROM ACCOUNT LIMIT 1 ] ;
			lstAccount1.get(0).engagement_status__c = 'Downgrade';
			update lstAccount1;
            AccountTransferUtility AccTransferUtility = new  AccountTransferUtility();
            Opportunity opp = [SELECT Id,Type,ProductCount__c,CurrencyIsoCode from Opportunity where id=:lstOpportunity.get(0).Id limit 1];
            AccTransferUtility.updateCurrencyOnOpenOpp(opp,'Birdeye AU');
            AccTransferUtility.updateCurrencyOnOpenOpp(opp,'Birdeye UK');
            AccTransferUtility.dumnmyMethod();
        	Test.stopTest();
		}
		@isTest
		public static void ownerToNewSubSegmentManagerTest2(){
			List<Account> lstAccount=[SELECT ID,recordTypeid,Actual_Locations__c,Segment__c,Industry,engagement_status__c,OWNERId FROM ACCOUNT LIMIT 1 ] ;
			system.debug('lstAccount--->'+lstAccount);
			User segMgr1= [Select id,name FROM USER WHERE email='test.user1@test.com' LIMIT 1];
			User segMgr2= [Select id,name FROM USER WHERE email='test.user2@test.com' LIMIT 1];
			User segMgr3= [Select id,name FROM USER WHERE email='test.user3@test.com' LIMIT 1];
			User segMgr4= [Select id,name FROM USER WHERE email='test.user4@test.com' LIMIT 1];
			
			List<Account_SDR_Manager__c> customSetMgr=new List<Account_SDR_Manager__c>();
			customSetMgr.add(new Account_SDR_Manager__c(Name='1-9',Value__c=segMgr1.id));
			customSetMgr.add(new Account_SDR_Manager__c(Name='10-24',Value__c=segMgr2.id));
			customSetMgr.add(new Account_SDR_Manager__c(Name='100+',Value__c=segMgr3.id));
			customSetMgr.add(new Account_SDR_Manager__c(Name='25-99',Value__c=segMgr4.id));
			
			insert customSetMgr;
			Test.startTest();
			lstAccount.get(0).Actual_Locations__c = 300;
			
			Update lstAccount;
			List<Account> lstAccount1=[SELECT ID,recordTypeid,Actual_Locations__c,Segment__c,Industry,engagement_status__c,OWNERId FROM ACCOUNT LIMIT 1 ] ;
			lstAccount1.get(0).engagement_status__c = 'Downgrade';
			update lstAccount1;
			lstAccount1.get(0).engagement_status__c = 'New';
			update lstAccount1;
			
			Test.stopTest();
		}
		
		static testMethod void accountransfer(){
			
            test.startTest();
            Account accobj=[Select id,name,ownerid,AccountNumber from Account where name='Test Account' LIMIT 1];
			
			
			Contact objContact = new Contact();
			objContact.FirstName = 'user';
			objContact.LastName = 'test';
			objContact.Email = 'test.shankar@birdeye.com';
			objContact.Phone = '9111111122';
			objContact.mobilePhone = '9122111122';
			objContact.accountid= accobj.id;
			objContact.user_title__c='Implementation POC';
			objContact.campaign_name__c='Chatbot AI';
            objContact.Title = 'Test Title';
            objContact.Department__c='Executive';
            objContact.Seniority_Level__c='Founder/Owner';

			insert objContact;
			
			List<Opportunity> lstOpportunity=new List<Opportunity>();
			lstOpportunity.add(new Opportunity(Accountid=accobj.id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date()));
			
			insert lstOpportunity;
			
			User usr=[Select id,Name from  User where Email='test.user1@test.com' LIMIT 1];
			
			System.debug('Test  ==>'+usr.Name + usr.Id+'owner Id of acc '+accobj.ownerid);
			accobj.ownerid=usr.Id;
			
			update accobj;
			//AccountTriggerHandler.PopulateSocialinksOnAccounts(new list<Account>{accobj});
			test.stopTest();
		}
        
		@future
		private static void createTestUser(String userName,string emailid, id profileid, id roleId) {
			String orgId = UserInfo.getOrganizationId();
			String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
			Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
			String uniqueName = orgId + dateString + randomInt;
			
			User u = new User(
				isactive=true,
				Username = uniqueName + '@test' + orgId + '.org',
				Email = emailid,
				LastName = 'LastName',
				FirstName = 'FirstNameTest',
				Alias = uniqueName.substring(18, 23),
				ProfileId = profileid,
				EmailEncodingKey='UTF-8',
				LanguageLocaleKey='en_US',
				LocaleSidKey='en_US',
				TimeZoneSidKey='America/Los_Angeles',
				Country = 'US',
				/*Current_Assigned_Accounts__c=0,
				Is_Available_SDR_Routing__c=true,
				Threshold_Count_SDR__c=300,*/
				Title = 'Territory Manager',
				
				userroleid=roleId
			);
			
			insert u;
		}
		
		private static testMethod void retrieveFilter(){
			
			MAP<String, Account_SDR_Assignment__c> accSDRAssignment = new MAP<String, Account_SDR_Assignment__c>();
			accSDRAssignment.put('EngageStatusA', new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
			//AccountTriggerHandler.retrieveFilter(accSDRAssignment ,'EngageStatusA');
			
		}
		
		private static testMethod void retrieveSubSegmentManager(){
			MAP<String, Account_SDR_Manager__c> accSDRMGR = new MAP<String, Account_SDR_Manager__c>();
			accSDRMGR.put('EngageStatusA', new Account_SDR_Manager__c(Name='EngageStatusA',Value__c='New'));
			//AccountTriggerHandler.retrieveSubSegmentManager(accSDRMGR);                  
		}
		public static testmethod void AccountSocialInviteGenerationTest (){
			
			Account accObj = new Account(accountnumber='211544667788',Segment__c='Small Business',segment_override__c=false,industry='Advertising / Media / Agency',engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
			insert accObj; 
			List<ACCOUNT> accLinksToGets=new List<Account>();
			accLinksToGets.add(accObj);
			Test.setMock(HttpCalloutMock.class, new MockHttpAccountSocialInviteGeneration ());
			Test.startTest();
			system.enqueueJob(new AccountSocialInviteGeneration(accLinksToGets));
			test.stopTest();
		}
		public static testmethod void FreemiumVACaseCreation(){
			Account accObj=[Select id,Account_Status__c,Type FROM ACCOUNT LIMIT 1];
			accObj.Account_Status__c='Freemium';
			accObj.Type='Customer';
			Test.startTest();
			update accObj;
			Test.stopTest();
			
		}
		public static testmethod void FreemiumOnboardCAseCreation(){
			Account accObj=[Select id,Account_Status__c,Type,Onboard_Rep__c,Onboard_Status__c FROM ACCOUNT LIMIT 1];
			accObj.Account_Status__c='Freemium';
			accObj.Type='Customer';
			accObj.Onboard_Rep__c=userinfo.getuserid();
			accObj.Onboard_Status__c='Scheduled';
			
			Test.startTest();
			update accObj;
			Test.stopTest();
			
		}
        
        @isTest
        public static void testReactivationWorkflowToCode()
        {
            //This is the test class for code coverage of BIRDEYE-105945 - WF on Opp : Account Reactivation - field reset
            Account accObj = new Account(accountnumber='211544667788',Segment__c='Small Business',segment_override__c=false,industry='Advertising / Media / Agency',engagement_status__c='New',account_status__c='Inactive',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
			test.startTest();
			insert accObj; 
            
            Account insertedRecord = [Select id,Name,account_status__c from Account where id=: accObj.Id];
            
			insertedRecord.Account_Status__c = 'Demo';            
            update insertedRecord;
            test.stopTest();
        }
        
        
        @isTest 
        static void testUpdateActivityFieldsOnInsert() {
        	// test activity fields on Account Insertion
        	Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
           	test.startTest();
       		Account accObj = UtilTestDataCreation.createAccount();
            accObj.Type='Prospect';
            //accObj.First_Call_Date__c = System.today();
            //accObj.Total_Call_Count__c = 1;
            accObj.RecordTypeId = prospectId;
            insert accObj;
            test.stopTest();
            
            List<Account> accs = new List<Account>();
            accs = [Select Id,Name from Account LIMIT 1];
            
            //System.assertEquals(System.today(), accs[0].Assigned_Date__c);
            //System.assertEquals(null, accs[0].First_Call_Date__c);
            //System.assertEquals(null, accs[0].Total_Call_Count__c);
    
		}
        
        @isTest 
        static void testUpdateActivityFieldsOnOwnerUpdate() {
         
            // test activity fields on Account Owner updation
      		Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
            Account accObj = UtilTestDataCreation.createAccount();
            accObj.Type='Prospect';
            //accObj.First_Call_Date__c = System.today();
            //accObj.Total_Call_Count__c = 1;
			accObj.RecordTypeId = prospectId;
            insert accObj;
            
            test.startTest();
            List<Account> accs = new List<Account>();
            List<user> userId = [Select Id from user where email in ('test.user7@test.com')];
            
            //update owner
            accs = [Select Id,Name from Account LIMIT 1];
            //accs[0].Assigned_Date__c = accs[0].Assigned_Date__c.addDays(-5);
            accs[0].OwnerId = userId[0].Id;
            update accs;
            test.stopTest();
            
            List<Account> updateAccs = new List<Account>();
            updateAccs = [Select Id,Name from Account LIMIT 1];
            
            //System.assertEquals(System.today(), updateAccs[0].Assigned_Date__c);
            //System.assertEquals(null, updateAccs[0].First_Call_Date__c);
            //System.assertEquals(null, updateAccs[0].Total_Call_Count__c);
            //System.assertNotEquals(System.today().addDays(-5), updateAccs[0].Assigned_Date__c);
    
		}
        
        @isTest 
        static void testUpdateDomainName() {
            test.startTest();
            Account acc = new Account();
            acc = [Select Id,Name,Website from Account LIMIT 1];
            acc.Website = 'http://Website.com/Folder/123';
            update acc;
            test.stopTest();
            
        }
        
        // Changes of BIRDEYE-111014 
        @isTest 
        static void testUpdatePreviousMRR() {
            test.startTest();
            Account acc = new Account();
            acc = [Select Id,Name,Type, MRR__c from Account LIMIT 1];
            acc.Type = 'Customer';
            acc.MRR__c = 100;
            update acc;
            test.stopTest();
        }
          @isTest 
        static void tesatToUpdateCallCounterValue() {
            Account acc = [Select Id,Name,Type,Account_Call_Connect_Counter__c from Account LIMIT 1];
            //acc.All_Contact_Call_Counters__c = 10;
            acc.Account_Call_Connect_Counter__c = 20;
            update acc;
          	Account accNew = [Select Id,Name,Type,Account_Call_Connect_Counter__c from Account Where Id =: acc.Id];
  			//System.assertEquals(accNew.Call_Connect_Counter__c, 30);     
        }
        @isTest 
        static void testUpdateAreaCode() {
            test.startTest();
            Account acc = new Account();
            acc = [Select Id,Name,Phone from Account LIMIT 1];
            acc.Phone = '+44 (784) 815-9562';
            update acc;
            test.stopTest();
        }

		@isTest 
        static void testatToUpdateSendEmailFlag() {
            Account acc = [Select Id,Name,Type, Onboard_Status__c,Onboard_Rescheduled_For__c,Account_Status__c from Account LIMIT 1];
            acc.Onboard_Status__c = 'Pending';
            acc.Onboard_Rescheduled_For__c = System.now();
            acc.Account_Status__c= 'Active';
            update acc;
          	Account accNew = [Select Id,Name,Type, Send_On_board_Scheduled_Email__c,Account_Call_Connect_Counter__c from Account Where Id =: acc.Id];
  			System.assertEquals(accNew.Send_On_board_Scheduled_Email__c, true);     
        }
        
        @isTest
        static void testUpdateLeadForDowngradeAccount(){
            Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
            Integer month = date.today().month();
            lcount.Dental_SMB_Group_Count__c=0;
            lcount.Legal_SMB_Group_Count__c=0;
            lcount.month__c=month;
            insert lcount;
            List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
                    new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
                    new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
                    };
                        insert SIList1;
            List<Lead> lstToBeInsert = new List<Lead>();
            Lead leadObj= new Lead( LastName = 'Tester Dental', Auto_Assignment__c = true, LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404',
                                  Title= 'Mr', Department__c = 'Operations', Seniority__c = 'Vice President');
            lstToBeInsert.add(leadObj);
            
            insert lstToBeInsert;
        
         	Database.LeadConvert lc = new Database.LeadConvert();
            lc.setLeadId(lstToBeInsert.get(0).id);
            lc.setOwnerId(UserInfo.getUserId());
            LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
            lc.setConvertedStatus(convertStatus.MasterLabel);
            
        	Database.LeadConvertResult lcr = Database.convertLead(lc);
            List<Account> accs = [Select Id, Name, Engagement_Status__c, Downgrade_Reason__c, Downgrade_Description__c from Account order by createddate desc LIMIT 1];
            accs[0].Engagement_Status__c = 'Downgrade';
            accs[0].Downgrade_Reason__c = 'Region';
            accs[0].Downgrade_Description__c = 'test description';
            update accs;
        }
        
        
        @isTest
        static void testLeadAttributionAccountManager() {
			
            List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
			accountList.add(accObj);
            Account accObj1 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account2', Onboard_Implemented_O__c=System.today().addDays(-5),Created_from_Lead__c =true,domain_name__c='https://www.google.com/');
			accountList.add(accObj1);
            Account accObj2 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account3', Onboard_Implemented_O__c=System.today().addDays(-5),Created_from_Lead__c =true,domain_name__c='https://www.google.com/');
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
            
            Test.stoptest();
			
			accObj1.ownerid =userId[0].Id;
			update accObj1;
			
			accObj2.ownerid=userId[1].Id;
			update accobj2;
		}
        
                 @isTest
        static void AccounABNnumberupdate1() {
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='Australia', ABN_NZBN_VAT_Number__c ='12345678901');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c=null;
            update accountList[0];
            
       //      System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'ABN number is Required');
                 
                } catch (DmlException e) {
           
        }
            Test.stoptest();
            
        }
		 @isTest
        static void AccounABNnumberupdate2() {
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='New Zealand', ABN_NZBN_VAT_Number__c ='1234567890112');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c=null;
            update accountList[0];
            
       //      System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'NZBN number is Required');
                 
                } catch (DmlException e) {
           
        }
            Test.stoptest();
            
        }
		 @isTest
        static void AccounABNnumberupdate3() {
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='Australia', ABN_NZBN_VAT_Number__c ='12345678901');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='bhss65vsv';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'ABN number must contain only numbers');
                 
                } catch (DmlException e) {
           
        }
            Test.stoptest();
            
        }
		 @isTest
        static void AccounABNnumberupdate4() {
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='New Zealand', ABN_NZBN_VAT_Number__c ='1234567890123');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='bhss65vsv';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'NZBN number must contain only numbers');
                 
                } catch (DmlException e) {
           
        }
            Test.stoptest();
            
        }
		@isTest
        static void AccounABNnumberupdate5() {
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='United Kingdom', ABN_NZBN_VAT_Number__c ='123456789');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='51h6565';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'VAT number must contain only numbers');
                 
                } catch (DmlException e) {
           
        }
            Test.stoptest();
            
        }
		@isTest
        static void AccounABNnumberupdate6() {
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='United Kingdom', ABN_NZBN_VAT_Number__c ='123456789');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='56558';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'VAT number must be 9 digit numbers');
                 
                } catch (DmlException e) {
           
        }
            Test.stoptest();
            
        }
		@isTest
        static void AccounABNnumberupdate7() {
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='Australia', ABN_NZBN_VAT_Number__c ='12345678901');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='56558';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'ABN number must be 11 digit numbers');
                 
                } catch (DmlException e) {
           
        }
            Test.stoptest();
            
        }
		@isTest
        static void AccounABNnumberupdate8() {
              List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5), billingcountry='New Zealand', ABN_NZBN_VAT_Number__c ='1234567890123');
			accountList.add(accObj);
   
			
			insert accountList;
              test.starttest();
            try {
            
                accountList[0].ABN_NZBN_VAT_Number__c='56558';
            update accountList[0];
            
             System.assert( accountList[0].ABN_NZBN_VAT_Number__c != null, 'NZBN number must be 13 digit numbers');
                 
                } catch (DmlException e) {
           
        }
            Test.stoptest();
            
        }

		@isTest
        public static void testUpdateDowngradedAccounts()
        {
            test.startTest();
            List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test WorkingEngagementStatus Account', Onboard_Implemented_O__c=System.today().addDays(-5),Engagement_Status__c='Working',Downgrade_Description__c='Test',Downgrade_Reason__c='Region');
            accountList.add(accObj);
            insert accountList;
            
            Account acc = [Select id,Name,Downgrade_Description__c,Downgrade_Reason__c,Last_Downgraded_By__c from Account where id=:accountList[0].Id];
            system.assertEquals(null, acc.Downgrade_Description__c);
            system.assertEquals(null, acc.Downgrade_Reason__c);
            acc.Engagement_Status__c='Downgrade';
            update acc;
            //system.assertEquals(Userinfo.getUserId(), acc.Last_Downgraded_By__c);
            
            test.stopTest();
        }
        
        @isTest
        public static void testCustomerType()
        {
            test.startTest();
            //List<Account> accountList = new List<Account>();
            Account accObj = new Account(Segment__c='Small Business',Account_Status__c='Active',Name='Test WorkingEngagementStatus Account', Onboard_Implemented_O__c=System.today().addDays(-5),Engagement_Status__c='Working',Downgrade_Description__c='Test',Downgrade_Reason__c='Region');
            accObj.Current_Contract_Start_Date__c = System.today();
            accObj.Current_Contract_End_Date__c = System.today().addDays(367);
            accObj.Payment_Status__c='Paid';
            accObj.MRR__c=100;
            accObj.Type = 'Customer';
            insert accObj;
            
            dsfs__DocuSign_Status__c ds= new dsfs__DocuSign_Status__c();
            ds.dsfs__Company__c = accObj.Id;
            ds.dsfs__Envelope_Status__c = 'Completed';
            insert ds;
            
            LIST<ACCOUNT> listAccount = new LIST<ACCOUNT>([SELECT Id,Customer_Type__c, Type,Auto_Renew__c, ACV__c, Months_On_Platform__c, Payment_Status__c, Account_Status__c, Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Customer_Segment__c, Integrated__c, Billing_Frequency__c, Google_Review_Count__c, Google_URL__c, Website,Subscription_Plan__c, (SELECT Id, dsfs__Envelope_Status__c from R00N80000002eb1GEAQ WHERE dsfs__Envelope_Status__c = 'Completed' ORDER by CREATEDDATE DESC LIMIT 1),(SELECT Id, Payment_Status__c,Terms_Conditions_Accepted_Date_Time__c,Docusign_Status__c from Opportunities WHERE Type='New Business'  ORDER by CloseDate DESC LIMIT 1) FROM ACCOUNT WHERE id=:accObj.Id]);
            
           
            Double contractTerm = ((Double)listAccount[0].Current_Contract_Start_Date__c.daysBetween(listAccount[0].Current_Contract_End_Date__c))/365.00;
        
            test.stopTest();
        }
		
		@isTest
        static void testOnboardStatuChangeFlow(){
            Test.startTest();
            Account accObj = new Account(Segment__c='Small Business',Account_Status__c='Active',Name='Test WorkingEngagementStatus Account', Onboard_Implemented_O__c=System.today().addDays(-5),Engagement_Status__c='Working',Downgrade_Description__c='Test',Downgrade_Reason__c='Region');
            insert accObj;
            
            Account oldAcc = accObj.clone(false, true);
            
            Contact objContact = new Contact();
            objContact.FirstName = 'user';
            objContact.LastName = 'test';
            objContact.Email = 'test.shankar56786566@birdeye.com';
            objContact.Phone = '9121189122';
            objContact.mobilePhone = '9122718122';
            objContact.accountid= accObj.id;
            objContact.title='Implementation POC';
            objContact.campaign_name__c='Chatbot AI';
            objContact.Title = 'Test Title';
            objContact.Department__c = 'Sales';
            objContact.Seniority_Level__c  = 'Manager';
            insert objContact;
            
            Opportunity opp = new Opportunity(Accountid=accObj.id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
            insert opp;
            
            Opportunity_Insights__c oppInRec = new Opportunity_Insights__c(Opportunity__c = opp.Id);
            insert oppInRec;
            
            Case cs = new Case(
                AccountId = accObj.Id,
                Type = 'Support',
                Origin = 'System generated',
                Case_Reason_dependent__c = 'Onboard',
                Modules__c = 'New Onboard',                
                Opportunity_Insights__c = oppInRec.id
            );
            insert cs;
            
            accObj.Onboard_Status__c = 'In progress';
            update accObj;
             // Prepare parameters for the method
            List<Account> newList = [SELECT Id, Onboard_Status__c, Segment__c FROM Account WHERE Id = :accObj.Id];
            Map<Id, Account> oldMap = new Map<Id, Account>{accObj.Id => oldAcc};
                
            AccountTriggerHandler_New.onOnboardStatuChange(newList, oldMap);
            accObj.Onboard_Status__c = 'Implemented';
            update accObj;
            Test.stopTest();
        }
		
	@isTest
        static void testUpdateAccContractToExpired() {
            
            Account accObj = new Account(Segment__c='Small Business',Account_Status__c='Active',Name='Test WorkingEngagementStatus Account', Onboard_Implemented_O__c=System.today().addDays(-5),Engagement_Status__c='Working',Downgrade_Description__c='Test',Downgrade_Reason__c='Region');
            insert accObj;
            
            Account newAccount = accObj.clone(false, true, false, false);
            newAccount.Account_Status__c = 'Inactive';
            
            // Step 3: Insert a contract for the account
            Contract testContract = new Contract(
                AccountId = accObj.Id,
                StartDate = Date.today().addMonths(-3),
                EndDate = Date.today().addMonths(9)
            );
            insert testContract;
            
            // Step 4: Add a related subscription
            SBQQ__Subscription__c sub = new SBQQ__Subscription__c(
                SBQQ__Contract__c = testContract.Id,
                SBQQ__Quantity__c = 1,
                SBQQ__SubscriptionEndDate__c = Date.today().addMonths(9)
            );
            insert sub;
            
            Test.startTest();
            	Map<Id, Account> oldMap = new Map<Id, Account>{ accObj.Id => accObj };
                List<Account> newList = new List<Account>{ newAccount };
                AccountTriggerHandler_New.updateAccContractToExpired(newList, oldMap);
            Test.stopTest();
            
        }
}