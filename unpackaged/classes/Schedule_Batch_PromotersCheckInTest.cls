@isTest
private class Schedule_Batch_PromotersCheckInTest{
    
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
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Master_Config__c> mConfig= new List<Master_Config__c>();
        mConfig.add(new Master_Config__c(Name='PromoterA',QueryText__c='DAY_ONLY(Survey_Received_Date_Time__c ) =:threeDays'));
        mConfig.add(new Master_Config__c(Name='PromoterB',QueryText__c='NPS_Score__c >= 9'));
        mConfig.add(new Master_Config__c(Name='PromoterC',FieldName__c='ErrorcheckinFailed__c',FieldOperator__c='like',FieldType__c='string',FieldValue__c='%Failed%'));
        mConfig.add(new Master_Config__c(Name='PromoterD',QueryText__c='Contact__r.Email!=null'));
        mConfig.add(new Master_Config__c(Name='PromoterE',QueryText__c='Contact__r.MobilePhone!=null'));
        mConfig.add(new Master_Config__c(Name='PromoterF',QueryText__c='Contact__r.Phone!=null'));
        mConfig.add(new Master_Config__c(Name='PromoterQueryFilterLogic',FilterLogic__c='PromoterB AND (PromoterA OR PromoterC) AND (PromoterD OR PromoterE OR PromoterF )'));        
        mConfig.add(new Master_Config__c(Name='Exclude_ChildCalculation',FieldValue__c=UserInfo.getuserId()));
        insert mConfig;
        
        List<NPS_Send_API__c> npsConfig= new List<NPS_Send_API__c>();
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsMMENT#Tag',Value__c='autonpsMMENT') );
        npsConfig.add(new NPS_Send_API__c(Name='AutonpsChannel#Tag',Value__c='autonpsChannel') );
        npsConfig.add(new NPS_Send_API__c(Name='promoterSMB',Value__c='promoterSMB'));
        npsConfig.add(new NPS_Send_API__c(Name='promoterChannel',Value__c='promoterChannel'));
        npsConfig.add(new NPS_Send_API__c(Name='promoterMMENT',Value__c='promoterMMENT'));
        insert npsConfig;
        
        List<Account> lstAccount=new List<Account>();
        lstAccount.add(new Account(name='test 1',Customer_Segment__c ='Small Business',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid(),Onboard_Implemented_O__c=Datetime.now().dategmt().addDays(-10)));
        insert lstAccount;
        
        List<Contact> lstContact= UtilTestDataCreation.createConRecords(1, lstAccount.get(0));
        for (Contact con:lstContact){
            con.HasOptedOutOfEmail =false;
        }
        insert lstContact;
        /*List<Contact> lstContact=new List<Contact>();
        Integer i=0;
        for (Account acc:lstAccount){
            i++;
            Contact objContact = new Contact();
            objContact.FirstName = 'Test '+i;
            objContact.LastName = acc.Name;
            objContact.accountId= acc.Id;
            objContact.Email = 'test'+i+'@mailinator.com';
            objContact.Phone = '4696643650';
            objContact.HasOptedOutOfEmail =false;
            lstContact.add(objContact);
        }
        insert lstContact;*/
        
        List<NPS_Survey_Request__c> npsObj=new list<NPS_Survey_Request__c>();
        npsObj.add(new NPS_Survey_Request__c(NPS_Score__c=9,Account__c=lstAccount.get(0).id,Contact__c=lstContact.get(0).id,Survey_Frequency__c='Three'));
        npsObj.add(new NPS_Survey_Request__c(NPS_Score__c=10,Account__c=lstAccount.get(0).id,Contact__c=lstContact.get(0).id,Survey_Frequency__c='Nine'));
        insert npsObj;
    }
    
    static testMethod void CheckInApiCallTest(){
        NPS_Survey_Request__c npsObj=[Select id,NPS_Score__c,Survey_Received_Date_Time__c FROM NPS_Survey_Request__c  WHERE Survey_Frequency__c ='Three' LIMIT 1];
        system.debug('NPS_Survey_Request__c ---'+npsObj);
        
        npsObj.ErrorcheckinFailed__c='Failed#Not a valid phone number';
        update npsObj;
        Test.StartTest();
        Batch_PromotersCheckIn promoCheckIN= new Batch_PromotersCheckIn ();
        ID batchprocessid = Database.executeBatch(promoCheckIN,5);
        Test.StopTest();
    }
    
    static testMethod void CheckInApiCallChannelTest(){
        NPS_Survey_Request__c npsObj=[Select id,NPS_Score__c,Survey_Received_Date_Time__c FROM NPS_Survey_Request__c  WHERE Survey_Frequency__c ='Three' LIMIT 1];
        system.debug('NPS_Survey_Request__c ---'+npsObj);
        
        npsObj.ErrorcheckinFailed__c='Failed#Not a valid phone number';
        update npsObj;
        Account accOb=[Select Id,Name,Customer_Segment__c FROM ACCOUNT LIMIT 1];
        accOb.Customer_Segment__c='Channel';
        update accOb;
        Test.StartTest();
        Batch_PromotersCheckIn promoCheckIN= new Batch_PromotersCheckIn ();
        ID batchprocessid = Database.executeBatch(promoCheckIN,5);
        Test.StopTest();
    }
    static testMethod void CheckInApiCallMMENTTest(){
        NPS_Survey_Request__c npsObj=[Select id,NPS_Score__c,Survey_Received_Date_Time__c FROM NPS_Survey_Request__c  WHERE Survey_Frequency__c ='Three' LIMIT 1];
        system.debug('NPS_Survey_Request__c ---'+npsObj);
        
        npsObj.ErrorcheckinFailed__c='Failed#Not a valid phone number';
        update npsObj;
        Account accOb=[Select Id,Name,Customer_Segment__c FROM ACCOUNT LIMIT 1];
        accOb.Customer_Segment__c='Mid Market';
        update accOb;
        Test.StartTest();
        Batch_PromotersCheckIn promoCheckIN= new Batch_PromotersCheckIn ();
        ID batchprocessid = Database.executeBatch(promoCheckIN,5);
        Test.StopTest();
    }
    
    static testMethod void CheckInApiCallNegativeTest(){
        NPS_Survey_Request__c npsObj=[Select id,NPS_Score__c,Survey_Received_Date_Time__c FROM NPS_Survey_Request__c  WHERE Survey_Frequency__c ='Nine' LIMIT 1];
        system.debug('NPS_Survey_Request__c ---'+npsObj);
        update npsObj;
        Test.StartTest();
        Batch_PromotersCheckIn promoCheckIN= new Batch_PromotersCheckIn ();
        ID batchprocessid = Database.executeBatch(promoCheckIN,5);
        Test.StopTest();
    }
    
    static testMethod void testSchedule_Batch_PromotersCheckIn(){
        NPS_Survey_Request__c npsObj=[Select id,NPS_Score__c,Survey_Received_Date_Time__c FROM NPS_Survey_Request__c  WHERE Survey_Frequency__c ='Three' LIMIT 1];
        system.debug('NPS_Survey_Request__c ---'+npsObj);
        
        npsObj.NPS_Score__c=9;
        npsObj.Survey_Received_Date_Time__c =Datetime.now().dategmt().addDays(-3);
        
        update npsObj;
        Test.StartTest();
        Schedule_Batch_PromotersCheckIn Survey= new Schedule_Batch_PromotersCheckIn();
        String sch = '0 0 23 * * ? ';
        system.schedule('Test Promoters Survey', sch, Survey);
        
        Test.StopTest();
    }
    
}