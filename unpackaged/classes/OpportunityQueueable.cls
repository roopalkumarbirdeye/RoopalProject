public class OpportunityQueueable implements Queueable,Finalizer,Database.AllowsCallouts {

    public List<Account> accountsToProcess1stBatch;
    public List<Account> accountsToProcess2ndBatch;
    
    public OpportunityQueueable(List<Account> accountsToProcess1stBatch,List<Account> accountsToProcess2ndBatch) {
        this.accountsToProcess1stBatch = accountsToProcess1stBatch;
        this.accountsToProcess2ndBatch = accountsToProcess2ndBatch;        
    }
     public void execute(QueueableContext qc) {
        // Used finalizer in a way to handle next 100 callouts in separate transaction
        if(accountsToProcess2ndBatch.size()>0){
        	System.attachFinalizer(new OpportunityQueueable(accountsToProcess1stBatch,accountsToProcess2ndBatch));
        }
        for(Account acc : accountsToProcess1stBatch){
            FieldSetComponentController.RestoreAccountApi(acc.AccountNumber);
        }
    }
    public void execute(FinalizerContext fc) {
        for(Account acc : accountsToProcess2ndBatch){
            FieldSetComponentController.RestoreAccountApi(acc.AccountNumber);
        }        
    }

}