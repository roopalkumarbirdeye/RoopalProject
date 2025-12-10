global class CreateJiraController {
    @AuraEnabled
    webservice static void createJIRATask(Id caseId) { 
    List<case> toBePushedToJira=[Select id,JIRA_Ticket_Created__c from case where id=:caseId];
    List<case> lstempty = new List<case>();
    if(!toBePushedToJira.isempty())
    {
    String projectId =  String.valueOf(System.Label.ProjectIdJIRA);
 //   JCFS.API.createJiraIssue('10002', '3',toBePushedToJira,lstempty ); 
    JCFS.API.createJiraIssue(projectId, '3',toBePushedToJira,lstempty );
    toBePushedToJira[0].JIRA_Ticket_Created__c=True;
    update toBePushedToJira;
    }
   }
  
    @AuraEnabled
  public static case getCase(Id caseId) { 
    List<case> toBePushedToJira=[Select id,Modules__c,JIRA_Ticket_Created__c from case where id=:caseId];
     return toBePushedToJira[0];
    }
                     
}