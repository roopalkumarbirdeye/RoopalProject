/*
    * @Created Date:- 20 Dec 2019
    * @Author : Faisal khan
    * @description : This Class is used to for testing
    * @Company : BirdEye
    * @Name : CreateBusinessCtrlTest
*/
@isTest
private class CreateBusinessCtrlTest{
    
    @testSetup
    static void setupTestData (){
        List<Billing_Country__c> lstBillingCountry =new List<Billing_Country__c>();
        lstBillingCountry.add(new Billing_Country__c(Name='UNITED STATES',CountryCode__c='US'));
        lstBillingCountry.add(new Billing_Country__c(Name='New York',StateCode__c='NY'));
        insert lstBillingCountry;
        
        Id profileidSDR=[select id from profile where name='Birdeye Sales User' limit 1 ].id;
        Id roleIdSDR =  [select id from userrole where name='US-SDR-All-IC-1' limit 1 ].id;
        
        Id profileidSale=[select id from profile where name='System Administrator' limit 1 ].id;
        Id roleIdSales =  [select id from userrole where name='US-Sales-SmallBusiness-IC-1' limit 1 ].id;
        
        createTestUser('test1111.user1@test.com','test.user112@test.com',profileidSDR,roleIdSDR,'1-9');
        createTestUser('test2133.user2@test.com','test.user222@test.com',profileidSale,roleIdSales,'10-24');
        
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<API_Config__c> listAPIConfig=new List<API_Config__c>();
        listAPIConfig.add(new API_Config__c(Name='AddUserAPI',Type__c='AddUserAPI',API_URL__c='http://demo13.birdeye.com:8080/resources/v1/business/adduser/locations/?'));
        insert listAPIConfig;
        List<API_Config__c> lstAPIConfig=new List<API_Config__c>();
        lstAPIConfig.add(new API_Config__c(Name='SignupAPI',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/signup',Enabled__c=true,Time_Out__c=8,Type__c='SignupAPI'));
        lstAPIConfig.add(new API_Config__c(Name='ValidateAddressAPI',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/recurly/validateaddress',Enabled__c=true,Time_Out__c=8,Type__c='ValidateAddressAPI'));
        lstAPIConfig.add(new API_Config__c(Name='ValidateNumberAPI',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/validatenumber?',Enabled__c=true,Time_Out__c=8,Type__c='ValidateNumber'));
        lstAPIConfig.add(new API_Config__c(Name='MultiLocationAPI',API_URL__c='http://api.demo13.birdeye.com:8080/resources/v1/business/convertToEnterprise/',Enabled__c=true,Time_Out__c=8,Type__c='MultiLocationAPI'));
        lstAPIConfig.add(new API_Config__c(Name='AddUserAPI',API_URL__c='http://demo13.birdeye.com:8080/resources/v1/business/adduser/locations/?',Enabled__c=true,Time_Out__c=8,Type__c='AddUserAPI'));
        insert lstAPIConfig;
        
        List<CountryStateDependency__c> listcountryState=new List<CountryStateDependency__c>();
        listcountryState.add(new CountryStateDependency__c(Name='California',Country__c='United States',State__c='California'));
        listcountryState.add(new CountryStateDependency__c(Name='New York',Country__c='United States',State__c='New York'));
   /*     listcountryState.add(new CountryStateDependency__c(Name='Northland',Country__c='New Zealand',State__c='Northland'));
        listcountryState.add(new CountryStateDependency__c(Name='New South Wales',Country__c='Australia',State__c='New South Wales'));
        listcountryState.add(new CountryStateDependency__c(Name='Wales',Country__c='United Kingdom',State__c='Wales'));   */
        insert listcountryState;
        
    /*    List<Billing_Country__c> listBillingCountryCode=new List<Billing_Country__c>();
        listBillingCountryCode.add(new Billing_Country__c(Name='UNITED STATES',CountryCode__c='US'));
        listBillingCountryCode.add(new Billing_Country__c(Name='AUSTRALIA',CountryCode__c='AU'));
        listBillingCountryCode.add(new Billing_Country__c(Name='NEW ZEALAND',CountryCode__c='NZ'));
        listBillingCountryCode.add(new Billing_Country__c(Name='UNITED KINGDOM',CountryCode__c='UK'));
        insert listBillingCountryCode;  */
        
        
        ApprovalProcessCoupons__c appcoupons=new ApprovalProcessCoupons__c();
        appcoupons.Approver_Level1__c='Manager';
        appcoupons.Type__c='Coupon';
        appcoupons.Coupon_Code__c='d_400';
        insert appcoupons;
        
        
        ApprovalProcessCoupons__c couponFuture=new ApprovalProcessCoupons__c();
        couponFuture.Approver_Level1__c='Manager';
        couponFuture.Type__c='Future';
        insert couponFuture;
        
        ApprovalProcessCoupons__c couponTerm=new ApprovalProcessCoupons__c();
        couponTerm.Approver_Level1__c='Manager';
        couponTerm.Approver_Level2__c='SalesLeader';
        couponTerm.Approver_Level1__c='SalesDirector';
        couponTerm.Type__c='Term';
        insert couponTerm;
        
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
                };
                    insert SIList1;
        
        User u1=[Select id from User where profile.Name='System Administrator' and isactive=true LIMIT 1];
        List<Account> lstacc=new List<Account>();

        System.runAs(u1){
        Account acc1=new Account();
        acc1.Domain_Name__c='flipkart.com';
        acc1.Name='test';
        acc1.AccountNumber='1111';
        acc1.type='Prospect';
        acc1.Business_Type__c='Single Location';
        acc1.BillingStreet='St Ann';
        acc1.BillingState='New York';
        acc1.BillingCountry='United States';
        acc1.BillingPostalCode='10001';
        acc1.BillingCity='New York City';
        acc1.Phone='099888888';
         lstacc.add(acc1);
            
        Account acc2=new Account();
        acc2.Domain_Name__c='flipkart.com';
        acc2.Name='test';
        acc2.AccountNumber='1111556666';
        acc2.type='Prospect';
        acc2.Business_Type__c='Single Location';
        acc2.BillingStreet='St Ann';
        acc2.BillingState='New York';
        acc2.BillingCountry='United States';
        acc2.BillingPostalCode='10001';
        acc2.BillingCity='New York City';
        acc2.Phone='099888888';
        lstacc.add(acc2);

        insert lstacc;
        
        
        }
        System.debug('acount size'+lstacc.size());
        
        
        Contact conObj=new Contact();
        conObj.firstname='Con';
        conObj.lastname='Con';
        conObj.accountId=lstacc.get(0).Id;
        conObj.Email='test12233@test5.com';
        conObj.Title = 'Test Title';
        conObj.Department__c='Executive';
        conObj.Seniority_Level__c='Founder/Owner';
        insert conObj;

        
        opportunity opp=new opportunity();
        opp.AccountId=lstacc.get(0).id;
        opp.Business_Contact__c=conObj.Id;
        opp.StageName='1. Qualify';
        opp.Name='Test';
        opp.Subscription_Months__c=13;
    //    opp.Promo_Code__c='d_400';
        opp.CloseDate=date.today()+5;
        insert opp;
        
        
        opp.Business_Contact__c=conObj.Id;
        update opp;
        
        
    }     
    
    
    static testMethod void getApproval(){
        
        Test.starttest();
        Account acc=[Select id,Phone,type,AccountNumber,Business_Type__c,BillingStreet,BillingState,BillingCountry,BillingPostalCode,BillingCity from Account where Name=:'test' LIMIT 1];
        Contact cont=[Select id,Email from Contact where lastname=:'Con'];

        CreateBusinessCtrl.CommonWrapper wrapObj=new CreateBusinessCtrl.CommonWrapper();
        wrapObj.objAcc=acc;
        wrapObj.objCon=cont;
        wrapObj.contactEmail='test21213@test.com';
        wrapObj.businessType='Prospect';
        wrapObj.Token='12344566';

        CreateBusinessCtrl.getCountryStatePickList();
        CreateBusinessCtrl.getStateofCountryPickList('United States');


        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSignupAPI());     
        Opportunity opp=[Select id from opportunity where StageName=:'1. Qualify'];
        CreateBusinessCtrl.checkAccountNumber(opp.id);
        CreateBusinessCtrl.validateNumber('202-555-0191','United States', 'Birdeye US');
        CreateBusinessCtrl.validateNumber('202-555-0191','Canada','Birdeye US');
        CreateBusinessCtrl.validateNumber('202-555-0191','Australia','Birdeye US');
        CreateBusinessCtrl.validateNumber('202-555-0191','United kingdom','Birdeye US');


        CreateBusinessCtrl.checkvalidAddress(Json.serialize(wrapObj));
        
        Test.stoptest();
    }
    
    static testMethod void getApprovalTest(){
         

        Account acc=[Select id,phone,Name,AccountNumber,type,Business_Type__c,BillingStreet,BillingState,BillingCountry,BillingPostalCode,BillingCity from Account where Name=:'test' Limit 1];
        Contact cont=[Select id,Email from Contact where lastname=:'Con'];

        CreateBusinessCtrl.CommonWrapper wrapObj=new CreateBusinessCtrl.CommonWrapper();
        wrapObj.objAcc=acc;
        wrapObj.objCon=cont;
        wrapObj.contactEmail='test12354321@test.com';
        wrapObj.businessType='Prospect';
        wrapObj.Token='12344566';
        Test.starttest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseSignupAPI());
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());     
            Opportunity opp=[Select id,Business_contact__r.Email from opportunity where StageName=:'1. Qualify'];
            CreateBusinessCtrl.getAccount(String.valueof(opp.Id),'Single Location',Json.serialize(wrapObj),'test123','Channel');
            CreateBusinessCtrl.getAccount(String.valueof(opp.Id),'Multiple Location',Json.serialize(wrapObj),'test123','SMB');
        	/*CreateBusinessCtrl.addUser('aaaaa','1223344',opp.Id,'Single Location');
            CreateBusinessCtrl.addUser('aaaaa','1223344',opp.Id,'Multiple Location');  */  
        
        	CreateBusinessCtrl.addUser('aaaaa',opp.Id);
            CreateBusinessCtrl.addUser('aaaaa',opp.Id);
        Test.stoptest();
    }
    

    
    
    @future
    private static void createTestUser(String userName,string emailid, id profileid, id roleId,string subSegment) {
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
           // Current_Assigned_Accounts__c=0,
            //Is_Available_SDR_Routing__c=true,
            //Threshold_Count_SDR__c=300,
            Title = 'Territory Manager',
            userroleid=roleId
        );
        
        insert u;
    }
    
    static testMethod void getSocialLinks(){
        
        Test.starttest();
        Account acc=[Select id,Phone,type,AccountNumber,Business_Type__c,BillingStreet,BillingState,BillingCountry,BillingPostalCode,BillingCity from Account where Name=:'test' LIMIT 1];
        Contact cont=[Select id,Email from Contact where lastname=:'Con'];

        CreateBusinessCtrl.CommonWrapper wrapObj=new CreateBusinessCtrl.CommonWrapper();
        wrapObj.objAcc=acc;
        wrapObj.objCon=cont;
        wrapObj.contactEmail='test21213@test.com';
        wrapObj.businessType='Prospect';
        wrapObj.Token='12344566';

        CreateBusinessCtrl.getCountryStatePickList();
        CreateBusinessCtrl.getStateofCountryPickList('United States');


        Test.setMock(HttpCalloutMock.class, new MockHttpResponseSignupAPI());     
        Opportunity opp=[Select id from opportunity where StageName=:'1. Qualify'];
        CreateBusinessCtrl.checkAccountNumber(opp.id);
        CreateBusinessCtrl.validateNumber('202-555-0191','United States','Birdeye US');
        CreateBusinessCtrl.validateNumber('202-555-0191','Canada','Birdeye US');
        CreateBusinessCtrl.validateNumber('202-555-0191','Australia','Birdeye US');
        CreateBusinessCtrl.validateNumber('202-555-0191','United kingdom','Birdeye US');


        CreateBusinessCtrl.getSocialLinks(acc.AccountNumber,'single location');
        
        Test.stoptest();
    }
    
    static testMethod void addUserTest(){
         

        Account acc=[Select id,phone,Name,AccountNumber,type,Business_Type__c,BillingStreet,BillingState,BillingCountry,BillingPostalCode,BillingCity from Account where Name=:'test' Limit 1];
        Contact cont=[Select id,Email from Contact where lastname=:'Con'];

        CreateBusinessCtrl.CommonWrapper wrapObj=new CreateBusinessCtrl.CommonWrapper();
        wrapObj.objAcc=acc;
        wrapObj.objCon=cont;
        wrapObj.contactEmail='test12354321@test.com';
        wrapObj.businessType='Prospect';
        wrapObj.Token='12344566';
        Test.starttest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());
            Opportunity opp=[Select id,Business_contact__r.Email from opportunity where StageName=:'1. Qualify'];
        	/*CreateBusinessCtrl.addUser('aaaaa','1223344',opp.Id,'Single Location');
            CreateBusinessCtrl.addUser('aaaaa','1223344',opp.Id,'Multiple Location'); */    
        
        	CreateBusinessCtrl.addUser('aaaaa',opp.Id);
            CreateBusinessCtrl.addUser('aaaaa',opp.Id);
        Test.stoptest();
    }
    
