@isTest
private class Trigger_NPSObjectHandlerTest {
    
    @testSetup
    static void setupdata(){
        Case_checkin_config__c checkConfig= new Case_checkin_config__c();
        checkConfig.Name='Closed Case check-in';
        checkConfig.Api_key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd';
        checkConfig.Api_Timeout__c=60000;
        checkConfig.Api_url__c='http://api.demo6.birdeye.com:8080/resources/v1/customer/checkin';
        checkConfig.BusinessId__c='147438940812114';
        checkConfig.Case_CheckIn__c=true;
        checkConfig.Review_email_templateId__c='447964';
        checkConfig.Review_sms_templateId__c='929372';
        checkConfig.Sms_enabled__c=false;
        insert checkConfig;
        
        createTestUser();
        
        List<Detractor_followup_Config__c> detFollowUp = new  List<Detractor_followup_Config__c>();
        detFollowUp.add(new Detractor_followup_Config__c(Name='Auto NPS',Type__c='Auto NPS',Industry__c='All',Send_to_Manager__c=false,case_owner__c=userinfo.getuserid(),Additional_Recipient__c='om.shankar@birdeye.com'));
        detFollowUp.add(new Detractor_followup_Config__c(Name='Auto NPS2',Type__c='Auto NPS',Industry__c='All',Send_to_Manager__c=false,case_owner__c=userinfo.getuserid(),Additional_Recipient__c='om.shankar@birdeye.com', Max_ACV__c = 200));
        detFollowUp.add(new Detractor_followup_Config__c(Name='Auto NPS3',Type__c='Auto NPS',Industry__c='All',Send_to_Manager__c=false,case_owner__c=userinfo.getuserid(),Additional_Recipient__c='om.shankar@birdeye.com', Min_ACV__c = 100));
        detFollowUp.add(new Detractor_followup_Config__c(Name='Auto NPS4',Type__c='Auto NPS',Industry__c='All',Send_to_Manager__c=false,case_owner__c=userinfo.getuserid(),Additional_Recipient__c='om.shankar@birdeye.com', Max_ACV__c = 200, Min_ACV__c = 100));
        insert detFollowUp;
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet; 
        
        List<Account_SDR_Manager__c> customSetMgr=new List<Account_SDR_Manager__c>();
        customSetMgr.add(new Account_SDR_Manager__c(Name='1-4',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='10-24',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='100+',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='25-99',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='5-9',Value__c='005360000021APu'));
        insert customSetMgr;
        
        List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        Sub_Industry__c SI2 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Business Law', Industry__c = 'Legal' );
        Sub_Industry__c SI3 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Contract Law', Industry__c = 'Legal' );
        
        SIList.add(SI1);
        SIList.add(SI2);
        SIList.add(SI3);
        
        insert SIList;
        
        List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 3];
        //Account accObj = new Account(recordTypeid='01236000000OgawAAC',Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,Sub_Industry2__c=subIndustry.get(1).id,Sub_Industry3__c=subIndustry.get(2).id,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        //Account accObj = new Account(recordTypeid='01236000000OgawAAC',Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        //  Account accObj = new Account(Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));//Nagaraju
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        
        //    accObj.RecordTypeId = prospectId; //Nagaraju
        // insert accObj;//Nagaraju
        
