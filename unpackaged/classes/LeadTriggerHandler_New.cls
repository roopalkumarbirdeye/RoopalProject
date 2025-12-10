/**
 * @description       : 
 * @author            : Yash
 * @group             : BizApps
 * @last modified on  : 
 * @last modified by  : Yash
**/
public class LeadTriggerHandler_New {
    
    public static map<Id,User> mapGetAllUsers = new Map<Id,User>([Select id,Name,Profile.Name,UserRole.Name,UserRoleId,User_Role__c,ManagerId,Manager.Name from User where isActive=true]);
    
    public static map<String,String> rolesUsed = GetEligibleRoleNames.populateRoleMap('LeadTriggerHandler');
    public static Set<String> firstPersonRoleMatch = GetEligibleRoleNames.returnLikeRoleList(rolesUsed.get('LeadTrig-FirstPersonRole'));
    public static Set<String> ldrRole = GetEligibleRoleNames.returnLikeRoleList(rolesUsed.get('LeadTrig-LDRTeam'));
    public static Set<String> salesRole = GetEligibleRoleNames.returnLikeRoleList(rolesUsed.get('LeadTrig-SalesRep'));
    
    public static Id currentUserId=UserInfo.getUserId();
    public static Id currentUserProfileId = UserInfo.getProfileId();
    public static Id demandBaseUserId=Label.DemandBaseUser;
    public static boolean isRunLeadTestClass = true;
    public static Boolean skipContactsUpdate = false;
    
    public static UtilityClass uc = new UtilityClass();
    
    /*public Static Void UpdateMQLDate(Lead newLead, Set<String> leadSourceSet){
        if(newLead.Open_Date__c == null){
            newLead.Original_MQL_Date_Time__c = System.now();
            newLead.LT_MQL_Date_Time__c = newLead.LT_MQL_Date_Time__c != null ? newLead.LT_MQL_Date_Time__c: System.now();
            newLead.Open_Date__c = System.today();
            newLead.MQL_DateTime__c = System.now();
        }
    }*/
    
    //BIRDEYE-111608-Nagaraju
   /* public static void updateLeadLandLineTexting(Lead newLead,Lead oldLead){
        if(newLead.Segment__c != 'Channel' && newLead.Phone == null){
            if(oldLead == null || (oldLead != null && (oldLead.Segment__c != newLead.Segment__c || oldLead.Phone != newLead.Phone))){
                newLead.Landline_Texting__c = null;
            }
        }
    }*/
    
    public static void updateLeadInfo(Lead newLead,Lead oldLead){
    //BIRDEYE-126206 - Changes from New to Open
        if(newLead.Status == 'Open' || newLead.Status == 'New' || newLead.Status == 'Working'){
            if(oldLead == null || (oldLead != null && (oldLead.Status != newLead.Status && oldLead.Status == 'Downgrade'))){
                newLead.Downgrade_Other_Description__c = null;
                newLead.Downgrade_Reason__c = null;
                //BIRDEYE-117141
                //le.Follow_up_date__c = null;
                newLead.Lost_to_Competitor_Name__c = null;
                newLead.Lost_to_Competitor__c = null;
               // newLead.What_didn_t_integrate__c =null;
            }
        }
    }
    
