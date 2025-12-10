/*
* @Created Date:- 16th Sep 2019
* @Author : Faisal khan
* @Description : This is Batch class is used to send Email Zapier - BIRDEYE-53603
* @Company : BirdEye
* @Name : Batch_BEConnectorEmailTrigger
*/
public class Batch_BEConnectorEmailTrigger implements Database.Batchable<sObject>,Database.stateful{
    
    Date dtToday;
    String Query;
    List<String> exception_List = new List<String>();
    Set<id> setAccId=new Set<Id>();
    Map<Id,List<Trigger_Detail__c>> mapofTriggerDetail=new Map<Id,List<Trigger_Detail__c>>();
    EmailTemplate  emailTemp;
    OrgWideEmailAddress owea;
    
    
    public Batch_BEConnectorEmailTrigger(){
        
        owea = [select Id from OrgWideEmailAddress where Address = 'partnersupport@birdeye.com'];
        dtToday=datetime.now().dategmt();
        emailTemp = [SELECT Id FROM EmailTemplate WHERE DeveloperName =:'EmailZapier' LIMIT 1];
        List<Trigger_Detail__c> lstTriggerDetail = new List<Trigger_Detail__c>();
        
        lstTriggerDetail= [SELECT TopLevel__c,Integration_Detail__c,Integration_Detail__r.Account__c FROM Trigger_Detail__c
        where Integration_Detail__r.crm__r.name='Zapier' AND Integration_Detail__r.Status__c='Active' AND  Integration_Detail__r.Account__r.Account_Status__c='Active' AND Email_Send_Date__c=today
        AND Integration_Detail__r.Account__r.Segment__c='Channel' AND (Integration_Detail__r.Case_Creation_Resume_Date__c=NULL OR Integration_Detail__r.Case_Creation_Resume_Date__c<=:dtToday) Limit 50000];
        
        if(!lstTriggerDetail.isempty())
        {
        For(Trigger_Detail__c tgDetail:lstTriggerDetail)
        {
            setAccId.add(tgDetail.TopLevel__c);

            if(mapofTriggerDetail.containsKey(tgDetail.TopLevel__c))
            {                      
                mapofTriggerDetail.get(tgDetail.TopLevel__c).add(tgDetail);
            }
            else
            {
                mapofTriggerDetail.put(tgDetail.TopLevel__c,new List<Trigger_Detail__c>{tgDetail});
            }
        }
        }
        System.debug('mapofTriggerDetail of mapofTriggerDetail'+mapofTriggerDetail);

    }
    
    public Database.QueryLocator start(Database.BatchableContext BC){
        if(setAccId.size()>0)
        {
        
            String subQury = 'Select id,Email  from Contacts where ';
            subQury = BatchProcessUtil.initQuery(subQury, 'ZapierConEmail', 'SubQuery');
            System.debug(':: subQury :: '+subQury);
            String query = 'SELECT Id,Name, (' + subQury + ') FROM Account WHERE ';
            query = BatchProcessUtil.initQuery(query, 'ZapierAcc', 'SubQuery');
            System.debug(':: query :: '+query);
            return Database.getQueryLocator(query);
        }
        else 
        query ='Select id from Account where createddate=null';
        System.debug(':: query :: '+query);
        return Database.getQueryLocator(query);
    }
    
    public void execute(Database.BatchableContext BC, List<Account> listAccount){       
        
        try{

            List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
            List<Trigger_Detail__c> updateTriggerList = new List<Trigger_Detail__c>();
            List<Integration_Detail__c> updateIntegrationList = new List<Integration_Detail__c>();
            List<String> sendTo;
            List<String> bccRecipients = new List<String>();
            bccRecipients.add('faisal.khan@birdeye.com');
            
            for(Account acc:listAccount)
            {            
                sendTo = new List<String>();
                if(!acc.Contacts.isempty())
                {
                
                    for(Contact objCon:acc.Contacts)
                    {
                        if(objCon.email<>null)
                        sendTo.add(objCon.Email); 
                    }            
                    
                    Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                    mail.setTemplateId(emailTemp.Id);
                    mail.setToAddresses(sendTo);
                    mail.setBccAddresses(bccRecipients);
                    mail.setOrgWideEmailAddressId(owea.id);
                    mail.setTargetObjectId(userinfo.getuserid());
                    mail.setTreatTargetObjectAsRecipient(false);
                    mail.setWhatId(acc.Id);
                    mail.setSaveAsActivity(true);        
                    mails.add(mail);
                            
                    for(Trigger_Detail__c td:mapofTriggerDetail.get(acc.Id))
                    {
                        Integration_Detail__c obj=new Integration_Detail__c(Id=td.Integration_Detail__c);
                        obj.Case_Creation_Resume_Date__c=datetime.now().dategmt().adddays(30);
                        
                        if(!updateIntegrationList.contains(obj))
                        updateIntegrationList.add(obj);
                        
                        td.Email_Send_Date__c=null;
                        td.Issue_Description__c='';
                        updateTriggerList.add(td);
                    } 
                }
                
            else{
                   for(Trigger_Detail__c td:mapofTriggerDetail.get(acc.Id))
                    {
                                                
                        td.Email_Send_Date__c=null;
                        td.Issue_Description__c='';
                        updateTriggerList.add(td);
                    } 
                }               
            }
            
            
                            
            if(!mails.isempty())
            {
                Messaging.sendEmail(mails);
                
                if(updateIntegrationList.size()>0)
                {
                    update updateIntegrationList;
                }
            }
            
             if(updateTriggerList.size()>0)
                {
                    update updateTriggerList;
                }
            
        }
        catch(Exception ex)
        {
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_BEConnectorEmailTrigger.execute');
        }
    }
    
    public void finish(Database.BatchableContext BC){        
        // execute any post-processing operations
        if(!exception_List.isempty())
        batchProcessUtil.sendErrorNotificationEmail ('Batch_BEConnectorEmailTrigger', String.join(exception_List,'\n'));    
    }
    

}