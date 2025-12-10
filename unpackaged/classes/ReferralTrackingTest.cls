@istest
public class ReferralTrackingTest
{

     @isTest
    static void testRenewelMethod2(){
        ReferralTracking.justIncrement();
    }
   /* @testsetup
    public static void setup1()
    {
        // Id roleIdSDR =  [select id from userrole where name like'%Channel CSM%' limit 1 ].id;
        Id roleIdSDR =  [select id from userrole where name like'%CSM%' limit 1 ].id;
        Id profileidSDR=[select id from profile where name like '%System Administrator%' limit 1 ].id;
        createTestUser('test1111.user1@test.com','test.user112@test.com',profileidSDR,roleIdSDR,'1-9');
        List<API_Config__c> apiConfig= new List<API_Config__c>();
        apiConfig.add(new API_Config__c(Extra_Param__c='9876',Name='SaaSquatch',API_URL__c='https://app.referralsaasquatch.com/api/v1/{tenant_alias}/open/account/{accountId}/user/{userId}',BirdEye_API_Key__c='TEST_hjg566GfdCAFgiZEyzAt3nZHAJCiaidq',Business_ID__c='test_apw9wxk5cx0cu',Enabled__c=true,Type__c='saasquatch',Time_Out__c=10));
        insert apiConfig;
        
        Referral_Profile__c rfp=new Referral_Profile__c();
        rfp.Name=profileidSDR;
        insert rfp;
        
        List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        Sub_Industry__c SI2 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Business Law', Industry__c = 'Legal' );
        Sub_Industry__c SI3 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Contract Law', Industry__c = 'Legal' );
        
        SIList.add(SI1);
        SIList.add(SI2);
        SIList.add(SI3);
        
        insert  SIList; 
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
            //Current_Assigned_Accounts__c=0,
            //Is_Available_SDR_Routing__c=true,
            //Threshold_Count_SDR__c=300,
            Title = 'Territory Manager',
            userroleid=roleId
        );
        
        insert u;
    }
    
    public static testmethod void testmethod1()
    {
        system.runAs([Select id from user where Email =:'test.user112@test.com'][0]){
            
            List<Account_SDR_Assignment__c> customSett=new List<Account_SDR_Assignment__c>();              
            
            customSett.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));  
            customSett.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
            customSett.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
            insert customSett;
            
            List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 3];
            //    Account accObj = new Account(Segment__c='Small Business',industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,type='Customer',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
            Account accObj = UtilTestDataCreation.createAccount();
            accObj.Created_from_Lead__c = true;
            insert accObj; 
            
            //Create a contact
            Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
            objContact.title='Implementation POC';
            objContact.campaign_name__c='Chatbot AI';
            objContact.Referral_link__c='http://brdeye.co/mzfs4wt';
            insert objContact;
            /*Contact objContact = new Contact();
objContact.FirstName = 'user';
objContact.LastName = 'test';
objContact.Email = 'testuser@birdeye.com';
objContact.Phone = '8527680051';
objContact.accountid=accObj.id;
objContact.title='Implementation POC';
objContact.campaign_name__c='Chatbot AI';
objContact.Referral_link__c='http://brdeye.co/mzfs4wt';
insert objContact;*/
            
            /*saasquatch__SaaSquatch_User__c saasUser=new saasquatch__SaaSquatch_User__c();
saasUser.Name='Test SSaaSquatch';
saasUser.saasquatch__Account_Id__c='C_'+accObj.id;
saasUser.saasquatch__Contact__c=objContact.id; 
saasUser.saasquatch__Email__c='testuser@birdeye.com';
saasUser.saasquatch__First_Name__c='Om';
saasUser.saasquatch__Last_Name__c='Shankar';
saasUser.saasquatch__SaaSquatch_Combined_User_Id__c='TestTest';
saasUser.saasquatch__Referral_Code__c='PARENTID2';
saasUser.saasquatch__Referral_Link__c='http://brdeye.co/mzfs4wt';
saasUser.saasquatch__User_Id__c='1234';
insert saasUser; 
system.debug('sUser------>'+saasUser);*/
            
