@isTest

Public Class Trigger_ExtCaseComments_Handler_Test{


   public static testmethod void testJIRAmethod()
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
        
        Account acc = new Account(name='test',segment__c='Small Business');
        insert acc; 
        
    /*    Contact objContact = new Contact();
        objContact.FirstName = 'Amit';
        objContact.LastName = 'Kushawaha';
        objContact.Email = 'amit.kushawaha@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=acc.id;
        insert objContact; */
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
                
        Case c = new Case();
        c.contactId = objContact.id;
        //c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
    //    c.modules__c='Billing Flow'; 
        c.modules__c='Past Due';
        c.accountid=acc.id;     
        insert c;
        
        External_Case_Comment__c objExcc =new External_Case_Comment__c(case__c=c.id);        
        insert objExcc;        
        }
        



}