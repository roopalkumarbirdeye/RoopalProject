/*
Purpose of class: Test class coverage for Trigger_TaskHandler
*/
@istest
public class Trigger_TaskHandler_Test
{
    
    @testSetup
    static void setupTestData (){
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        List<API_Config__c> lstApiConfig=new List<API_Config__c>();
        lstApiConfig.add(new API_Config__c(Enabled__c=true,Time_Out__c=10,name='LeadAttackAPI',API_URL__c='https://devbizappsapi1.birdeye.com:8443/operations/sfdc/updateLeadAttackTime',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Type__c='LeadAttackAPI'));
        lstApiConfig.add(new API_Config__c(name='UpdateFeature',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Type__c='UpdateFeature'));
        insert lstApiConfig;
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        /*List<Lead_Analysis__c> lAnalysis= new List<Lead_Analysis__c>();
        lAnalysis.add(new Lead_Analysis__c( Name='Dental',Lead_Value__c=1000,Industry1__c='Dental',isValueChanged__c=true,Segment__c='Small Business',Sub_Segment__c='1-9') );
        lAnalysis.add(new Lead_Analysis__c( Name='Retail',Lead_Value__c=100,Industry1__c='Retail',isValueChanged__c=true,Segment__c='Small Business',Sub_Segment__c='1-9') );
        insert lAnalysis;*/
        
        
        Lead_Duplicate_Check_Access__c lDCA=new Lead_Duplicate_Check_Access__c();
        lDCA.SetupOwnerId=UserInfo.getUserId();
        insert lDCA;
        
        list<Copy_Lead_Attribution_Lead__c> lstclc = new List<Copy_Lead_Attribution_Lead__c>();
        Copy_Lead_Attribution_Lead__c clc = new Copy_Lead_Attribution_Lead__c(name='Enabled',enabled__c=true);
        lstclc.add(clc);
        Copy_Lead_Attribution_Lead__c clc1 = new Copy_Lead_Attribution_Lead__c(name='Lead_campaign__c',source_field__c='Lead_campaign__c');
        lstclc.add(clc1);
        
        Clone_Converted_Lead_Config__c ccc = new Clone_Converted_Lead_Config__c(name='Small Business',enabled__c=true);
        insert ccc;
        
        Lead_Clone_Config__c lcc = new Lead_Clone_Config__c(name='clone1',source_field__c='lastname',target_field__c='lastname');
        insert lcc;
        
        Lead_Clone_Config__c lcc1 = new Lead_Clone_Config__c(name='remove1',source_field__c='phone');
        insert lcc1;
        
        insert lstclc; 
        List<DomainName__c> cstdoma=new List<DomainName__c>();
        cstdoma.add(new DomainName__c(Name='gmail.com'));
        insert cstdoma;
        
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true );
        scList.add(sc);
        
