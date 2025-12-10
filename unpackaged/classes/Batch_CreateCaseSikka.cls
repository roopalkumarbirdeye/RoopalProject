/**
Purpose of class: Batch class for creating Sikka cases based on last refresh date,load date - BIRDEYE-24948
**/
global class Batch_CreateCaseSikka implements Database.Batchable<sObject>,Database.Stateful  {
    @testvisible

    String errors;
    Date checkDt;
    Date dtToday;
    
    global Batch_CreateCaseSikka()
    {
        errors='Errors';    
        checkDt=datetime.now().dategmt().adddays(-7); 
        dtToday=datetime.now().dategmt();        
    }

    global Database.QueryLocator start(Database.BatchableContext BC){
        system.debug(checkDt ); 

        return Database.getQueryLocator('select account__c,Case_Creation_Resume_Date__c,refreshDate__c,lastLoadDate__c,(Select id, Status, Comments  from cases__r where  isclosed = false and  Type=\'Support\') from Integration_Detail__c where Integration_type__c=\'3rd Party - Sikka\'  and account__r.segment__c!=\'Channel\' and account__r.account_status__c=\'Active\' and Status__c=\'Active\' and  (DAY_ONLY(lastLoadDate__c)<=:checkDt OR DAY_ONLY(RefreshDate__c)<=:checkDt) and (Case_Creation_Resume_Date__c=NULL OR Case_Creation_Resume_Date__c <=:dtToday)');
        
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope)
    {

        List<case> lstCaseCreate = new List<case>();  
        Set<id> accIds = new Set<id>();
        Id caseOwnerid = label.Sikka_Cases_Queue; 
        List<Account> lstpAcc = new List<Account>();
        List<Case> CaseToUpdateStatus = new List<Case>();
         
        for(Sobject obj : scope)
        {        
            accIds.add(((Integration_detail__c)obj).Account__c);
        }              
        
        map<Id,Account> mapAcc = new map<Id,Account>([Select parentid,Integration_Status__c,(Select id from contacts order by createddate desc limit 1) from account where id in : accIds]);
                
        try
        {
            for(Sobject obj : scope)
            {            
                Integration_detail__c objIDetail = (Integration_detail__c)obj;
                Account objAcc; 
                Case objCase;             
                                             
                //check if we have a case open already for Sikka Detail
                if(objIDetail.cases__r.size()==0 && mapAcc<>null)
                {                
                    objAcc = mapAcc.get(objIDetail.account__c);  
                    
                    if(objIDetail.RefreshDate__c<>null && objIDetail.RefreshDate__c.dategmt()<=checkDt )
                    {
                        objCase = new Case(Origin='System generated',integration_detail__c=objIDetail.id,Type='Support',ownerid=caseOwnerid,accountid=objAcc.id,Sub_module__c='Sikka',Status='New',Modules__c='Integrations',Case_Reason_dependent__c='Product',Subject=Label.Batch_CreateSikkalastRefDateSubject,description=Label.Batch_CreateSikkalastRefDateDescription);
                        if(objAcc.contacts.size()>0)
                        {
                            objCase.contactid=objAcc.contacts[0].id;
                        }
                        
                        lstCaseCreate.add(objCase);

                    }                
                    else if(objIDetail.lastLoadDate__c<>null && objIDetail.lastLoadDate__c.dategmt()<=checkDt)
                    {
                        objCase = new Case(Origin='System generated',integration_detail__c=objIDetail.id,Type='Support',ownerid=caseOwnerid,accountid=objAcc.id,Sub_module__c='Sikka',Status='New',Modules__c='Integrations',Case_Reason_dependent__c='Product',Subject=Label.Batch_CreateSikkalastLoadDateSubject,description=Label.Batch_CreateSikkalastLoadDateDescription);
                        lstCaseCreate.add(objCase);
                    }
                    objAcc.Integration_Status__c='Not Working';
                    system.debug( mapAcc.get(objIDetail.account__c));
                    if(objAcc.parentid<>null)
                    {
                        Account pObjAcc = new Account(id=objAcc.parentid,Integration_Status__c='Not Working');
                        if(!lstpAcc.contains(pObjAcc))
                        {
                        lstpAcc.add(pObjAcc);
                        }
                    }                  
                    
                }   
                
               else
               {
               // find existing resolved case  
                for(Case ca : objIDetail.cases__r){
                    if(ca.Status == 'Resolved'){
                        ca.Status = 'In Support';
                        ca.Comments = Label.Case_Moveback_Comment;
                        CaseToUpdateStatus.add(ca);                             
                    }
                }
               
               }           
            }
            if(!lstCaseCreate.isempty())
            {
                insert lstCaseCreate;
                update mapAcc.values();
                if(!lstpAcc.isempty())
                {
                    update lstpAcc;
                }
            } 
            
            if(CaseToUpdateStatus.size() > 0 ){
                update CaseToUpdateStatus;
            }           
        }  
        
        catch(Exception e)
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
            mail.setsubject('Error Occured in Batch_CreateCaseSikka- '+datetime.now());
            mail.setToAddresses(new List<String>{label.Exception_Notification_Email});
            mail.setTargetObjectId(label.Super_Admin_User_Id);
            mail.setTreatTargetObjectAsRecipient(False);
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail},false);     
        }   
    }
}