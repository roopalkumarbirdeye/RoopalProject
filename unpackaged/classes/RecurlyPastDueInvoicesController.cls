/*
purpose of class: to create html table to invoices for past due emails
*/

public class RecurlyPastDueInvoicesController {

    public id recurlyAccId{get;set;}

    public string getOutText()
    {
        String htmlText='<table style="border: 1px solid;border-collapse:collapse;width:510px;table-layout: fixed;text-align:center;"><tr><th style="border: 1px solid;">Invoice#</th><th style="border: 1px solid;">Invoice Date</th><th style="border: 1px solid;">Due Date</th><th style="border: 1px solid;">Amount</th></tr>';
        List <recurly_v2__Recurly_Invoice__c > lstobjRInv = [select name,recurly_v2__Total__c,recurly_v2__Due_At__c,recurly_v2__Currency__c,recurly_v2__Due__c,Total_Due__c,recurly_v2__Created_At__c,recurly_v2__Account__c,Recurly_Email_Contact__c,Invoice_Past_Due_Age__c from recurly_v2__Recurly_Invoice__c where recurly_v2__Recurly_Account__c=:recurlyAccId and (recurly_v2__Status__c ='Past Due' OR recurly_v2__Status__c='Pending') and Recurly_Email_Contact__c<>null order by recurly_v2__Due_At__c asc ];
        for(recurly_v2__Recurly_Invoice__c  objRInv : lstobjRInv )
        {
            datetime invDt=objRInv.recurly_v2__Created_At__c;
            datetime dueDt=objRInv.recurly_v2__Due_At__c;
            htmlText=htmlText+'<tr>';
            htmlText=htmlText+'<td style="border: 1px solid;">'+objRInv.name+'</td>';
            htmlText=htmlText+'<td style="border: 1px solid;">'+invDt.format('dd-MMM-yyyy')+'</td>';
            htmlText=htmlText+'<td style="border: 1px solid;">'+dueDt.format('dd-MMM-yyyy')+'</td>';
            htmlText=htmlText+'<td style="border: 1px solid;">'+objRInv.recurly_v2__Currency__c+' '+objRInv.Total_Due__c+'</td>';
            htmlText=htmlText+'</tr>';
        }
        htmlText=htmlText+'</table>';

        return htmlText;
    }

}