    @isTest
    static void testCheckvalidAddressError(){
        
        Test.starttest();
        Account acc=[Select id,Phone,type,AccountNumber,Business_Type__c,BillingStreet,BillingState,BillingCountry,BillingPostalCode,BillingCity from Account where Name=:'test' LIMIT 1];
        Contact cont=[Select id,Email from Contact where lastname=:'Con'];

        CreateBusinessCtrl.CommonWrapper wrapObj=new CreateBusinessCtrl.CommonWrapper();
        wrapObj.objAcc=acc;
        wrapObj.objCon=cont;
        wrapObj.contactEmail='test21213@test.com';
        wrapObj.businessType='Prospect';
        wrapObj.Token='12344566';

        //   Test.setMock(HttpCalloutMock.class, new MockHttpResponseSignupAPI());     
        
		CreateBusinessCtrl.checkvalidAddress(Json.serialize(wrapObj));
        
        Test.stoptest();
    }
    
    @isTest
    static void testGetAccountUK(){
        
        CountryStateDependency__c a = new CountryStateDependency__c(Name='Wales',Country__c='United Kingdom',State__c='Wales');
        insert a;
        
        Billing_Country__c b = new Billing_Country__c(Name='UNITED KINGDOM',CountryCode__c='UK');
        insert b; 
         

        Account acc=[Select id,phone,Name,AccountNumber,type,Business_Type__c,BillingStreet,BillingState,BillingCountry,BillingPostalCode,BillingCity from Account where Name=:'test' Limit 1];
        acc.BillingCountry = 'United Kingdom';
        Contact cont=[Select id,Email from Contact where lastname=:'Con'];

        CreateBusinessCtrl.CommonWrapper wrapObj=new CreateBusinessCtrl.CommonWrapper();
        wrapObj.objAcc=acc;
        wrapObj.objCon=cont;
        wrapObj.contactEmail='test12354321@test.com';
        wrapObj.businessType='Prospect';
        wrapObj.Token='12344566';
        
        Test.starttest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseSignupAPI());
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());     
            Opportunity opp=[Select id,Business_contact__r.Email from opportunity where StageName=:'1. Qualify'];
            CreateBusinessCtrl.getAccount(String.valueof(opp.Id),'Single Location',Json.serialize(wrapObj),'test123','Channel');
            CreateBusinessCtrl.getAccount(String.valueof(opp.Id),'Multiple Location',Json.serialize(wrapObj),'test123','SMB');
        Test.stoptest();
    }
    
    @isTest
    static void testGetAccountNZ(){
         
		CountryStateDependency__c a = new CountryStateDependency__c(Name='Northland',Country__c='New Zealand',State__c='Northland');
        insert a;
        
        Billing_Country__c b = new Billing_Country__c(Name='NEW ZEALAND',CountryCode__c='NZ');
        insert b;  
        
        Account acc=[Select id,phone,Name,AccountNumber,type,Business_Type__c,BillingStreet,BillingState,BillingCountry,BillingPostalCode,BillingCity from Account where Name=:'test' Limit 1];
        acc.BillingCountry = 'New Zealand';
        Contact cont=[Select id,Email from Contact where lastname=:'Con'];
        
       

        CreateBusinessCtrl.CommonWrapper wrapObj=new CreateBusinessCtrl.CommonWrapper();
        wrapObj.objAcc=acc;
        wrapObj.objCon=cont;
        wrapObj.contactEmail='test12354321@test.com';
        wrapObj.businessType='Prospect';
        wrapObj.Token='12344566';
    /*    Opportunity opp=[Select id,Business_contact__r.Email, Business_contact__c  from opportunity where StageName=:'1. Qualify'];
        	opp.Business_contact__c = cont.Id;
            update opp;  */
        
        Test.starttest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseSignupAPI());
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());     
            Opportunity opp=[Select id,Business_contact__r.Email from opportunity where StageName=:'1. Qualify'];
        	CreateBusinessCtrl.getAccount(String.valueof(opp.Id),'Single Location',Json.serialize(wrapObj),'test123','Channel');
            CreateBusinessCtrl.getAccount(String.valueof(opp.Id),'Multiple Location',Json.serialize(wrapObj),'test123','SMB');
        Test.stoptest();
    }
    
    @isTest
    static void testGetAccountAus(){
        
        CountryStateDependency__c a = new CountryStateDependency__c(Name='New South Wales',Country__c='Australia',State__c='New South Wales');
        insert a;
        
        Billing_Country__c b = new Billing_Country__c(Name='AUSTRALIA',CountryCode__c='AU');
        insert b;  
         

        Account acc=[Select id,phone,Name,AccountNumber,type,Business_Type__c,BillingStreet,BillingState,BillingCountry,BillingPostalCode,BillingCity from Account where Name=:'test' Limit 1];
        acc.BillingCountry = 'Australia';
        //acc.ABN_NZBN_VAT_Number__c = 'ABN 44 545 454 543';
        Contact cont=[Select id,Email from Contact where lastname=:'Con'];

        CreateBusinessCtrl.CommonWrapper wrapObj=new CreateBusinessCtrl.CommonWrapper();
        wrapObj.objAcc=acc;
        wrapObj.objCon=cont;
        wrapObj.contactEmail='test12354321@test.com';
        wrapObj.businessType='Prospect';
        wrapObj.Token='12344566';
        
        Test.starttest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseSignupAPI());
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi());     
            Opportunity opp=[Select id,Business_contact__r.Email from opportunity where StageName=:'1. Qualify'];
            CreateBusinessCtrl.getAccount(String.valueof(opp.Id),'Single Location',Json.serialize(wrapObj),'test123','Channel');
            CreateBusinessCtrl.getAccount(String.valueof(opp.Id),'Multiple Location',Json.serialize(wrapObj),'test123','SMB');
        Test.stoptest();
    }
    
    @isTest
    static void testCheckAccountNumber(){
        
        

        Account acc=[Select id,phone,Name,AccountNumber,type,Business_Type__c,BillingStreet,BillingState,BillingCountry,BillingPostalCode,BillingCity from Account where Name=:'test' Limit 1];
        acc.BillingCountry = 'US';
       	update acc;
        Contact cont=[Select id,Email from Contact where lastname=:'Con'];

        CreateBusinessCtrl.CommonWrapper wrapObj=new CreateBusinessCtrl.CommonWrapper();
        wrapObj.objAcc=acc;
        wrapObj.objCon=cont;
        wrapObj.contactEmail='test12354321@test.com';
        wrapObj.businessType='Prospect';
        wrapObj.Token='12344566';
        
        Opportunity opp=[Select id,Business_contact__r.Email from opportunity where StageName=:'1. Qualify'];
        //opp.Add_User_Session__c = '31a096d2-687b-43e1-afff-655a7a93136c';
        update opp;
        Test.starttest();
        CreateBusinessCtrl.checkAccountNumber(opp.Id);
        Test.stoptest();
    }
    
    @isTest
    static void testAddUser(){
        
        Account acc=[Select id,phone,Name,AccountNumber,type,Business_Type__c,BillingStreet,BillingState,BillingCountry,BillingPostalCode,BillingCity from Account where Name=:'test' Limit 1];
        Contact cont=[Select id,Email from Contact where lastname=:'Con'];

        CreateBusinessCtrl.CommonWrapper wrapObj=new CreateBusinessCtrl.CommonWrapper();
        wrapObj.objAcc=acc;
        wrapObj.objCon=cont;
        wrapObj.contactEmail='test12354321@test.com';
        wrapObj.businessType='Prospect';
        wrapObj.Token='12344566';
        Test.starttest();
        	Test.setMock(HttpCalloutMock.class, new MockHttpResponseAddUserApi(200));     
            Opportunity opp=[Select id,Business_contact__r.Email from opportunity where StageName=:'1. Qualify'];
       		CreateBusinessCtrl.addUser('aaaaa',opp.Id);
       	Test.stoptest();
    } 
    
}