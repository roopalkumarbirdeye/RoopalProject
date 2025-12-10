@IsTest
public class Schedule_BatchCalculateCABHOnCaseObjTest {
    
    @testSetup
    static void setupdata(){
        
        List<Master_Config__c> customSet=new List<Master_Config__c>();
        customSet.add(new Master_Config__c(Name='CalculateCABHA',QueryText__c='Change_Time__c =null'));
        customSet.add(new Master_Config__c(Name='CalculateCABHB',QueryText__c='Set_Time__c !=null'));
        customSet.add(new Master_Config__c(Name='CalculateCABHC',QueryText__c='Case__r.businessHoursId !=null'));
        customSet.add(new Master_Config__c(Name='CalculateCABHQueryFilterLogic',FilterLogic__c='CalculateCABHA AND CalculateCABHB AND CalculateCABHC'));
        
        insert customSet;
        Case newCase = new Case();
        newCase.Subject = 'Unittest';
        newCase.Status = 'New';
        newCase.Origin='System generated'; 
        insert newCase; 
        
        Case[] testCase = [select CreatedDate,Subject, CaseNumber, Status, Owner.Name from Case where Subject = 'Unittest'];
    }
    
    static testMethod void Batch_CalculateCABHOnCaseObjTest(){
        
        
        Test.startTest();
        Schedule_Batch_CalculateCABHOnCaseObj batchCABH= new Schedule_Batch_CalculateCABHOnCaseObj();
        String sch = '0 0 23 * * ?';
        system.schedule('Test calculateCABHOnCaseTest', sch, batchCABH);
        
        Test.StopTest(); 
        Case c = [SELECT Id FROM Case Limit 1];
        new Batch_CalculateCABHOnCaseObj().execute(null, new List<CAse>{c});
    }

}