@isTest

Public Class Trigger_IntegrationDetail_Handler_Test
{
    @testsetup
    public static void testsetup1()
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
        
        Account acc = new Account(name='test',segment__c='Small Business',account_Status__c='Active');
        insert acc;
        
        /*   Contact objContact = new Contact();
objContact.accountId = acc.id;
objContact.FirstName = 'Amit';
objContact.LastName = 'Kushawaha';
objContact.Email = 'amit.kushawaha@birdeye.com';
objContact.Phone = '8527680051';
insert objContact; */
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        
        Integration_Detail__c  objID = new Integration_Detail__c(account__c=acc.id,Status__c='Active',Integration_type__c='3rd Party - Salesforce',lastloaddate__c=datetime.now().adddays(-8),refreshdate__c=datetime.now().adddays(-8),name='D1233');
        insert obJID;
        
        Case c = new Case();
        c.contactId = objContact.id;
        //c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
    //    c.modules__c='Billing Flow';
        c.modules__c='Past Due';
        c.Integration_detail__c=objID.id;
        c.accountid=acc.id;
        insert c;
    }
    
    public static testmethod void test1()
    {
        Integration_Detail__c  objID = [Select status__c,Integration_Type__c from Integration_detail__c where status__c='Active'];
        map<Id,Integration_detail__c> mapOldIDetail = new Map<Id,Integration_detail__c>();
        mapOldIDetail.put(objID.Id, objID);
        objID.Status__c='Inactive';
        objId.Integration_Type__c= '3rd Party - Sikka';
        update objID;
    } 
    
    
}