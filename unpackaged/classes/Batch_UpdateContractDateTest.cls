@isTest
private class Batch_UpdateContractDateTest {
    @testsetup
    static void setup(){
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Closed_Lost_Survey__c> customSet1=new List<Closed_Lost_Survey__c>();
        customSet1.add(new Closed_Lost_Survey__c(Name='api_key=',Value__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd'));
        customSet1.add(new Closed_Lost_Survey__c(Name='bid=',Value__c='150041257014140'));
        customSet1.add(new Closed_Lost_Survey__c(Name='ClosedLostChannel#Tag',Value__c='ClosedLostChannel'));
        customSet1.add(new Closed_Lost_Survey__c(Name='ClosedLostCommercial#Tag',Value__c='ClosedLostCommercial'));
        customSet1.add(new Closed_Lost_Survey__c(Name='ClosedLostENT#Tag',Value__c='ClosedLostEnterprise'));
        customSet1.add(new Closed_Lost_Survey__c(Name='ClosedLostMM#Tag',Value__c='ClosedLostMM'));
        customSet1.add(new Closed_Lost_Survey__c(Name='ClosedLostSMB#Tag',Value__c='ClosedLostSMB'));
        customSet1.add(new Closed_Lost_Survey__c(Name='endPoint',Value__c='https://api.birdeye.com/resources/v1/customer/checkin?'));
        insert customSet1;
        
        List<Quota_Credit_Config__c> listQCConfig = new List<Quota_Credit_Config__c>();
        listQCConfig.add(new Quota_Credit_Config__c(Name='Channel_Renewal',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Commercial_Existing Business',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Small Business_Renewal',ACV_Limit__c= 0,No_of_Month__c= 90,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Channel_Existing Business',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Mid Market_Existing Business',ACV_Limit__c= 10000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Small Business_Existing Business',ACV_Limit__c= 0,No_of_Month__c= 90,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Enterprise_Renewal',ACV_Limit__c= 25000,No_of_Month__c= 365,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Mid Market_Renewal',ACV_Limit__c= 10000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Commercial_Renewal',ACV_Limit__c= 15000,No_of_Month__c= 180,QC_Percent__c= 1,Rule_Applied__c= null));
        listQCConfig.add(new Quota_Credit_Config__c(Name= 'Enterprise_Existing Business',ACV_Limit__c= 25000,No_of_Month__c= 365,QC_Percent__c= 1,Rule_Applied__c= null));
        insert listQCConfig;
        
        
        Id recId=[Select Id from Recordtype where name='Channel'].Id;
        System.debug('tsttt==Record Id'+recId);
        
        List<API_Config__c> lstApiConfig=new List<API_Config__c>();
        lstApiConfig.add(new API_Config__c(name='BillingSetup',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Type__c='billingSetup'));
        lstApiConfig.add(new API_Config__c(name='UpdateFeature',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Type__c='UpdateFeature'));
        insert lstApiConfig;
        
        List<Master_Config__c> configs = new List<Master_Config__c>();
        configs.add(new Master_Config__c(name = 'UpdateContractDateA', QueryText__c = 'Contract_Start_Date__c = TODAY'));
        configs.add(new Master_Config__c(name = 'UpdateContractDateB', QueryText__c = 'Type = \'Renewal\' '));
        configs.add(new Master_Config__c(name = 'UpdateContractDateC', QueryText__c = 'Upsell_Billing_Type__c != \'Immediately\' '));
        configs.add(new Master_Config__c(name = 'UpdateContractDateD', QueryText__c = 'IsWon = true'));
        configs.add(new Master_Config__c(name = 'UpdateContractDateQueryFilterLogic', FilterLogic__c = 'UpdateContractDateA AND UpdateContractDateB AND UpdateContractDateC AND UpdateContractDateD'));
        configs.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
            
        
        insert configs;
        
        List<RoleRestriction__c> lstRole=new List<RoleRestriction__c> ();
        lstRole.add(new RoleRestriction__c(Name='Channel BDR'));
        lstRole.add(new RoleRestriction__c(Name='Executive'));   
        insert lstRole;
		
        List<CRM_Detail__c> lstCRMDetails=new List<CRM_Detail__c>();
        lstCRMDetails.add(new CRM_Detail__c(Name='Eaglesoft',Integration_Type__c='BirdEye Windows Connector,Sikka Implementation',Version__c='V9.0, V10.0, V11.0, V12.0, V13.0, V14.0, V15.0, V16.0, V17.0, V18.0, V19.0, V20.0, V21.0'));
        lstCRMDetails.add(new CRM_Detail__c(Name='ABELDent',Integration_Type__c='BirdEye Windows Connector,Sikka Implementation',Version__c='V9.0, V10.0, V11.0, V12.0, V13.0, V14.0, V15.0, V16.0, V17.0, V18.0'));
        insert lstCRMDetails;
        
    //    Account acc = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
    //    Insert acc;
        Account acc = UtilTestDataCreation.createAccount();
    //    Account acc1=new Account(name='Test Channel',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',accountnumber='1234567801',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(), CRM_Detail__c = lstCRMDetails.get(1).Id, Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration');
    //    Insert acc1;
        
        Account acc1 = UtilTestDataCreation.createAccount();
        List<Account>  accs = new List<Account>();
        accs.add(acc);
        accs.add(acc1);
        
        Id profileidSDR=[select id from profile where name='System Administrator' limit 1 ].id;
        Id roleIdSDR =  [select id from userrole where name like '%SDR%' limit 1].id;
        
        UtilTestDataCreation.createContactForAccounts(accs);
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New', Discovery_Date_Time__c = System.now().addDays(-100)));
        lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date(), Discovery_Date_Time__c = System.now().addDays(-100)));
  //      lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='Existing Business',  Upsell_Type__c='Upsell Product',Term__c='Annual',name='TestRecontract upsell',Stagename='Qualify',CloseDate=datetime.now().date(), Discovery_Date_Time__c = System.now().addDays(-100)));
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Type='New Business',  Upsell_Type__c='Reactivation', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Reactivation',Stagename='Qualify',CloseDate=datetime.now().date(), Discovery_Date_Time__c = System.now().addDays(-100)));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='Test Channel',Stagename='Qualify',CloseDate=datetime.now().date(), Leadsource='Live Chat', Discovery_Date_Time__c = System.now().addDays(-100)));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurvey',Stagename='Align',CloseDate=datetime.now().date(), Discovery_Date_Time__c = System.now().addDays(-100)));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveySMB',Stagename='Align',CloseDate=datetime.now().date(), Discovery_Date_Time__c = System.now().addDays(-100)));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveyMM',Stagename='Align',CloseDate=datetime.now().date(), Discovery_Date_Time__c = System.now().addDays(-100)));
        lstOpportunity.add(new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business', Upsell_Type__c='New', Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='ClosedLostSurveyCOM',Stagename='Align',CloseDate=datetime.now().date(), Discovery_Date_Time__c = System.now().addDays(-100)));
        
        insert lstOpportunity;
        
               
        List<Opportunity> opps = [Select Id, Name, Type, Upsell_Type__c, StageName, Discovery_Date_Time__c, Opportunity_Sales_Segment__c from Opportunity  ];
        for(Opportunity op : opps){
            op.Type = 'New Business';
            op.Upsell_Type__c = 'New';
            op.StageName = 'Align';
            op.Discovery_Date_Time__c = System.now().addDays(-100);
            op.Opportunity_Sales_Segment__c = 'Small Business';
        }
        update opps;
        
    }
    
    @isTest
    static void testUpdateContractDate(){
         Account acc = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc;
       
        Id recId=[Select Id from Recordtype where name='Channel'].Id;
        Opportunity opp = new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business', Upsell_Type__c='New',Term__c='Annual',name='Test Opp Contarct',Stagename='Negotiate',CloseDate=datetime.now().date());
        insert opp;
        opp.Stagename='Finalize';
        opp.Demo_Held__c=true;
        opp.Upsell_Type__c='AS IS';
        opp.Type='Renewal';
        opp.Payment_Status__c='Paid';
        opp.RecordTypeId=recId;
        opp.Contract_Start_Date__c = System.today();
        opp.Upsell_Billing_Type__c = 'Next Billing Date';
        update opp;
        
        opp.Stagename='Closed Won';
        opp.payment_status__c='Paid';
        opp.onboard_status__c='Skipped';
        update opp;
        
        Test.startTest();
        Batch_UpdateContractDate obj = new Batch_UpdateContractDate();
        Master_Config__c mConfig=Master_Config__c.getInstance('BatchSize_ContractDateOnAccount');
        Integer batchSize = mConfig!=null && mConfig.fieldvalue__c!=null?Integer.ValueOf(mConfig.fieldvalue__c):100;
        ID batchprocessid = Database.executeBatch(obj,batchSize);
        Test.stopTest();
    }
    
    
    
    @isTest
    static void testSchedule_Batch_UpdateContractDate(){
        Test.startTest();
            String cronexpression = '0 0 10 ? * MON-FRI';
            Schedule_Batch_UpdateContractDate batch1 = new Schedule_Batch_UpdateContractDate();
            System.schedule('Contract date update', cronexpression, batch1);
        Test.stopTest();
        
    }
    
    
    
}