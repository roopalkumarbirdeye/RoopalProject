@isTest
public class LogEventTriggerHandler_Test {
    
    @isTest 
    static void testPublishException() {
        Test.startTest();
        try{
            Contact c = new Contact();
            insert c;
        }
        catch(Exception e){
            Log.get().publish(e, 'LogEventTriggerHandler_Test.testPublishException');
        }
        Test.stopTest();
        System.assertEquals(1, [SELECT Id, Name FROM Log__c].size());
        
    }
    
    @isTest 
    static void testPublishDebug() {
        Test.startTest();
        try{
            Contact c = new Contact();
            insert c;
        }
        catch(Exception e){
            Log.get().publish(String.ValueOf(e), 'LogEventTriggerHandler_Test.testPublishDebug', '');
        }
        Test.stopTest();
        System.assertEquals(1, [SELECT Id, Name FROM Log__c].size());
        
    }

}