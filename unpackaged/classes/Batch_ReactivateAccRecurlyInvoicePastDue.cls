/**
Purpose of class: Batch class for reactivate account
**/
global class Batch_ReactivateAccRecurlyInvoicePastDue  implements Database.Batchable<sObject>,Database.AllowsCallouts,Database.Stateful{
    String Status;
    String recurlyAccountStatus;
    String failedAccts;
    String errors;
    
    global Batch_ReactivateAccRecurlyInvoicePastDue()
    {
        Status='Processing Reactivation';
        recurlyAccountStatus='Active';
        failedAccts='Failed';
        errors='Errors';
    }   
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator('select name,recurly_v2__Account__c,recurly_v2__Code__c,suspension_status__c from recurly_v2__Recurly_Account__c where suspension_status__c=:status and recurly_v2__Status__c=:recurlyAccountStatus');
    }     
    

    global void execute(Database.BatchableContext BC, List<sObject> scope)
    {        
        Set<Id> setRacc = new Set<Id>();
        List<recurly_v2__Recurly_Account__c> lstObjRAcc;
        recurly_v2__Recurly_Account__c objRAcc;
        set<Id> accIds = new Set<Id>();
        Map<Id,Account> mapAcc;
        
        for(Sobject obj : scope)
        {
            objRAcc = (recurly_v2__Recurly_Account__c)obj;
            accIds.add(objRAcc.recurly_v2__Account__c); 
        }
        
        if(!accIds.isempty())
        {
            mapAcc = new Map<Id,Account>([select id,name,cc_rep__c,segment__c,Suspension_Status__c,AccountNumber from Account where id in:accIds]);
        }
       try
        {
            for(Sobject obj : scope)
            {
                objRAcc = (recurly_v2__Recurly_Account__c)obj; 
                //if(doAPICallout(objRAcc.recurly_v2__Code__c,'activate'))
                if(doAPICallout(mapAcc.get(objRAcc.recurly_v2__Account__c).AccountNumber,'activate'))
                {     
                    objRAcc.Suspension_Status__c='';
                    if(mapAcc.get(objRAcc.recurly_v2__Account__c)<>null)  
                    mapAcc.get(objRAcc.recurly_v2__Account__c).suspension_status__c='';       
                    
                    
                }
                else
                {
                    //objRAcc.Suspension_Status__c='Suspension Failed';
                    failedAccts=failedAccts+'\n'+objRAcc.name+'('+objRAcc.id+')\n';
                }
            }  
            
            update scope;
            if(mapAcc.size()>0)
            update mapAcc.values();
           
        }
        
        catch(Exception e)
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
            mail.setsubject('Error Occured in Batch_ReactivateAccRecurlyInvoicePastDue-'+datetime.now());
            mail.setToAddresses(new List<String>{label.Exception_Notification_Email});
            mail.setTargetObjectId(label.Super_Admin_User_Id);
            mail.setTreatTargetObjectAsRecipient(False);
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail},false);     
        }    
    }
    //callout to activate users    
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
                //requestURL=requestURL+'?api_key='+APIKey;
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