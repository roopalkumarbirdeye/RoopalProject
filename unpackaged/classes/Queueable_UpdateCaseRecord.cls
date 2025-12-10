public class Queueable_UpdateCaseRecord implements Queueable{
    Map<Id, Id> updateCaseMap = new Map<Id, Id>();
    
    public Queueable_UpdateCaseRecord(Map<Id, Id> updateCaseMap){
        this.updateCaseMap = updateCaseMap;
    }
    
    public void execute(QueueableContext context) {
        try{
            list<Case> updateCaseList = new List<Case>();
            for(Id caseId : updateCaseMap.keySet()){
                Case tempRec = new Case(Id = caseId, Opportunity__c = updateCaseMap.get(caseId));
                updateCaseList.add(tempRec);
            }
            if(updateCaseList.size() > 0){
                update updateCaseList;
            }
        }catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail ('Queueable_UpdateCaseRecord\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().publish(ex, 'Queueable_UpdateCaseRecord.execute');}
    }

}