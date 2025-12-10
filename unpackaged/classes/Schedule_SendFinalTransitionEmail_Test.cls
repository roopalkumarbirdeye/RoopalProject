@isTest
private class Schedule_SendFinalTransitionEmail_Test{

    static testMethod void myUnitTest() { 
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        List<Master_Config__c> mconfig=new List<Master_Config__c>();
        mconfig.add(new Master_Config__c(Name='FTConMailA',FieldName__c='title',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Implementation POC'));
        mconfig.add(new Master_Config__c(Name='FTConMailB',QueryText__c='email!=null'));
        mconfig.add(new Master_Config__c(Name='FTConMailSubQueryFilterLogic',FilterLogic__c='FTConMailA AND FTConMailB'));
        mconfig.add(new Master_Config__c(Name='FTAcMailA',FieldName__c='Final_Onboard_Transition_Email_Sent__c',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='false'));
        mconfig.add(new Master_Config__c(Name='FTAcMailQueryFilterLogic',FilterLogic__c='FTAcMailA'));
        insert mconfig;
        
        Account accObj = new Account(onboard_rep__c=userinfo.getuserid(),Segment__c='Small Business',account_status__c='Active',Name='Test Account',onboard_Status__c='Implemented');
        insert accObj; 
        system.debug('accObj---#'+accObj);
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        //objContact.Referral_link__c='http://brdeye.co/mPf9M6R';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=accObj.id;
        objContact.title='Implementation POC';
        objContact.Referral_link__c='http://brdeye.co/mPf9M6R';
        insert objContact;*/
        
        Case objCase = new Case(accountid=accObj.id,Type='Support',Case_Reason_dependent__c='Onboard',modules__c='Upsell Onboard',Subject='Two-Week Onboard Adoption Review',Status='Closed');
        insert objCase;
        system.debug('%%objCase---#'+objCase);
        test.starttest();
              
        Schedule_SendFinalTransitionEmail m2 = new Schedule_SendFinalTransitionEmail();
        String sch2 = '0 41 10 ? * * ';
        String jobID2 = system.schedule('Job2', sch2, m2);
        
        Batch_SendFinalTransitionEmail bc = new Batch_SendFinalTransitionEmail();
        bc.exception_List=new List<string>{'testing'};
        database.executebatch(bc,100);        
        test.stoptest();    
       
    }
    
  }