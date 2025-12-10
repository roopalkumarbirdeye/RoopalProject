@isTest
private class SAL_VPApprovalControllerTest {
    

    @testsetup
    public static Void testsetup()
    {
        List<Master_Config__c> customSet1=new List<Master_Config__c>();
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchA',FieldName__c='Account_Status__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Active'));
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchB',FieldName__c='Type',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Customer'));
         customSet1.add(new Master_Config__c(Name='Exclude_ChildCalculation',FieldValue__c=UserInfo.getUserId()));
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchC',QueryText__c='Parentid = null'));
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchD',FieldName__c='Auto_Renew__c',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='True'));
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchE',QueryText__c='Current_Contract_End_Date__c = THIS_QUARTER'));
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchQueryFilterLogic',FilterLogic__c='CustomerSegmentbatchA AND CustomerSegmentbatchB AND CustomerSegmentbatchC AND ( NOT(CustomerSegmentbatchD AND CustomerSegmentbatchE))'));
         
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
        
        Account acc = new Account(name='test11',Birdeye_Entity__c = 'Birdeye US', accountnumber='511321332',segment__c='Enterprise', Total_Past_Due__c =500, Parentid = null ,Type='Customer',MRR__c =1000.00);
        insert acc;
        Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'test.shankar@birdeye.com';
        objContact.Phone = '9111114122';
        objContact.mobilePhone = '9122111122';
        objContact.accountid= acc.id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        objContact.Title = 'Test Title';
        objContact.Department__c = 'Sales';
        objContact.Seniority_Level__c  = 'Manager';
        insert objContact;
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        Date db = date.today().addDays(-80);
        lstOpportunity.add(new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='Discovery',CloseDate=db, Type='New Business',Opportunity_Sales_Segment__c='Channel'));
        insert lstOpportunity;
    }
    
     static testMethod void getOpportunityDataTest(){
        String oppId = [SELECT ID FROM OPPORTUNITY LIMIT 1].Id;
        Test.startTest();
            SAL_VPApprovalController.getOpportunityData(oppId );
            SAL_VPApprovalController.getValidUserForApproval(oppId );
            SAL_VPApprovalController.getOpportunityData(oppId );
            SAL_VPApprovalController.sendEmailForSALVPApproval(oppId );
            SAL_VPApprovalController.getOppJsonData(oppId );
            SAL_VPApprovalController.salesVPResponse(oppId, [SELECT ID,SAL_VP_Approval_Response__c FROM OPPORTUNITY LIMIT 1].SAL_VP_Approval_Response__c,'Approved' );
             SAL_VPApprovalController objcls = new SAL_VPApprovalController();
             objcls.opportunityId = oppId;
             objcls.getSalData();
            
            
        Test.StopTest(); 
    } 
    

}