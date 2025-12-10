@isTest
public class Schedule_Batch_EmailMessagesCleanupTest {
    
    @testSetup
    static void setupdata()
    {

        List<Master_Config__c> customSet1 = new List<Master_Config__c>();
        //PhoneNumberReport Configuration --
        customSet1.add(new Master_Config__c(Name='DelEmailPhoneReportA',QueryText__c='Subject like \'%Phone Number Report%\''));
        customSet1.add(new Master_Config__c(Name='DelEmailPhoneReportB',QueryText__c='createdDate=today'));
        customSet1.add(new Master_Config__c(Name='DelEmailPhoneReportQueryFilterLogic',FilterLogic__c='DelEmailPhoneReportA and DelEmailPhoneReportB'));
        
        customSet1.add(new Master_Config__c(Name='SfdcDevEmailsA',QueryText__c='Subject like \'%Error Occured in%\''));
        customSet1.add(new Master_Config__c(Name='SfdcDevEmailsB',QueryText__c='ToAddress =\'sfdc.dev@birdeye.com\''));
        customSet1.add(new Master_Config__c(Name='SfdcDevEmailsC',QueryText__c='createdDate=today'));
        customSet1.add(new Master_Config__c(Name='SfdcDevEmailsQueryFilterLogic',FilterLogic__c='SfdcDevEmailsA and SfdcDevEmailsB and SfdcDevEmailsC'));
        
        customSet1.add(new Master_Config__c(Name='BirdeyeCustomerSupportA',QueryText__c='Subject like \'%Thank you for Contacting Birdeye Customer Support%\''));
        customSet1.add(new Master_Config__c(Name='BirdeyeCustomerSupportB',QueryText__c='FromAddress =\'support@birdeye.com\''));
        customSet1.add(new Master_Config__c(Name='BirdeyeCustomerSupportC',QueryText__c='createdDate=today'));
        customSet1.add(new Master_Config__c(Name='BirdeyeCustomerSupportQueryFilterLogic',FilterLogic__c='BirdeyeCustomerSupportA and BirdeyeCustomerSupportA and BirdeyeCustomerSupportC'));

        insert customSet1;
    }
    
    static testMethod void testBatch_EmailMessagesCleanup()
    {
        Test.StartTest();
        
        List<EmailMessage> emailMessagesInsert = new List<EmailMessage> ();
        
        EmailMessage emObjPhoneNumber= new EmailMessage();
        emObjPhoneNumber.Subject='Phone Number Report Test';
        emailMessagesInsert.add(emObjPhoneNumber);
        
        EmailMessage emObjSfdcDev= new EmailMessage();
        emObjSfdcDev.Subject='Error Occured in';
        emObjSfdcDev.ToAddress='sfdc.dev@birdeye.com';
        emailMessagesInsert.add(emObjSfdcDev);
        
        EmailMessage emObjCustSupport= new EmailMessage();
        emObjCustSupport.Subject='Thank you for Contacting Birdeye Customer Support';
        emObjCustSupport.FromAddress ='support@birdeye.com';
        emailMessagesInsert.add(emObjCustSupport);
        
        if (emailMessagesInsert != null && emailMessagesInsert.size()>0)
        insert emailMessagesInsert;

        Batch_EmailMessagesCleanup batchLead= new Batch_EmailMessagesCleanup('PhoneNumberReport');
        ID batchprocessid = Database.executeBatch(batchLead,200);
        Test.StopTest();
    }
    
    static testMethod void testSchedule_Batch_EmailMessagesCleanup()
    {
        Test.StartTest();
        Schedule_Batch_EmailMessagesCleanup ldUpdate= new Schedule_Batch_EmailMessagesCleanup();
        String sch = '0 0 23 * * ? ';
        system.schedule('Schedule_Batch_EmailMessagesCleanup', sch, ldUpdate);
        Test.StopTest();
    }

}