    public static void beforeInsertBusinessRules(list<Lead> newLeads){
        if( Lead_Duplicate_Check_Access__c.getInstance( currentUserId ).Id != null || Lead_Duplicate_Check_Access__c.getInstance( currentUserProfileId ).Id != null ){
            checkForDuplicateLeads(newLeads);
        }
    }
    private static void checkForDuplicateLeads(list<Lead> newLeads){
        set<String> leadsEmail = new set<String>();
        for(Lead leadObj : newLeads){
            if( leadObj.Email != null ){
                leadsEmail.add( leadObj.Email );
            }
        }   
        
        if(!leadsEmail.isEmpty()){
            map<Boolean, set<String>> mapStatusByDupliFlag = new map<Boolean, set<String>>();
            for(Duplicate_Lead_Setting__mdt setting : [SELECT MasterLabel, DeveloperName, Allow_Duplicate__c FROM Duplicate_Lead_Setting__mdt ]){
                if( mapStatusByDupliFlag.containsKey( setting.Allow_Duplicate__c ) ){
                    mapStatusByDupliFlag.get( setting.Allow_Duplicate__c ).add( setting.MasterLabel.toLowerCase() );
                }else{
                    mapStatusByDupliFlag.put( setting.Allow_Duplicate__c, new set<String>{ setting.MasterLabel.toLowerCase() } );
                }
            }
            
            set<String> dupliRistrictedStatus = mapStatusByDupliFlag.get(false);
            map<String, Integer > mapLeadCountByStatus = new map<String, Integer>();
            map<String, list<Lead> > mapLeadsByEmail = new map<String, list<Lead>>();
            
            for(Lead leadObj : [SELECT Id, Name, Email, Status, OwnerId, Owner.Name, LastModifiedDate FROM lead WHERE Email in: leadsEmail and Status in:dupliRistrictedStatus ] ){
                String emailLowerCase = leadObj.Email.toLowerCase();
                if(mapLeadsByEmail.containsKey(emailLowerCase)){
                    mapLeadsByEmail.get( emailLowerCase ).add(leadObj);
                }else{
                    mapLeadsByEmail.put(emailLowerCase, new list<Lead>{leadObj});
                }
            }
            for( Lead leadObj : newLeads ){
                if( leadObj.Email != null && dupliRistrictedStatus != null && dupliRistrictedStatus.contains(leadObj.Status.toLowerCase()) 
                   && mapLeadsByEmail.get( leadObj.Email.toLowerCase() ) != null ){
                       list<Lead> existingLeads = mapLeadsByEmail.get( leadObj.Email.toLowerCase() );
                       String errorMessage = '<br/>'+existingLeads.size()+' Possible Duplicate Records Found.<br/>'+
                           'You\'re creating a duplicate record. We recommend you use an existing record instead.'+
                           '<br/>';
                       errorMessage += returnHTMLTable( existingLeads );
                       leadObj.addError( errorMessage, false);
                   }else{
                       if( mapStatusByDupliFlag.get( true ) != null ){
                           set<String> allowedStatus = mapStatusByDupliFlag.get( true );
                           if( allowedStatus.contains( leadObj.Status.toLowerCase() ) ){
                               leadObj.Status = 'Open';//BIRDEYE-126206 - Changes from New to Open
                           }
                       }
                   }
            }
        }
    }
    @TestVisible
    private static String returnHTMLTable(List<Lead> leads){
        String html = '<div class="DedupeMatchResult">'+
            '    <div class="MatchResultObjectType"><img src="/img/icon/leads16.png" alt="Lead" title="Lead">Leads</div>'+
            '    <div>'+
            '        <div class="listRelatedObject leadBlock MatchResultList">'+
            '            <div class="bPageBlock brandSecondaryBrd secondaryPalette">'+
            '                <div class="pbHeader"></div>'+
            '                <div class="pbBody">'+
            '                    <table class="list" border="0" cellspacing="0" cellpadding="0">'+
            '                        <tbody>'+
            '                            <tr class="headerRow">'+
            '                                <th scope="col" class=" zen-deemphasize">Name</th>'+
            '                                <th scope="col" class=" zen-deemphasize">Email</th>'+
            '                                <th scope="col" class=" zen-deemphasize">Lead Status</th>'+
            '                                <th scope="col" class=" zen-deemphasize">Lead Owner</th>'+
            '                                <th scope="col" class=" zen-deemphasize">Last Modified Date</th>'+
            '                            </tr>';
        for( Lead leadObj : leads ){
            html += '                            <tr class="dataRow even first" onblur="if (window.hiOff){hiOff(this);}" onfocus="if (window.hiOn){hiOn(this);}" onmouseout="if (window.hiOff){hiOff(this);}" onmouseover="if (window.hiOn){hiOn(this);}">'+
                '                                <th scope="row" class=" dataCell  "><a href="/'+leadObj.Id+'" target="_blank">'+leadObj.Name+'</a></th>'+
                '                                <td class=" dataCell  ">'+leadObj.Email+'</td>'+
                '                                <td class=" dataCell  ">'+leadObj.Status+'</td>'+
                '                                <td class=" dataCell  "><a href="/'+leadObj.OwnerId+'" target="_blank">'+leadObj.Owner.Name+'</a></td>'+
                '                                <td class=" dataCell  ">'+leadObj.LastModifiedDate+'</td>'+
                '                            </tr>';
        }               
        
        html += '                        </tbody>'+
            '                    </table>'+
            '                </div>'+
            '                <div class="pbFooter secondaryPalette">'+
            '                    <div class="bg"></div>'+
            '                </div>'+
            '            </div>'+
            '        </div>'+
            '        <div class="listElementBottomNav"></div>'+
            '    </div>'+
            '    <input type="hidden" class="dedupe_override" name="dedupe_override" value="true">'+
            '</div>';
        
        return html;
    }
    
    // BIRD-9706 Change Segmnet Change on the Basis of Location on Lead
    Public static void updateSalesSegment(Lead newLead, Lead oldLead){
        try{
            Decimal annualRevenueValueUSD = 0;
            if(oldLead==null || (oldLead<>null && (newLead.industry__c<>oldLead.industry__c || newLead.business_location__c<>oldLead.business_location__c || newLead.AnnualRevenue<>oldLead.AnnualRevenue))){
                if(newLead.industry__c<>null && newLead.industry__c=='Advertising / Media / Agency'){
                    newLead.segment__c='Channel';
                }
                else if(newLead.business_location__c<>null || newLead.AnnualRevenue<>null){
                    If(newLead.AnnualRevenue != null)
                    	annualRevenueValueUSD = uc.convertToUSD(newLead.CurrencyIsoCode ,newLead.AnnualRevenue);
                    if((newLead.business_location__c<>null && newLead.business_location__c>=250) || (newLead.AnnualRevenue<>null && annualRevenueValueUSD >= 1000000000)){
                        newLead.segment__c='Enterprise';
                    }
                    else if(newLead.business_location__c<>null &&  newLead.business_location__c>=10 && newLead.business_location__c<=249){
                        newLead.segment__c='Commercial';
                    }
                    else if((newLead.business_location__c<>null && newLead.business_location__c>=4 && newLead.business_location__c<=9)){
                        newLead.segment__c='Mid Market';
                    }
                    else if((newLead.business_location__c<>null &&  newLead.business_location__c>=1 && newLead.business_location__c<=3)){
                        newLead.segment__c='Small Business';
                    }
                }
            }
        }catch(Exception e){                
            batchProcessUtil.sendErrorNotificationEmail('Error: Trigger > LeadTriggerhandler.updateSalesSegment\n', +e.getLineNumber()+'\n'+e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'LeadTriggerHandler_New.updateSalesSegment');
        }
    }
    
