@isTest
private class LeadSyncTest {
    
    @testSetup
    static void setupTestData (){
        
        //Testing Deployment
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
    }
    
    static testMethod void testLeadConvert(){
        
        
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' )
        };
        insert SIList1;
        
        //List<Lead> lstToBeInsert = new List<Lead>();
        Task taskCreate = new Task(Status = 'Completed',Priority = 'Normal',Subject = 'Dummy subject' ,ActivityDate = system.today());
        insert taskCreate;
        Task taskCreate2 = new Task(Status = 'Completed',Priority = 'Normal',Subject = 'Dummy subject' ,ActivityDate = system.today());
        insert taskCreate2;
        Lead leadObj1= new Lead( LastName = 'Tester Dental', LeadSource='Outbound Lead',Lead_Campaign__c ='referral',Lead_Sub_Campaign__c ='sikka',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester1@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        insert leadObj1;
        taskcreate.WhoId = leadObj1.Id  ; 
        update taskcreate;
        leadObj1.Status='New';
        leadObj1.MQL_DateTime__c=datetime.now();
        leadObj1.Expired_Date__c=Date.today().adddays(-40);
        leadObj1.Title = 'Test Title';
        leadObj1.Department__c = 'Sales';
        leadObj1.Seniority__c = 'Manager';
        update leadObj1;
        //Second Lead
        Lead leadObj2= new Lead( LastName = 'Tester2 Dental2', LeadSource='Outbound Lead',Lead_Campaign__c ='referral',Lead_Sub_Campaign__c ='sikka',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tes34r1@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        insert leadObj2;
        taskcreate2.WhoId = leadObj2.Id  ; 
        update taskcreate2;
        leadObj2.Status='New';
        leadObj2.MQL_DateTime__c=datetime.now();
        leadObj2.Expired_Date__c=Date.today().adddays(-40);
        leadObj2.Title = 'Test Title';
        leadObj2.Department__c = 'Sales';
        leadObj2.Seniority__c = 'Manager';
        update leadObj2;
        
        Test.startTest();
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(leadObj1.id);
        lc.setOwnerId(UserInfo.getUserId());
        //LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setConvertedStatus('Converted');
        System.debug('Lead before conversion-->'+lc);
        IndustrySubcategory_Helper.UpdateDone=true;
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        system.debug( 'Errors are ' + lcr.getErrors() );
        system.assert( lcr.isSuccess() );
        
        
        Database.LeadConvert lc2 = new Database.LeadConvert();
        lc2.setLeadId(leadObj2.id);
        lc2.setOwnerId(UserInfo.getUserId());
        lc2.setDoNotCreateOpportunity(TRUE);
        //LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc2.setConvertedStatus('Converted');
        Database.LeadConvertResult lcr2 = Database.convertLead(lc2);
        system.assert( lcr2.isSuccess() );
        
        Test.stopTest();
        
    }
    
    static testMethod void testLeadConvert2(){
        Account acc2 = new Account(name='Test',Subscription_Expiration_Date__c=Date.today(),Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc2;
        
        Task taskCreate = new Task(whatid = acc2.Id,Status = 'Completed',Priority = 'Normal',Subject = 'Dummy subject' ,ActivityDate = system.today());
        insert taskCreate;
        
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' )
                };
                    insert SIList1;
        
        //List<Lead> lstToBeInsert = new List<Lead>();
        Lead leadObj1= new Lead( LastName = 'Tester Dental', LeadSource='Outbound Lead',Lead_Campaign__c ='referral',Lead_Sub_Campaign__c ='sikka',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester1@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        insert leadObj1; 
        
        leadObj1.Status='New';
        leadObj1.MQL_DateTime__c=datetime.now();
        leadObj1.Expired_Date__c=Date.today().adddays(-40);
        leadObj1.Title = 'Test Title';
        leadObj1.Department__c = 'Sales';
        leadObj1.Seniority__c = 'Manager';
        update leadObj1;
        Test.startTest();
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(leadObj1.id);
        lc.accountid=acc2.id;
        
        lc.setOwnerId(UserInfo.getUserId());
        //LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        lc.setConvertedStatus('Converted');
        System.debug('Lead before conversion-->'+lc);
        IndustrySubcategory_Helper.UpdateDone=true;
        Database.LeadConvertResult lcr = Database.convertLead(lc);
        system.debug( 'Errors are ' + lcr.getErrors() );
        system.assert( lcr.isSuccess() );
        
        Test.stopTest();
        
    }
    
}