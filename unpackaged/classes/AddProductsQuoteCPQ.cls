public class AddProductsQuoteCPQ {
    @AuraEnabled(Cacheable=true)
    public static Id getCustomActionRecordIdByName(String actionName) {
        // Query the CustomAction__c object by Name
        SBQQ__CustomAction__c customAction = [SELECT Id FROM SBQQ__CustomAction__c WHERE Name = :actionName LIMIT 1];
        
        // Return the Id of the custom action if found, otherwise return null
        return customAction != null ? customAction.Id : null;
    }
}