    /*
    public static void beforeInsertUpdateLeadType(List<lead> triggerNew,map<Id, Lead> mapOldLeads){
        try{
            //BIRDEYE-99372 -Stop lead cloning process
            // List<lead> cloneCLead = new List<Lead>();
            User cUser =mapGetAllUsers.get(currentUserId);
            date todayDt = datetime.now().dategmt();
            for(Lead leadObj:triggerNew){
                if(mapOldLeads<>null){
                    // - BIRDEYE-122942 - Remove the Lead Type functionality
                    if(leadObj.MQL_DateTime__c!=null && leadObj.MQL_DateTime__c!=mapOldLeads.get(leadObj.Id).MQL_DateTime__c){
                        if(!leadObj.IsConverted){
                            //&& mapOldleads.get(leadobj.id).lead_type__c<> null && mapOldleads.get(leadobj.id).lead_type__c=='Expired'
                            if(leadobj.expired_date__c<>null && mapOldleads.get(leadobj.id).Status <> null && mapOldleads.get(leadobj.id).status.contains('Downgrade') && leadObj.status != null && !leadObj.status.contains('Downgrade')){ 
                                //usecase 3: form fill on expired lead
                                if(userinfo.getuserid()==Label.Web_Form_User){
                                    //leadObj.Lead_Type__c='ReEngaged'; 
                                } 
                                //usecase 4: less than 180 days
                                //BIRDEYE-65154: replaced 60 days to 180 days as part of Jira
                                else if(leadobj.expired_date__c.daysbetween(TodayDt)<180){
                                    //leadObj.Lead_Type__c='ReEngaged';
                                    leadobj.lt_mql_date_time__c=datetime.now();
                                    if(cUser !=null && cUser.UserRoleId !=null && cUser.userrole.name != null){
                                        if(rolesUsed!=null && rolesUsed.get('LeadTrig-SDR') != null && GetEligibleRoleNames.roleNameContains(cUser.userrole.name, rolesUsed.get('LeadTrig-SDR'))){
                                            leadobj.LT_lead_campaign__c='SDR_generated';
                                        }
                                        else if(rolesUsed!=null && rolesUsed.get('LeadTrig-Sales') != null && GetEligibleRoleNames.roleNameContains(cUser.userrole.name, rolesUsed.get('LeadTrig-Sales'))){
                                            leadobj.LT_lead_campaign__c='AE_generated';
                                        }   
                                    }
                                }
                                //usecase 5 more than 60 days
                                //BIRDEYE-65154: replaced 60 days to 180 days as part of Jira
                                else if(leadobj.expired_date__c.daysbetween(TodayDt)>=180){
                                    //leadObj.Lead_Type__c='ReEngaged';
                                    leadobj.lt_mql_date_time__c=datetime.now();
                                    
                                    if(rolesUsed!=null && rolesUsed.get('LeadTrig-SDR') != null && GetEligibleRoleNames.roleNameContains(cUser.userrole.name, rolesUsed.get('LeadTrig-SDR'))){
                                        leadobj.leadsource='Outbound Lead';
                                        leadobj.lead_campaign__c='SDR_generated';
                                        leadobj.LT_lead_campaign__c='SDR_generated';
                                        //leadobj.Marketing_Channel__c='SDR Generated';
                                    }
                                    else if(rolesUsed!=null && rolesUsed.get('LeadTrig-Sales') != null && GetEligibleRoleNames.roleNameContains(cUser.userrole.name, rolesUsed.get('LeadTrig-Sales'))){
                                        leadobj.leadsource='Outbound Lead';
                                        leadobj.lead_campaign__c='SDR_generated';
                                        leadobj.LT_lead_campaign__c='AE_generated';
                                        leadobj.Marketing_Channel__c='AE Generated';
                                    }
                                }
                                leadobj.expired_date__c=null;
                            }
                        }  
                    }                
                    else if(leadObj.status.contains('Downgrade') && mapOldLeads.get(leadObj.Id).status!=leadObj.status){
                        //leadObj.Lead_Type__c='Expired';
                        leadobj.expired_date__c= datetime.now().date();
                        leadobj.Started_Working__c=null;
                        //leadobj.lead_score__c=0;
                    }else if(mapOldLeads.get(leadObj.Id).status != leadObj.status && mapOldLeads.get(leadObj.Id)?.status.contains('Downgrade')){
                        leadobj.expired_date__c=null;
                    }
                }
                else if(mapOldLeads==null && leadObj.Original_Lead__c==null){
                    if(leadObj.LeadSource=='Outbound Lead' && ( leadObj.Lead_Campaign__c==null || (leadObj.Lead_Campaign__c!=null && !leadObj.Lead_Campaign__c.equalsignorecase('bdlead')))){
                        //leadObj.Lead_Type__c='Suspect';
                    }
                    else if(leadobj.leadsource<>null && (!leadobj.leadsource.equalsignorecase('Email Click'))){
                        //leadObj.Lead_Type__c='MQL';                    
                    }  
                }
                
                //BIRD-34660 - FT touch are not being tracked when we have an existing converted leads - Start
                //use case1 : copy Lead campaign to LT/FT fields on creation for all leads
                if(mapOldLeads==null && Copy_Lead_Attribution_Lead__c.getinstance('Enabled').enabled__c && leadobj.Original_Lead__c==null){ 
                    for(Copy_Lead_Attribution_Lead__c objLAC: Copy_Lead_Attribution_Lead__c.getall().values()){
                        if(objLAC.name<>'Enabled' && !(currentUserId == Label.Marketo_Integration || currentUserId == Label.Leandata_Integration || currentUserId == Label.Qualified_Integration)){                    
                            leadobj.put(objLAC.name,leadobj.get(objLAC.source_field__c));
                        }
                    } 
                }
                
                else if (mapOldLeads==null && leadobj.Original_Lead__c!=null) {
                    
                    Lead origLead = [Select id,name,FT_Lead_Campaign__c,FT_Lead_Medium__c,FT_Lead_Sub_Campaign__c,FT_Lead_Content__c,FT_Lead_Campaign_KW__c from Lead where id=:leadobj.Original_Lead__c];
                    
                    leadobj.FT_Lead_Campaign__c = origLead.FT_Lead_Campaign__c;
                    leadobj.FT_Lead_Medium__c = origLead.FT_Lead_Medium__c;
                    leadobj.FT_Lead_Sub_Campaign__c = origLead.FT_Lead_Sub_Campaign__c;
                    leadobj.FT_Lead_Content__c = origLead.FT_Lead_Content__c;
                    leadobj.FT_Lead_Campaign_KW__c = origLead.FT_Lead_Campaign_KW__c;
                    
                }
                //BIRD-34660-End
            }
        }catch(Exception e){                
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > LeadTriggerhandler.updateLeadType\n',+e.getLineNumber()+'\n'+e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'LeadTriggerHandler_New.beforeInsertUpdateLeadType');
        }
    }*/
    
