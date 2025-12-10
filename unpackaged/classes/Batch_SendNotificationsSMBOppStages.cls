/**
Purpose of class: Batch class for sending Email notifications for Opp Stages for SMB
**/
global class Batch_SendNotificationsSMBOppStages implements Database.Batchable<sObject>,Database.Stateful  {

    String errors;
    Set<String> setStages;
    Set<date> setDates;
    Map<String,Opp_stages_SMB__c> mapnameOppStagesSMB;
    Map<date,integer> mapDurationDt;
    //User admin;
    OrgWideEmailAddress[] owea;
    Set<String> setRoleIds;
    Map<Id,UserRole> maproleUsers;
    
    global Batch_SendNotificationsSMBOppStages()
    {
        errors='Errors'; 
        setStages = new set<String>();
        mapnameOppStagesSMB = new Map<String,Opp_stages_SMB__c>();
        mapDurationDt = new Map<date,integer>();
        setDates = new Set<Date>();
        setRoleIds = new Set<String>();
        
        owea = [select Id from OrgWideEmailAddress where Address = 'admin@birdeye.com'];
        //admin = [select id from user where name='BirdEye Inc.'];
        
        for(Opp_stages_SMB__c objStage : [Select name,Bcc_Recipients__c,Alert_Owner__c,Alert_Manager__c,Email_Template_ID__c,Email_Recipients__c,Role_Recipients__c from Opp_stages_SMB__c ])      
        {
            Integer duration = Integer.valueOf(objStage.name.split('-')[1]);
            Date dt = datetime.now().adddays(-duration).dategmt();
            setStages.add(objStage.name.split('-')[0]);
            setDates.add(dt);       
            mapnameOppStagesSMB.put(objStage.name,objStage); 
            mapDurationDt.put(dt,duration);
            if(objStage.Role_recipients__c<>null)
            setRoleIds.addall(objStage.Role_recipients__c.contains(',')?objStage.Role_recipients__c.split(','):new List<String>{objStage.Role_recipients__c});    
            system.debug(setRoleIds);
        }   
        If(!setRoleIds.isempty())
        {    
      mapRoleUsers = new Map<Id,Userrole>([select id,(select id,email from users where isactive=true) from userrole where id in : setRoleIds]);  
       }
        
    }

    global Database.QueryLocator start(Database.BatchableContext BC){
    
    system.debug(mapDurationDt);
    system.debug(setStages); 
    system.debug(setRoleIds.size()); 
           
    return Database.getQueryLocator('select id,stagename,owner.userrole.name,owner.manager.email,owner.email,(select stagename,createddate  from OpportunityHistories where stagename in: setStages  order by createddate desc limit 1) from opportunity where iswon=false and ((owner.userrole.name like \'%SMB%\') OR account.segment__c=\'Small Business\') and stagename in: setStages');
        
    }

    global void execute(Database.BatchableContext BC, List<sObject> scope)
    {
        try
        {
            Opportunity objOpp;
            Messaging.SingleEmailMessage mail;
            List<String> recipients;
            List<String> bccrecipients;
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();        
            
            
            for(Sobject s: scope)
            {
                objOpp=(Opportunity)s;
                
                system.debug(objOpp.opportunityhistories.size());
                                
                if(test.isrunningtest() || objOpp.opportunityhistories.size()>0 && mapDurationDt.get(objOpp.opportunityhistories[0].createddate.dategmt())<>null)
                {
                    
                    Integer duration = test.isrunningtest()?0:mapDurationDt.get(objOpp.opportunityhistories[0].createddate.dategmt());       
                    recipients = new List<String>();
                    bccrecipients = new List<String>();
                    String type;
                    
                    if(objOpp.owner.userrole.name.contains('retention'))
                    {
                    type='Retention';
                    }
                    else if(objOpp.owner.userrole.name.contains('SDR') || objOpp.owner.userrole.name.contains('Sales Development Rep'))
                    {
                    type='SDR';
                    }
                    else
                    {
                    type='AE';
                    }
                    
                    Opp_stages_SMB__c  objStage = mapnameOppStagesSMB.get(objOpp.Stagename+'-'+duration+'-'+type);
                    
                    system.debug(objStage );
                    
                    if(objStage<>null)
                    {
                    mail = new Messaging.SingleEmailMessage();
                    mail.setTemplateID(objStage.Email_Template_ID__c); 
                    
                    if(objStage.Role_Recipients__c<>null)
                    {  
                    String roles = objStage.Role_Recipients__c;
                    List<String> lstRoles = roles.contains(',')?new List<String>(roles.split(',')):new List<String>{roles};
                    
                    system.debug(lstRoles +'``'+ mapRoleUsers);
                    
                    for(String strRole : lstRoles)
                    {
                    system.debug(strRole);
                    for(user objUser : mapRoleUsers.get(strRole).users)
                    {
                    Recipients.add(objUser.email);
                    }
                    }                    
                    }
                    
                    if(objOpp.owner.manager.email<>null && objStage.Alert_Manager__c<>false)
                    {
                    Recipients.add(ObjOpp.owner.manager.email);
                    }                    
                    
                    if(objStage.Email_Recipients__c<>null)
                    {  
                    String emails = objStage.Email_Recipients__c;
                    List<String> lstEmails= emails.contains(',')?new List<String>(emails.split(',')):new List<String>{emails};
                    
                    for(String strEmail : lstEmails)
                    {                    
                    Recipients.add(strEmail);                    
                    }   
                    mail.setToAddresses(recipients);                 
                    }         
                                        
                    mail.setTargetObjectId(label.Super_Admin_User_Id);
                    mail.setWhatId(objOpp.id);
                    mail.setTreatTargetObjectAsRecipient(False);
                    mail.setSaveAsActivity(true);  
                     
                    if(objStage.Alert_Owner__c<>false)
                    {   
                    mail.setCCAddresses(new List<String>{objOpp.owner.email}); 
                    }    
                    
                    if(objStage.Bcc_Recipients__c<>null)
                    {  
                    String emails = objStage.Bcc_Recipients__c;
                    List<String> lstEmails= emails.contains(',')?new List<String>(emails.split(',')):new List<String>{emails};
                    
                    for(String strEmail : lstEmails)
                    {                    
                    bccrecipients.add(strEmail);                    
                    }
                    
                    mail.setBccAddresses(bccrecipients);                 
                    }    
                         
                    
                    if ( owea.size() > 0 ) {
                        mail.setOrgWideEmailAddressId(owea.get(0).Id);
                    }
                    
                    system.debug(mail);
                    allmsg.add(mail);      
                    
                }    
                    
                }                
            }
            
          if(!allmsg.isempty())
            {   
                system.debug('sending');
                Messaging.sendEmail(allmsg,false); 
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
            mail.setsubject('Error Occured in Batch_SendNotificationsSMBOppStages -'+datetime.now());
            mail.setToAddresses(new List<String>{label.Exception_Notification_Email});
            mail.setTargetObjectId(label.Super_Admin_User_Id);
            mail.setTreatTargetObjectAsRecipient(False);
            Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{mail},false);     
        }   
    }
}