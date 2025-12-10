@isTest
Public Class Schedule_SendNotificationsSMBOpp_Test
{
    @testsetup
    public static void setupData()
    {
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        //Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account',Refresh_Date__c=date.today().adddays(-7),Onboard_Scheduled_For__c=date.today());
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account',Onboard_Scheduled_For__c=date.today());    
        insert accObj;	 
        
    /*    Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=accObj.id;
        objContact.title='Implementation POC';
        insert objContact;   */
        
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        insert objContact; 
        
        Opportunity opp = new Opportunity(Accountid=accObj.id,Term__c='Annual',name='Test Opp',Stagename='1. Qualify',CloseDate=datetime.now().date());
        insert opp;
        
        opp.stagename='3. Demo';
        update opp;
        
        Emailtemplate Etemp = [Select id from emailtemplate where folder.name='SMB Alerts' limit 1];
        
        List<Opp_Stages_SMB__c> lstOppStages = new List<Opp_Stages_SMB__c>();    
        Opp_Stages_SMB__c op1 = new Opp_Stages_SMB__c(Bcc_Recipients__c='test@test.com',Role_recipients__c='00E36000000fEyq',email_recipients__c='test@birdeye.com',Alert_Manager__c=true,Alert_Owner__c=true,name='3. Demo-0-AE',Email_Template_ID__c=Etemp.id,StageName__c='3. Demo');
        lstOppStages.add(op1);
        
        insert lstOppStages; 
    }
    
    
    public static testmethod void testmethod1()
    {
        
        test.starttest();
        
        Schedule_SendNotificationsSMBOppStages m1= new Schedule_SendNotificationsSMBOppStages();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        test.stoptest();    
        
    }
    
}