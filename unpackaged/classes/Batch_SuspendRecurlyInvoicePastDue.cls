/**
Purpose of class: Batch class for suspend accont and notify customer
**/
global class Batch_SuspendRecurlyInvoicePastDue  implements Database.Batchable<sObject>,Database.AllowsCallouts,Database.Stateful{
    String Status;
    String recurlyAccountStatus;
    String failedAccts;
    String errors;
    public String query{get;set;} 

    
    global Batch_SuspendRecurlyInvoicePastDue()
    {    
       
        failedAccts='Failed';
        errors='Errors';
    }
    
     global Database.QueryLocator start(Database.BatchableContext BC) {
    
        query='select recurly_v2__Account__c,Email_Alert__c,recurly_v2__Recurly_Account__c,Recurly_Email_Contact__c,Invoice_Past_Due_Age__c from recurly_v2__Recurly_Invoice__c  WHERE ';
        query= batchProcessUtil.initQuery(query,'PD4','Query');
        system.debug('query inside initQueryCreate Final->'+query );                  
        
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator( query );
    }
    
    /*
    global Database.QueryLocator start(Database.BatchableContext BC){
    //Invoice_Past_Due_Age__c>=60 and Invoice_Past_Due_Age__c<90 and

       return Database.getQueryLocator('select recurly_v2__Account__c,Email_Alert__c,recurly_v2__Recurly_Account__c,Recurly_Email_Contact__c,Invoice_Past_Due_Age__c from recurly_v2__Recurly_Invoice__c where recurly_v2__Status__c =:status and Recurly_Email_Contact__c<>null and recurly_v2__Recurly_Account__r.recurly_v2__Status__c=:recurlyAccountStatus and  Email_Alert__c=4 order by recurly_v2__Recurly_Account__c');
    }  */   
    

    global void execute(Database.BatchableContext BC, List<sObject> scope)
    {
        recurly_v2__Recurly_Invoice__c objRInv;
        Emailtemplate ETemp = [select id,name from emailtemplate where name='Recurly Invoice Past Due_4'];
        OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'billing@birdeye.com'];
        user admin = [select id from user where Id=:Label.Super_Admin_User_Id];


        Messaging.SingleEmailMessage mail;
        List<Messaging.SingleEmailMessage> allmsg;
        List<String> recipients;
        allmsg = new List<Messaging.SingleEmailMessage>();
        Set<Id> setRacc = new Set<Id>();
        List<recurly_v2__Recurly_Account__c> lstObjRAcc;
        set<Id> accIds = new Set<Id>();
        Map<Id,Account> mapAcc;
        try
        {
            for(Sobject obj : scope)
            {
                objRInv = (recurly_v2__Recurly_Invoice__c)obj; 
                if(objRInv.recurly_v2__Recurly_Account__c<>null)
                {
                setRacc.add(objRInv.recurly_v2__Recurly_Account__c); 
                }                
                if(objRInv.recurly_v2__Account__c<>null)
                {
                accIds.add(objRInv.recurly_v2__Account__c);
                }
                  
            }    
            system.debug(setRacc);
            
            if(!accIds.isempty())
            {
                mapAcc =new Map<Id,Account>([select id,Suspension_Status__c,AccountNumber from Account where id in:accIds]);
            }
            
            /*BIRDEYE-69507 -New Change to consider particular segment*/
            List<Customer_Segment__c> custSegment = Customer_Segment__c.getall().values();
            List<String> custsegList=new List<String>();
            
            for(Customer_Segment__c cs:custSegment){
                custsegList.add(cs.Name);
                
            }


            lstObjRAcc =[select id,recurly_v2__Recurly_Email__c,Suspension_Override__c,name,recurly_v2__Account__c,recurly_v2__Code__c,Suspension_Email_Sent_60_Days__c,Suspension_Status__c,recurly_v2__Account__r.Birdeye_Entity__c from recurly_v2__Recurly_Account__c  where id in : setRacc and Suspension_Override__c<>true and Segment__c IN:custsegList];
            system.debug(lstObjRAcc);
            /*BIRDEYE-69507 -New Change to consider particular segment*/

            
            List<String> bccRecipients = new List<String>();
            bccRecipients.add('AccountsReceivable@birdeye.com');
            
            for(recurly_v2__Recurly_Account__c objRAcc : lstObjRAcc)
            {
            if(objRAcc.Suspension_Email_Sent_60_Days__c<>true)
            {
                //if(objRacc.Suspension_Status__c=='User Access Suspended' || doAPICallout(objRAcc.recurly_v2__Code__c,'suspend'))
                if(objRacc.Suspension_Status__c=='User Access Suspended' || doAPICallout(mapAcc.get(objRAcc.recurly_v2__Account__c).AccountNumber,'suspend'))
                {     
                    recipients = new List<String>();
                    mail = new Messaging.SingleEmailMessage();
                    mail.setTemplateID(Etemp.id);    
                    
                    recipients.add(objRAcc.recurly_v2__Recurly_Email__c);
                    mail.setToAddresses(recipients);
                    mail.setTargetObjectId(admin.id);
                    mail.setWhatId(objRAcc.id);
                    mail.setTreatTargetObjectAsRecipient(False);
                    mail.setSaveAsActivity(true);
                    mail.setBccAddresses(bccRecipients);                   
                    
                    if ( owea.size() > 0 ) {
                        mail.setOrgWideEmailAddressId(owea.get(0).Id);
                    }
                    
                    system.debug(mail);
                    allmsg.add(mail); 
                    objRAcc.Suspension_Status__c='User Access Suspended';
                    objRAcc.Suspension_Email_Sent_60_Days__c=true; 
                    if(mapAcc.get(objRAcc.recurly_v2__Account__c)<>null)  
                    mapAcc.get(objRAcc.recurly_v2__Account__c).suspension_status__c='<html><body><div style="background-color:red;color:white;width:141px;"><b>User Access Suspended</b></div></body></html>';       
                }
                else
                {
                    objRAcc.Suspension_Status__c='Suspension Failed';
                    failedAccts=failedAccts+'\n'+objRAcc.name+'('+objRAcc.id+')\n';
                }
            }    
            } 
             
            if(!allmsg.isempty())
            {
                if(mapAcc.size()>0)
                update mapAcc.values();
                Messaging.sendEmail(allmsg,false); 
            }
            
            if(!lstObjRAcc.isempty())
            {
            update lstObjRAcc;
            }
        }
        catch(exception e)
        {
            errors=errors+'\n\n'+e.getmessage()+'\n'+e.getStackTraceString();  
        }
    }
    
    
    global void finish(Database.BatchableContext BC){
        Messaging.SingleEmailMessage mail;
        //send email if errors ocured
        if(failedAccts<>'Failed' || errors<>'Errors')
        {
            mail = new Messaging.SingleEmailMessage();
            mail.setplaintextbody(errors+'\n'+failedAccts);   
            mail.setsubject('Error Occured in Batch_SuspendRecurlyInvoicePastDue-'+datetime.now());
            mail.setToAddresses(new List<String>{label.Exception_Notification_Email});
            mail.setTargetObjectId([select id from user where Id=:Label.Super_Admin_User_Id].id);
            mail.setTreatTargetObjectAsRecipient(False);
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail},false);     
        }   
    }
    
    public Boolean doAPICallout(String accNum,String action)
    {
        Suspend_Account_API__c ObjSAPI=Suspend_Account_API__c.getInstance('Suspend Account');
        String APIKey;
        String requestURL;
        httpresponse  response;
        
        if(accNum==null)
        return false;
        else
        {
            if(objSAPI<>null)
            {
                //BIRDEYE-104760 Global API key used in checkin APIs from Salesforce
                //APIKey=objSAPI.BirdEye_API_Key__c;
                requestURL=objSAPI.Suspend_API__c;
                
                requestURL=requestURL.replace('<AccountNum>',accNum);
                requestURL=requestURL.replace('<Action>',action);
               // requestURL=requestURL+'?api_key='+APIKey;
                system.debug(requestURL);
                Http http = new Http();
                /*HttpRequest request = new HttpRequest();
                request.setEndpoint(requestURL);
                request.settimeout(Integer.ValueOf(objSAPI.Time_Out__c)*1000);
                request.setMethod('PUT');
                request.setHeader('Content-Type','application/json');
                request.setHeader('Accept','application/json');*/
                
                HttpRequest request = UtilityClass.createRequest('PUT', requestURL, accNum, Integer.ValueOf(objSAPI.Time_Out__c)*1000, null, null);
                response = http.send(request);
                               
                system.debug(response.getStatusCode());
                // If the request is successful, parse the JSON response.
                if(response.getStatusCode()==200) 
                {
                    return true;
                }
                else
                {
                    return false;
                }    
            }
            else
            {   
                return false;
            }
        }
    }
}