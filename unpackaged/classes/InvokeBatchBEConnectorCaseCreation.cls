public class InvokeBatchBEConnectorCaseCreation {
    
    @InvocableMethod
    public static void scheduleBeConnectorCaseCreation ()
    {
        Batch_BEConnectorCaseCreation objCase = new Batch_BEConnectorCaseCreation();
        Database.executeBatch(objCase);
    }

}