        Account accObj = new Account(Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5),MRR__c = 12.5);//Nagaraju
        accObj.RecordTypeId = prospectId;//Nagaraju
        insert accObj;//Nagaraju
        List<Contact> lstContact=new List<Contact>();
        /*   Integer i=0;

Contact objContact = new Contact();
objContact.FirstName = 'Test '+i;
objContact.LastName = accobj.Name;
objContact.accountId= accobj.Id;
objContact.Email = 'test'+i+'@mailinator.com';
objContact.Phone = '4696643650';
objContact.HasOptedOutOfEmail =false;
lstContact.add(objContact);

insert lstContact; */
        lstContact.add(UtilTestDataCreation.createConRecords(1, accobj).get(0));
        for(Contact con : lstContact){
            con.HasOptedOutOfEmail = false;
        }
        insert lstContact;
        
        NPS_Survey_Request__c npsObj=new NPS_Survey_Request__c();
        npsObj.Account__c=accobj.id;
        npsObj.Contact__c=lstcontact.get(0).id;
        npsObj.Survey_Frequency__c='Three';
        insert npsObj;
        
        NPS_Survey_Request__c npsObjDel =new NPS_Survey_Request__c();
        npsObjDel.Account__c=accobj.id;
        npsObjDel.Contact__c=lstcontact.get(0).id;
        npsObjDel.Survey_Frequency__c='Three';
        insert npsObjDel;
        delete npsObjDel;
        
        
        Account accObj_1 = new Account(Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5),MRR__c = 12.5);
        accObj_1.RecordTypeId = prospectId;
        insert accObj_1;
        
        
        NPS_Survey_Request__c npsObj_1=new NPS_Survey_Request__c();
        npsObj_1.Account__c=accObj_1.id;
        npsObj_1.Contact__c=lstcontact.get(0).id;
        npsObj_1.Survey_Frequency__c='Three';
        insert npsObj_1;
        
        NPS_Survey_Request__c npsObj_2=new NPS_Survey_Request__c();
        npsObj_2.Account__c=accObj_1.id;
        npsObj_2.Contact__c=lstcontact.get(0).id;
        npsObj_2.Survey_Frequency__c='Three';
        insert npsObj_2;
        
        NPS_Survey_Request__c npsObj_3=new NPS_Survey_Request__c();
        npsObj_3.Account__c=accObj_1.id;
        npsObj_3.Contact__c=lstcontact.get(0).id;
        npsObj_3.Survey_Frequency__c='Three';
        insert npsObj_3;
        
    }
    
    
    static testMethod void detractorsCaseCreateTest (){
        
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        NPS_Survey_Request__c npsObj=[Select id,NPS_Score__c,Survey_Received_Date_Time__c FROM NPS_Survey_Request__c  WHERE Survey_Frequency__c ='Three' LIMIT 1  ];
        
        system.debug('NPS_Survey_Request__c ---'+npsObj);
        Test.StartTest();
        npsObj.NPS_Score__c=5;
        npsObj.Survey_Received_Date_Time__c=system.now();
        update npsObj;
        Test.StopTest(); 
        
    }
    
    
    
    @future
    private static void createTestUser() {
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;
        
        User u = new User(
            isactive=true,
            Username = uniqueName + '@test' + orgId + '.org',
            Email = uniqueName + '@test' + orgId + '.org',
            LastName = 'LastName',
            FirstName = 'FirstNameTest',
            Alias = uniqueName.substring(18, 23),
            ProfileId = [select id from profile where name='Birdeye Sales User' limit 1 ].id,
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            TimeZoneSidKey='America/Los_Angeles',
            Country = 'US',
            //Current_Assigned_Accounts__c=0,
            //Is_Available_SDR_Routing__c=true,
            //Threshold_Count_SDR__c=300,
            Title = 'Territory Manager',
            userroleid=[select id from userrole where name like '%BDR%' limit 1].id
        );
        
        insert u;
    }
    
    private static Account_Assignment_Group__c createAssignmentGroup() {
        Account_Assignment_Group__c ag = new Account_Assignment_Group__c(
            Name = 'Mid Market#10-24'
        );
        
        insert ag;
        return ag;
    }
    
    private static Account_Assignment_Groups__c createAGMember(Account_Assignment_Group__c ag, User u) {
        Account_Assignment_Groups__c  member = new Account_Assignment_Groups__c(
            Group_Name__c = ag.Id,
            User__c = u.Id,
            Active__c='True',
            Last_Assignment__c = DateTime.now()
        );
        
        insert member;
        return member;
    }
    
    static testMethod void testToUpdateNpsScore (){
        NPS_Survey_Request__c npsObj=[Select id,NPS_Score__c,Contact__c,Survey_Received_Date_Time__c,Account__c FROM NPS_Survey_Request__c  WHERE Survey_Frequency__c ='Three' LIMIT 1  ];//NAGARAJU
        npsObj.NPS_Score__c = 80;
        npsObj.Survey_Status__c = 'Sent';
        update npsObj;
        Contact con = [SELECT Id,Last_NPS_Score__c FROM Contact LIMIT 1];
        //try{new TAF_NPS_Survey_Request_AfterUnDelete().afterUndelete(new List<NPS_Survey_Request__c>{npsObj});//Nagaraju
          // }catch(Exception e){}//Nagaraju
        System.assertEquals(con.Last_NPS_Score__c, npsObj.NPS_Score__c );
    }
    
}