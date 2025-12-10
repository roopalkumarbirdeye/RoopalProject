@isTest
public class AddProductsQuoteCPQTest {
    
    @isTest
    static void testGetCustomActionRecordIdByName() {
        // Arrange: Create a test CustomAction__c record
        SBQQ__CustomAction__c customAction = new SBQQ__CustomAction__c(Name = 'Test Action',SBQQ__DisplayOrder__c = 1);
        insert customAction;
        
        // Act: Call the method we want to test
        Id resultId = AddProductsQuoteCPQ.getCustomActionRecordIdByName('Test Action');
        
        // Assert: Verify that the returned Id is correct
        System.assertNotEquals(null, resultId, 'The result Id should not be null');
        System.assertEquals(customAction.Id, resultId, 'The returned Id should match the Id of the inserted custom action');
    }
}