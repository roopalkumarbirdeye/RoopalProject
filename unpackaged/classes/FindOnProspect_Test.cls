/**
* This class contains unit tests for validating the behavior of Apex classes
*/
@isTest
private class FindOnProspect_Test{
    
    @testSetup
    static void setupTestData (){
         List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
         Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;       
      /*  Id profileidSDR=[select id from profile where name='SDR' limit 1 ].id;
        Id roleIdSDR =  [select id from userrole where name='Small Business SDR' limit 1 ].id;
        
        Id profileidSale=[select id from profile where name='System Administrator' limit 1 ].id;
        Id roleIdSales =  [select id from userrole where name='Small Business Sales Rep 1' limit 1 ].id;
        
        createTestUser('test1111.user1@test.com','test.user112@test.com',profileidSDR,roleIdSDR,'1-9');
        createTestUser('test2133.user2@test.com','test.user222@test.com',profileidSale,roleIdSales,'10-24');*/
           
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;  
        
        Lead leadObj= new Lead( LastName = 'Test Dental',status='Downgrade- Bad/Data',website='www.google.com', OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Paid Social', Company = 'Testco', Email = 'tester@test.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        insert leadObj;
         Lead leadObj1= new Lead( LastName = 'Test Dental',status='Downgrade- Bad/Data',website='www.google.com', OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Paid Social', Company = 'Testco', Email = 'tester1@test.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2);
        insert leadObj1;      
     }     

      
      static testMethod void getQueryText(){
      
       Lead leadObj=[Select Id from Lead where Email='tester@test.com'];
       Lead leadObj1=[Select Id from Lead where Email='tester1@test.com'];

      Test.starttest();
       
User u1=[Select id from User where Profile.Name='System Administrator' And IsActive = true LIMIT 1];        
        
        Account acc1=new Account();
        acc1.Domain_Name__c='flipkart.com';
        acc1.Name='test';
        acc1.type='Prospect';
        acc1.Ownerid=u1.Id;
        insert acc1;
               
        opportunity opp=new opportunity();
        opp.AccountId=acc1.id;
        opp.StageName='1. Qualify';
        opp.Name='Test';
        opp.CloseDate=date.today();
        insert opp;
        
        opportunity opp1=new opportunity();
        opp1.AccountId=acc1.id;
        opp1.StageName='1. Qualify';
        opp1.Name='Test';
        opp1.CloseDate=date.today();
        opp1.Lead_name__c=leadObj.Id;
        insert opp1;
        
        opportunity opp2=new opportunity();
        opp2.AccountId=acc1.id;
        opp2.StageName='1. Qualify';
        opp2.Name='Test';
        opp2.CloseDate=date.today();
        opp2.Lead_name__c=leadObj1.Id;
        insert opp2;
     
       FindOnProspector.getLeadDetails(leadObj1.id);
       //FindOnProspector.getLeadDetails(acc1.Id);
       FindOnProspector.getAccountDetails(acc1.id);
       FindOnProspector.getOppDetails(opp.id);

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
        //Current_Assigned_Accounts__c=0,
       // Is_Available_SDR_Routing__c=true,
       // Threshold_Count_SDR__c=300,
        Title = 'Territory Manager',
        userroleid=roleId
      );
  
      insert u;
    }
    
    
}