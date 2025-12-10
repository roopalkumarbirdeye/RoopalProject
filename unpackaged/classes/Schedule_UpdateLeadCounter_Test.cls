/*
Purpose of class: Test class coverage for Trigger_TaskHandler
*/
@istest
public class Schedule_UpdateLeadCounter_Test
{
    public static testmethod void testmethod1()
    {
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        Id ownerid=userinfo.getuserid();
        
        lead l1 = new lead(company='test',email='test@test.com',lastname='test',phone='+2121321',auto_assignment__c=true,ownerid=ownerid);
        insert l1;

        Task t4 = new Task(subject='Outbound to +2121321',ownerid=ownerid,processed__c=false);
        insert t4;
        
        Test.startTest();
          String sch = '0 1 1 * * ?'; 
          System.schedule ('Batch', sch, new Schedule_UpdateLeadCounter());    
      Test.stopTest();
    }
}