    /*
    Name:Ravi
    Date:23-08-2023
    Userstory:BIRDEYE-122942
    Change:Before update
    Description: Update Lead Stage,after converts the Lead
    */
    /*
    public static void updateLeadStageAfterConvert(set<Id> optyIds, List<Lead> newList){
        Map<Id, Opportunity> optyMap = new Map<Id, Opportunity>([SELECT Id, StageName,Qualify_Date_Time__c FROM Opportunity Where Id In:optyIds ]);
        for(Lead newLead: newList){
            if(newLead.IsConverted && newLead.ConvertedOpportunityId <> null && optyMap.containskey(newLead.ConvertedOpportunityId) && optyMap.get(newLead.ConvertedOpportunityId).stagename <> null){
                String optyStageName = optyMap.get(newLead.ConvertedOpportunityId)?.StageName;
                Datetime salDate = optyMap.get(newLead.ConvertedOpportunityId).Qualify_Date_Time__c;
                String leadStage = (optyStageName == 'Qualify' && salDate <> null) ? 'SAL' : OpportunityTriggerHandler_New.featchLeadStage(optyStageName);
                if(String.IsNotBlank(leadStage)){
                    newLead.Lead_Stage__c = leadStage; 
                }
            }
        }
    }*/
    
    /*
    Name:Ravi
    Date:23-08-2023
    Userstory:BIRDEYE-122942
    Change:After update
    Description: Update Converted Contact Stage, Source, Status values
    */
    public static void updateConvertedContacts(List<Lead> newList, Map<Id, Lead> oldMap){
        
        Map<Id, Lead> convertedConIDLeeadMap = new Map<Id, Lead>();
        List<Contact> updatedConList = new List<Contact>();
        try{
            for(Lead newLead : newList){
                system.debug(newLead.isConverted+' : Is Convrted : '+oldMap.get(newLead.Id)?.IsConverted);
                if(newLead.isConverted && newLead.ConvertedContactId <> null){
                    if(newLead.Lead_Stage__c <> oldMap.get(newLead.Id)?.Lead_Stage__c || newLead.Status <> oldMap.get(newLead.Id)?.Status || newLead.LeadSource <> oldMap.get(newLead.Id)?.LeadSource || newLead.IsConverted <> oldMap.get(newLead.Id)?.IsConverted){
                        convertedConIDLeeadMap.put(newLead.ConvertedContactId, newLead);
                    }
                }
            }
            if(convertedConIDLeeadMap !=null && convertedConIDLeeadMap.size() > 0){
                for(Contact con : [Select Id,Contact_Source__c,Contact_Stage__c,Contact_Status__c FROM Contact Where Id In:convertedConIDLeeadMap.keyset() ]){
                    Boolean isUpdateContact = false;
                    Contact updatedCon = new Contact();
                    if(con.Contact_Source__c <> convertedConIDLeeadMap.get(con.Id)?.LeadSource || convertedConIDLeeadMap.get(con.Id)?.LeadSource <> oldMap.get(convertedConIDLeeadMap.get(con.Id)?.Id)?.LeadSource){
                        updatedCon.Contact_Source__c = convertedConIDLeeadMap.get(con.Id)?.LeadSource;
                        isUpdateContact = true;
                    }
                    if(con.Contact_Stage__c <> convertedConIDLeeadMap.get(con.Id)?.Lead_Stage__c || convertedConIDLeeadMap.get(con.Id)?.Lead_Stage__c <> oldMap.get(convertedConIDLeeadMap.get(con.Id)?.Id)?.Lead_Stage__c){
                        updatedCon.Contact_Stage__c = convertedConIDLeeadMap.get(con.Id)?.Lead_Stage__c;
                        isUpdateContact = true;
                    }
                    if(con.Contact_Status__c <> convertedConIDLeeadMap.get(con.Id)?.Status || convertedConIDLeeadMap.get(con.Id)?.Status <> oldMap.get(convertedConIDLeeadMap.get(con.Id)?.Id)?.Status){
                        if(convertedConIDLeeadMap.get(con.Id)?.LeanData__Reporting_Matched_Account__c == null){
                            updatedCon.Contact_Status__c = convertedConIDLeeadMap.get(con.Id)?.Status;
                            isUpdateContact = true;
                        }
                    }
                    if(isUpdateContact){
                        updatedCon.Id = con.Id;
                        updatedConList.add(updatedCon); 
                    }
                }  
            }
            
            if(updatedConList.size()>0){            
                Database.update(updatedConList, false);
            }
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail('Error: Trigger > LeadTriggerHandler_New.updateConvertedContacts\n', +e.getLineNumber()+'\n'+e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'LeadTriggerHandler_New.updateConvertedContacts');
        }
    }
    
    
    /*
    Name:Om Shankar
    Date:24-08-2020
    Userstory:BIRDEYE-73063
    Change:Before update/before insert
    Description: r
    */
    public static void LeadActivityReports(List<lead> triggerNew, List<lead> triggerOld,map<Id,Lead> mapOldLeads){
        date mqlDate = date.newInstance(2022, 08, 19);
        for(Lead ldObj:triggerNew){
            //BIRDEYE-106900 - Remove marketing channel filter for unassigned C leads to send out texts
            if(mapOldLeads!= null && ldobj.Open_Date__c!=null && ldobj.Open_Date__c >=mqlDate && ldObj.OwnerId!=null && ldObj.OwnerId!=mapOldLeads.get(ldObj.Id).OwnerId && ldObj.OwnerId==System.Label.Marketing_User && ldObj.Is_Setup_texting_message_Sent__c==false && ldObj.Lead_Ranking__c=='C'){
                ldObj.Is_Setup_texting_message_Sent__c=true;
            }
            
            if(ldObj.OwnerId!=null && ((string)(ldObj.OwnerId)).startswith('005')&& (mapOldLeads==null || (mapOldLeads!=null && ldObj.OwnerId!=mapOldLeads.get(ldObj.Id).OwnerId))){
                ldObj.Last_Assigned_Date__c=system.today();
                //ldObj.Last_Assigned_Date_Time__c=system.now();
                //ldObj.No_of_Calls__c=0;
                //ldObj.No_of_Emails__c=0;
                //ldObj.No_of_Email_Connected__c=0;
                //ldObj.No_of_Call_Connected__c=0;
                //ldObj.Last_Assigned_Date__c=null;
            }
            
            if(mapOldLeads!=null && (mapOldLeads.get(ldObj.Id).status!=ldObj.status && mapOldLeads.get(ldObj.Id).status.contains('Downgrade') && ldObj.status=='Open' )){//BIRDEYE-126206 -//New
                ldObj.Last_Assigned_Date__c=system.today();
                //ldObj.Last_Assigned_Date_Time__c=system.now();
                //BIRDEYE-90412-Updating Lead Source when a lead reMQLs
                if(ldobj.TradeshowName__c != null){
                    ldobj.TradeshowName__c = null;
                }
                //--- end
                ldObj.Is_Setup_texting_message_Sent__c=false;
                //ldObj.First_Assigned_Date__c=null;
                ldObj.First_Person_Assigned_To__c =null ;
                LeadReassignReasonAndNotes(triggerNew,triggerOld,mapOldLeads);
                //ldObj.No_of_Calls__c=0;
                //ldObj.No_of_Emails__c=0;
                //ldObj.No_of_Email_Connected__c=0;
                //ldObj.No_of_Call_Connected__c=0;
                
                //ldObj.Total_No_of_Calls__c=0;
                //ldObj.Total_No_of_Emails__c=0;
                //ldObj.Total_No_of_Email_Connected__c=0;
                //ldObj.Total_No_of_Calls_Connected__c=0;
            //    if(ldObj.LeadAttacked__c)
            //    {
                    //ldObj.LeadAttacked__c=false;
                    //ldObj.LeadAttackedTime__c=null;
                    //ldObj.LeadAttackedTimeInMin__c=null;
            //        ldObj.Attack_Time_In_Min__c=null;
             //       ldObj.Send_Escalation__c=false;
               //     ldObj.Lead_Escalation_Level1__c=null;
              //      ldObj.Lead_Escalation_Level2__c=null;
            //    }
            }
        }
        
    }
    
