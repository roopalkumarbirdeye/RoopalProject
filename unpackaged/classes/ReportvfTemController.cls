public class ReportvfTemController{
public String reportids{get;set;}
public tabularReportResponse gettbr()
{
List<id> lstid = reportids.split(',');
Id reportid=lstid[0];
return(reportcontroller1.getMatrixReportResponse(Reports.ReportManager.runReport(reportId, true)));
}
public tabularReportResponse gettbr1()
{
List<id> lstid = reportids.split(',');
Id reportid=lstid[1];
return(reportcontroller1.getMatrixReportResponse(Reports.ReportManager.runReport(reportId, true)));
}
public tabularReportResponse gettbr2()
{
List<id> lstid = reportids.split(',');
Id reportid=lstid[2];
return(reportcontroller1.getMatrixReportResponse(Reports.ReportManager.runReport(reportId, true)));
}
public tabularReportResponse gettbr3()
{
List<id> lstid = reportids.split(',');
Id reportid=lstid[3];
return(reportcontroller1.getMatrixReportResponse(Reports.ReportManager.runReport(reportId, true)));
}
public tabularReportResponse gettbr4()
{
List<id> lstid = reportids.split(',');
Id reportid=lstid[4];
return(reportcontroller1.getMatrixReportResponse(Reports.ReportManager.runReport(reportId, true)));
}
public tabularReportResponse gettbr5()
{
List<id> lstid = reportids.split(',');
Id reportid=lstid[5];
return(reportcontroller1.getTabularReportResponse(Reports.ReportManager.runReport(reportId, true)));
}
public tabularReportResponse gettbr6()
{
List<id> lstid = reportids.split(',');
Id reportid=lstid[6];
return(reportcontroller1.getTabularReportResponse(Reports.ReportManager.runReport(reportId, true)));
}
public tabularReportResponse gettbr7()
{
List<id> lstid = reportids.split(',');
Id reportid=lstid[7];
return(reportcontroller1.getTabularReportResponse(Reports.ReportManager.runReport(reportId, true)));
}

public tabularReportResponse gettbr8()
{
List<id> lstid = reportids.split(',');
Id reportid=lstid[8];
return(reportcontroller1.getTabularReportResponse(Reports.ReportManager.runReport(reportId, true)));
}

public tabularReportResponse gettbr9()
{
List<id> lstid = reportids.split(',');
Id reportid=lstid[9];
return(reportcontroller1.getTabularReportResponse(Reports.ReportManager.runReport(reportId, true)));
}

}