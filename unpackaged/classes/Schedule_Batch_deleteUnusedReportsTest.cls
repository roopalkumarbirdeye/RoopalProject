@isTest
public class Schedule_Batch_deleteUnusedReportsTest {
    @isTest(SeeAllData='true')
    public static void testAsyncReportWithTestData() {        
        try{
            Test.startTest();
            new Schedule_Batch_deleteUnusedReports().execute(null);
            Test.stopTest();
        }catch(Exception e){
            System.debug('Exception is:'+e.getMessage());
        }
    }
    
    
}