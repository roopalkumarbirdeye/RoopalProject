/**
Purpose of this class: To sync lead info to Opp and Account
**/
Public Class LeadSync
{
    // Update industry from lead on Account/Opportunity and set Type of Opportunity on conversio
    public static void updateAccountOppfromLead(list<Lead> newLeads, map<Id, Lead> mapNewLeads, list<Lead> oldLeads, map<Id, Lead> mapOldLeads){
        List<Id> accIds = new List<Id>();
        Map<id,Lead> mapaccidLeads = new Map<id,Lead>();
        Map<id,Account> mapaccIds;
        List<Opportunity> lstOppstoUpdate;
        Set<Opportunity> setOppstoUpdate;
        String lstAccFlds;
        String currentUserId = UserInfo.getUserId();
        List<Lead_Sync_Fields__mdt> lstSyncFlds = [select lead_field_name__c,account_field_name__c from Lead_Sync_Fields__mdt];
        
        try{
            for(Lead_Sync_Fields__mdt objSync:lstSyncFlds){
                lstAccFlds=lstAccFlds==null?objSync.account_field_name__c:lstAccFlds+','+objSync.account_field_name__c;
            }
            
            for(Lead l : newLeads){
                if(l.IsConverted ){
                    if(mapOldLeads.get(l.id).isconverted<>l.IsConverted && l.Industry__c <> null){
                        accIds.add(l.Convertedaccountid);
                        mapaccidLeads.put(l.Convertedaccountid,l);
                    }
                }
            }
            
            if(!accIds.isempty()){
                system.debug('Select id,Industry,'+lstAccFlds+' (select id,accountnumber,Created_from_Lead__c,lead_id__c,Industry__c from Opportunities) from account where id in : accIds');
                mapaccIds=new Map<id,Account>((List<Account>)Database.query('Select id,Engagement_Status__c,RecordType.Name,accountnumber,Industry,By_pass_validation__c,'+lstAccFlds+', (select id,AccountId,Created_from_Lead__c,lead_id__c,Industry__c,Marketing_Channel__c,Lead_Campaign__c,leadsource,Lead_Name__c,Lead_Email__c from Opportunities),(Select Id,accountid from Contacts) from account where id in : accIds'));
                
                setOppstoUpdate=new Set<Opportunity>();
                lstOppstoUpdate=new List<Opportunity>();
                
                List<String> accountIds = new List<String>();
                List<Account> accountsForUpdateVRFlag = new List<Account>();
                
                for(Account acc : mapaccIds.Values()){
                    Lead objLead = mapaccidLeads.get(acc.id);
                    
                    if(!(mapaccIds.get(acc.id).Industry != null && ( currentUserId.contains(label.LeanData_Integration_User ) || currentUserId.contains(label.Integration_User)))){
                        mapaccIds.get(acc.id).Industry=objLead.industry__c; 
                    }
                    
                    mapaccIds.get(acc.id).By_pass_validation__c=true;
                    accountIds.add(acc.id);
                    
                    for(Lead_Sync_Fields__mdt objSync:lstSyncFlds){
                        if(objSync.Lead_Field_Name__c == 'Sub_industry1__c' && !(mapaccIds.get(acc.id).Industry != null && ( currentUserId.contains(label.LeanData_Integration_User ) || currentUserId.contains(label.Integration_User)))){
                            acc.put(objsync.account_field_name__c,objLead.get(objSync.lead_field_name__c));
                        }else if(objSync.Lead_Field_Name__c != 'Sub_industry1__c'){
                            acc.put(objsync.account_field_name__c,objLead.get(objSync.lead_field_name__c));
                        }
                    }                
                    
                    if(acc.Opportunities.size()>0){
                        for(Opportunity opp:acc.Opportunities){
                            if(mapnewLeads.get(opp.lead_id__c)<>null){
                                if(acc.Contacts.size()>0){
                                    opp.Business_Contact__c=acc.Contacts[0]!=null ? acc.Contacts[0].Id:null;
                                }
                                opp.Industry__c=mapaccidLeads.get(acc.id).industry__c;
                                lstOppstoUpdate.add(opp);
                                system.debug(mapaccidLeads.get(acc.id).industry__c);
                                if(mapOldLeads.get(opp.lead_id__c).isconverted<>mapNewLeads.get(opp.lead_id__c).IsConverted){
                                    //opp.Type='New Business';
                                    opp.Created_from_Lead__c=True;
                                    if(acc.RecordType.Name=='Prospect'){
                                        acc.Engagement_Status__c='Converted';
                                        
                                    }
                                }
                                if(opp.leadsource =='Outbound Lead'){
                                    opp.Lead_Name__c=null;
                               //     opp.Lead_Created_Date__c =null;
                                    opp.Lead_Email__c =null;
                                }
                                else{
                                    opp.Lead_Name__c=mapaccidLeads.get(acc.id).id;
                                }
                                lstOppstoUpdate.add(opp);
                            }
                        }    
                    }
                    else if(acc.Opportunities.size()==0){
                        if(acc.RecordType.Name=='Prospect'){
                            acc.Engagement_Status__c='Converted';
                        }                   
                    }
                }
                update mapaccIds.values();
                
                if(accountIds.size() > 0){
                    for(String accId : accountIds){
                        Account a = new Account();
                        a.Id = accId;
                        a.By_pass_validation__c = false;
                        accountsForUpdateVRFlag.add(a);
                    }
                    AccountTriggerHandler_New.isRunTesClass = false;
                    update accountsForUpdateVRFlag;
                    AccountTriggerHandler_New.isRunTesClass = true;
                }
                
                if(!lstOppstoUpdate.isempty()){
                    setOppstoUpdate.addall(lstOppstoUpdate);
                    lstOppstoUpdate.clear();
                    lstOppstoUpdate.addall(setOppstoUpdate);
                    update lstOppstoUpdate;
                }
            }
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > LeadTriggerhandler.LeadSync.updateAccountOppfromLead\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'LeadSync.updateAccountOppfromLead');
        }
    }
    
    //BIRD-12277 : 
    public static void updateContactfromLead(list<Lead> newLeads, map<Id, Lead> mapNewLeads, list<Lead> oldLeads, map<Id, Lead> mapOldLeads){
        String lstConFlds;
        Map<Id,Lead> mapOfConIdLeads = new Map<Id,Lead>();
        List<Contact> lstConstoUpdate =new List<Contact>();
        List<Id> conIds = new List<Id>();
        try{
            Map<String, L2CConversion__mdt> lstSyncFldsMap = L2CConversion__mdt.getAll();
            for(L2CConversion__mdt objSync:lstSyncFldsMap.values()){
                if(objSync.Contact_Field_Name__c != null){
                    lstConFlds=lstConFlds==null?objSync.Contact_Field_Name__c:lstConFlds+','+objSync.Contact_Field_Name__c;
                }
            }
            for(Lead l : newLeads){
                if(l.IsConverted && mapOldLeads.get(l.id).isconverted<>l.IsConverted){
                    conIds.add(l.ConvertedContactId);
                    mapOfConIdLeads.put(l.ConvertedContactId,l);
                }
            }
            
            If(!conIds.isempty()){
                boolean downgradeContacts;
                List<String> downgradeStatusList = new List<String>();
                
                Map<id,Contact> mapConIds=new Map<id,Contact>((List<Contact>)Database.query('Select id,Name,Lead_ID__c,AccountId,Contact_Status__c,LeanData_L2C_L2A_auto_converted__c,'+lstConFlds+' from Contact where id in : conIds'));
                for(Contact con : mapConIds.Values()){
                    Contact updatedCon = new Contact();
                    downgradeStatusList = L2CConversion__mdt.getInstance('Downgrade_Conversion_Status').Conversion_Status__c.split(',');
                    downgradeContacts = (downgradeStatusList.contains(con.Contact_Status__c))? true:false;
                    Lead objLead =  mapOfConIdLeads.get(con.id);
                    for(L2CConversion__mdt objSync:lstSyncFldsMap.values()){
                        if(objSync.Contact_Field_Name__c != null && (downgradeContacts || !(objSync.Required_For_Downgrade_Contacts__c))){
                            updatedCon.put(objsync.Contact_Field_Name__c,objLead.get(objSync.Lead_Field_Name__c));
                        }
                    }
                    
                    updatedCon.Lead_ID__c = objLead.Id;
                        
                    if(objLead.LeanData_Reporting_Matched_Contact__c != null){
                        updatedCon.L2C_converted__c = true;
                        updatedCon.LeanData_L2C_L2A_auto_converted__c = true;
                        if(con.Contact_Status__c == 'Open' || con.Contact_Status__c == 'Converted' || con.Contact_Status__c == 'Nurture' || con.Contact_Status__c == 'Downgrade'){
                            updatedCon.Contact_Status__c = 'New';
                        }
                    }
                    updatedCon.Id = con.Id;
                    lstConstoUpdate.add(updatedCon);
                }
                if(lstConstoUpdate != null)
                    update lstConstoUpdate;
            }
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > LeadTriggerhandler.LeadSync.updateContactfromLead\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'LeadSync.updateContactfromLead');
        }
    }
}