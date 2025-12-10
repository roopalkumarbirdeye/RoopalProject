global class JIRATask{
    webservice static void createJIRATask(Id caseId) { 
    List<case> toBePushedToJira=[Select id,JIRA_Ticket_Created__c from case where id=:caseId];
    List<case> lstempty = new List<case>();
    if(!toBePushedToJira.isempty())
    {
    JCFS.API.createJiraIssue('10002', '3',toBePushedToJira,lstempty );   
    toBePushedToJira[0].JIRA_Ticket_Created__c=True;
    update toBePushedToJira;
    }
                     
    }
}