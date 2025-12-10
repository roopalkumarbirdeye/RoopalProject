@isTest
public class Batch_updateCSMRepOnAccountTest {
    
    @testSetup
    static void setupData()
    {
        List<Master_Config__c> customSet1=new List<Master_Config__c>();
        customSet1.add(new Master_Config__c(Name='CSM_SMB_US_User',FieldValue__c=userinfo.getUserId()));
        customSet1.add(new Master_Config__c(Name='UpAccCsmA',FieldName__c='Account_Status__c',FieldOperator__c='!=',FieldType__c='string',FieldValue__c='Inactive'));
        customSet1.add(new Master_Config__c(Name='UpAccCsmB',QueryText__c='Customer_Segment__c != NULL'));
        customSet1.add(new Master_Config__c(Name='UpAccCsmC',FieldName__c='Customer_Segment__c',FieldOperator__c='=',FieldType__c='string',FieldValue__c='Small Business'));
        //customSet1.add(new Master_Config__c(Name='UpAccCsmD',QueryText__c='ACV__c >= 5500'));
        //customSet1.add(new Master_Config__c(Name='UpAccCsmE',QueryText__c='ACV__c < 8000'));
        customSet1.add(new Master_Config__c(Name='UpAccCsmD',QueryText__c='Birdeye_Entity__c != null'));
        customSet1.add(new Master_Config__c(Name='UpAccCsmF',QueryText__c='Onboard_Status__c = \'In progress\''));
        customSet1.add(new Master_Config__c(Name='UpAccCsmG',QueryText__c='Onboard_Status__c = \'Implemented\'')); 
        customSet1.add(new Master_Config__c(Name='UpAccCsmH',QueryText__c='Onboard_Status__c = \'Could not onboard\'')); 
        customSet1.add(new Master_Config__c(Name='UpAccCsmI',QueryText__c='Onboard_Status__c = \'Self-onboarded\'')); 
        customSet1.add(new Master_Config__c(Name='UpAccCsmJ',QueryText__c='Onboard_Status__c = \'Debooked - Held to Contract\'')); 
        customSet1.add(new Master_Config__c(Name='UpAccCsmK',QueryText__c='Onboard_Status__c = \'Implemented - Held to Contract\'')); 
        customSet1.add(new Master_Config__c(Name='UpAccCsmL',QueryText__c='Onboard_Status__c = \'Failed\'')); 
        
        
        customSet1.add(new Master_Config__c(Name='UpAccCsmQueryFilterLogic',FilterLogic__c='UpAccCsmA AND UpAccCsmB AND UpAccCsmC AND UpAccCsmD AND (UpAccCsmF OR UpAccCsmG OR UpAccCsmH OR UpAccCsmI OR UpAccCsmJ OR UpAccCsmK OR UpAccCsmL)'));//AND UpAccCsmE
        insert customSet1;
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        Id customerRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        Id prospectRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
          
        Account acc = new Account(name='TestSC',Type='Customer',RecordTypeId=customerRecordTypeId,Account_Status__c='Active',Customer_Segment__c='Small Business',Business_Type__c='Single Location',Birdeye_Entity__c='Birdeye US',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date());
        acc.Current_Contract_Start_Date__c = system.today().addDays(-70);
        Insert acc;
        Account acc1 = new Account(name='TestSC1',Type='Prospect',RecordTypeId=prospectRecordTypeId,Account_Status__c='Active',Customer_Segment__c='Small Business',Business_Type__c='Single Location',Birdeye_Entity__c='Birdeye US',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date());
        acc1.Current_Contract_Start_Date__c = system.today();
        Insert acc1;
        
        createTestUser();
        
    }
    
