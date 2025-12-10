/**
Purpose of class: Batch class for creating cancellation case for invoice past due 75 days
Modified by :Om SHankar on 12/01/21 as part of https://birdeye.atlassian.net/browse/BIRDEYE-78677
**/
global class Batch_CancellationCaseRecurlyInvoiceDue  implements Database.Batchable<sObject>,Database.Stateful{

    @testvisible
    String Status;
    String recurlyAccountStatus;
    public String errors;
    public String query{get;set;} 

    
    global Batch_CancellationCaseRecurlyInvoiceDue()
    {
        errors='Errors';       
    }
   
   global Database.QueryLocator start(Database.BatchableContext BC) {
    
        query='select Email_Alert__c,recurly_v2__Account__c,recurly_v2__Recurly_Account__c,Recurly_Email_Contact__c,Invoice_Past_Due_Age__c from recurly_v2__Recurly_Invoice__c WHERE ';
        query= batchProcessUtil.initQuery(query,'PDCC','Query');
        system.debug('query inside initQueryCreate Final->'+query );                  
        
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator( query );
    }
    
 /*   global Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator('select Email_Alert__c,recurly_v2__Account__c,recurly_v2__Recurly_Account__c,Recurly_Email_Contact__c,Invoice_Past_Due_Age__c from recurly_v2__Recurly_Invoice__c where recurly_v2__Status__c =:status and Recurly_Email_Contact__c<>null and recurly_v2__Recurly_Account__r.recurly_v2__Status__c=:recurlyAccountStatus and recurly_v2__Recurly_Account__r.Suspension_Override__c<>true and Invoice_Past_Due_Age__c>=75 and recurly_v2__Recurly_Account__r.Cancellation_Case_Created_90_Days__c<> true');
    }   */  
    

    global void execute(Database.BatchableContext BC, List<sObject> scope)
    {

        recurly_v2__Recurly_Invoice__c RInv;
        Set<Id> setAccIds = new Set<Id>();    
        List<case> lstcase = new List<case>();    
        Set<Id> setRacc = new Set<Id>();    
        List<recurly_v2__Recurly_Account__c> lstObjRAcc = new List<recurly_v2__Recurly_Account__c>();
        List<case>lstCaseCreate = new List<case>();
        Map<Id,Account> mapAcc;
        
        try
        {
            for(Sobject obj : scope)
            {
                rInv=(recurly_v2__Recurly_Invoice__c )obj;
                setAccIds.add(RInv.recurly_v2__Account__c);
            }  
            
            if(!setAccIds.isempty())
            {
                mapAcc = new Map<Id,Account>([select id,ownerid,Customer_Segment__c,name,segment__c,CC_Rep__c,(select id,Cancellation_Case_Created_90_Days__c,Suspension_Override__c from recurly_v2__Recurly_Accounts__r where Suspension_Override__c<>true),(select id from cases where Modules__c='Unresponsive' and Case_Reason_dependent__c='Cancellation' and isclosed<>true and subject like '%Cancellation :%' ) from account where id in: setAccIds]);

                for(Sobject obj : scope)    
                {
                    rInv=(recurly_v2__Recurly_Invoice__c )obj;
                    Account objAcc = mapAcc.get(rInv.recurly_v2__Account__c);
                    id caseOwnerid;
                    boolean autoAssign=true;

                    if(objAcc <>null && objAcc.Customer_Segment__c<>null)
                    {
                        recurly_v2__Recurly_Account__c  objReAcc=mapAcc.get(rInv.recurly_v2__Account__c).recurly_v2__Recurly_Accounts__r[0];
                        if(objReAcc.Suspension_Override__c<>true && objReAcc<>null && objAcc.cases.size()==0 && objReAcc.Cancellation_Case_Created_90_Days__c<>true )
                        {
                            
                            if(objAcc.Customer_Segment__c=='Small Business')
                            {
                                caseownerid=label.Retention_Team_Queue_ID;
                                autoAssign=false;
                            }                    
                            else if(objAcc.Customer_Segment__c=='Mid Market' || objAcc.Customer_Segment__c=='Commercial' || objAcc.Customer_Segment__c=='Enterprise')
                            {
                                if(objAcc.cc_rep__c<>null)
                                {
                                    caseOwnerid = objAcc.cc_rep__c;
                                }
                                else
                                {
                                    caseownerid=label.Retention_Team_Queue_ID;
                                    autoAssign=false;
                                }                              
                            }                            
                            else
                            {
                                caseownerid=label.Retention_Team_Queue_ID;
                                autoAssign=false;    
                            }          
                            //id caseOwnerid = (mapAcc.get(rInv.recurly_v2__Account__c)<>null && mapAcc.get(rInv.recurly_v2__Account__c).cc_rep__c<>null &&(mapAcc.get(rInv.recurly_v2__Account__c).segment__c=='Mid Market' || mapAcc.get(rInv.recurly_v2__Account__c).segment__c=='Enterprise'))?mapAcc.get(rInv.recurly_v2__Account__c).cc_rep__c:Label.Past_Due_Invoice_Case_Owner;
                            Case objCase = new Case(Type='Support',Auto_assignment__c=autoAssign,accountid=objAcc.id,Modules__c='Unresponsive',Status='New',Case_Reason_dependent__c='Cancellation',Subject=('Cancellation : '+objAcc.name),ownerid=caseOwnerid,Origin='System generated');
                            objReAcc.Cancellation_Case_Created_90_Days__c =true;
                            lstCaseCreate.add(objCase);
                            lstObjRAcc.add(objReAcc); 
                            mapAcc.remove(objAcc.id);
                        }
                    }
                    /* Updated:Faisal
                    Date:28/05/2019
                    */                 
                    else if(objAcc <>null && objAcc.Customer_Segment__c==null){
                        recurly_v2__Recurly_Account__c  objReAcc=mapAcc.get(rInv.recurly_v2__Account__c).recurly_v2__Recurly_Accounts__r[0];
                        if(objReAcc.Suspension_Override__c<>true && objReAcc<>null && objAcc.cases.size()==0 && objReAcc.Cancellation_Case_Created_90_Days__c<>true)
                        {
                            caseownerid=label.Retention_Team_Queue_ID;
                            autoAssign=false;
                            Case objCase = new Case(Type='Support',Origin='System generated',Auto_assignment__c=autoAssign,accountid=objAcc.id,Modules__c='Unresponsive',Status='New',Case_Reason_dependent__c='Cancellation',Subject=('Cancellation : '+objAcc.name),ownerid=caseOwnerid);
                            objReAcc.Cancellation_Case_Created_90_Days__c =true;
                            lstCaseCreate.add(objCase);
                            lstObjRAcc.add(objReAcc); 
                        }                   
                    }
                }               
                
                if(!lstCaseCreate.isempty())
                {
                    insert lstCaseCreate;    
                    update lstObjRAcc;
                } 
                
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
        if(errors<>'Errors')
        {
            mail = new Messaging.SingleEmailMessage();
            mail.setplaintextbody(errors);   
            mail.setsubject('Error Occured in Batch_CancellationCaseRecurlyInvoiceDue-'+datetime.now());
            mail.setToAddresses(new List<String>{label.Exception_Notification_Email});
            mail.setTargetObjectId(label.Super_Admin_User_Id);
            mail.setTreatTargetObjectAsRecipient(False);
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail},false);     
        }   
    }
    

}