/**
Purpose of class: Test class for Batch_SendDashboardSnapshot  and Schedule_SendDashboardSnapshot 
**/
@isTest
Public Class Batch_SendDashboardSnapshot_Test
{
Public Static testmethod void testmetho1()
{
Dashboard_Reports__c dr=new Dashboard_Reports__c(name='Test',Recipients__c='a@a.com',Dashboard_ID__c='',Template_Name__c='DashboardVF Template');
insert dr;

Test.startTest();
Batch_SendDashboardSnapshot bs = new Batch_SendDashboardSnapshot();
Database.ExecuteBatch(bs,200);
Schedule_SendDashboardSnapshot m = new Schedule_SendDashboardSnapshot();
String sch = '0 41 10 ? * * ';
String jobID = system.schedule('Dashboard Job', sch, m);

Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

ScheduleDashboardRefreshBatch bs1 = new ScheduleDashboardRefreshBatch();
Database.ExecuteBatch(bs1,200);
ScheduleDashboardRefreshBatchSch m1 = new ScheduleDashboardRefreshBatchSch();
String sch1 = '0 41 10 ? * * ';
String jobID1 = system.schedule('Dashboard Job1', sch1, m1);
Test.StopTest();

}



}