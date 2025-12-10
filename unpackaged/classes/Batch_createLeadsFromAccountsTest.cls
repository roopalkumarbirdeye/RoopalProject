@isTest
private class Batch_createLeadsFromAccountsTest{

    @testSetup
    static void setupdata(){
        
        List<Master_Config__c> mConfig= new List<Master_Config__c>();
        mConfig.add(new Master_Config__c(Name='LCAccA',FieldName__c='Engagement_Status__c',FieldOperator__c='=',FieldType__c='string',FieldValue__c='New'));
        //mConfig.add(new Master_Config__c(Name='LCAccB',FieldName__c='Sub_Segment__c',FieldOperator__c='=',FieldType__c='string',FieldValue__c='1-9'));
        //mConfig.add(new Master_Config__c(Name='LCAccC',FieldName__c='ICP__c',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='True'));
        mConfig.add(new Master_Config__c(Name='LCAccD',QueryText__c='Owner.IsActive=True'));
        //mConfig.add(new Master_Config__c(Name='LCAccE',FieldName__c='Account_Verified__c',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='True'));
        mConfig.add(new Master_Config__c(Name='LCAccF',FieldName__c='Type',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Prospect'));
        //mConfig.add(new Master_Config__c(Name='LCAccQueryFilterLogic',FilterLogic__c='LCAccA AND LCAccB AND LCAccD AND LCAccE AND LCAccF'));
        mConfig.add(new Master_Config__c(Name='LCAccQueryFilterLogic',FilterLogic__c='LCAccA AND LCAccD AND LCAccE AND LCAccF'));
        
        mConfig.add(new Master_Config__c(Name='LCConA',QueryText__c='Email !=null'));
        mConfig.add(new Master_Config__c(Name='LCConSubQueryFilterLogic   ',FilterLogic__c='LCConA'));
        
        mConfig.add(new Master_Config__c(Name='LCOppA',FieldName__c='isClosed',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='False'));
        mConfig.add(new Master_Config__c(Name='LCOppSubQueryFilterLogic',FilterLogic__c='LCOppA'));
        
        
        insert mConfig;
        List<Copy_Lead_Value_From_Contact__c> lConfig= new List<Copy_Lead_Value_From_Contact__c>();
        //lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='Account_Id1__c',Enabled__c=false,Source_Field__c='AccountId'));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='Company',Enabled__c=false,Source_Field__c='Account.Name'));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='Contact_Id1__c',Enabled__c=false,Source_Field__c='Id'));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='Email',Enabled__c=false,Source_Field__c='Email'));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='Enabled',Enabled__c=True));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='FirstName',Enabled__c=false,Source_Field__c='FirstName'));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='Industry__c',Enabled__c=false,Source_Field__c='Account.Industry'));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='LastName',Enabled__c=false,Source_Field__c='LastName'));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='MobilePhone',Enabled__c=false,Source_Field__c='MobilePhone'));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='OwnerId',Enabled__c=false,Source_Field__c='Account.OwnerId'));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='Phone',Enabled__c=false,Source_Field__c='Phone'));
        lConfig.add(new Copy_Lead_Value_From_Contact__c(Name='Segment__c',Enabled__c=false,Source_Field__c='Account.Segment__c'));
        insert lConfig;
        List<Lead_Copy_Config__c> LCConfigList = new List<Lead_Copy_Config__c>();
        LCConfigList.add(new Lead_Copy_Config__c(Name='Email', Source_Field__c='Email',Target_Field__c='Email'));
        LCConfigList.add(new Lead_Copy_Config__c(Name='FirstName', Source_Field__c='FirstName',Target_Field__c='FirstName'));
        LCConfigList.add(new Lead_Copy_Config__c(Name='Lead_Score__c', Source_Field__c='Lead_Score__c',Target_Field__c='Lead_Score__c'));
        insert LCConfigList;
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
        
        
         List<Account_SDR_Assignment__c> customSett=new List<Account_SDR_Assignment__c>();
        
        customSett.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));  
        customSett.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSett.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSett;
        Date checkinDate=datetime.now().date().adddays(-21); 
        List<Account> lstAccount=new List<Account>();
        lstAccount.add(new Account(Type='Prospect',Created_from_Lead__c=false,Engagement_Status__c='New',Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-21)));
        lstAccount.add(new Account(Type='Prospect',Created_from_Lead__c=true,Engagement_Status__c='New',Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-21),industry='Legal',Sub_Industry1__c=SIList[0].id));
        insert lstAccount;
        system.debug('lstAccount---->1'+lstAccount.get(0));
        //system.debug('lstAccount---->2'+lstAccount.get(0));
        
        //Create a contact
        List<Contact> conList = new List<Contact>();
        Contact objContact = UtilTestDataCreation.createConRecords(1, lstAccount.get(0)).get(0);
        //objContact.Processed__c=false;
        Contact objContact1 = UtilTestDataCreation.createConRecords(1, lstAccount.get(1)).get(0);
        //objContact1.Processed__c=false;
        conList.add(objContact);
        conList.add(objContact1);
        insert conList;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=lstAccount.get(0).id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        objContact.Processed__c=false;
        insert objContact;*/
        /*
        Contact objContact1 = new Contact();
        objContact1.FirstName = 'user';
        objContact1.LastName = 'test';
        objContact1.Email = 'usertest@birdeye.com';
        objContact1.Phone = '8527680051';
        objContact1.accountid=lstAccount.get(1).id;
        objContact1.title='Implementation POC';
        objContact1.campaign_name__c='Chatbot AI';
        insert objContact1;
        */
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        Lead leadObj= new Lead( LastName = 'Test Dental',status='Downgrade- Bad/Data',website='www.google.com',OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Outbound Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@test.com',industry__c='Legal',Sub_Industry1__c=SIList[0].id,business_location__c=2,zip_code__c='90404');
        insert leadObj; 
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.Setcontactid(objContact.id);
        
       
        
    }
    
    @isTest
    static void createLeadsFromAccountsTest(){
        //Test.StartTest();
        Batch_createLeadsFromAccounts createLeads= new Batch_createLeadsFromAccounts ();
       // ID batchprocessid = Database.executeBatch(createLeads,5);
        List<Account> accList = [SELECT Id,Created_from_Lead__c, CreatedBy.UserRole.NAME,Name, Industry, OwnerId, Segment__c,
                                 (SELECT Id,Email,FirstName,LastName, MobilePhone, Phone,Account.OwnerId, Account.Name, Account.Industry, Account.Segment__c,
                                  Account.Created_from_Lead__c,AccountId FROM Contacts) FROM Account];
        Lead le = [SELECT Id, Email,Lead_Score__c, FirstName FROM Lead];
        System.debug('1244::');
       createLeads.initQuery();
        createLeads.createContactQuery();
        createLeads.execute(null,accList);
        /*try{
        	createLeads.execute(null,accList);
        }Catch(Exception e){
            
        }*/
        
       createLeads.checkDuplicateLeads(le);
        createLeads.finish(null);
      //  Test.StopTest();
    }
    
   /*
    static testMethod void ScheduleBatchCreateThreeWeekCheckinCase(){
        
        Test.StartTest();
        Schedule_BatchCreateThreeWeekCheckinCase ThreeWeekcheckIn= new Schedule_BatchCreateThreeWeekCheckinCase();
        String sch = '0 0 23 * * ? ';
        system.schedule('Test Three week checkIn', sch, ThreeWeekcheckIn);
        
        Test.StopTest(); 
    }
   */
}