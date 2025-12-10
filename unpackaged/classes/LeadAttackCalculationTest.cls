@isTest
public class LeadAttackCalculationTest {

	@future
    public static void insertuser() {
        User u = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name like '%Sales User%' limit 1].Id,
            userroleid = [Select id from userrole where name like '%SDR%' limit 1].id,
            LastName = 'last',
            Email = 'puser000@amamama.com',
            Username = 'puser000@amamama.com' + System.currentTimeMillis(),
            CompanyName = 'TEST',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US'
        );        
        insert u;
    }
    
    @testsetup
    public static void testsetup1(){
        insertuser();
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true );
        scList.add(sc);
        
        insert scList;
        
        List<Copy_Lead_Attribution_Lead__c> lstConfig= new List<Copy_Lead_Attribution_Lead__c> ();
        lstConfig.add(new Copy_Lead_Attribution_Lead__c(Name='Enabled',enabled__c=True));
        //lstConfig.add(new Copy_Lead_Attribution_Lead__c(Name='LT_Lead_Campaign__c',source_field__c='Lead_Campaign__c'));
        insert lstConfig;
        
        insert ( new Lead( phone='23242425' ,LastName = 'Tester Dental', Company = 'Testco', Email = 'tester@test.com', Status = 'New',industry__c='Retail',zip_code__c='90404',segment__c='Small Business', MQL_DateTime__c=System.today(),  LeadSource='Web Lead'));
        
        insert ( new Lead( phone='23242452' ,LastName = 'Tester Dental1', Company = 'T1estco', Email = 'tester1@test.com', Status = 'New',industry__c='Other',zip_code__c='90404',segment__c='Small Business'));
        
        //insert ( new Lead( phone='23242452' ,LastName = 'Tester Dental1', Company = 'T1estco', Email = 'tester1@test.com', Status = 'New',industry__c='Retail',Sub_Industry__c='Grocery',zip_code__c='90404',segment__c='Small Business'));
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        
        API_Config__c ap=new API_Config__c(name='LeadAttackAPI',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10);
        insert ap;
        Id profileid=[select id from profile  limit 1 ].id;
        Id roleId =  [select id from userrole  limit 1 ].id;
        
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
        Account accObj = new Account(recordTypeid='01236000000OgawAAC',Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        insert objContact;
        /*Contact con1 =new Contact(firstname ='Con',lastname ='test', accountid =accObj.id , email ='test@gmail.com');
        insert con1;*/
    }
   
    private static testMethod void callFutureMethod() {
		user u = [select id from user where email='puser000@amamama.com'];
        System.runas(u){
            Lead objLead= [Select id,lastname,company,status,industry__c,lead_campaign__c,lead_sub_campaign__c,lead_campaign_kw__c,leadsource from lead where Phone='23242425' limit 1];
            
        Test.startTest();
        Map<id,datetime> leadtoCallTime = new Map<id,datetime>();
        leadtoCallTime.put(objLead.Id, System.today());
        // Call your @future method here.
        LeadAttackCalculation.CallLeadAttackCalculation(leadtoCallTime);
        
        // Now that we've queued up the @future method to be executed, we
        // need to call Test.stopTest(). When Test.stopTest() runs, all
        // queued and scheduled Apex that would occur in the future is actually
        // executed immediately at this time.
        
        Test.stopTest();
        }
    }
}