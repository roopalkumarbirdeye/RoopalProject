/*
    @Name:Om SHankar
    @Userstory:BIRDEYE-96152
    @Created Date:- 07th April  2022
    @Description :Test class for Batch_UpdateMobileTextableOnLead and Schedule_BatchUpdateMobileTextableOnLead
*/
@isTest
public class Batch_UpdateMobileTextableOnLeadTest {
    @testSetup
    static void setupData()
    {
          list<Copy_Lead_Attribution_Lead__c> lstclc = new List<Copy_Lead_Attribution_Lead__c>();
        Copy_Lead_Attribution_Lead__c clc = new Copy_Lead_Attribution_Lead__c(name='Enabled',enabled__c=false);
        lstclc.add(clc);
        Copy_Lead_Attribution_Lead__c clc1 = new Copy_Lead_Attribution_Lead__c(name='Lead_campaign__c',source_field__c='Lead_campaign__c');
        lstclc.add(clc1);
        insert lstclc;
        List<Master_Config__c> customSet1=new List<Master_Config__c>();
        customSet1.add(new Master_Config__c(Name='MOBTEXA',FieldName__c='SalesLoft1__SalesLoft_Type__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Message'));
        customSet1.add(new Master_Config__c(Name='MOBTEXB',FieldName__c='Who.Type',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Lead'));
        customSet1.add(new Master_Config__c(Name='MOBTEXC',QueryText__c='CREATEDDATE=TODAY'));
        
        customSet1.add(new Master_Config__c(Name='MOBTEXQueryFilterLogic',FilterLogic__c='MOBTEXA AND MOBTEXB AND MOBTEXC'));
        insert customSet1;
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
         Lead leadObj1 = new Lead( LastName='test lead',Status='New',email='testemail@gmail.com', company='test company',LeadSource='Inbound Lead', OwnerId=Label.assignment_user );
            insert leadObj1;
        Task t = new Task (Subject='Message: Cant talk now.',Type='Messages', Status='Completed',WhoId=leadObj1.id,description='status: undelivered'+'\n Hello how are you');
        insert t;
        
        system.debug(t);
    }
    
    
     static testMethod void testBatchClass ()
    {
        
        
        Batch_UpdateMobileTextableOnLead obj = new Batch_UpdateMobileTextableOnLead();
        Test.startTest();
        DataBase.executeBatch(obj,5);
        Test.stopTest();
        Task t = [SELECT Id FROM Task LIMIT 1];
        obj.execute(null,new List<task>{t});
    }
    
    
     static testMethod void testBatchClassScheduler()
    {
        String CRON_EXP = '0 0 0 15 3 ? *';
        Schedule_BatchUpdateMobileTextableOnLead batch = new Schedule_BatchUpdateMobileTextableOnLead();
        test.startTest();
        String jobId = System.schedule('UpdateMoileno',  CRON_EXP, batch);
        test.stopTest();
    }

}