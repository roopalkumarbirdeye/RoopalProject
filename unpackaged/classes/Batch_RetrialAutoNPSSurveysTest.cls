/*
@Name:Om Shankar
@Change:New
@Created Date:- 22/07/2022
@ as part of BIRDEYE-87162

@Description :Test Class for Batch_RetrialAutoNPSSurveys
*/
@isTest
private class Batch_RetrialAutoNPSSurveysTest {
    
    @testSetup
    static void setupdata(){
        
        List<NPS_Send_API__c> npsConfig= new List<NPS_Send_API__c>();
        npsConfig.add(new NPS_Send_API__c(Name='api_key#',Value__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd') );
        npsConfig.add(new NPS_Send_API__c(Name='bid#',Value__c='155000830365028') );
        npsConfig.add(new NPS_Send_API__c(Name='endPoint#',Value__c='http://api.demo14.birdeye.com:8080/resources/v1/customer/checkin?') );
        npsConfig.add(new NPS_Send_API__c(Name='isEnabled#',Value__c='True') );
        npsConfig.add(new NPS_Send_API__c(Name='surveyId#',Value__c='2773') );
        npsConfig.add(new NPS_Send_API__c(Name='surveyEmailTemplateId#',Value__c='5947') );
        npsConfig.add(new NPS_Send_API__c(Name='surveySmsTemplateId#',Value__c='75975') );
        npsConfig.add(new NPS_Send_API__c(Name='Autonps#Tag',Value__c='autonps') );
        insert npsConfig;
        //insert filter on NPS Objects
        List<Master_Config__c> customSet1=new List<Master_Config__c>();
        customSet1.add(new Master_Config__c(Name='RANPSA',FieldName__c='Survey_Status__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Failed'));
        customSet1.add(new Master_Config__c(Name='RANPSB',QueryText__c='CreatedDate = TODAY'));
        customSet1.add(new Master_Config__c(Name='RANPSQueryFilterLogic',FilterLogic__c='RANPSA AND RANPSB'));
        customSet1.add(new Master_Config__c(Name='RTaskA',QueryText__c='Subject !=null'));
        customSet1.add(new Master_Config__c(Name='RTaskB',QueryText__c='ORDER BY CREATEDDATE DESC LIMIT 1'));
        customSet1.add(new Master_Config__c(Name='RTaskSubQueryFilterLogic',FilterLogic__c='RTaskA RTaskB'));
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
                
        
        List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        
        SIList.add(SI1);
        
        insert SIList;
        
        List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 1];
        Account accObj = new Account(recordTypeid='01236000000OgawAAC',type='Customer',Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj;
        
        List<Contact> lstContact=new List<Contact>();
        Integer i=0;
        
        Contact objContact = new Contact();
        objContact.FirstName = 'Test '+i;
        objContact.LastName = accobj.Name;
        objContact.accountId= accobj.Id;
        objContact.Email = 'test'+i+'@mailinator.com';
        objContact.Phone = '4696643650';
        objContact.HasOptedOutOfEmail =false;
        objContact.Title = 'Test Title';
        objContact.Department__c = 'Sales';
        objContact.Seniority_Level__c  = 'Manager';
        lstContact.add(objContact);
        
        insert lstContact;
        NPS_Survey_Request__c npsObj=new NPS_Survey_Request__c();
        npsObj.Account__c=accobj.id;
        npsObj.Contact__c=lstcontact.get(0).id;
        npsObj.Survey_Frequency__c='Three';
        npsObj.Survey_Status__c='Failed';
        insert npsObj;
        
        NPS_Survey_Request__c npsObjDel =new NPS_Survey_Request__c();
        npsObjDel.Account__c=accobj.id;
        npsObjDel.Contact__c=lstcontact.get(0).id;
        npsObjDel.Survey_Frequency__c='Three';
        npsObj.Survey_Status__c='Failed';
        insert npsObjDel;
       
        Task t1 = new Task(subject='NPS Survey Request: NPS-000072144 | NPS Automated API Check-In Failed ',whatid=npsObj.id,type='Other',Description='Another customer with same phone already present');
        insert t1;
        
    }
    
    
    
    
   static testMethod void testReTrialautomatedNPSSurveysBatch(){
        
        Test.StartTest();
        
        Batch_RetrialAutoNPSSurveys  failedSurvey= new Batch_RetrialAutoNPSSurveys();
        ID batchprocessid = Database.executeBatch(failedSurvey,5);
        Test.StopTest(); 
        
    }
    
    static testMethod void testBatch_RetrialAutoNPSSurveysScheduler(){
        Test.StartTest();
        Scheduler_Batch_RetrialAutoNPSSurveys Survey= new Scheduler_Batch_RetrialAutoNPSSurveys();
        String sch = '0 0 23 * * ?';
        String jobId = System.schedule('SchedulerRetrial',sch,Survey);
        Test.StopTest(); 
    }
   
    
}