    public static void LeadReassignReasonAndNotes(List<lead> listNewLead, List<lead> listOldLead, map<Id, Lead> mapOldLeads){
        Set<Id> setNewUserRoleId = new Set<Id>();
        Map<Id, User> mapIdToUser;
        Map<Id, User> mapLDRTeam;
        List<Lead> listLead = new List<Lead>();
        List<Task> listTask = new List<Task>();
        String profileId= userinfo.getProfileId();
        String profileIds = System.label.Lead_Reassign_Profiles;
        String ownerId;
        
        //  BIRDEYE-90655
        Set<Id> Setfirstpersonid = new Set<Id>();
        Map <Id, User> Mapidtofirstperson;
        List<Lead> listLeadNewPerson = new List<Lead>();
        
        for(Lead objNew : listNewLead){
            if(ObjNew.First_Person_Assigned_To__c == null && ObjNew.status!=null && ObjNew.status!='Downgrade' && 
               (mapOldLeads==null || (objNew.OwnerId != mapOldLeads.get(objNew.Id).OwnerId || 
               (mapOldLeads.get(objNew.Id).status!=objNew.status && mapOldLeads.get(objNew.Id).status.contains('Downgrade') && objNew.status=='Open' )))){//BIRDEYE-126206
                   if(mapGetAllUsers.get(currentUserId) != null && checkCondition(firstPersonRoleMatch, mapGetAllUsers.get(currentUserId).User_Role__c)){
                       objNew.First_Person_Assigned_To__c = objNew.OwnerId;
                       //objNew.First_Assigned_Date__c  =System.now();
                   }
               }
            
            /*if(!profileIds.contains(profileId) && mapOldLeads<> null){
                ownerId = objNew.OwnerId;
                if(objNew.OwnerId != mapOldLeads.get(objNew.Id).OwnerId && ownerId.contains(System.label.LDR_Queue)){
                    if(mapGetAllUsers.get(mapOldLeads.get(objNew.Id).OwnerId) !=null  && checkCondition(salesRole, mapGetAllUsers.get(mapOldLeads.get(objNew.Id).OwnerId).User_Role__c)){
                        if(String.isEmpty(objNew.Reassign_Reason__c)){
                            objNew.Reassign_Reason__c.addError(System.label.Lead_Reassign_Message);
                        }
                        if(String.isEmpty(objNew.Reassign_Notes__c)){
                            objNew.Reassign_Notes__c.addError(System.label.Lead_Reassign_Message); 
                        }
                        
                        Task t = new Task();
                        t.OwnerId = mapOldLeads.get(objNew.Id).OwnerId;
                        t.Subject = 'Reassigned with reason: '+objNew.Reassign_Reason__c;
                        t.Status = 'Open';
                        t.Priority = 'Normal';
                        t.Description = 'Additional notes for reassignment are: '+ objNew.Reassign_Notes__c;
                        t.WhoId = objNew.Id;
                        listTask.add(t);
                    }
                }
                
                if(mapGetAllUsers.get(mapOldLeads.get(objNew.Id).OwnerId) !=null && checkCondition(ldrRole, mapGetAllUsers.get(mapOldLeads.get(objNew.Id).OwnerId).User_Role__c)){
                    objNew.Reassign_Reason__c = '';
                    objNew.Reassign_Notes__c = '';
                }
            }*/
        }
    }
    private Static Boolean checkCondition(Set<String> roleContainsSet, String userRole){
        Boolean flag = false;
        for(String data : roleContainsSet){
            if(data!= null && userRole.contains(data.replace('%',''))){
                flag = true;
            }
        }
        return flag;
    }
    
/*    public static void assignedDateRepOnOwnerChange(lead newLead, Lead oldLead){
        if(!String.valueof(newLead.ownerid).startswithignoreCase('00G') && (oldLead==null ||(oldLead<>null && newLead.ownerId!=oldLead.ownerId))){
        //    newLead.Last_Assigned_Rep__c=newLead.ownerId;
            //commented below line as part of BIRDEYE-125626
            //newLead.Assigned_Date_Time__c=Datetime.now();
        } */
       //Commented below code as part of BIRDEYE-125626
        /*if(newLead.status<>null && oldLead<>null && (newLead.ownerId==oldLead.ownerId) && newLead.Status=='New' && oldLead.Status.containsIgnoreCase('Downgrade') && userinfo.getuserid()!=Label.Web_Form_User){
            newLead.Assigned_Date_Time__c=Datetime.now();
            newLead.Manually_Reassign__c=false;
        }*/
//    }
    
