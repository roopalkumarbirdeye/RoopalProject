/**
Purpose of class: Test class for Schedule_SendTicketDashboard
**/
@isTest
Public Class Schedule_SendTicketDashboard_Test
{
Public Static testmethod void testmetho1()
{
Tickets_Dashboard__c dr=new Tickets_Dashboard__c (name='Test',Type__c='Ticket',Email_Recipients__c='a@a.com',Report_ID__c='00O36000007GERv,00O36000007GERv,00O36000007GERv,00O36000007GERv,00O36000007GERv,00O36000007GES0,00O36000007GES0,00O36000007GES0,00O36000007GES0,00O36000007GES0',Template_Name__c='ReportVF Template');
insert dr;
summaryReportGroup srg = new summaryReportGroup();
srg.fieldvalue='a';
srg.fieldname='a';
srg.fieldsInGroup=1;

Test.startTest();

Schedule_SendTicketDashboard m = new Schedule_SendTicketDashboard();
String sch = '0 41 10 ? * * ';
String jobID = system.schedule('Dashboard Job', sch, m);
Test.StopTest();

}



}