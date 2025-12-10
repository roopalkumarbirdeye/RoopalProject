public class Trigger_Contact_handler
{
    public static map<String,String> rolesUsed = GetEligibleRoleNames.populateRoleMap('Trigger_Contact_handler');
    // set welcome sent flag
    public void updateAccountWelcomeFlag(List<contact> triggerNew,map<id,contact> triggeroldMap)
    {
        set<id> accIds = new Set<Id>();
        List<account> lstAccount;
        for(contact c: triggernew)
        {
            if(c.User_Title__c<>null && (triggerOldmap==null || c.User_Title__c<>triggerOldmap.get(c.id).User_Title__c) && c.User_Title__c.equalsignorecase('Implementation POC') && c.accountid<>null)
                //  if(c.title<>null && (triggerOldmap==null || c.title<>triggerOldmap.get(c.id).title) && c.title.equalsignorecase('Implementation POC') && c.accountid<>null)
                
                
            {
                accIds.add(c.accountid);
            }
        }
        
        if(!accIds.isempty())
        {
            lstAccount= [select id,On_boarding_Welcome_Email_Sent__c from account where id in : accIds and On_boarding_Welcome_Email_Sent__c=false and account_status__c='Active' and Onboard_Status__c<>'Implemented' and Onboard_Scheduled_For__c>=:datetime.now().dateGMT()];
            
            for(account acc: lstAccount)
            {
                acc.On_boarding_Welcome_Email_Sent__c =true;
                acc.Send_On_board_Scheduled_Email__c=true;
            }
            
            update lstAccount;
        }
    }
    
    //create task for upsell campaign
    public void createUpsellTaskCampaign(List<contact> triggerNew,map<id,contact> triggeroldMap)
    {
        try{
            List<Contact> lstContact = new List<Contact>();
            List<Task> lstTask = new List<Task>();
            Upsell_Campaign__c objUpsell;
            
            for(contact c: triggernew)
            {
                if(c.campaign_name__c<>null)
                {
                    objUpsell = Upsell_campaign__c.getinstance(c.campaign_name__c);
                    if(objUpsell<>null && objUpsell.enabled__c==true)
                    {
                        if((triggerOldmap==null || (c.campaign_name__c<>triggerOldmap.get(c.id).campaign_name__c)))
                        {
                            lstContact.add(c);
                        }
                    }
                }
            }
            
            for(Contact objCon : lstContact)
            {
                Task objTask = new Task();
                objTask.subject=(objUpsell.subject__c<>null?objUpsell.subject__c+'-':'')+objCon.campaign_name__c;
                objTask.whoid=objCon.id;
                if(objCon.accountid<>null)
                {
                    objTask.whatid=objCon.accountid;
                }
                objTask.ownerid=objUpsell.ownerid__c;
                objTask.ActivityDate=date.today();
                lstTask.add(objTask);
            }
            
            if(!lstTask.isempty())
            {
                insert lstTask;
            }
            
        }catch(Exception ex){
            Log.get().add(ex, 'Trigger_Contact_handler.createUpsellTaskCampaign');
        }
    }
    
    //BIRDEYE-35273- Email opt out Flag
    /*
public void onBeforeInsert(List<Contact> newCons) {

System.debug('on Before Insert Contact');
set<id> accountids= new set<id>(); 
Map<id,Account> emailOptmap; 
List<contact> lstContact = new List<contact>();

for(Contact newCon: newCons){
System.debug('newCon---->'+newCon);
if(newCon.accountid != null){
accountids.add(newCon.accountid); 
lstContact.add(newCon);              
}                 
}

if(accountids.size()>0)
{
emailOptmap=new Map<id,Account>([Select id,Email_Opt_Out__c FROM Account WHERE id IN :accountids and Email_Opt_Out__c = true]);          

if(emailOptmap.size()>0){
for(Contact Con: lstContact)
{
System.debug('newCon---->'+Con);
if(emailOptmap.get(Con.accountid)<>null && Con.HasOptedOutOfEmail==false)
{
Con.HasOptedOutOfEmail=true;              
}             

}
}
}
}*/
    /*
    Name:Om Shankar
    Date:24-08-2020
    Userstory:BIRDEYE-73063
    Change:Before update/before insert
    Description: r
    */
    public void ContactActivityReports(List<Contact> triggerNew,map<Id,Contact> mapOldLeads){
        for(Contact conObj:triggerNew){
            if(conObj.OwnerId!=null  &&  (mapOldLeads==null || (mapOldLeads!=null && conObj.OwnerId!=mapOldLeads.get(conObj.Id).OwnerId ) )){
                if(conObj.Sales_Activity_Reports__c){
                    conObj.Sales_Activity_Reports__c=false;
                }
                else{
                    /*if(conObj.First_Assigned_Date__c==null){
                        conObj.First_Assigned_Date__c=system.now();
                    }*/
                    
                    conObj.Last_Assigned_Date__c=system.today();
                    //conObj.Last_Assigned_Date_Time__c=system.now();
                    //conObj.No_of_Calls__c=0;
                    //conObj.No_of_Emails__c=0;
                    //conObj.No_of_Email_Connected__c=0;
                    //conObj.No_of_Call_Connected__c=0;
                    
                }
            }
            
        }
        
    } 
    /*public void Accountcontactrollup(List<Contact> triggerlist){
        Set<Id> recaccIdSet = new Set<id>();
        if(triggerlist != null && triggerlist.size() >0){
            for(Contact objcon : triggerlist){
                if(objcon.accountid != null){
                    recaccIdSet.add(objcon.accountid);
                }	
            }
        } 
        Map<id, Account> RecaccMapToUpdate = new Map<id, Account >();
        for(AggregateResult res : [SELECT Sum(call_connect_counter__c) con , accountid FROM Contact WHERE accountid in:recaccIdSet AND isDeleted = false AND account.type = 'Prospect'  GROUP BY accountid ]) {
            RecaccMapToUpdate.put((Id)res.get('accountid'),new Account(Id=(Id)res.get('accountid'),All_Contact_Call_Counters__c=(Decimal)res.get('con')));
            
        }
        try{
            if(RecaccMapToUpdate !=null && RecaccMapToUpdate.size()>0){
                update RecaccMapToUpdate.values();
            }
            
        }catch(DmlException de){
            System.debug(de);
        }
    }*/
    //BIRDEYE-122942
    public void updateLeadStageMQL(List<Contact> newList, Map<Id, Contact> oldMap){
        Set<Id> ownerIdSet = new Set<Id>();
        for(Contact con : newList){
            if(con.ownerId != null && (oldMap == null || (oldMap != null && con.OwnerId != oldMap.get(con.Id)?.OwnerId))){
                ownerIdSet.add(con.ownerId);
            }
            //BIRDEYE-126206 - Update Contact stage
            if(oldMap==null || (oldMap != null && con.Contact_Status__c<>null  &&  oldMap.get(con.Id)?.Contact_Status__c<>null && oldMap.get(con.Id)?.Contact_Status__c.startswith('Downgrade') && con.Contact_Status__c=='Open' && con.Contact_Status__c <> oldMap.get(con.Id)?.Contact_Status__c))
            {
                if(userinfo.getuserid()==Label.Web_Form_User && con.Contact_Source__c=='Web Lead'){
                    con.Contact_Stage__c = 'Prospect'; 
                }else if((con.Contact_Source__c == 'List Upload' && String.IsBlank(con.Contact_Stage__c)) || (con.Contact_Source__c != 'List Upload')){
                    con.Contact_Stage__c = 'Suspect';
                }
            }
        }
        if(ownerIdSet.size() > 0){
            Map<Id, User> ownerMap = new Map<Id, User>([SELECT Id, UserRole.Name FROM User WHERE Id IN :ownerIdSet]);
            for(Contact con : newList){                    
                if(con.ownerId != null && con.Contact_Status__c == 'Open' && (oldMap == null || (oldMap != null && con.OwnerId != oldMap.get(con.Id)?.OwnerId))){
                    string ownerRoleName = ownerMap.get(con.ownerId)?.UserRole.Name;
                    if(ownerRoleName != null && rolesUsed!=null && rolesUsed.get('ContactTrig-MQL') != null && !GetEligibleRoleNames.roleNameContains(ownerRoleName, rolesUsed.get('ContactTrig-MQL'))){
                        con.Contact_Stage__c = 'MQL';
                        con.Contact_Status__c ='New';
                    }
                }
            }
            
        }
    }
    
    //BIRD-12348 : Lead-to-Contact Infra re-architecture (Phase 2)
    public void addToCampaignMember(List<Contact> newList, Map<Id, Contact> oldMap){
        try{
            Set<Id> setOfConId=new Set<Id>();
            for(Contact objCon: newList ){
                if(objCon.Campaign_id__c!=null && (oldMap==null || objCon.Campaign_id__c!=oldMap.get(objCon.Id).Campaign_id__c)){
                    setOfConId.add(objCon.id);
                }
            }
            if(!setOfConId.isEmpty()){
                addCampaignMembersClass addCam= new addCampaignMembersClass(setOfConId, 'Contact');
                System.enqueueJob(addCam);
            }
        }Catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger_Contact_handler > Trigger_Contact_handler.addToCampaignMember \n',+e.getLineNumber()+'\n'+e.getMessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_Contact_handler.addToCampaignMember');
        }
    }
    
    public void updateChannelOnCampaignFieldUpdateOnContact(List<Contact> newList,Map<Id,Contact> oldMap){
        try{
            List<Contact> conToUpdate = new List<Contact>();
            String currentUserId = UserInfo.getUserId();
            for(Contact con : newList){
                if(oldMap != null && (currentUserId == System.label.Integration_User) && (con.Lead_Medium__c != oldMap.get(con.Id).Lead_Medium__c || con.Lead_Campaign__c != oldMap.get(con.Id).Lead_Campaign__c || con.Campaign_Name__c != oldMap.get(con.Id).Campaign_Name__c)){
                    conToUpdate.add(con);
                }
            }
            if(conToUpdate.size() > 0){
                UtilityClass.updateChannel(conToUpdate,'Contact');
            }
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail('Trigger_Contact_handler.updateChannelOnCampaignFieldUpdateOnContact\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'Trigger_Contact_handler.updateChannelOnCampaignFieldUpdateOnContact');
        }
    }
    //BIRD-12348 End
    
    //BIRD-18370
    public void SetDefaultValueForTitleSeniorityDepartment(List<Contact> newList){
        boolean checkExecutiveRole = System.Label.ExecutiveProfileId.containsAny(UserInfo.getUserRoleId());
        for(Contact con : newList){
            if(con.ownerId != null && (checkExecutiveRole || con.Lead_Campaign__c == 'LinkedIn')){
                if(con.Title == '' || con.Title == null){
                    con.Title = 'X';
                }
                if(con.Department__c == '' || con.Department__c == null){
                    con.Department__c = 'Other';
                }
                if(con.Seniority_Level__c == '' || con.Seniority_Level__c == null){
                    con.Seniority_Level__c = 'Other';
                }
            }
        }
    }

    public static void handleContacts(List<Contact> newContacts, List<Contact> oldContacts, Boolean isInsert, Boolean isDelete, Boolean isUpdate) {
        try
        {
            if (isInsert || isUpdate || isDelete) {
                Set<Id> accountIdsToUpdate = new Set<Id>();
                
                // Handling Contact Inserts and Updates
                if (isInsert) {
                    for (Contact con : newContacts) {
                        if (con.AccountId != null) {
                            accountIdsToUpdate.add(con.AccountId);
                        }
                    }
                }
                
                // Handling Contact Deletes
                if (isDelete) {
                    for (Contact con : oldContacts) {
                        if (con.AccountId != null) {
                            accountIdsToUpdate.add(con.AccountId);
                        }
                    }
                }
                
                // Handling Contact Account Changes
                if (isUpdate) {
                    for (Integer i = 0; i < newContacts.size(); i++) {
                        Contact newCon = newContacts[i];
                        Contact oldCon = oldContacts[i];
                        if (newCon.AccountId != oldCon.AccountId) {
                            if (newCon.AccountId != null) {
                                accountIdsToUpdate.add(newCon.AccountId);
                            }
                            if (oldCon.AccountId != null) {
                                accountIdsToUpdate.add(oldCon.AccountId);
                            }
                        }
                    }
                }
                
                // Query and update Account records with Contact count
                Map<Id, Integer> accountContactCountMap = new Map<Id, Integer>();
                for (AggregateResult aggResult : [
                    SELECT AccountId, COUNT(Id) contactCount
                    FROM Contact
                    WHERE AccountId IN :accountIdsToUpdate
                    GROUP BY AccountId
                ]) {
                    accountContactCountMap.put((Id)aggResult.get('AccountId'), (Integer)aggResult.get('contactCount'));
                }
                
                // Update Account records only if AccountId is changed on the contact
                List<Account> accountsToUpdate = new List<Account>();
                for (Id accId : accountIdsToUpdate) {
                    Integer contactCount = accountContactCountMap.containsKey(accId) ? accountContactCountMap.get(accId) : 0;
                    
                    accountsToUpdate.add(new Account(
                        Id = accId,
                        Contacts_Total__c = contactCount
                    ));
                }
                
                // Perform bulk update of Account records
                if (!accountsToUpdate.isEmpty()) {
                    update accountsToUpdate;
                }
            }
        }
        
        Catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger_Contact_handler > Trigger_Contact_handler.handleContacts \n',+e.getLineNumber()+'\n'+e.getMessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_Contact_handler.handleContacts');
        }  
    }
    
    //BIRD-30827
    public void SetDefaultRecordType(List<Contact> newList){
        for(Contact con : newList){
            if(con.RecordTypeId != null && con.RecordTypeId == System.Label.Contact_Customer_Engagement_RecordType){
                con.RecordTypeId = System.Label.Contact_Default_RecordType;
            }
        }
    }
    
    //BIRD-19095
    public void updateContactStatus(List<Contact> newList, Map<Id, Contact> oldMap){
        Map<Id, Id> conIdToOppMap = new Map<Id, Id>();
        Map<Id, Opportunity> oppMap = new Map<Id, Opportunity>();
        Set<Id> conIdSet = new Set<Id>();
        Set<String> SQLStageSet = new Set<String>{'Align', 'Acceptance', 'Negotiate', 'Finalize'};
        Set<String> closeStageSet = new Set<String>{'Closed Won', 'Closed Lost', 'Dead'};
        try{
            for(Contact con : newList){
                if(con.Contact_Stage__c != null && (oldMap == null || (oldMap != null && oldMap.get(con.Id).Contact_Stage__c != con.Contact_Stage__c))){
                    if(con.Id != null) conIdSet.add(con.Id);
                }
            }
            if(conIdSet.size() > 0){
                List<Opportunity> oppList = [Select Id, Name, StageName, Qualify_Date_Time__c, Business_Contact__c From Opportunity Where Business_Contact__c IN: conIdSet];
                if(oppList.size() > 0){
                    for(Opportunity opp : oppList){
                        oppMap.put(opp.Business_Contact__c, opp);
                    }
                }
            }
            
            for(Contact con : newList){
                if(oppMap != null && oppMap.containsKey(con.Id)){
                    if((con.Contact_Stage__c == 'MQL' && (oppMap.get(con.Id).StageName == 'Qualify'))
                       || (con.Contact_Stage__c == 'SAL' && ((oppMap.get(con.Id).StageName == 'Qualify' &&  oppMap.get(con.Id).Qualify_Date_Time__c != null) || oppMap.get(con.Id).StageName == 'Discovery')) 
                       || (con.Contact_Stage__c == 'SQL' && SQLStageSet.contains(oppMap.get(con.Id).StageName))
                       || (closeStageSet.contains(con.Contact_Stage__c) && closeStageSet.contains(oppMap.get(con.Id).StageName))
                      ){
                          con.Contact_Status__c = 'Converted';
                      }
                }
                else{
                    if(!con.Created_From_Lead__c && (oldMap == null || (oldMap != null && oppMap != null && oppMap.containsKey(con.Id) && conIdSet.contains(con.Id)))){
                        if(con.Contact_Stage__c == 'Suspect' || con.Contact_Stage__c == 'Prospect'){
                            con.Contact_Status__c = 'Open';
                        }
                        if(con.Contact_Stage__c == 'MQL'){
                            con.Contact_Status__c = 'New';
                        }
                    }
                }
            }
        }catch(Exception ex){System.debug(ex);}
    }
    
    public void setTitleOnQualificationForm(List<Contact> newList, Map<Id, Contact> oldMap){
        Set<Id> conIdSet = new Set<Id>();
        list<Opportunity_Insights__c> oppInsightList = new list<Opportunity_Insights__c>();
        list<Opportunity> oppList = new list<Opportunity>();
        Map<Id, Contact> conIdToTitleValueMap = new Map<Id, Contact>();
        for(Contact con : newList){
            if( oldMap != null && (( con.Title != null && oldMap.get(con.Id).Title != con.Title) || ( con.Role__c != null && oldMap.get(con.Id).Role__c != con.Role__c))){
                conIdSet.add(con.Id);
                conIdToTitleValueMap.put(con.Id, con);
            }
        }
        If(conIdSet.size() > 0){
            //List<Opportunity_Insights__c> oppInsList= [Select Id, Meeting_Set_with_Contact__c,Title__c, Role__c From Opportunity_Insights__c Where Meeting_Set_with_Contact__c In: conIdSet and Opportunity__r.IsClosed = false];
            List<Opportunity> recordToUpdate = [Select Id, Name, Contact_Title__c, Contact_Role__c,Opportunity_Sales_Segment__c, Meeting_Set_with_Contact__c, (SELECT Id, Meeting_Set_with_Contact__c,Title__c, Role__c FROM Opportunity_Insights__r limit 1) From Opportunity Where (Meeting_Set_with_Contact__c IN :conIdSet Or Business_Contact__c IN :conIdSet) and IsClosed = false];
            for(Opportunity oppRec : recordToUpdate){
                
                if( oppRec.Opportunity_Sales_Segment__c != 'Small Business'){
                    if(conIdToTitleValueMap.containsKey(oppRec.Meeting_Set_with_Contact__c) && (conIdToTitleValueMap.get(oppRec.Meeting_Set_with_Contact__c).Title != oppRec.Contact_Title__c || conIdToTitleValueMap.get(oppRec.Meeting_Set_with_Contact__c).Role__c != oppRec.Contact_Role__c)){
                        Opportunity tempOppRec = new Opportunity(Id = oppRec.id, Contact_Title__c = conIdToTitleValueMap.get(oppRec.Meeting_Set_with_Contact__c).Title, Contact_Role__c = conIdToTitleValueMap.get(oppRec.Meeting_Set_with_Contact__c).Role__c);
                        oppList.add(tempOppRec);
                    }
                }else{
                    if(oppRec.Opportunity_Insights__r.size() > 0){
                        Opportunity_Insights__c rec = oppRec.Opportunity_Insights__r.get(0);
                        if(conIdToTitleValueMap.containsKey(rec.Meeting_Set_with_Contact__c) && (conIdToTitleValueMap.get(rec.Meeting_Set_with_Contact__c).Title != rec.Title__c || conIdToTitleValueMap.get(rec.Meeting_Set_with_Contact__c).Role__c != rec.Role__c)){
                            Opportunity_Insights__c tempOppInsRec = new Opportunity_Insights__c(Id = rec.id, Title__c = conIdToTitleValueMap.get(rec.Meeting_Set_with_Contact__c).Title, Role__c = conIdToTitleValueMap.get(rec.Meeting_Set_with_Contact__c).Role__c);
                            oppInsightList.add(tempOppInsRec);
                        }
                    }
                }
            }
            OpportunityInsightsTriggerHandler.toStopOpportunityInsightsTrigger = true;
            TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass = true;
            TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass = true;
            
            if(oppList.size() > 0)update oppList;
            if(oppInsightList.size() > 0) update oppInsightList;
            
            TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass = false;
            TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass = false;
            OpportunityInsightsTriggerHandler.toStopOpportunityInsightsTrigger = false;
        }
    }
}