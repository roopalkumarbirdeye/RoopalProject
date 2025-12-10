public class createDCORCaseQueuebleJOB implements Queueable {
    List<Case> lstCasestoCreate = new List<Case>();
    public createDCORCaseQueuebleJOB (List<Case> lstCasestoCreate) { 
        this.lstCasestoCreate = lstCasestoCreate;        
    } 
    public  void execute (QueueableContext context){
        CaseTriggerHandler.stopCaseReassignmentForDrocCase = true;
        insert lstCasestoCreate;
    }
}