        insert scList;
    }
    
    public static testmethod void testmethod1(){
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        Test.starttest();
        
        lead l1 = new lead(company='test',email='test@test.com',lastname='test',phone='+2121321',auto_assignment__c=true);
        insert l1;
        
        Task t1 = new Task(whoid=l1.id,subject='Outbound to +2121321');
        insert t1;
        
        Task t2 = new Task(whoid=l1.id,subject='[Outreach]');
        insert t2;
        
        Task t3 = new Task(whoid=l1.id,subject='Email: test');
        insert t3;
        
        Task t4 = new Task(whoid=l1.id,calldurationinseconds=110,subject='Outbound to +2121321',calltype='outbound',rcsfl__RC_Logging_Type__c='call');
        insert t4;
        
        t4.calldurationinseconds=120;
        update t4;
        
        Account acc = new Account(name='Test',actual_locations__c=1,Type='Prospect',Engagement_status__c='New',segment__c='Small Business');
        Insert acc;
        
        //Trigger_TaskHandler.isStatusUpdate=true;
        Task t6 = new Task(subject='Outbound:',whatid=acc.id,calltype='outbound',rcsfl__RC_Logging_Type__c='call');
        insert t6;
        
        Opportunity opp = new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='1. Qualify',CloseDate=datetime.now().date());
        insert opp;
        
        acc.Engagement_status__c='New';
        update acc;
        
        //Trigger_TaskHandler.isStatusUpdate=true;
        Task t8 = new Task(subject='Outbound:',whatid=opp.id,calltype='Outbound',rcsfl__RC_Logging_Type__c='call');
        insert t8;
        
   /*     Contact objContact = new Contact();
        objContact.FirstName = 'Om';
        objContact.accountid = acc.id;
        objContact.LastName = 'Shankar';
        objContact.Email = 'Om.shankar@birdeye.com';
        objContact.Phone = '9212345678';
        insert objContact; 
        */
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        
        
        Case c = new Case();
        c.contactId = objContact.id;
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
   		//c.Case_Reason_dependent__c='Billing Update';
   //     c.modules__c='Billing Flow'; 
        c.modules__c='Past Due'; 
        insert c;
        
        Task t5 = new Task(subject='Outbound:',whatid=c.id,calltype='outbound',rcsfl__RC_Logging_Type__c='call',status='Completed');
        insert t5; 
        Task t11 = new Task(subject='Outbound call +9212345678',whatid=acc.id,calltype='outbound',rcsfl__RC_Logging_Type__c='call',status='Completed');
        insert t11;
        //Trigger_TaskHandler.isVisibilityUpdated=false;
        Task t12 = new Task(subject='Outbound call +9212345678',whoid=objContact.id,calltype='outbound',rcsfl__RC_Logging_Type__c='call',status='Completed');
        insert t12;
        
        //Trigger_TaskHandler.isStatusUpdate=true;
        Task t7 = new Task(subject='Outbound:',whoid=objContact.id,whatid=acc.id,status='Completed',calltype='outbound',rcsfl__RC_Logging_Type__c='call');
        insert t7;
        
        Test.stoptest();
    }
    
    public static testmethod void testmethod2(){
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        Id ownerid=userinfo.getuserid();
        
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
                };
                    insert SIList1;
        
        List<Lead> lstToBeInsert = new List<Lead>();
     /*   Lead leadObj= new Lead( ownerid=ownerid,LastName = 'Tester Dental',Web_Submit_Date_Time__c=datetime.now(),Phone='+2121321',LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),
                               LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Other', Company = 'Testco', Email = 'tester@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,
                               business_location__c=2,zip_code__c='90404', Title = 'Implementation POC', Department__c = 'Sales', Seniority__c = 'Manager');*/
        Lead leadObj = UtilTestDataCreation.createLeads(1).get(0);
        leadObj.Ownerid = ownerid;
        leadObj.Sub_Industry1__c = SIList1.get(0).id;
        lstToBeInsert.add(leadObj);
        
        insert lstToBeInsert;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        Test.startTest();
        //Task t1 = new Task(whoid=lstToBeInsert.get(0).id,subject='Outbound to +2121321',calltype='Outbound',rcsfl__RC_Logging_Type__c='call');
      
        Task t1 = new Task(whoid=lstToBeInsert.get(0).id,CallDurationInSeconds=10,subject='Call Outbound to +2121321',calltype='Outbound',Call_Start_Time__c=datetime.now(),CallEndTime__c=datetime.now().addMinutes(5));
        insert t1;
        
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(lstToBeInsert.get(0).id);
        lc.setOwnerId(ownerid);
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setConvertedStatus(convertStatus.MasterLabel);
        
        IndustrySubcategory_Helper.UpdateDone= true;
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        System.assert(lcr.isSuccess());
        
        Lead ld=[SELECT id,ConvertedaccountId,ConvertedContactId,ConvertedOpportunityId from Lead where id=:lstToBeInsert.get(0).id LIMIT 1];
        system.debug('$$$$$$$$$$$->'+ld);
        if(ld!=null){
            Opportunity temp=[Select id,Name from Opportunity where id=:ld.ConvertedOpportunityId];
            List<Task> lstTask=new List<Task>();
            lstTask.add(new Task(subject='Outbound:',ownerid=ownerid,whatid=temp.id,calltype='Outbound',rcsfl__RC_Logging_Type__c='call'));
            lstTask.add(new Task(subject='Outbound:',ownerid=ownerid,whoid=ld.ConvertedContactId,calltype='Outbound',rcsfl__RC_Logging_Type__c='call'));
            lstTask.add(new Task(subject='Outbound:',ownerid=ownerid,whatid=ld.ConvertedaccountId,calltype='Outbound',rcsfl__RC_Logging_Type__c='call'));
            insert lstTask;
        }
        Test.stoptest();
    }
    
    public static testmethod void leadCalculation(){
        User usrObj=[SELECT id,Name from user where userrole.name='US-BDR-Enterprise-IC-1' and isactive=true LIMIT 1];
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        //Id ownerid=userinfo.getuserid();
        
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
                };
                    insert SIList1;
        
        List<Lead> lstToBeInsert = new List<Lead>();
        Lead leadObj= new Lead( ownerid=usrObj.id,LastName = 'Tester Dental',country='United States',Web_Submit_Date_Time__c=datetime.now(),Phone='+2121321',LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Other', Company = 'Testco', Email = 'tester@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        lstToBeInsert.add(leadObj);
        insert lstToBeInsert;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
        Test.startTest();
        //System.runAs(u2){
        //Task t1 = new Task(whoid=lstToBeInsert.get(0).id,subject='Outbound to +2121321',calltype='Outbound',rcsfl__RC_Logging_Type__c='call');
        
        Task t1 = new Task(ownerid=usrObj.id,whoid=lstToBeInsert.get(0).id,CallDurationInSeconds=10,subject='Call Outbound to +2121321',calltype='Outbound',Call_Start_Time__c=datetime.now(),CallEndTime__c=datetime.now().addMinutes(5));
        insert t1;
        Test.stoptest();
    }
    
    public static testmethod void test_WFToCodeScenarios(){
        Account acc = new Account(name='Test',actual_locations__c=1,Type='Prospect',Engagement_status__c='New',segment__c='Small Business');
        Insert acc;
        Task t9 = new Task(subject='Inbound from Chorus',whatid=acc.id,calltype='Outbound',rcsfl__RC_Logging_Type__c='call', MeetingDate__c=System.today());
        insert t9;
        t9.CallObject = 'CallObject';
        update t9;
        t9.type = 'InMail';
        update t9;
        try{
            t9.WhatId = '0001';
            update t9;
        }
        catch(exception ex)
        {
            system.debug('ex message'+ex.getStackTraceString());
        }
    }
    
    @isTest
    static void testMovePBUpdatesToCode(){
        Account acc = new Account(name='Test',actual_locations__c=1,Type='Prospect',Engagement_status__c='New',segment__c='Small Business');
        Insert acc;
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        
        
        Case c = new Case();
        c.contactId = objContact.id;
        c.type='support';
      c.Case_Reason_dependent__c='Billing';
   		//c.Case_Reason_dependent__c='Billing Update';
    //    c.modules__c='Billing Flow';
    	c.modules__c='Past Due';
        insert c;
        
        Task t5 = new Task(subject='Outbound:',WhoId = objContact.Id, whatid=c.id,calltype='outbound',rcsfl__RC_Logging_Type__c='call',status='Completed');
        insert t5; 
        //Trigger_TaskHandler.movePBUpdatesToCode(new List<Id>{objContact.Id});
    }
    
    //static testmethod void executeOldCode(){
        //Trigger_TaskHandler_New.isRunTaskTestClass = false;
        //test_WFToCodeScenarios();
        //Trigger_TaskHandler_New.isRunTaskTestClass = true;
    //}
}