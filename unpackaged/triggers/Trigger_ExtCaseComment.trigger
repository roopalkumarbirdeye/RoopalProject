trigger Trigger_ExtCaseComment on External_Case_Comment__c (after insert) 
{
Trigger_ExtCaseComments_Handler.UpdateLastActivityDt(trigger.new);
}