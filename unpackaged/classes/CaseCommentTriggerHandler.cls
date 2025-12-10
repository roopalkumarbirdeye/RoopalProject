public class CaseCommentTriggerHandler {
    public static void updateCaseLastModifiedDateTime(List<CaseComment> caseComments){
        Set<Id> caseIds = new Set<Id>();
        for(CaseComment caseCm:caseComments){
            if(caseCm.parentId != null){
                caseIds.add(caseCm.parentId);
            }
        }
        Map<Id,Case> caseRecords =  new Map<Id,Case>([SELECT Id,OwnerId,Last_Activity_Date_Time__c FROM Case WHere Id IN:caseIds]);
        List<Case> toUpdateCase = new List<Case>();
        if(!caseRecords.isEmpty()){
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
    }
}