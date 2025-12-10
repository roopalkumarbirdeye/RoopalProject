@isTest
public class TAF_CampaignMember_Test {
    
    @testSetup
    static void setupTestData (){
        
        List<Master_Config__c> mconf=new List<Master_Config__c>();
        mconf.add(new Master_Config__c(Name='BusinessHours',FieldValue__c='01m36000000XcYb'));
        insert mconf;
        
        List<Lead_Escalations__c> ldConfig=new List<Lead_Escalations__c>();
        ldConfig.add(new Lead_Escalations__c(Name='Small Business',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Channel',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Commercial',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Enterprise',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Mid Market',Escalation_Level1__c=120,Escalation_Level2__c=240));
        insert ldConfig;        
        
        Lead_Duplicate_Check_Access__c lDCA=new Lead_Duplicate_Check_Access__c();
        lDCA.SetupOwnerId=UserInfo.getUserId();
        insert lDCA;
        
        list<Copy_Lead_Attribution_Lead__c> lstclc = new List<Copy_Lead_Attribution_Lead__c>();
        Copy_Lead_Attribution_Lead__c clc = new Copy_Lead_Attribution_Lead__c(name='Enabled',enabled__c=true);
        lstclc.add(clc);
        Copy_Lead_Attribution_Lead__c clc1 = new Copy_Lead_Attribution_Lead__c(name='Lead_campaign__c',source_field__c='Lead_campaign__c');
        lstclc.add(clc1);
        
        Clone_Converted_Lead_Config__c ccc = new Clone_Converted_Lead_Config__c(name='Small Business',enabled__c=true);
        insert ccc;
        
        Lead_Clone_Config__c lcc = new Lead_Clone_Config__c(name='clone1',source_field__c='lastname',target_field__c='lastname');
        insert lcc;
        
        Lead_Clone_Config__c lcc1 = new Lead_Clone_Config__c(name='remove1',source_field__c='phone');
        insert lcc1;
        
        insert lstclc;
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<DomainName__c> cstdoma=new List<DomainName__c>();
        cstdoma.add(new DomainName__c(Name='gmail.com'));
        insert cstdoma;
        
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true, Fallback_for_All__c = true );
        scList.add(sc);
        
        insert scList;
        
        Campaign CampaignObj= new Campaign();
        CampaignObj.Name='Testing1';
        CampaignObj.IsActive=true;
        CampaignObj.StartDate=system.today();
        CampaignObj.EndDate=Datetime.now().dategmt().addMonths(1);
        CampaignObj.status='Planned';
        insert CampaignObj;
        
        List<Lead_add_user_config__c> configList = new List<Lead_add_user_config__c>{ new Lead_add_user_config__c( Name = 'Lead Add User', Api_Key__c = 'uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd', Api_Url__c = 'http://api.demo17.birdeye.com:8080/resources/v1/user/signup', Api_Timeout__c = 6000, enabled__c=true)};
        insert configList;
        
        Integer month = date.today().month()-1;
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;
        
        List<Lead> lstToBeInsert = new List<Lead>();
        
        Lead leadObj= new Lead( LastName = 'Test Dental',status='Downgrade- Bad/Data',website='www.google.com', OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@test.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        leadObj.Title = 'Test Title';
        leadObj.Department__c='Executive';
        leadObj.Seniority__c='Founder/Owner';
        lstToBeInsert.add(leadObj);
        insert lstToBeInsert;
        
    }
    
    @isTest
    static void CampaignMemberTest(){
        Test.startTest();
        List<Sub_Industry__c> SIList1 = [select Id from Sub_Industry__c];
        Campaign c1=[select Id from Campaign where Name=:'Testing1'];
        List<Lead> lstToBeInsert=new List<Lead>(); 
        Lead leadObj= new Lead( LastName = 'Test Dental',Campaign_id__c=c1.Id, OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-20),MQL_DateTime__c=datetime.now().adddays(-15),LeadSource='Web Lead',Lead_Campaign__c ='bingjkj',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester12@test.com', Status = 'Open',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        lstToBeInsert.add(leadObj);
        insert lstToBeInsert;
        Test.stopTest();
    }
}