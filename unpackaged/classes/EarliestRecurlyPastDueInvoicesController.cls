/*
purpose of class : return earliest due date of past due invoices
*/

public class EarliestRecurlyPastDueInvoicesController {

    public id recurlyAccId{get;set;}

    public string getOutText()
    {
        recurly_v2__Recurly_Invoice__c objRInv = [select name,recurly_v2__Due_At__c,recurly_v2__Currency__c,recurly_v2__Due__c,recurly_v2__Created_At__c,recurly_v2__Account__c,Recurly_Email_Contact__c,Invoice_Past_Due_Age__c from recurly_v2__Recurly_Invoice__c where recurly_v2__Recurly_Account__c=:recurlyAccId and recurly_v2__Status__c =:'Past Due' and Recurly_Email_Contact__c<>null order by recurly_v2__Due_At__c asc limit 1 ];
        datetime dueDt=objRInv.recurly_v2__Due_At__c;

        return dueDt.format('dd-MMM-yyyy');
    }

}