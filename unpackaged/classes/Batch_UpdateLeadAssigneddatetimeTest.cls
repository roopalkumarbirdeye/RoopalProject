@isTest
private class Batch_UpdateLeadAssigneddatetimeTest{

    @testSetup
    static void setupdata(){
 
     
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=10;
        insert lcount;
     
     Lead leadObj= new Lead();
     leadObj.LastName='Test Lead';
     leadObj.Company = 'Test Account'; 
     leadObj.Email = 'tester'+'@test.com';
     leadObj.Status = 'New';
     leadObj.leadsource='Web Lead';
     leadObj.MQL_DateTime__c =system.today()-1;
 //    leadObj.LeadAttacked__c=false;
     leadObj.Assigned_Date_Time__c=null;

     insert leadObj;
     
       Lead leadObj1= new Lead();
     leadObj1.LastName='Test Lead1';
     leadObj1.Company = 'Test Account1'; 
     leadObj1.Email = 'tester1'+'@test.com';
     leadObj1.Status = 'New';
     leadObj1.leadsource='Web Lead';
     leadObj1.MQL_DateTime__c =system.today();
 //    leadObj1.LeadAttacked__c=false;
     leadObj1.Assigned_Date_Time__c=null;
     insert leadObj1;
     
    
    
    }
    
    
    static testMethod void testBatch_leadTypeUpdate(){                
        
        Test.StartTest();
        
        List <Lead> lstlead=[Select id from lead where leadsource=:'Web Lead'];
         for(lead ld:lstlead){
         ld.Assigned_Date_Time__c=null;
         update ld;
         }
         Leadhistory lh = new Leadhistory(Field='Owner',LeadId=lstlead[0].id);
         insert lh;
     
      
        Batch_UpdateLeadAssigneddatetime batchLead= new Batch_UpdateLeadAssigneddatetime();
        ID batchprocessid = Database.executeBatch(batchLead,200);
        Test.StopTest(); 
        
    }
    
    
    
}