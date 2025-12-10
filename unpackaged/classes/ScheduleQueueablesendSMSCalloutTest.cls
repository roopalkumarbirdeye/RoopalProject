@isTest
private class ScheduleQueueablesendSMSCalloutTest{
    
    @testSetup
    static void setupTestData (){
        SMS_API__C smsAPI = new SMS_API__C(Business_ID__c='952821504', Time_Out__c=21.0, Name='Lead SMS API',
											Enable_SMS__c=true,API_URL__c='https://qabizappsapi.birdeye.com/operations/business/952821504/communication/send' ,
											BirdEye_API_Key__c='2QwKVooAsqWj');
        insert smsAPI;
            
        List<Master_Config__c> mconf=new List<Master_Config__c>();
        mconf.add(new Master_Config__c(Name='BusinessHours',FieldValue__c='01m36000000XcYb'));
        insert mconf;
        List<Lead_Escalations__c> ldConfig=new List<Lead_Escalations__c>();
        ldConfig.add(new Lead_Escalations__c(Name='Small Business',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Channel',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Commercial',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Enterprise',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Mid Market',Escalation_Level1__c=120,Escalation_Level2__c=240));
        insert ldConfig;
        
    /*    List<Lead_Analysis__c> lAnalysis= new List<Lead_Analysis__c>();
        lAnalysis.add(new Lead_Analysis__c( Name='Dental',Lead_Value__c=1000,Industry1__c='Dental',isValueChanged__c=true,Segment__c='Small Business') );
        lAnalysis.add(new Lead_Analysis__c( Name='Retail',Lead_Value__c=100,Industry1__c='Retail',isValueChanged__c=true,Segment__c='Small Business') );
        insert lAnalysis;   */
        
        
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
        
        Id profileidSDR=[select id from profile where name='System Administrator' limit 1 ].id;
        Id roleIdSDR =  [select id from userrole where name like '%sdr%' limit 1 ].id;
        
        Id profileidSale=[select id from profile where name='System Administrator' limit 1 ].id;
        Id roleIdSales =  [select id from userrole where name like '%Sales%' limit 1 ].id;
        
        createTestUser('test1111.user1@test.com','test.user112@test.com',profileidSDR,roleIdSDR);
        createTestUser('test2133.user2@test.com','test.user222@test.com',profileidSale,roleIdSales);
        updateMobilephone();
        
        List<DomainName__c> cstdoma=new List<DomainName__c>();
        cstdoma.add(new DomainName__c(Name='gmail.com'));
        insert cstdoma;
        
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true );
        scList.add(sc);
        
        insert scList;
        
        List<Lead_add_user_config__c> configList = new List<Lead_add_user_config__c>{
            new Lead_add_user_config__c(
                Name = 'Lead Add User',
                Api_Key__c = 'uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',
                Api_Url__c = 'http://api.demo17.birdeye.com:8080/resources/v1/user/signup',
                Api_Timeout__c = 6000,
                enabled__c=true
            )         
                };
                    insert configList;
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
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
        List<lead> lstLeads=new list<Lead>();
        lstLeads.add(new Lead( LastName = 'Test Dental1',status='New',website='www.google.com',OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@gmail.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404'));
        lstLeads.add(new Lead( LastName = 'Test Denta2l',status='New',website='www.google.com',OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@hotmail.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404'));
        lstLeads.add(new Lead( LastName = 'Test Dental3',status='New',website='www.google.com',OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@yahoo.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404'));
        lstLeads.add(new Lead( LastName = 'Test Dental4',status='New',website='www.google.com',OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@cmail.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404'));
        
        
        insert lstLeads; 
        
        
    }     
    static testMethod void myUnitTest() {
        map<Id,id> mapids=new map<Id,id>();
        Lead ldObJ1=[Select Id,Segment__c,ownerid from Lead LIMIT 1];
        User u = [SELECT Id,mobilePhone,IsActive FROM User where Id =:ldObJ1.OwnerId];
        System.debug('103::'+u);
        for(Lead ldObJ:[Select Id,Segment__c,ownerid from Lead LIMIT 1]){
            mapids.put(ldObJ.Id,ldObJ.ownerid);
        }
        Test.startTest();        
        ScheduleQueueablesendSMSCallout schedule1= new ScheduleQueueablesendSMSCallout(mapids);
        String sch = '0 0 23 * * ? ';
        system.schedule('ScheduleQueueablesendSMSCallout', sch, schedule1);
       SMSGlipLeadJob.LeadSMS s = new SMSGlipLeadJob.LeadSMS();
        s.message = '1';
        s.receiverPhone = '12';
        s.receiverEmail = 'hhh';
        
        SMSGlipLeadJob.convertSMSBody(s);
        Test.StopTest();
        
    }
    
    @future
    private static void updateMobilephone(){
        List<User> usersToUpdate = new List<User>();
        usersToUpdate = [Select Id,Name,Mobilephone,Isactive from User where Id =:Label.assignment_user LIMIT 1];
        if(usersToUpdate.size() > 0){
            usersToUpdate[0].Mobilephone= '301-225-3259';
            update usersToUpdate;
        }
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
            //Current_Assigned_Accounts__c=0,
           // Is_Available_SDR_Routing__c=true,
            //Threshold_Count_SDR__c=300,
            Title = 'Territory Manager',
            userroleid=roleId
        );
        
        insert u;
    }
  }