    @isTest
    public static void testUpdateCSMRepOnAccount ()
    {
        Double Mrr = 600;        
        Id RecordTypeIdAccount = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        
        User marketingUser = [Select id,name,UserroleID,Userrole.Name  from User where username='randomuser9876543@salesforceTest.com'];
        system.debug('Name - ' +marketingUser.Name);
        //CC_Rep__c=marketingUser.Id
       // system.runAs(marketingUser){
            Account accObj = new Account(recordtypeid=RecordTypeIdAccount,Segment__c='Small Business',account_status__c='Active',Name='Test Account',MRR__c=600,Type='Customer',Onboard_Status__c='In progress');
            insert accObj;
            Account accObj2 = new Account(OwnerId = marketingUser.Id,recordtypeid=RecordTypeIdAccount,Segment__c='Small Business',account_status__c='Active',Name='Test Account2',MRR__c=600,Type='Customer',Onboard_Status__c='In progress');
            accObj2.Current_Contract_Start_Date__c = system.today();
            accObj2.Birdeye_Entity__c = 'Birdeye US';
            insert accObj2;
        	
            
        
            Account insertedAcc = [Select id,Segment__c, ACV__c,Birdeye_Entity__c,OwnerId,Account_Status__c,CC_Rep__c,name,MRR__c,RecordType.Name from Account where name='Test Account'];
            system.debug('Id - '+insertedAcc.Id+ 'Account Segment - ' +insertedAcc.Segment__c+ ' and ACV = ' +insertedAcc.ACV__c+ ' and Status ' +insertedAcc.Account_Status__c + ' CSM Rep - ' +insertedAcc.CC_Rep__c + 'MRR - ' +insertedAcc.MRR__c+ 'account status - ' +insertedAcc.Account_Status__c+ 'recordtypename - '+insertedAcc.RecordType.Name);
            insertedAcc.Customer_Segment__c='Small Business';
            insertedAcc.Current_Contract_Start_Date__c = system.today().addDays(-70);
            insertedAcc.Birdeye_Entity__c = 'Birdeye US';
            insertedAcc.OwnerId = marketingUser.Id;
            update insertedAcc;
            system.debug('insertedAcc:::'+insertedAcc);
            system.debug('@@@REPIS>>>'+ Master_Config__c.getInstance('CSM_SMB_US_User')?.fieldvalue__c);
         //AND CC_Rep__r.Name='Marketing User'
            List<Account> accList = [Select id,Name,CC_Rep__c,Current_Contract_Start_Date__c,Customer_Segment__c,Account_Status__c,Onboard_Status__c,ACV__c,Birdeye_Entity__c FROM Account where ( Onboard_Status__c = 'In progress'  or  Onboard_Status__c = 'Implemented' ) AND Account_Status__c != 'Inactive' AND Customer_Segment__c != NULL  and  Customer_Segment__c = 'Small Business'];//AND ACV__c >= 5500  and  ACV__c < 8000
            system.debug('accList.size-' +accList.size());
            
            test.startTest();
            Batch_updateCSMRepOnAccount obj = new Batch_updateCSMRepOnAccount();
            Database.QueryLocator ql = obj.start(null);
            obj.execute(null,accList);
            obj.Finish(null);
            test.stopTest();
        //}
    }
    
    
    
    static testMethod void testUpdateCSMRepOnAccountSceduler(){
        Test.StartTest();
        Schedule_Batch_updateCSMRepOnAccount updateCSM= new Schedule_Batch_updateCSMRepOnAccount();
        String sch = '0 0 23 * * ?';
        String jobId = System.schedule('SchedulerRetrial',sch,updateCSM);
        Test.StopTest(); 
    }
    
    @future
    private static void createTestUser() {
        Profile userProf = [SELECT Id FROM Profile WHERE Name='System Administrator'];
        UserRole userRole = [SELECT Id FROM UserRole WHERE Name='Executive'];
        
        //Create marketing user for reference
        User u = new User(
            alias = 'bbird', email='random@salesforce.com', 
            emailencodingkey='UTF-8', lastname='User',firstName='Marketing', 
            localesidkey='en_US', languagelocalekey='en_US',
            profileid = userProf.Id, userroleid = userRole.Id,
            timezonesidkey='America/Los_Angeles',
            username='randomuser9876543@salesforceTest.com');
        
        //Insert Marketing User record
        insert u;
    }
    
}