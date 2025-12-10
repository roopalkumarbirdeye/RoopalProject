/**
Purpose of this class: Test class for UsageVFController
**/

@isTest

Public Class UsageVFController_Test
{
@testsetup
public static void testsetup1()
{
WebChat_Messenger_API__c objWeb = new WebChat_Messenger_API__c(name='Messenger API',time_out__c=10,API_url__c='http://api.demo1.birdeye.com',record_count__c=100);
insert objWeb;
}

public static testmethod void testmethod1()
{
test.starttest();
Test.setMock(HttpCalloutMock.class, new MockHttpResponseUsageVf());
test.setcurrentpage(page.UsageVf);
UsageVFController objUsage = new UsageVFController();
objUsage.getDateOptions();
objUsage.adjustDate();
objUsage.setDateRange();
objUsage.fromdate=date.today();
objUsage.toDate=date.today();
objUsage.getUsage();
List<UsageVFController.MessengerAPIResponse> lstResponse = new List<UsageVFController.MessengerAPIResponse>();
UsageVFController.MessengerAPIResponse objResponse = new UsageVFController.MessengerAPIResponse();
objResponse.accountNumber='112';
objResponse.accountName='test';
objResponse.webchatInitiated=0;
objResponse.customerSent=0;
objResponse.businessSentWeb=0;
objResponse.businessSentMob=0;
objResponse.sfdcId='dsfsdf';
lstResponse.add(objResponse);
objUsage.lstresponse = lstResponse;
Test.stoptest();
}

public static testmethod void testmethod2()
{
test.starttest();
Test.setMock(HttpCalloutMock.class, new MockHttpResponseUsageVf());
test.setcurrentpage(page.UsageVf);
UsageVFController objUsage = new UsageVFController();
objUsage.seldate='Yesterday';
objUsage.getDateOptions();
objUsage.adjustDate();
objUsage.seldate='This Week';
objUsage.adjustDate();
objUsage.seldate='This Month';
objUsage.busid='050943t79843yyt437';
objUsage.adjustDate();
objUsage.setDateRange();
//objUsage.fromdate=date.today();
//objUsage.toDate=date.today();
objUsage.getUsage();
List<UsageVFController.MessengerAPIResponse> lstResponse = new List<UsageVFController.MessengerAPIResponse>();
UsageVFController.MessengerAPIResponse objResponse = new UsageVFController.MessengerAPIResponse();
objResponse.accountNumber='112';
objResponse.accountName='test';
objResponse.webchatInitiated=0;
objResponse.customerSent=0;
objResponse.businessSentWeb=0;
objResponse.businessSentMob=0;
objResponse.sfdcId='dsfsdf';
lstResponse.add(objResponse);
objUsage.lstresponse = lstResponse;
Test.stoptest();
}

}