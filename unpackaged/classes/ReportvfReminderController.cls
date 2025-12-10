public class ReportvfReminderController{
    public String reportids{get;set;}
    public list<String> JiraAssignee{get;set;}
    public ReportvfReminderController(){
        AggregateResult [] results ;
        JiraAssignee=new List<string>();
        String query = 'select Jira_Assignee__c,count(id) from case where status=\'In Development\' and Jira_Assignee__c<>null and Jira_ticket_id__c<>null and type=\'Bug\' group by Jira_Assignee__c';
        results= Database.query(query); 
        if(results.size()>0){
            for(AggregateResult  ar:results){
                String str='';
                str=(string)ar.get('Jira_Assignee__c');
                
                system.debug('Str--->'+str);
                JiraAssignee.add(str);
            }  
        } 
    }
    public tabularReportResponse gettbr1()

    {
        List<id> lstid = reportids.contains(',')?reportids.split(','):new List<String>{reportids};
        Id reportid=lstid[0];
        return(reportcontroller1.getMatrixReportResponse(Reports.ReportManager.runReport(reportId,true)));
    }

   }