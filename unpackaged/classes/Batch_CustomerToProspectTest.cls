@isTest
public class Batch_CustomerToProspectTest {
    @testSetup
    static void setupData()
    { List<Master_Config__c> customSet1=new List<Master_Config__c>();
     customSet1.add(new Master_Config__c(Name='CustomerToProspectA',FieldName__c='Account_Status__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Active'));
     customSet1.add(new Master_Config__c(Name='CustomerToProspectB',FieldName__c='Type',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Customer'));
     customSet1.add(new Master_Config__c(Name='Exclude_ChildCalculation',FieldValue__c=UserInfo.getUserId()));
     customSet1.add(new Master_Config__c(Name='CustomerToProspectC',QueryText__c='Parentid = null'));
     customSet1.add(new Master_Config__c(Name='CustomerToProspectD',FieldName__c='Auto_Renew__c',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='True'));
     customSet1.add(new Master_Config__c(Name='CustomerToProspectE',QueryText__c='Current_Contract_End_Date__c = THIS_QUARTER'));
     customSet1.add(new Master_Config__c(Name='CustomerToProspectQueryFilterLogic',FilterLogic__c='CustomerToProspectA AND CustomerToProspectB AND CustomerToProspectC'));
     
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
     
    }
    @isTest
    static void testCustomerToProspect()
    {   
        List<User> CSMs = new List<User>();
        CSMs = [Select Id, Name, UserRole.Name, IsActive from User where IsActive = true AND UserRole.Name like '%CSM-MidMarket%' limit 1];
        Account acc = new Account(name='test11',accountnumber='511321332',segment__c='Enterprise', Total_Past_Due__c =500, Parentid = null ,Type='Customer',MRR__c =4000.00);
        insert acc;
        system.debug('acc==>'+acc);
        Account acc2 = new Account(name='test12',accountnumber='5114521332',segment__c='Enterprise', Total_Past_Due__c =500, Parentid = null ,Type='Customer',MRR__c =1000.00);
        insert acc2;
        Account acc3 = new Account(name='test12',accountnumber='5114521336',segment__c='Enterprise', Total_Past_Due__c =500, Parentid = null ,Type='Customer',MRR__c =1000.00, Industry = 'Advertising / Media / Agency', Account_Status__c = 'Active');
        insert acc3;
        Account acc4 = new Account(name='test12',accountnumber='5114521382',segment__c='Enterprise', Total_Past_Due__c =500, Parentid = null ,Type='Customer',MRR__c =1000.00, Account_Status__c = 'Active', CC_Rep__c = UserInfo.getUserId());
        if(CSMs.size() > 0){
            acc4.CC_Rep__c = CSMs[0].Id;
        }
        insert acc4;
        system.debug('acc2==>'+acc2);
        Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'test.shankar@birdeye.com';
        objContact.Phone = '9111114122';
        objContact.mobilePhone = '9122111122';
        objContact.accountid= acc2.id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        objContact.Title = 'Test Title';
        objContact.Department__c = 'Sales';
        objContact.Seniority_Level__c  = 'Manager';
        insert objContact;
        Contact objContact2 = new Contact();
        objContact2.FirstName = 'user2';
        objContact2.LastName = 'test2';
        objContact2.Email = 'test.shankar1@birdeye.com';
        objContact2.Phone = '9111111122';
        objContact2.mobilePhone = '9122111122';
        objContact2.accountid= acc.id;
        objContact2.title='Implementation POC';
        objContact2.campaign_name__c='Chatbot AI';
        objContact2.Title = 'Test Title';
        objContact2.Department__c = 'Sales';
        objContact2.Seniority_Level__c  = 'Manager';
        insert objContact2;
        system.debug('objContact2==>'+objContact2);
          List<Opportunity> lstOpportunity=new List<Opportunity>();
       Date db = date.today().addDays(-80);
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='Closed Won',CloseDate=db, Type='New Business'));
         lstOpportunity.add(new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp2',Stagename='Qualify',CloseDate=datetime.now().date(), Type='Renewal'));
          lstOpportunity.add(new Opportunity(Accountid=acc2.id,Term__c='Annual',name='Test Opp3',Stagename='Closed Won',CloseDate=datetime.now().date(), Type='Existing Business'));
        lstOpportunity.add(new Opportunity(Accountid=acc2.id,Term__c='Annual',name='Test Opp4',Stagename='Closed Won',CloseDate=datetime.now().date(), Type='Renewal'));
 system.debug('lstOpportunity==>'+lstOpportunity);
        insert lstOpportunity;
        system.debug('lstOpportunity**'+lstOpportunity);
        Acc.Account_Status__c ='Active';
        Update Acc;
        Acc2.Account_Status__c ='Active';
        Update Acc2;
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseNPS());
        test.startTest();
        String query;
        Batch_CustomerToProspect shn = new Batch_CustomerToProspect(); 
        database.executeBatch(shn );
        
       Schedule_Batch_CustomerToProspect sh1 = new Schedule_Batch_CustomerToProspect();
        
       String sch = '0 0 23 * * ?';
       system.schedule('Test Customer to prospect', sch, sh1); 
        test.stopTest();
        
    }
    
    @isTest
    static void sendEmailToRepTest(){
        Map<String, String> mapQuoteTorep = new Map<String,String>();
        mapQuoteTorep.put('a6qEk000000WZHBIA4', 'test User');
        BatchProcessUtil.sendEmailToRep(mapQuoteTorep,mapQuoteTorep);
    }

}