    public static void SetSkipDuplicateRuleField(lead newLead){
        if(newLead.Status!=null && (newLead.Status=='New' || newLead.Status=='Working' || newLead.Status=='Open')){//BIRDEYE-126206
            newLead.Skip_DuplicateRule__c = 'New-Working';
        }else{
            newLead.Skip_DuplicateRule__c = newLead.Status;
        }
    }
    
    /*
    Name:Om Shankar
    Date:06-12-2021
    Userstory:BIRDEYE-92315
    Change:before insert,before update,
    Description: once lead is created or updated and Lead assigned to any one from these roles BDR/SDR,Sales,Onbaording and CSM
    */
    /*
    public static void UpdateLeadStage(lead newLead , Lead oldLead){
       //BIRDEYE-126206 - Update Lead stage
        if(oldLead==null || (oldLead != null && newLead.Status<>null  &&  oldLead.Status<>null && oldLead.Status.startswith('Downgrade') && newLead.Status=='Open' && newLead.Status<> oldLead.Status))
        {
            if(userinfo.getuserid()==Label.Web_Form_User && newLead.LeadSource=='Web Lead'){
                newLead.Lead_Stage__c = 'Prospect'; 
            }else if((newLead.LeadSource == 'List Upload' && String.IsBlank(newLead.Lead_Stage__c)) || (newLead.LeadSource != 'List Upload')){
                newLead.Lead_Stage__c = 'Suspect';
            }
        }
        //BIRDEYE-122942: lead is created or updated and Lead assigned to any one from these roles SDR/Sales
        if(newLead.Lead_Owner_Role__c !=null && (oldLead==null || (oldLead!=null && newLead.Lead_Owner_Role__c !=oldLead.Lead_Owner_Role__c)) && newLead.Status == 'Open'){
           if(rolesUsed!=null && rolesUsed.get('LeadTrig-MQL') != null && !GetEligibleRoleNames.roleNameContains(newLead.Lead_Owner_Role__c, rolesUsed.get('LeadTrig-MQL'))){
               newLead.Lead_Stage__c = 'MQL';
               //newLead.Status ='New';
               newLead.Send_Escalation__c=true;
           }
             /*
            if(rolesUsed!=null && rolesUsed.get('LeadTrig-Sales') != null && GetEligibleRoleNames.roleNameContains(newLead.Lead_Owner_Role__c, rolesUsed.get('LeadTrig-Sales'))){
                newLead.Lead_Stage__c='MQL to Sales';
                newLead.Send_Escalation__c=true;
            }
            else if((rolesUsed!=null && rolesUsed.get('LeadTrig-SDR') != null && GetEligibleRoleNames.roleNameContains(newLead.Lead_Owner_Role__c, rolesUsed.get('LeadTrig-SDR'))) || (rolesUsed!=null && rolesUsed.get('LeadTrig-BDR') != null && GetEligibleRoleNames.roleNameContains(newLead.Lead_Owner_Role__c, rolesUsed.get('LeadTrig-BDR')))){
                newLead.Lead_Stage__c='MQL to SDR/BDR';
                if(rolesUsed!=null && rolesUsed.get('LeadTrig-SDR') != null && GetEligibleRoleNames.roleNameContains(newLead.Lead_Owner_Role__c, rolesUsed.get('LeadTrig-SDR'))){
                    newLead.Send_Escalation__c=true;
                }
                if(rolesUsed!=null && rolesUsed.get('LeadTrig-BDR') != null && GetEligibleRoleNames.roleNameContains(newLead.Lead_Owner_Role__c, rolesUsed.get('LeadTrig-BDR'))){
                    newLead.Send_Escalation__c=false;
                }
            }
            else if((rolesUsed!=null && rolesUsed.get('LeadTrig-Onboard') != null && GetEligibleRoleNames.roleNameContains(newLead.Lead_Owner_Role__c, rolesUsed.get('LeadTrig-Onboard'))) || (rolesUsed!=null && rolesUsed.get('LeadTrig-CSM') != null && GetEligibleRoleNames.roleNameContains(newLead.Lead_Owner_Role__c, rolesUsed.get('LeadTrig-CSM')))){
                newLead.Lead_Stage__c='MQL to CS';
                newLead.Send_Escalation__c=false;
            }
            else{
                newLead.Lead_Stage__c='Lead';
                newLead.Send_Escalation__c=false;
            //}
        }
    }*/
    
    // Method will update or Populate Domain Name When Website is Changed
    // BIRDEYE-111604
    public static void updateDomainName(List<Lead> newLeads,Map<Id,Lead> oldLeadMap){
        String domainName;
        try{
            for(Lead ld : newLeads){
                if((ld.Website != null && oldLeadMap == null) || (oldLeadMap != null && ld.Website != oldLeadMap.get(ld.id).Website)){
                    domainName = ld.Website != null ? ld.Website : '';
                    if(domainName.contains('http://'))
                        domainName = domainName.replace( 'http://', '');
                    if(domainName.contains('https://'))
                        domainName = domainName.replace('https://', '');
                    if(domainName.contains('www.'))
                        domainName = domainName.replace( 'www.', '');
                    if(domainName.contains('/')){
                        List<String> parts = domainName.split('/');
                        domainName =  parts[0];
                    }
                    ld.Domain_Name__c = domainName;
                }
            }
        }catch(exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > CalltoCountLeads \n',ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().add(ex, 'LeadTriggerHandler.updateDomainName');
        }
    }
    
