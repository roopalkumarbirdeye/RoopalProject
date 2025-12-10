global class UpdateQuotaCreditScheduler implements Schedulable {
    global void execute(SchedulableContext sc) {
        UpdateQuotaCreditSubscriptionPlanBatch batch = new UpdateQuotaCreditSubscriptionPlanBatch();
        Database.executeBatch(batch, 200);
    }
}