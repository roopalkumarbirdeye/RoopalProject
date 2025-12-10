/*
purpose of class: Salutation for past due emails
*/

public class RecurlyPastDueEmailSalutationController {
    public id recurlyAccId{get;set;}

    public string getOutText()
    {
        String salutation;
        Account acc;
        recurly_v2__Recurly_Account__c  objRAcc = [select recurly_v2__Account__c from recurly_v2__Recurly_Account__c  where id =:recurlyAccId ];
        if(objRAcc.recurly_v2__Account__c <>null)
        {
            acc = [select name from account where id =:objRAcc.recurly_v2__Account__c];
        }
        salutation=(acc<>null && acc.name<>null)?'Dear '+acc.name:'Dear Valued Customer';
        return salutation;
    }

}