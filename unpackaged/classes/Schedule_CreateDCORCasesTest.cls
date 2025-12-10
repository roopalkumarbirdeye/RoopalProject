@IsTest
public class Schedule_CreateDCORCasesTest {
    @testSetup
    static void setupdata(){
        List<Account_SDR_Assignment__c> sdrCustomSet=new List<Account_SDR_Assignment__c>();
        sdrCustomSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        sdrCustomSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        sdrCustomSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        sdrCustomSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        sdrCustomSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        sdrCustomSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        sdrCustomSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert sdrCustomSet;
        
        List<Master_Config__c> customSet=new List<Master_Config__c>();
        customSet.add(new Master_Config__c(Name='DCOR Criteria',fieldvalue__c='0'));
        customSet.add(new Master_Config__c(Name='DCORCaseA',FieldName__c='Subject',FieldOperator__c='like',FieldType__c='string',FieldValue__c='%#DCOR%'));
        customSet.add(new Master_Config__c(Name='DCORCaseB',FieldName__c='isclosed',FieldOperator__c='=',FieldType__c='boolean',FieldValue__c='true'));
        customSet.add(new Master_Config__c(Name='DCORCaseC',QueryText__c='DAY_ONLY(ClosedDate)=: DCORdate'));
        customSet.add(new Master_Config__c(Name='DCORCaseQueryFilterLogic',FilterLogic__c='DCORCaseA AND DCORCaseB AND DCORCaseC'));
        customSet.add(new Master_Config__c(Name='DCORChildCaseA',FieldName__c='Subject',FieldOperator__c='like',FieldType__c='string',FieldValue__c='%#DCOR30%'));
        customSet.add(new Master_Config__c(Name='DCORChildCaseQueryFilterLogic',FilterLogic__c='DCORChildCaseA'));
        
        //List<sObject> ls = Test.loadData(Account_SDR_Assignment__c.sObjectType, 'Assignment_SDR_Test');
        
        List<Account_SDR_Manager__c> customSetMgr=new List<Account_SDR_Manager__c>();
        customSetMgr.add(new Account_SDR_Manager__c(Name='1-4',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='10-24',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='100+',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='25-99',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='5-9',Value__c='005360000021APu'));
        insert customSetMgr;
        
        List<Detractor_followup_Config__c> detFollowUp = new  List<Detractor_followup_Config__c>();
        detFollowUp.add(new Detractor_followup_Config__c(Name='DCORA',Type__c='DCOR',Industry__c='All',Send_to_Manager__c=false,case_owner__c=userinfo.getuserid(),Additional_Recipient__c='om.shankar@birdeye.com'));
        insert detFollowUp;
        
        
        insert customSet;
        //create test Account 
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business',account_Status__c='Active');
        insert acc;
        //Create a test Contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'Test';
        objContact.LastName = 'Nps';
        objContact.Email = 'Om.shankar@mailinator.com';
        objContact.Phone = '(469) 664-3650';
        objContact.AccountId=acc.Id;
        insert objContact;*/
        //Create a test case
        
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'testing NPS email and sms after case closure';
        c.type='support';
        c.Case_Reason_dependent__c='Onboard';
        c.modules__c='New Onboard';
        c.sendnpssurvey__c='Onboard';
        c.origin='Email';
        c.subject='test';
        c.accountid=acc.id;
        insert c;
        
        c.status = 'Closed';
        update c;
        
        Case newCase = new Case(subject=Label.DCOR_Subject.replace('<score>',String.valueOf(1)));
        newCase.contactid=objContact.id;
        newCase.ownerid=userinfo.getuserid();
        newCase.accountid=acc.id;
        newCase.parentid=c.id;
        newCase.Description='';
        newCase.type='Support';
        newCase.Priority= 'Medium';
        newCase.Case_Reason_dependent__c='Task';
        newCase.Modules__c='Account';  
        newCase.Survey_Type__c='DCOR'; 
        newCase.Origin='System generated';                 
        insert newCase;
        
        newCase.status='Closed';
        update newCase;
        
        
        
    }
    
    static testMethod void CreateDCORCasesTest(){
        Test.startTest();
        Schedule_CreateDCORCases m = new Schedule_CreateDCORCases();
        String sch = '0 41 10 ? * * ';
        String jobID = system.schedule('Create DCOR 30', sch, m);
        Test.StopTest(); 
    }
    
}