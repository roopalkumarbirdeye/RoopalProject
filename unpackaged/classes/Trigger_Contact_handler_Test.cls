@istest
public class Trigger_Contact_handler_Test
{
    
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
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
        
        Test.setMock(HttpCalloutMock.class, new MockHttpCampaignCallout());
        List<Campaign> CampaignList = new List<Campaign>();
        Campaign CampaignObj= new Campaign();
        CampaignObj.Name='Testing1';
        CampaignObj.IsActive=true;
        CampaignObj.StartDate=system.today();
        CampaignObj.EndDate=Datetime.now().dategmt().addMonths(1);
        CampaignObj.status='Planned';
        CampaignList.add(CampaignObj);
        
        Campaign CampaignObj1= new Campaign();
        CampaignObj1.Name='Testing2';
        CampaignObj1.IsActive=true;
        CampaignObj1.StartDate=system.today();
        CampaignObj1.EndDate=Datetime.now().dategmt().addMonths(1);
        CampaignObj1.status='Planned';
        CampaignList.add(CampaignObj1);
        
        insert CampaignList;
        
    }
    
    public static testmethod void testmethod1(){
        
        //List<sObject> ls = Test.loadData(Account_SDR_Assignment__c.sObjectType, 'Assignment_SDR_Test');
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj; 
        
        Upsell_campaign__c objUpsell = new Upsell_campaign__c(name='Chatbot AI',subject__c='Upsell',ownerid__c=userinfo.getuserid(),enabled__c=true);
        insert objUpsell;
        
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.user_title__c = 'Implementation POC';
        insert objContact; 
        objContact.title = 'X';
        update objContact;         
        
    }
    
    //to test before insert in trigger
    public static testmethod void testmethod2(){
        //List<sObject> ls = Test.loadData(Account_SDR_Assignment__c.sObjectType, 'Assignment_SDR_Test');
        Upsell_campaign__c objUpsell = new Upsell_campaign__c(name='Chatbot AI',subject__c='Upsell',ownerid__c=userinfo.getuserid(),enabled__c=true);
        insert objUpsell;
        
        List<Account> tempAccountToInsert=new List<Account>();
        List<Contact> tempContactToInsert=new List<Contact>();
        
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        Account accObj1 = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));        
        tempAccountToInsert.add(accObj);
        tempAccountToInsert.add(accObj1);   
        insert tempAccountToInsert;
        
        //insert accObj; 
        tempContactToInsert.add(new Contact(FirstName = 'user',LastName = 'test',accountid=tempAccountToInsert.get(0).id,HasOptedOutOfEmail = true,
                                            Title='Implementation POC', Department__c = 'Sales', Seniority_Level__c  = 'Manager'));   
        tempContactToInsert.add(new Contact(FirstName = 'user',LastName = 'test',accountid=tempAccountToInsert.get(0).id,HasOptedOutOfEmail = false,
                                            Title='Implementation POC', Department__c = 'Sales', Seniority_Level__c  = 'Manager')); 
        
        insert tempContactToInsert;
    }
    
    public static testmethod void testAddToCampaignMember(){
        
        Campaign c1=[select Id from Campaign where Name=:'Testing1'];
        
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj;
        
        Upsell_campaign__c objUpsell = new Upsell_campaign__c(name='Chatbot AI',subject__c='Upsell',ownerid__c=userinfo.getuserid(),enabled__c=true);
        insert objUpsell;
        
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.user_title__c = 'Implementation POC';
        objContact.Campaign_Id__c = c1.Id;
        insert objContact;
        
    }
    
    public static testmethod void testUpdateChannelOnCampaignFieldUpdateOnContact(){
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj;
        
        Upsell_campaign__c objUpsell = new Upsell_campaign__c(name='Chatbot AI',subject__c='Upsell',ownerid__c=userinfo.getuserid(),enabled__c=true);
        insert objUpsell;
        
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.user_title__c = 'Implementation POC';
        objContact.Lead_Medium__c = 'ORGANIC';
        objContact.Lead_Campaign__c = 'SEO';
        objContact.Campaign_Name__c= 'PAID PROFILES';
        insert objContact;
    }
}