    public static void beforeUpdateBusinessRules(lead newLead , Lead oldLead){
    	/*if(String.valueOf(oldLead.OwnerId).startsWith('00G') &&  String.valueOf( newLead.OwnerId ).startsWith('005') && newLead.User_Queue_Name__c!='LDR Queue'){
            newLead.User_Queue_Name__c = '';
        }else if (String.valueOf(oldLead.OwnerId).startsWith('005') && String.valueOf( newLead.OwnerId ).startsWith('005')){
            newLead.User_Queue_Name__c = '';
        } */
        
        if(oldLead.status=='Working' && (newLead.status.contains('Downgrade') || newLead.status.contains('New') || newLead.status.contains('Open'))){ ////BIRDEYE-126206
            newLead.Started_Working__c=null;
        }
        //upgrade leads- reassign again
    //BIRDEYE-126206 - Changes from New to Open
        if(newLead.Status<>null  &&  oldLead.Status<>null && oldLead.Status.startswith('Downgrade') && newLead.Status=='Open' && newLead.Status<> oldLead.Status && userinfo.getuserid()==Label.Web_Form_User)
        {
         //   newLead.verified__c=false;
        //    newLead.upgraded__c=true;
            //newLead.Auto_assignment__c=false;
            newLead.Owner_Change_Email_Sent__c=false;
            //leadObj.lead_score__c=0;   
        }
    }
    
    //BIRDEYE-104654
   //BIRDEYE-126206 - Changes from New to Open
    public static void updateMQLDateTime(Lead newLead, lead oldLead){       
            if((newLead.Status != oldLead.Status) && (oldLead.Status.containsIgnoreCase('Downgrade')) && (newLead.Status == 'New' || newLead.Status == 'Working' || newLead.Status == 'Open')){
                newLead.Started_Working__c = null;
         //       newLead.Attack_Time_In_Min__c = null; 
                //newLead.LeadAttackedTime__c = null;
                //newLead.LeadAttackedTimeInMin__c = null;
          /*      if(newLead.Status == 'Open'){
                    newLead.Send_Escalation__c=false;
           //         newLead.Lead_Escalation_Level1__c=null;
           //         newLead.Lead_Escalation_Level2__c=null;
                } */
           //     newLead.LeadAttacked__c = false;
                //BIRDEYE-117387 - Start
                /*if(currentUserId == Label.Integration_User){
                    newLead.MQL_DateTime__c = System.now();
                    newLead.Open_Date__c = newLead.MQL_DateTime__c != null ? newLead.MQL_DateTime__c.date() : null;
                }*/
        }
    }
    
    //BIRDEYE-117008
/*    public static void updateDowngradeCounter(lead newLead , Lead oldLead){
        if( newLead.Status == 'Downgrade' && newLead.Status != oldLead.Status){
            newLead.Lead_Downgrade_Counter__c = oldLead.Lead_Downgrade_Counter__c == null ? 1 : oldLead.Lead_Downgrade_Counter__c + 1;
        }
    } */
    