            /*Contact con=[SELECT id, accountid, email, Name, Refer_By__c, Referral_Email_Sent_Date_Time__c, Owner.UserRole.NAME, (SELECT id, saasquatch__Referral_Link__c FROM saasquatch__SaaSquatch_Users__r) FROM Contact WHERE id = :objContact.Id];
if(con.saasquatch__SaaSquatch_Users__r.size()>0)
{
system.debug(con);   
}
saasquatch__SaaSquatch_User__c   sUser=[ SELECT Id,Name,saasquatch__Contact__c,saasquatch__Referral_Link__c,saasquatch__Referral_Code__c FROM saasquatch__SaaSquatch_User__c LIMIT 1];
system.debug('sUser------>'+sUser);
*/
            
           /* Contact con=[SELECT id, accountid, email, Name, Refer_By__c, Referral_Email_Sent_Date_Time__c, Owner.UserRole.NAME FROM Contact WHERE id = :objContact.Id];
            Test.startTest();
            string message= ReferralTracking.sendReferral(objContact.id);
            ReferralTracking rt = new ReferralTracking();
            rt.objconid=objContact.id;
            rt.getReferralLink();
            system.debug('message------>'+message);
            Test.stopTest();
        }
    } 
    
    public static testmethod void testmethod2(){
        List<Account_SDR_Assignment__c> customSett=new List<Account_SDR_Assignment__c>();
        
        customSett.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));  
        customSett.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSett.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSett;
        
        Account accObj = new Account(Segment__c='Small Business',type='Customer',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj; 
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        objContact.Referral_link__c='http://brdeye.co/mzfs4wt';
        insert objContact;
        /*Contact objContact = new Contact();
objContact.FirstName = 'user';
objContact.LastName = 'test';
objContact.Email = 'testuser2929@birdeye.com';
objContact.Phone = '8527680015';
objContact.accountid=accObj.id;
objContact.title='Implementation POC';
objContact.campaign_name__c='Chatbot AI';
insert objContact;*/
        
       /* Test.setMock(HttpCalloutMock.class, new MockHttpResponseSaasquatchUsers());
        Test.startTest();
        string message= ReferralTracking.sendReferral(objContact.id);
        ReferralTracking rt = new ReferralTracking();
        rt.objconid=objContact.id;
        rt.getReferralLink();
        system.debug('message------>'+message);
        
        ReferralTracking.sendReferral(accObj.id);
        objContact.Referral_link__c = null;
        update objContact;
        ReferralTracking.getContact(objContact.id);
        ReferralTracking.sendReferral(objContact.id);
        Test.stopTest();
        
    } 
    
    public static testmethod void testmethod3(){
        List<Account_SDR_Assignment__c> customSett=new List<Account_SDR_Assignment__c>();
        
        customSett.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));  
        customSett.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSett.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSett;
        
        Account accObj = new Account(Segment__c='Small Business',type='Customer',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj; 
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        insert objContact;
        /*Contact objContact = new Contact();
objContact.FirstName = 'user';
objContact.LastName = 'test';
objContact.Email = 'testuser2929@birdeye.com';
objContact.Phone = '8527680015';
objContact.accountid=accObj.id;
objContact.title='Implementation POC';
objContact.campaign_name__c='Chatbot AI';
insert objContact;*/
        
        /*Test.setMock(HttpCalloutMock.class, new MockHttpResponseSaasquatchUsers());
        Test.startTest();
        string message= ReferralTracking.sendReferral(objContact.id);
        ReferralTracking rt = new ReferralTracking();
        rt.objconid=objContact.id;
        rt.getReferralLink();
        ReferralTracking.sendReferral(accObj.Id);
        system.debug('message------>'+message);
        Test.stopTest();
        
    }  */
}