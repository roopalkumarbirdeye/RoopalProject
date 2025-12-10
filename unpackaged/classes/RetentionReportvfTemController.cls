public class RetentionReportvfTemController{
public String reportids{get;set;}

public tabularReportResponse gettbr()
{
List<id> lstid = reportids.split(',');
return(reportcontroller1.getTabularReportResponse(Reports.ReportManager.runReport(lstid[0], true)));
}
public tabularReportResponse gettbr1()
{
List<id> lstid = reportids.split(',');
return(reportcontroller1.getTabularReportResponse(Reports.ReportManager.runReport(lstid[1], true)));
}

}