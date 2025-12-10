/**
Trigger Handler on Product Detail trigger 
**/
public with sharing class ProductDetailTriggerHandler {
    public static set<Id> vaCaseCreatedfor=new set<Id>();
    /*
    @Name: Ritesh
    @Change:New
    @User Stroy : BIRDEYE-103325
    @Created Date:- 07/26/2022
    @Description : VA team case creation
    */
    public static void createVATeamAndOnboardCases(List<Product_Detail__c> newList,Map<Id,Product_Detail__c> oldMap){
        List<id> lstOfAccountids=new List<id>();
        List<Case> listCases;
        String stOnboardDate = '';
        List<Id> listCaseIds = new List<Id>();
        try{
            for(Product_Detail__c pdObj:newList){
            if(!vaCaseCreatedfor.contains(pdObj.Id) && pdObj.Enabled__c == true && pdObj.Product_Name__c =='Birdeye Prime' && pdObj.Customer_Segment__c=='Channel' ){
                if(oldMap == NULL || (oldMap != NULL && pdObj.Enabled__c!=oldMap.get(pdObj.Id).Enabled__c) ){
                    lstOfAccountids.add(pdObj.Account__c);
                    vaCaseCreatedfor.add(pdObj.Id);  
                    }
                }
            }
            if(!lstOfAccountids.isEmpty()){
                listCases = new List<Case>();
                for(Account acc :[SELECT id, Name,Onboard_Rep__c,  Onboard_Rep__r.IsActive,ParentId, parent.Onboard_Rep__c, Parent.Onboard_Rep__r.IsActive, Onboard_Scheduled_For__c FROM Account WHERE id IN: lstOfAccountids]){
                    Case newCase=new case();
                    newCase.AccountId=acc.id;
                    newCase.Case_Reason_dependent__c='Task';
                    newCase.Modules__c='Setup';
                    newCase.Origin='System generated';
                    newCase.OwnerId=Master_Config__c.getInstance('ChannelVACaseOwner')!=null?Master_Config__c.getInstance('ChannelVACaseOwner').FieldValue__c:userinfo.getUserId();
                    newCase.Status='New';
                    newCase.Type='Support';
                    newCase.Priority = 'Medium';
                    newCase.Subject='Please complete Setup for - '+acc.Name;
                    listCases.add(newCase);
                    
                    Case newCaseOnboard=new case();
                    newCaseOnboard.AccountId=acc.id;
                    newCaseOnboard.Case_Reason_dependent__c='Onboard';
                    newCaseOnboard.Modules__c='Prime Onboard';//updated as part of BIRDEYE-111583
                    newCaseOnboard.Origin='System generated';
                    //newCaseOnboard.OwnerId=Master_Config__c.getInstance('ChannelOnboardCaseOwner')!=null?Master_Config__c.getInstance('ChannelOnboardCaseOwner').FieldValue__c:userinfo.getUserId();
                    newCaseOnboard.OwnerId=(acc.ParentId != null && acc.Parent.Onboard_Rep__c != null && acc.Parent.Onboard_Rep__r.IsActive != false)?acc.Parent.Onboard_Rep__c:(acc.ParentId == null && acc.Onboard_Rep__c != null && acc.Onboard_Rep__r.IsActive != false)?acc.Onboard_Rep__c:Master_Config__c.getInstance('ChannelOnboardCaseOwner').FieldValue__c;
                    newCaseOnboard.Status='New';
                    newCaseOnboard.Type='Support';
                    if(acc.Onboard_Scheduled_For__c != NULL)stOnboardDate = ' - '+ acc.Onboard_Scheduled_For__c;
                    newCaseOnboard.Subject='Prime Onboard - '+ acc.Name + stOnboardDate;//updated as part of BIRDEYE-111583
                    //newCaseOnboard.Description=Label.Freemium_Onboard_Descriptions;
                    newCaseOnboard.Priority = 'Medium';
                    listCases.add(newCaseOnboard);
                }
            }
            if(listCases != NULL && !listCases.isEmpty()){
                Database.SaveResult[] srList = Database.insert(listCases, false);
                for (Database.SaveResult sr : srList){
                    if (sr.isSuccess()){  
                        listCaseIds.add(sr.getId());
                    }
                }
            }
            if(listCaseIds != NULL && !listCaseIds.isEmpty())sendEmails(listCaseIds);
        }catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('ProductDetailTriggerHandler.createVATeamAndOnboardCases\n',e.getmessage()+'\n'+e.getStackTraceString()); 
            Log.get().add(e, 'ProductDetailTriggerHandler.createVATeamAndOnboardCases');
        }
    }
    @future
    public static void sendEmails(List<Id> recordIds){   
        try{
            if(recordIds != NULL && !recordIds.isEmpty()){
                List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
                EmailTemplate Etemp = [Select id from emailtemplate where developername='SUPPORTNewassignmentnotificationSAMPLE'];        
                OrgWideEmailAddress owea = [select id from OrgWideEmailAddress where Address = 'admin@birdeye.com'];
                List<Case> caseForEmail = new List<Case>([Select id,Owner.Email,OwnerId,Owner.IsActive from Case where id in : recordIds and Modules__c ='Prime Onboard']);//updated as part of BIRDEYE-111583
                if(caseForEmail != NULL && caseForEmail.size() > 0){
                    for(Case c : caseForEmail){
                        if(Test.isRunningTest() || (c.OwnerId != NULL && ((string)(c.OwnerId)).startswith('005') && c.Owner.IsActive)){
                            Messaging.SingleEmailMessage message = Messaging.renderStoredEmailTemplate(Etemp.Id, c.OwnerId, c.Id);
                            message.setSubject(message.getSubject());
                            message.setPlainTextBody(message.getPlainTextBody());
                            message.setTargetObjectId(c.OwnerId);
                            message.setOrgWideEmailAddressId(owea.id); 
                            message.setSaveAsActivity(false);
                            message.setTemplateID(Etemp.id);
                            message.setWhatId(c.id);
                            message.toAddresses = new String[]{c.Owner.Email};
                                allmsg.add(message);
                            if(!allmsg.isEmpty()){ 
                                Messaging.sendEmail(allmsg);
                                System.debug('sending');
                            }
                        }
                    }
                }
            }
        }catch(exception e){
            BatchProcessUtil.sendErrorNotificationEmail('ProductDetailTriggerHandler.sendEmails\n',e.getmessage()+'\n'+e.getStackTraceString()); 
            Log.get().publish(e, 'ProductDetailTriggerHandler.sendEmails'); 
		}
    }
}