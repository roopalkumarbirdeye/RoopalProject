@isTest
private class customTaskListControllerTest {
    //create An Account,Contact,Lead,Opportunity and Task of type Email and calls
    @testSetup
    static void setupdata(){
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<sObject> ls = Test.loadData(RelatedTasksOnObject__c.sObjectType, 'RelatedTasksOnObject');
        List<Account> lstAccount=new List<Account>();
        lstAccount.add(new Account(name='test 1',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid()));
        lstAccount.add(new Account(name='test 2',segment__c='Small Business',account_Status__c='Active',onboard_rep__c=userinfo.getuserid()));
        insert lstAccount;
        List<Contact> listOfContacts=new List<Contact>();
     /*   Integer i=0;
        for (Account acc:lstAccount){
            i++;
            Contact objContact = new Contact();
            objContact.FirstName = 'Test '+i;
            objContact.LastName = acc.Name;
            objContact.accountId= acc.Id;
            objContact.Email = 'test'+i+'@mailinator.com';
            objContact.Phone = '4696643650';
            objContact.HasOptedOutOfEmail =false;
            lstContact.add(objContact);
        }
        insert lstContact; */
        listOfContacts = UtilTestDataCreation.createContactForAccounts(lstAccount);
        for(Contact con : listOfContacts){
            con.HasOptedOutOfEmail = false;
        }
        insert listOfContacts;
        List<Opportunity> lstOpportunity = new List<Opportunity>();
        lstOpportunity.add(new Opportunity(accountId=lstAccount.get(0).id,stagename='1. Qualify', Name='Test Opportunity',closedate=system.today()));
        insert lstOpportunity;
        /*
        List<Task> lstTask=new List<Task>();
        lstTask.add(new Task(subject='Outbound to +16094287722',description='Hello test call test',activitydate=system.today(),whatId=lstOpportunity.get(0).id,Status='Completed',rcsfl__RC_Logging_Type__c='call'));
        lstTask.add(new Task(subject='Inbound to +16094287723',description='Hello test call test',activitydate=system.today(),Status='Completed',rcsfl__RC_Logging_Type__c='call'));
        lstTask.add(new Task(subject='[Outreach] [Email] [In] Re: I Just Called You From BirdEye',description='Hello test hellow test',activitydate=system.today(),Status='Completed',type='Email'));
        lstTask.add(new Task(subject='[Outreach] [Email] [Out] Re: I Just Called You From BirdEye',description='Hello test hellow test',activitydate=system.today(),Status='Completed',type='Email'));
        lstTask.add(new Task(subject='Email: Re: I Just Called You From BirdEye',description='Hello test hellow test',activitydate=system.today(),Status='Completed',type='Email'));
        lstTask.add(new Task(subject='test is nothing',description='Hello test hellow test',activitydate=system.today(),Status='Completed',type='Email'));
        insert lstTask;
        */
    }
    
    
    static testMethod void testOpportunityComponentPage (){
        Opportunity objOpp=[Select id FROM Opportunity WHERE stagename='1. Qualify' LIMIT 1  ];
        
        system.debug('objOpportunity---'+objOpp);
        List<Task> lstTask=new List<Task>();
        lstTask.add(new Task(subject='Outbound to +16094287722',description='Hello test call test',activitydate=system.today(),WhatId=objOpp.id,Status='Completed',rcsfl__RC_Logging_Type__c='call',Type='Call'));
        lstTask.add(new Task(subject='Inbound to +16094287723',description='Hello test call test',activitydate=system.today(),WhatId=objOpp.id,Status='Completed',rcsfl__RC_Logging_Type__c='call',Type='Call'));
        lstTask.add(new Task(subject='[Outreach] [Email] [In] Re: I Just Called You From BirdEye',activitydate=system.today(),description='Hello test hellow test',WhatId=objOpp.id,Status='Completed',type='Email'));
        lstTask.add(new Task(subject='[Outreach] [Email] [Out] Re: I Just Called You From BirdEye',activitydate=system.today(),description='Hello test hellow test',WhatId=objOpp.id,Status='Completed',type='Email'));
        insert lstTask;
        Test.StartTest();
        PageReference pageRef = Page.OpportunityRelatedTask;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id',objOpp.Id );
        customTaskListController controller = new customTaskListController();
        Test.StopTest(); 
        
    }
    
    static testMethod void testAccountComponentPage(){
        
        Account objAcc=[Select id FROM Account WHERE Name ='test 1' LIMIT 1 ];
        system.debug('objAcc---'+objAcc);
        
        List<Task> lstTask=new List<Task>();
        lstTask.add(new Task(subject='Outbound to +16094287722',description='Hello test call test',activitydate=system.today(),WhatId=objAcc.id,Status='Completed',rcsfl__RC_Logging_Type__c='call',Type='Call'));
        lstTask.add(new Task(subject='Inbound to +16094287723',description='Hello test call test',activitydate=system.today(),WhatId=objAcc.id,Status='Completed',rcsfl__RC_Logging_Type__c='call',Type='Call'));
        lstTask.add(new Task(subject='[Outreach] [Email] [In] Re: I Just Called You From BirdEye',description='Hello test hellow test',WhatId=objAcc.id,Status='Completed',type='Email'));
        lstTask.add(new Task(subject='[Outreach] [Email] [Out] Re: I Just Called You From BirdEye',description='Hello test hellow test',WhatId=objAcc.id,Status='Completed',type='Email'));
        insert lstTask;
        
        Test.StartTest();
        PageReference pageRef = Page.AccountRelatedTask;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id',objAcc.Id );
        customTaskListController controller = new customTaskListController();
        Test.StopTest(); 
        
        
        
    }
    
    static testMethod void testContactComponentPage(){
        
        Contact objCon=[Select id FROM Contact WHERE lastname ='test 1' LIMIT 1 ];
        system.debug('objOpp---'+objCon);
        
        List<Task> lstTask=new List<Task>();
        lstTask.add(new Task(subject='Outbound to +16094287722',description='Hello test call test',activitydate=system.today(),WhoId=objCon.id,Status='Completed',rcsfl__RC_Logging_Type__c='call',Type='Call'));
        lstTask.add(new Task(subject='Inbound to +16094287723',description='Hello test call test',activitydate=system.today(),WhoId=objCon.id,Status='Completed',rcsfl__RC_Logging_Type__c='call',Type='Call'));
        lstTask.add(new Task(subject='[Outreach] [Email] [In] Re: I Just Called You From BirdEye',description='Hello test hellow test',WhoId=objCon.id,activitydate=system.today(),Status='Completed',type='Email'));
        lstTask.add(new Task(subject='[Outreach] [Email] [Out] Re: I Just Called You From BirdEye',description='Hello test hellow test',WhoId=objCon.id,activitydate=system.today(),Status='Completed',type='Email'));
        lstTask.add(new Task(subject='Email: I Just Called You From BirdEye',description='Hello test hellow test',WhoId=objCon.id,activitydate=system.today(),Status='Completed',type='Email'));
        lstTask.add(new Task(subject='Test body ignore',description='Hello test hellow test',WhoId=objCon.id,activitydate=system.today(),Status='Completed',type='Email'));
        insert lstTask;
        Test.StartTest();
        PageReference pageRef = Page.ContactRelatedTask;
        Test.setCurrentPage(pageRef);
        ApexPages.currentPage().getParameters().put('id',objCon.Id );
        customTaskListController controller = new customTaskListController();
        Test.StopTest(); 
        
        
        
    }
    
    
}