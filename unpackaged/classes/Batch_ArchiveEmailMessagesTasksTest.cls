/*
@Name:Om Shankar
@Userstory:
@Created Date:- 21-06-24
@Description :TestClass for Batch_ArchiveEmailMessagesTasks
*/


@isTest
public class Batch_ArchiveEmailMessagesTasksTest {
    
    @testSetup
    static void setupdata()
    {

        List<Master_Config__c> mconfig = new List<Master_Config__c>();
        mconfig.add(new Master_Config__c(Name='AEMSG1',QueryText__c='Subject like \'%Thank you for Contacting Birdeye Customer Support%\''));
        mconfig.add(new Master_Config__c(Name='AEMSG2',QueryText__c='createdDate=today'));
        mconfig.add(new Master_Config__c(Name='AEMSGQueryFilterLogic',FilterLogic__c='AEMSG1 and AEMSG2'));
        //mconfig.add(new Master_Config__c(Name='AEMSG1',QueryText__c='Subject like \'%Thank you for Contacting Birdeye Customer Support%\''));
        mconfig.add(new Master_Config__c(Name='ARCCIOTest',QueryText__c='createdDate=today'));
        mconfig.add(new Master_Config__c(Name='ARCCIOQueryFilterLogic',FilterLogic__c='ARCCIOTest'));
        insert mconfig;
    }
    
    static testMethod void testArchiveEmailMessagesTasksTest()
    {
        List<EmailMessage> emailMessagesInsert = new List<EmailMessage> ();
        EmailMessage emObjCustSupport= new EmailMessage();
        emObjCustSupport.Subject='Thank you for Contacting Birdeye Customer Support';
        emObjCustSupport.FromAddress ='support@birdeye.com';
        emailMessagesInsert.add(emObjCustSupport);
        insert emailMessagesInsert;
        Test.StartTest();
        Batch_ArchiveEmailMessagesTasks batchArchive= new Batch_ArchiveEmailMessagesTasks('EmailMessage');
        ID porcId = Database.executeBatch(batchArchive,200);
        Test.StopTest();
    }
    static testMethod void testArchiveTasksTest()
    {
        List<Task> taskList = new List<Task> ();
        
    }
    static testMethod void testArchiveCCIOTest()
    {
        Test.StartTest();
        Batch_ArchiveEmailMessagesTasks batchArchive= new Batch_ArchiveEmailMessagesTasks('CCIO');
        ID porcId = Database.executeBatch(batchArchive,200);
        Test.StopTest();
        
    }

}