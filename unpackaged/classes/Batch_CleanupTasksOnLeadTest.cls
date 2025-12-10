@isTest
public class Batch_CleanupTasksOnLeadTest {
    @testSetup
    static void setupdata(){
        List<Master_Config__c> customSet=new List<Master_Config__c>();
        
        customSet.add(new Master_Config__c(Name='TaskDeleteA',QueryText__c='CREATEDDATE=TODAY'));
        customSet.add(new Master_Config__c(Name='TaskDeleteQueryFilterLogic	',FilterLogic__c='TaskDeleteA'));
        insert customSet; 
    
    }
    @isTest
    public static void testDeleteTaskRecords(){
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
                };
                    insert SIList1;    
        
        Lead leadObj= new Lead( LastName = 'Test Dental',status='Downgrade- Bad/Data',website='www.google.com',OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@test.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        insert leadObj; 
        
        
        Task s = new Task();
        s.Subject = 'Lead Alert Api called';
        s.WhoId = leadObj.Id;
        insert s;
      
        Database.BatchableContext bc;
        try{
        new Batch_CleanupTasksOnLead().start(bc);
        }catch(Exception e){
			System.debug('Exception Occured');
        }
        new Batch_CleanupTasksOnLead().execute(bc, new List<Task>{s});
        new Batch_CleanupTasksOnLead().finish(bc);
    }
    
    static testMethod void CleanupTasksOnLeadscheduler(){
        Test.StartTest();
        Scheduler_Batch_CleanupTasksOnLead Survey= new Scheduler_Batch_CleanupTasksOnLead();
        String sch = '0 0 23 * * ?';
        String jobId = System.schedule('SchedulerCleanup',sch,Survey);
        Test.StopTest(); 
    }
}