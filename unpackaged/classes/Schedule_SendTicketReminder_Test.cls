/**
Purpose of class: Test class for Schedule_SendTicketReminder
**/
@isTest
Public Class Schedule_SendTicketReminder_Test
{
    @testSetup
    static void setupdata(){
        //List<sObject> ls = Test.loadData(Account_SDR_Assignment__c.sObjectType, 'Assignment_SDR_Test');
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
      }
    Public Static testmethod void testmetho1()
    {

        Account acc = new Account(name='test',segment__c='Small Business');
        insert acc; 
        
    /*    Contact objContact = new Contact();
        objContact.FirstName = 'Amit';
        objContact.LastName = 'Kushawaha';
        objContact.Email = 'amit.kushawaha@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=acc.id;
        insert objContact;   */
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
        c.jira_assignee__c=userinfo.getuserid();
        c.jira_ticket_id__c='B-123';
        c.Status='In Development';  
        c.type='Bug';
        insert c;
        

        Tickets_Dashboard__c dr=new Tickets_Dashboard__c (name='Reminder',Type__c='Reminder',Email_Recipients__c='a@a.com',Report_ID__c='00O1Q000007h70n',Template_Name__c='ReportVF Reminder Template');
        insert dr;
        summaryReportGroup srg = new summaryReportGroup();
        srg.fieldvalue='a';
        srg.fieldname='a';
        srg.fieldsInGroup=1;

        Test.startTest();

        Schedule_SendTicketReminder m = new Schedule_SendTicketReminder();
        String sch = '0 41 10 ? * * ';
        String jobID = system.schedule('Dashboard Job', sch, m);
        Test.StopTest();

    }



}