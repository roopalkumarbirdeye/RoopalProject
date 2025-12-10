global class UpdateQuotaCreditSubscriptionPlanBatch implements Database.Batchable<SObject>, Database.Stateful {

    // Start method - returns the query locator
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, Subscription_Plan__c, Opportunity__r.Subscription_Plan__c FROM Quota_Credit__c WHERE Subscription_Plan__c = NULL AND Opportunity__r.Subscription_Plan__c != NULL ORDER BY CreatedDate DESC';
        return Database.getQueryLocator(query);
    }

    // Execute method - processes each batch of records
    global void execute(Database.BatchableContext bc, List<Quota_Credit__c> records) {
        List<Quota_Credit__c> recordsToUpdate = new List<Quota_Credit__c>();
        for (Quota_Credit__c qc : records) {
            if (qc.Subscription_Plan__c == null && qc.Opportunity__r.Subscription_Plan__c != null) {
                qc.Subscription_Plan__c = qc.Opportunity__r.Subscription_Plan__c;
                recordsToUpdate.add(qc);
            }
        }
        if (!recordsToUpdate.isEmpty()) {
            try {
                update recordsToUpdate;
            } catch (DmlException e) {System.debug('Error updating Quota_Credit__c records: ' + e.getMessage());}
        }
    }

    global void finish(Database.BatchableContext bc) {}
}