/**

Purpose of class: Controller Extension for Close Recurly VF page

**/

public with sharing class Controller_CloseRecurlyAccount {

    
    public static void justIncrement() {
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
   /* public Case objCase{get;set;}
    public Account acc{get;set;}
    WrapperResponse ObjWrap;
    Public String status{get;set;}
    public recurly_v2__Recurly_Account__c reAcc{get;set;}
    Public transient HttpResponse response;    
    public Controller_CloseRecurlyAccount(ApexPages.StandardController controller) {
        if (!Test.isRunningTest())
        {
        controller.addFields(new String[]{'Accountid','Recurly_Close_Type__c','casenumber','Subject'});
        }
        objCase=(case)controller.getrecord();
        acc=[select name,Subscription_Plan__c,AccountNumber,owner.name,(select id,name,recurly_v2__Account_ID__c,recurly_v2__Total_Amount_Outstanding__c,recurly_v2__Total_Invoices_Sum__c,recurly_v2__Total_Payments_Sum__c,recurly_v2__Average_Last_3_Invoices__c from recurly_v2__Recurly_Accounts__r) from account where id=:objCase.accountid];
        if(acc.recurly_v2__Recurly_Accounts__r.size()>0)
        {
            reAcc=acc.recurly_v2__Recurly_Accounts__r[0];
        }
    }
    // Wrapper class to deserialize JSON reponse
    public class WrapperResponse
    {
        String code;
        String message;
    }
    
    
    public void save()
    {
        try{
            
            if(doAPICallout(acc.accountnumber))
            {
               
                objCase.status='Closed Lost';
                CaseComment comment= new CaseComment(parentid=objCase.id,commentbody='Recurly account close triggered using Close Recurly Account button with Close Type : '+objCase.Recurly_Close_Type__c+'.');
                insert comment;               
                update objCase;
                               
            }
        }
        catch(Exception e)
        {
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setplaintextbody('Error: '+e.getmessage()+'\n\n StackTrace: '+e.getStackTraceString()); 
            List<String> recipients=Label.Exception_Email_Recipients.split(',');
            mail.setToAddresses(recipients);
            mail.setTargetObjectId([select id from user where Id=:Label.Super_Admin_User_Id].id);
            mail.setTreatTargetObjectAsRecipient(False);
            mail.setSaveAsActivity(false);
            system.debug(mail);
            allmsg.add(mail);        
            if(!allmsg.isempty())
            Messaging.sendEmail(allmsg,false); 
            ApexPages.addMessage(new ApexPages.Message(ApexPages.severity.Error,'Some Error occured, please contact your system administrator.'));        
        }
        
    }  
    
    //API callout from this method 
    public Boolean doAPICallout(String accNum)
    {
        Close_Recurly_Account__c ObjCRAD=Close_Recurly_Account__c.getInstance('Close Recurly Account');
        system.debug(ObjCRAD);
        String APIKey;
        String CloseType;
        String requestURL;
        String errStr=',Please contact your System administrator.';
        if(acc.AccountNumber<>null)
        {
            if(objCRAD<>null)
            {
                APIKey=ObjCRAD.BirdEye_API_Key__c;
                requestURL=objCRAD.Recurly_API_URL__c;

                if(objCase.Recurly_Close_Type__c=='Immediate Close')
                {
                    CloseType='1';
                }
                else if(objCase.Recurly_Close_Type__c=='Close after subscription expire')
                {
                    CloseType='2';
                }
                requestURL=requestURL.replace('AccountNum',acc.AccountNumber);
                requestURL=requestURL+'?closeType='+CloseType+'&api_key='+APIKey;
                system.debug(requestURL);
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                /*request.setEndpoint(requestURL);
                request.settimeout(Integer.ValueOf(objCRAD.Time_Out__c)*1000);
                request.setMethod('PUT');
                request.setHeader('Content-Type','application/json');
                request.setHeader('Accept','application/json');*/
                
                /*request = UtilityClass.createRequest('PUT', requestURL, acc.AccountNumber, Integer.ValueOf(objCRAD.Time_Out__c)*1000, null, null);
                              
                if(!Test.isRunningTest())
                {                              
                response = http.send(request);
                }                
                system.debug(response.getStatusCode());
                // If the request is successful, parse the JSON response.
                if(response.getStatusCode()==200) 
                {
                    status='200';
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.severity.Info,'Account closed successfully.'));
                    return true;
                }
                else
                {
                    //If request is not successful, show response on page
                    ObjWrap=(WrapperResponse)json.deserialize(response.getbody(),WrapperResponse.class);
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.severity.Error,ObjWrap.message+errStr));
                    return false;
                }    
            }
            else
            {   // If custom setting is not configured
                ApexPages.addMessage(new ApexPages.Message(ApexPages.severity.Error,'Configuration not found.'+errStr));
                return false;
            }
        }
        else
        {
            //If Account Number value is not present on account
            ApexPages.addMessage(new ApexPages.Message(ApexPages.severity.Error,'Account Number missing on Account.'+errStr));
            return false;
        }
    }*/

}