public class CaseInvalidQAutoClose
{
  public static void autoCloseCaseCommentInvalid(list<Case> lstNewCases, map<Id, Case> mapOldCases )
    {
        Id invalidQueueId=Label.Invalid_Queue_ID;
        List<CaseComment> lstCaseComment = new List<CaseComment>();
        CaseComment objCaseComment; 
        for(case caseObj: lstNewCases)
        {
            if(caseObj.OwnerId != mapOldCases.get(caseObj.id).OwnerId && caseObj.ownerid==invalidQueueId && caseObj.Status=='Invalid')
            {
                objCaseComment= new CaseComment(parentid=caseObj.id,commentbody='Closing Invalid Case');
                lstCaseComment.add(objCaseComment);                      
            }
        } 
        if(!lstCaseComment.isempty())
        {
            insert lstCaseComment;
        }
}        
        
 public static void autoCloseCasesInvalid(list<Case> lstNewCases, map<Id, Case> mapOldCases )
    {
        
        Id invalidQueueId=Label.Invalid_Queue_ID;
        for(case caseObj: lstNewCases)
        {
            system.debug(caseObj.OwnerId != mapOldCases.get(caseObj.id).OwnerId && caseObj.owner.name=='Invalid Queue');
            if(caseObj.OwnerId != mapOldCases.get(caseObj.id).OwnerId && caseObj.ownerid==invalidQueueId)
            {        
                caseObj.Status='Invalid';                
                caseObj.Type='Support';
                caseObj.Case_Reason_dependent__c='Question';
                caseObj.Modules__c='Account';
                
            }    
        }    
        
    }
 

}