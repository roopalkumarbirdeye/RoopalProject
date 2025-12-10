/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class LeadAssignmentBatchSchedulerTest {

    @testsetup
    static void testdata()
    {
    
    List<master_config__c> lstMC = new List<master_config__c>();
    
    master_config__c mc1 = new master_config__c(name='LeadAssignA',fieldtype__c='String',fieldname__c='Leadsource',fieldvalue__c='Web Lead',fieldoperator__c='=');
    lstMC.add(mc1);
    
    master_config__c mc2 = new  master_config__c(name='LeadAssignQueryFilterLogic',FilterLogic__c='LeadAssignA');
    lstMC.add(mc2);
    
    master_config__c mc3 = new master_config__c(name='LeadScoreAssignA',fieldtype__c='String',fieldname__c='Leadsource',fieldvalue__c='Web Lead',fieldoperator__c='=');
    lstMC.add(mc3);
    
    master_config__c mc4 = new  master_config__c(name='LeadScoreAssignQueryFilterLogic',FilterLogic__c='LeadScoreAssignA');
    lstMC.add(mc4);    
    
    insert lstMC;    
    
    }

    static testMethod void myUnitTest() {
        // TO DO: implement unit test
        // TO DO: implement unit test
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        User birdeyeAdminUser = [SELECT ID FROM User WHERE Id=:Label.Super_Admin_User_Id limit 1];
        Lead leadObj = new Lead( LastName='test lead', company='test company', LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj;
        
        Test.startTest();
            String sch = '0 1 1 * * ?'; 
            System.schedule ('Batch', sch, new LeadAssignmentBatchScheduler());  
  
        Test.stopTest();
    }
    
    static testMethod void myUnitTestWithQuery() {
        // TO DO: implement unit test
        // TO DO: implement unit test
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        User birdeyeAdminUser = [SELECT ID FROM User WHERE Id=:Label.Super_Admin_User_Id limit 1];
        Lead leadObj = new Lead( LastName='test lead', company='test company', LeadSource='Web Lead', OwnerId=birdeyeAdminUser.Id );
        insert leadObj;
        
        Test.startTest();
            String sch = '0 1 1 * * ?';
            System.schedule ('Batch1', sch, new LeadAssignmentBatchScheduler() ); 
            System.schedule ('Batch2', sch, new LeadScoreAssignmentBatchScheduler() );  
  
        Test.stopTest();
    }
}