    public static void addToCampaignMember(list<Lead> newLeads, map<Id, Lead> mapOldLeads){
        try{
            Set<Id> setOfLeadId=new Set<Id>();
            for(Lead objLead: newLeads ){
                if(objLead.Campaign_id__c!=null && objLead.isConverted==false && (mapOldLeads==null || objLead.Campaign_id__c!=mapOldLeads.get(objLead.Id).Campaign_id__c)){
                    setOfLeadId.add(objLead.id);
                }
            }
            if(!setOfLeadId.isEmpty()){
                //BIRD-12348 : Lead-to-Contact Infra re-architecture (Phase 2) Contact 
                addCampaignMembersClass addCam= new addCampaignMembersClass(setOfLeadId, 'Lead');
                System.enqueueJob(addCam);
            }
        }Catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: LeadTriggerHandler > LeadTriggerHandler.addToCampaignMember \n',+e.getLineNumber()+'\n'+e.getMessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'LeadTriggerHandler_New.addToCampaignMember');
        }
    }
    
    public static void addUserFreeTrial(List<lead> newLeads,Map<Id,Lead> mapOldLeads){
        List<id> leadIds = new List<id>();
        for(lead l :newLeads){
            //l.FreeTrial__c==true - BIRDEYE-98975 
            if(l.IsConverted && mapOldLeads.get(l.id).isconverted<>l.IsConverted && l.BirdEye_URL__c <> null && l.BirdEye_URL__c.startsWithIgnoreCase('https://birdeye.com/') /*&& l.Birdeye_Employee_Username__c==null*/){
                leadIds.add(l.id);
            }
        }
        if(!leadIds.isempty()){
            LeadAddUser.addUser(leadIds);
        }
    }
    
    /*public static void beforeLeadDelete( list<Lead> oldLeads){
        Boolean allowLeadDelete = true;
        User userObj = mapGetAllUsers.get(currentUserId);
        
        if (userObj!=null && userObj.UserRole!=null && userObj.UserRole.Name!=null && rolesUsed!=null && rolesUsed.get('LeadTrig-SmbSales') != null && GetEligibleRoleNames.roleNameContains(userObj.UserRole.Name, rolesUsed.get('LeadTrig-SmbSales')) || userObj.Profile.Name=='Birdeye Sales User'){
            allowLeadDelete = false;  
        }
        
        for(Lead leadObj : oldLeads){
            if(!allowLeadDelete){ 
                leadObj.addError('You are not allowed to delete lead record. Please contact your System Adminitrator.');
            }
        } 
    }*/
    
    //BIRDEYE-121764
   /* public static void leadconversionduplicate(List<lead> triggerNew,map<Id,Lead> mapOldLeads){
        system.debug('leadconversionduplicate00');
        Map <Id , Lead > Mapleadcompare =New Map<Id, Lead>();
        Set<String> EmailSet = New Set<String>();
        Set<String> MobileSet= New Set<String>();
        Set<String> PhoneSet = New Set<String>();
        for (Lead lerec : triggerNew){
            system.debug('conversionnew'+lerec.IsConverted);
            system.debug('conversionold'+mapOldLeads.get(lerec.Id).IsConverted);
            if(lerec.IsConverted && !mapOldLeads.get(lerec.Id).IsConverted){
                Mapleadcompare.put(lerec.Id, lerec);
                EmailSet.add(lerec.Email);
                MobileSet.add(lerec.MobilePhone);
                PhoneSet.add(lerec.Phone);
            }
        }
          List<Lead> leadduplicatelist =new List<Lead>();
        if (Mapleadcompare != null && !Mapleadcompare.isEmpty()) {
            leadduplicatelist = [Select id ,Phone,MobilePhone,Email,ConvertedAccountId,ConvertedContactId from Lead where email in:EmailSet and isconverted =true and (mobilephone in:MobileSet OR phone in: PhoneSet)];
        }
        Map<Id , Integer > newleadcount =New Map<id , Integer>();
        Map<id, Lead> Newleadduplead =New Map<id, Lead>();
        if(leadduplicatelist !=null && leadduplicatelist.size()>0){
            for (lead le : Mapleadcompare.values()) {
                Integer i =0;
                if(leadduplicatelist !=null && leadduplicatelist.size()>0){
                for (lead ledup :leadduplicatelist)  {
                    
                     if (le.Email == ledup.Email && (le.Phone == ledup.Phone || le.MobilePhone == ledup.MobilePhone))  {
                       newleadcount.put(Le.id, i+1);
                         Newleadduplead.put(le.id,ledup);
                       }
            }
                } 
                else {
                     newleadcount.put(Le.id, i);
                }
            }
        }
        if ( newleadcount !=null &&  !newleadcount.isEmpty()){
            for (Id keylead :newleadcount.keySet() ){
                if(newleadcount.get(keylead) !=null && newleadcount.get(keylead)==1 ){
                    Database.LeadConvert lc = new Database.LeadConvert();
                    lc.setLeadId(keylead);
                    lc.setAccountId(Newleadduplead.get(keylead).ConvertedAccountId);
                    lc.setContactId(Newleadduplead.get(keylead).ConvertedContactId);
                    LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
                    lc.setConvertedStatus(convertStatus.MasterLabel);  
                    Database.LeadConvertResult lcr ;
                    lcr = Database.convertLead(lc);
                }
                else if (newleadcount.get(keylead)==0){
                    
                }
            }
            
        }

    } */

    public static void updateRetentionScore(Lead newLead, Lead oldLead){        
        try{           
            if(!String.isBlank(newLead.Retention_Score_Data__c) && newLead.Retention_Score_Data__c!=oldLead.Retention_Score_Data__c){
                RetentionScoreWrap objRetentionScoreWrap = (RetentionScoreWrap)System.JSON.deserialize(newLead.Retention_Score_Data__c, RetentionScoreWrap.class);
                newLead.Retention_Score__c = objRetentionScoreWrap.score;
            }
            
        }catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail('LeadTriggerHandler_New.updateRetentionScore\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'LeadTriggerHandler_New.updateRetentionScore'); }
    }

    public class RetentionScoreWrap{
        @AuraEnabled
        public double score;
        @AuraEnabled
        public String advice;
    }
	
    // BIRD-12277 : Lead-to-Contact Infra re-architecture (Phase 2) Lead
    /*public static void updateChannelOnCampaignFieldUpdateOnLead(List<lead> newLeads,Map<Id,Lead> mapOldLeads){
        try{
            List<Lead> leadToUpdate = new List<Lead>();
            for(Lead ld : newLeads){
                if(mapOldLeads != null && (ld.Lead_Medium__c != mapOldLeads.get(ld.Id).Lead_Medium__c || ld.Lead_Campaign__c != mapOldLeads.get(ld.Id).Lead_Campaign__c || ld.Lead_Sub_Campaign__c != mapOldLeads.get(ld.Id).Lead_Sub_Campaign__c)){
                    leadToUpdate.add(ld);
                }
            }
            if(leadToUpdate.size() > 0){
                UtilityClass.updateChannel(leadToUpdate,'Lead');
            }
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail('LeadTriggerHandler_New.updateChannelOnCampaignFieldUpdate\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'LeadTriggerHandler_New.updateChannelOnCampaignFieldUpdate');
		}
    }*/
    
    //BIRD-12277: Lead-to-Contact Infra re-architecture
    public static void leadToContactConversion(List<lead> newLeads,Map<Id,Lead> mapOldLeads){
        try{
            List<Database.LeadConvert> leadConverts = new List<Database.LeadConvert>();
            for(Lead ld : newLeads){
                if(!ld.IsConverted && ld.LeanData_Reporting_Matched_Contact__c != null && ld.LeanData__Reporting_Matched_Account__c != null && (mapOldLeads == null || (mapOldLeads != null && ld.LeanData_Reporting_Matched_Contact__c != mapOldLeads.get(ld.Id).LeanData_Reporting_Matched_Contact__c))){
                    Database.LeadConvert lc = new Database.LeadConvert();
                    lc.setLeadId(ld.Id);
                    lc.setAccountId(ld.LeanData__Reporting_Matched_Account__c);
                    lc.setContactId(ld.LeanData_Reporting_Matched_Contact__c);
                    lc.setConvertedStatus('Converted');
                    lc.setDoNotCreateOpportunity(True);
                    leadConverts.add(lc);
                }
            }
            if(leadConverts.size() > 0){
                List<Database.LeadConvertResult> results = Database.convertLead( leadConverts );
            }
        }catch(Exception ex){
            //batchProcessUtil.sendErrorNotificationEmail('LeadTriggerHandler_New.leadToContactConversion\n', ex.getmessage() + '\n' + ex.getStackTraceString());
			Log.get().add(ex, 'LeadTriggerHandler_New.leadToContactConversion');
        }
    }
}