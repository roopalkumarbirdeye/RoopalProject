/**
Purpose of class: Send Final Onboard Transition Email- on closure of adoption review case- BIRDEYE-25314
Modified By: OM Shankar
Jira:BIRDEYE-52754
Modified By: OM Shankar
Jira:BIRDEYE-59405
Modified By: Sushant Singh
Jira:BIRDEYE-97367
Modification: Deprecated the SaaSquatch functionality
**/
global class Batch_SendFinalTransitionEmail implements Database.Batchable<sObject>,Database.Stateful  {
    @testvisible
    
    Date checkDt;
    EmailTemplate Etemp;
    //User admin;
    OrgWideEmailAddress[] owea;
    public String query;
    Public string contactQuery;
    global List<String> exception_List = new List<String>();
    
    global Batch_SendFinalTransitionEmail()
    {
        
        checkDt = datetime.now().dategmt().adddays(Integer.valueOf(label.Final_Onboard_Transition_Email_Duration_days)); 
        //checkDt = datetime.now().dategmt().adddays(-90); 
        ETemp = [select id,name from emailtemplate where developername='Welcome_Email_Onboard_Transition_Email'];
        //admin = [select id from user where name='BirdEye Inc.'];
        owea =  [select id from OrgWideEmailAddress where Address = 'onboard@birdeye.com'];
        PrepareQuery();
    }
    
     public void PrepareQuery(){        
            contactQuery='select firstname,User_Title__c,title,email from contacts WHERE ';
            contactQuery=batchProcessUtil.initQuery(contactQuery,'FTConMail','SubQuery');
            system.debug('Contact Query'+contactQuery);
            query = 'SELECT id,name,Onboard_Rep__r.email,Onboard_Rep__r.name,( '+contactQuery + ' ) '+ ' from account WHERE ';
            //((Onboard_Implemented_O__c !=null and onboard_Status__c=\'Implemented\' and Onboard_Implemented_O__c=:checkDt )OR (Original_Contract_Start_Date__c !=null and Original_Contract_Start_Date__c:checkDt )) and Final_Onboard_Transition_Email_Sent__c=false and Segment__c=\'Small Business\' and Account_Status__c=\'Active\' and id=\'0011100001tIgV6AAK\''); WHERE ';
            query=batchProcessUtil.initQuery(query,'FTAcMail','Query');
            system.debug('query inside initQuery->'+query );
         system.debug('date - ' +checkDt);
          
        
    }
    global Database.QueryLocator start(Database.BatchableContext BC){
        system.debug(checkDt );
        //return Database.getQueryLocator('Select id,AccountId from case where Type=\'Support\' and Case_Reason_dependent__c=\'Onboard\' and modules__c=\'Onboard Follow-up\' and Subject=\'Two-Week Onboard Adoption Review\' and isclosed=true and accountid<>null and account.onboard_Status__c=\'Implemented\' and account.Final_Onboard_Transition_Email_Sent__c=false and account.Segment__c=\'Small Business\' and account.Account_Status__c=\'Active\'  and DAY_ONLY(closeddate)=:checkDt');
        //return Database.getQueryLocator('select id,name,Onboard_Rep__r.email,Onboard_Rep__r.name,Final_Onboard_Transition_Email_Sent__c,(select firstname,title,email,Referral_link__c from contacts where User_Title__c=\'Implementation POC\' and email!=null ) from account where  ((Onboard_Implemented_O__c !=null and onboard_Status__c=\'Implemented\' and Onboard_Implemented_O__c=:checkDt )OR (Original_Contract_Start_Date__c !=null and Original_Contract_Start_Date__c:checkDt )) and Final_Onboard_Transition_Email_Sent__c=false and Segment__c=\'Small Business\' and Account_Status__c=\'Active\' and id=\'0011100001tIgV6AAK\'');
        return Database.getQueryLocator(query);
    }

    global void execute(Database.BatchableContext BC, List<Account> scope)
    {

        List<Account> lstAccountUpdate=new List<Account>();
        Messaging.SingleEmailMessage mail;
        List<Messaging.SingleEmailMessage> allmsg;
        allmsg = new List<Messaging.SingleEmailMessage>();
        set<id> contactIds=new set<Id>();
        set<string> setOfEmails=new set<string>();
        Map<Id,string> mapContactIdToRefLink=new Map<Id,string>();
        Map<string,string> mapEmailToRefLink=new Map<string,string>();
        
        try
        {
            //mapAcc= new Map<Id,account>([select id,name,Onboard_Rep__r.email,Onboard_Rep__r.name,Final_Onboard_Transition_Email_Sent__c,(select firstname,title,email,Referral_link__c from contacts where User_Title__c='Implementation POC' and email!=null ) from account where id in: accIds]);
            /*for(Account accObj:scope)
            { 
                for(Contact conObj:accObj.contacts)
                {   
                    if(conObj.Referral_link__c!=null){
                         mapContactIdToRefLink.put(conObj.Id,conObj.Referral_link__c);
                    }
                    else
                    {                            
                        contactIds.add(conObj.Id);
                    }     
                }
            }*/
            
            
            /*if(contactIds.size()>0)
            {
                for(Contact obj:[Select id,accountid,Referral_link__c,email,firstname,lastname,Refer_By__c,Referral_Email_Sent_Date_Time__c,Owner.UserRole.NAME,(Select id,saasquatch__Referral_Link__c from saasquatch__SaaSquatch_Users__r) from Contact where id=:contactIds] ){
                    if(obj.Referral_link__c==null && !obj.saasquatch__SaaSquatch_Users__r.isEmpty() && obj.saasquatch__SaaSquatch_Users__r.get(0).saasquatch__Referral_Link__c<>null){
                        mapContactIdToRefLink.put(obj.Id,obj.saasquatch__SaaSquatch_Users__r.get(0).saasquatch__Referral_Link__c);
                    }
                    else{
                        setOfEmails.add(obj.email);
                    }
                }
            }*/
            
            /*if(setOfEmails.size()>0)
            {
                for(saasquatch__SaaSquatch_User__c sqUser:[SELECT id,saasquatch__Email__c,saasquatch__Referral_Link__c,saasquatch__Contact__c FROM saasquatch__SaaSquatch_User__c WHERE saasquatch__User_Link_Type__c='Contact' AND saasquatch__Email__c IN :setOfEmails AND saasquatch__Email__c!=null AND saasquatch__Referral_Link__c!=null]){
                    
                    mapEmailToRefLink.put(sqUser.saasquatch__Email__c,sqUser.saasquatch__Referral_Link__c);
                    
                }
            }*/
            
            for(Account objAcc : scope)
            {            
                
                Set<id> processedaccIds = new Set<id>();
                
                if( !objAcc.contacts.isempty())
                { 
                    //Account objAcc= mapAcc.get(objCase.accountid);
                    
                    for(contact con : objAcc.contacts)
                    {   
                
                                mail = new Messaging.SingleEmailMessage();
                                mail.setTemplateID(Etemp.id);    
                                mail.setTargetObjectId(con.id);
                                mail.setWhatId(objAcc.id);
                                mail.setSaveAsActivity(true);                
                                processedaccIds.add(objAcc.id); 
                                
                                if (owea.size() > 0) 
                                {
                                    mail.setOrgWideEmailAddressId(owea.get(0).Id);
                                }                
                                
                                if(objAcc.Onboard_Rep__r.email<>null)
                                {
                                    mail.setreplyto(objAcc.Onboard_Rep__r.email);
                                }
                                else
                                {
                                    //mail.setreplyto('onboard@birdeye.com');
                                }
                                system.debug(mail);
                                allmsg.add(mail);
                    }  
                    
                    if(processedaccIds.contains(objAcc.id)){                  
                        //objAcc.Final_Onboard_Transition_Email_Sent__c=true;
                        lstAccountUpdate.add(objAcc);
                    }
                }
            }
            
            
            if(allmsg.size()>0)
            {
                system.debug('sending');
                Messaging.sendEmail(allmsg,false); 
                //update mapAcc.values();
                update lstAccountUpdate;
            }            
        }  
        
        catch(Exception e)
        {
            exception_List.add(e.getMessage()+'\n'+e.getStackTraceString()); 
            Log.get().publish(e, 'Batch_SendFinalTransitionEmail.execute');
        }   
    }
    
    global void finish(Database.BatchableContext BC){    
        
        if(!exception_List.isempty()){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_SendFinalTransitionEmail ', String.join(exception_List,'\n'));
        }  
    }
}