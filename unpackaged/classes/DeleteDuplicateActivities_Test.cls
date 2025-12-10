@isTest
public class DeleteDuplicateActivities_Test {

    @testSetup
    static void setupData(){
        List<task> tasks = new List<task>{ 
        
            new task(
                callObject = '1234-1234-1234',                
                Subject='Donni1',
                Status='Closed',
                Priority='Low',
                //Call_Object_Unique_Identifier__c = '1111-2222-3333',
                CallDurationInSeconds = 12345,
                rcsfl__Recording_Information__c = ''
            )
               
        };

        insert tasks; 
      
    }
    
    static testmethod void testCase1(){
        
        DeleteDuplicateActivities M = new DeleteDuplicateActivities();
        Database.executeBatch(M);   
        
        BatchProcessUtil.sendErrorNotificationEmail('test', 'msg');
            
    }
    
}