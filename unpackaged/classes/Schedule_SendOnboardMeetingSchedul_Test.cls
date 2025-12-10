@isTest
private class Schedule_SendOnboardMeetingSchedul_Test{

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
        Account accObj = new Account(Customer_Segment__c='Small Business',Send_On_board_Scheduled_Email__c=true,Onboard_Rescheduled_For__c=date.today().adddays(3),account_status__c='Active',Name='Test Account',Onboard_Status__c='Scheduled',Onboard_Scheduled_For__c=date.today().adddays(3));
        insert accObj; 
        
    /*    Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=accObj.id;
        objContact.User_Title__c='Implementation POC';
        insert objContact;    
		*/
        Contact objContact = UtilTestDataCreation.createConRecords(1, accObj).get(0);
        objContact.User_Title__c='Implementation POC';
        insert objContact; 
        
        //accObj.Onboard_Rescheduled_For__c=date.today().adddays(2);
        //accObj.Send_On_board_Scheduled_Email__c=true;
        //update accObj;
        
        accObj=[Select Segment__c,account_status__c,Onboard_Scheduled_For__c,name,email_date__c,Send_On_board_Scheduled_Email__c from account where id =:accObj.id];
        
        system.debug(accObj.email_date__c+'``'+accObj.Send_On_board_Scheduled_Email__c);  
              
        test.starttest();
              
        Schedule_SendOnboardMeetingScheduled m2 = new Schedule_SendOnboardMeetingScheduled();
        String sch2 = '0 41 10 ? * * ';
        String jobID2 = system.schedule('Job2', sch2, m2);
        
        test.stoptest();
        
       
    }
}