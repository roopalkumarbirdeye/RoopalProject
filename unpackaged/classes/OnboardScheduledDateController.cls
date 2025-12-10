Public Class OnboardScheduledDateController
{
    public Id objAccId{get;set;}

    public String getoutText()
    {
        String dtOnboard='';

        Account objAcc = [Select id,Onboard_Scheduled_For__c,Onboard_Rescheduled_For__c from account where id = : objAccId ];
        if(objAcc.Onboard_Rescheduled_For__c==null)
        {
            dtOnboard=(objAcc.Onboard_Scheduled_For__c).format('MM/dd/yyyy hh:mm aa','America/Los_Angeles');
        }
        else 
        {
            dtOnboard=(objAcc.Onboard_Rescheduled_For__c).format('MM/dd/yyyy hh:mm aa','America/Los_Angeles');
        }

        return dtOnboard;
    }

}