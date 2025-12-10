public class TAF_CaseComment_AfterInsert implements TriggerAction.AfterInsert {
    public void AfterInsert(List<CaseComment> caseComments){
        Set<Id> caseIds = new Set<Id>();
        for(CaseComment caseCm:caseComments){
            if(caseCm.parentId != null){
                caseIds.add(caseCm.parentId);
            }
        }
        List<Case> toUpdateCase = new List<Case>();
        try{
            if(!caseIds.isEmpty()){
            Map<Id,Case> caseRecords =  new Map<Id,Case>([SELECT Id,OwnerId,Last_Activity_Date_Time__c FROM Case WHere Id IN:caseIds]);
            
            for(CaseComment caseCmnt:caseComments){
                Case ca= new Case();
                if(caseRecords.containsKey(caseCmnt.ParentId)){
                    ca.Id = caseCmnt.ParentId;
                    ca.Last_Comment_DateTime__c = System.now();
                    ca.Case_Comment__c = caseCmnt.CommentBody;
                    if(caseCmnt.CreatedById == caseRecords.get(caseCmnt.ParentId).OwnerId){
                        ca.Last_Activity_Date_Time__c= System.now();
                    }
                    toUpdateCase.add(ca);
                }
            }
            }
            if(!toUpdateCase.isEMpty()){
                update toUpdateCase;
            }
        }catch(exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('TAF_CaseComment_AfterInsert.AfterInsert\n',ex.getmessage()+'\n'+ex.getStackTraceString() );  
            Log.get().add(ex, 'TAF_CaseComment_AfterInsert.AfterInsert');
            System.debug('Message --> '+ex.getmessage()+'_StackTrace --> '+ex.getStackTraceString());
        }
        
    }
}