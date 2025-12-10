@isTest
Public Class Test_JIRATask
{
//Test Class for JIRA task creation
public static testmethod void testmethod1()
{
case c = new Case();
c.JIRA_Ticket_Created__c=False;
insert c;

JIRATask.createJIRATask(c.Id);

}

}