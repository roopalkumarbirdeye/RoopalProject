/**
Trigger Handler on Account trigger
**/
public with sharing class AccountTriggerHandler {
    
    /*
    Public Static Boolean firstRun=true;
    Public Static Boolean isrunAlready=false;
    public static boolean isAccountAssigned=false;
    public static boolean isOpportunitiesAssigned=false;
    Public Static Map<Id,Account> mapAcc;
    public static Map<Id,Id> accountToOwnerForDowngrade = new Map<Id,Id>();
    public Static Boolean dontSkipCopyOnBatch=true;
    public static set<Id> onboardcaseCreatedfor=new set<Id>();
    public static set<Id> vaCaseCreatedfor=new set<Id>();
    public  static Set<Id> memberId = new Set<id>();
    public static map<String,String> accountRolesUsed = GetEligibleRoleNames.populateRoleMap('AccountTriggerHandler');
    
    
    //Birdeye - 97946 - Code deprecation as a part of Account Field deletion - engagement_life_cycle__c    
    
    /*public void updateEngagementLifecycle(list<Account> newAccs, map<Id, Account> mapOldAccs, map<Id, Account> mapNewAccs)
{   
try{
Set<Id> setAccIds = new Set<Id>();
Map<Id,Account> mapAcc;
Schema.DescribeSObjectResult d = Schema.SObjectType.Account; 
Map<Id,Schema.RecordTypeInfo> rtMapById = d.getRecordTypeInfosById();

for(Account objAcc : newAccs)
{
if(rtMapById.get(objAcc.recordtypeid)<>null && rtMapById.get(objAcc.recordtypeid).getname()=='Prospect' )
{
if(objAcc.engagement_status__c<>null && mapoldAccs==null) 
objAcc.engagement_life_cycle__c=objAcc.engagement_status__c;    
else if(objAcc.engagement_status__c<>mapOldAccs.get(objAcc.id).engagement_status__c || objacc.Recordtypeid<>mapOldAccs.get(objAcc.id).recordtypeid)
{
setAccIds.add(objAcc.id);
}
}
}

if(!setAccIds.isempty())
{
mapAcc = new map<id,Account>([Select id,(Select accountid,stagename from opportunities order by createddate desc limit 1) from account where id in: setAccIds]);    
for(Id accId: setAccIds)
{
if(mapAcc.get(accId).opportunities.size()==0)
{
mapNewAccs.get(accId).engagement_life_cycle__c=mapNewAccs.get(accId).engagement_status__c;
} 
else
{
mapNewAccs.get(accId).engagement_life_cycle__c=mapAcc.get(accId).Opportunities[0].stagename;
}   
} 

}
}Catch(Exception ex){
batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler:updateEngagementLifecycle ', ex.getStackTraceString()+': '+ex.getMessage());
Log.get().add(ex, 'AccountTriggerHandler.updateEngagementLifecycle');
}  
}
    
    //Upate Sales Segment  
    Public void updateSalesSegment(list<Account> newAccs, map<Id, Account> mapOldAccs)
    {
        try
        {
            system.debug('Update Sales segment');            
            
            for(Account objAcc : newAccs)
                
            {   
                
                system.debug(objAcc.Created_from_Lead__c );
                if(objAcc.segment_override__c==false && objAcc.parentid==null && (mapOldAccs==null || (mapOldAccs <>null && (objAcc.segment_override__c!=mapOldAccs.get(objAcc.id).segment_override__c || objAcc.parentid != mapOldAccs.get(objAcc.id).parentid ||objAcc.industry<>mapOldAccs.get(objAcc.id).industry || objAcc.Actual_Locations__c<>mapOldAccs.get(objAcc.id).Actual_Locations__c || objAcc.AnnualRevenue<>mapOldAccs.get(objAcc.id).AnnualRevenue))))
                {    //BIRDEYE-106363 -Channel changes
                    // if(mapOldAccs <>null && mapOldAccs.get(objAcc.id).segment__c!='Channel'){
                    if(objAcc.industry<>null && objAcc.industry=='Advertising / Media / Agency')
                    {
                        objAcc.segment__c='Channel';
                        //objAcc.sub_segment__c='Channel';
                    }
                    else if(objAcc.Actual_Locations__c<>null || objAcc.AnnualRevenue<>null)
                    {
                        if((objAcc.Actual_Locations__c<>null && objAcc.Actual_Locations__c>=250) || (objAcc.AnnualRevenue<>null && objAcc.AnnualRevenue>=1000000000))
                        {
                            objAcc.segment__c='Enterprise';
                            //objAcc.sub_segment__c='100+';
                        }
                        else if((objAcc.Actual_Locations__c<>null && objAcc.Actual_Locations__c>=15 && objAcc.Actual_Locations__c<=249) || (objAcc.AnnualRevenue<>null && objAcc.AnnualRevenue>=50000000 && objAcc.AnnualRevenue<1000000000))
                        {
                            objAcc.segment__c='Commercial';
                            
                        }
                        else if( (objAcc.Actual_Locations__c<>null && objAcc.Actual_Locations__c>=4 && objAcc.Actual_Locations__c<=14) )
                        {
                            objAcc.segment__c='Mid Market'; 
                            /*
if((objAcc.Actual_Locations__c>=25 && objAcc.Actual_Locations__c<=99) || (objAcc.Actual_Locations__c==1 && objAcc.AnnualRevenue<>null && objAcc.AnnualRevenue>=100000000 && objAcc.AnnualRevenue<=599999999))
{
objAcc.sub_segment__c='25-99';
}
else if((objAcc.Actual_Locations__c>=10 && objAcc.Actual_Locations__c<=24) || (objAcc.Actual_Locations__c==1 && objAcc.AnnualRevenue<>null && objAcc.AnnualRevenue>=40000000 && objAcc.AnnualRevenue<=99999999))
{
objAcc.sub_segment__c='10-24';
}                        

                        }
                        else if((objAcc.Actual_Locations__c<>null && objAcc.Actual_Locations__c>=1 && objAcc.Actual_Locations__c<=3 ))
                        {
                            objAcc.segment__c='Small Business';
                            /*
if(objAcc.Actual_Locations__c>=1 && objAcc.Actual_Locations__c<=9)
{
objAcc.sub_segment__c='1-9';
}                         

                        }
                        
                    }
                    // }
                }                
                
                //BIRDEYE-105945 - WF on Opp : Account Reactivation - field reset
                if (mapOldAccs!=null && objAcc.Account_Status__c!=mapOldAccs.get(objAcc.id).Account_Status__c && mapOldAccs.get(objAcc.id).Account_Status__c=='Inactive' && (objAcc.Account_Status__c=='Demo' || objAcc.Account_Status__c=='Active'))
                {
                    objAcc.Subscription_Expiration_Date__c = null;
                    objAcc.Suspension_Status__c = null;
                    objAcc.Onboard_Upsell_Reschedule__c = false;
                    objAcc.Onboard_Scheduled_For__c = null;
                    objAcc.Onboard_Case_Created__c = false;
                    objAcc.Onboard_Implemented_O__c = null;
                    objAcc.Onboard_Rep__c = null;
                    objAcc.Onboard_Rescheduled_For__c = null;
                    objAcc.Onboard_Status__c = null;
                    objAcc.Strategy_Call__c = null;
                    objAcc.ROI_3rd_Call__c = null;
                    objAcc.Training_Final_OB_4th_Call__c = null;
                }
                //BIRDEYE-105945 - End
                
            }   
        }
        catch(Exception e)
        {                
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > AccountTriggerhandler.updateSalesSegment\n', e.getStackTraceString());
            Log.get().add(e, 'AccountTriggerHandler.updateSalesSegment');
        }
    }  
    
    // Method to set send Welcome Email flag
    public void setWelcomeEmailFlag( list<Account> newAccounts,  map<Id, Account> newAccountsMap, map<Id, Account> oldAccountsMap)
    {
        
        Set<Id> setAccIds = new Set<Id>();
        
        for(account objAcc : newAccounts)
        {
            
            if(objAcc.account_status__c<>null && objAcc.Onboard_Status__c<>'Implemented' && objAcc.Customer_Segment__c!='Channel' && (objAcc.account_status__c=='Active'|| objAcc.account_status__c=='Demo' || objAcc.account_status__c=='Freemium') && objAcc.Onboard_Scheduled_For__c<> null &&  objAcc.Onboard_Scheduled_For__c>=datetime.now().dateGMT()&& objAcc.Onboard_Scheduled_For__c<>oldAccountsMap.get(objAcc.id).Onboard_Scheduled_For__c)
            {
                setAccIds.add(objAcc.id);            
            }
        }
        
        system.debug(setAccIds);        
        
        if(!setAccIds.isempty())
        {
            mapAcc = new Map<Id,Account>([Select id,account_status__c,Onboard_Rep__r.email,name,Landline_Texting__c,Phone,Onboard_Rep__c,Onboard_Scheduled_For__c,(select title,User_Title__c,email from contacts where User_Title__c='Implementation POC') from Account where id in: setAccIds]);
            
            for(Id idAcc : setAccIds)
            {
                Account objAcc = mapAcc.get(idAcc);
                if(objAcc.contacts.size()>0)
                {    
                    if(objAcc.account_status__c!=null && objAcc.account_status__c<>'Freemium'){
                        newAccountsMap.get(objAcc.id).On_boarding_Welcome_Email_Sent__c=true;
                    }
                    newAccountsMap.get(objAcc.id).Send_On_board_Scheduled_Email__c=true;
                }
            }  
        }
    }
    
    // Method to send Welcome Email
    public void sendWelcomeEmail( list<Account> newAccounts, map<Id, Account> oldAccountsMap)
    {
        
        Set<Id> setAccIds = new Set<Id>();        
        
        for(account objAcc : newAccounts)
        {
            
            //if(objAcc.account_status__c<>null && (objAcc.account_status__c=='Active'|| objAcc.account_status__c=='Demo') && objAcc.On_boarding_Welcome_Email_Sent__c== true && objAcc.Onboard_Scheduled_For__c>=datetime.now().dateGMT() && objAcc.On_boarding_Welcome_Email_Sent__c<>oldAccountsMap.get(objAcc.id).On_boarding_Welcome_Email_Sent__c && objAcc.Onboard_Status__c<>'Implemented' && objAcc.Onboard_Scheduled_For__c<> null && objAcc.Segment__c!='Channel')
            if(objAcc.account_status__c<>null && (objAcc.account_status__c=='Active'|| objAcc.account_status__c=='Demo')  && objAcc.Onboard_Scheduled_For__c<> null && objAcc.Onboard_Scheduled_For__c<>oldAccountsMap.get(objAcc.id).Onboard_Scheduled_For__c && objAcc.Onboard_Scheduled_For__c>=datetime.now().dateGMT() && objAcc.Onboard_Status__c<>'Implemented' && objAcc.Segment__c!='Channel')
            {
                setAccIds.add(objAcc.id);
            }
        }        
        
        system.debug(setAccIds);        
        
        if(!setAccIds.isempty())   
        {
            CustomerWelcomeEmailClass.createUserAndSendEmail(setAccIds);
            /*if(mapAcc==null)
{
mapAcc = new Map<Id,Account>([Select id,Onboard_Rep__r.email,Landline_Texting__c,Phone,name,Onboard_Rep__c,Onboard_Scheduled_For__c,(select title,User_Title__c,email from contacts where User_Title__c='Implementation POC') from Account where id in: setAccIds]);
}        

OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'onboard@birdeye.com'];
Emailtemplate ETemp = [select id,name from emailtemplate where developername='Welcome_Email_Onboarding'];
//user admin = [select id from user where name='BirdEye Inc.'];
Messaging.SingleEmailMessage mail;
List<Messaging.SingleEmailMessage> allmsg;
List<String> recipients;
allmsg = new List<Messaging.SingleEmailMessage>();

for(id accId: setAccIds)
{ 
Account objAcc = mapAcc.get(accId);
if(objAcc.contacts.size()>0)
{               

recipients = new List<String>();
mail = new Messaging.SingleEmailMessage();
mail.setTemplateID(Etemp.id); 
for(contact con : objAcc.contacts)
{               
recipients.add(con.email);
}
mail.setToAddresses(recipients); 

mail.setTargetObjectId(label.Super_Admin_User_Id);
mail.setWhatId(objAcc.id);
mail.setTreatTargetObjectAsRecipient(False);
mail.setSaveAsActivity(true);                

if ( owea.size() > 0 ) {
mail.setOrgWideEmailAddressId(owea.get(0).Id);
}

if(objAcc.Onboard_Rep__c<>null)
{
mail.setreplyto(objAcc.Onboard_Rep__r.email);
}
else
{
mail.setreplyto('onboard@birdeye.com');
}  

system.debug(mail);
allmsg.add(mail);              

}
} 
if(!allmsg.isempty())
{   system.debug('sending');
Messaging.sendEmail(allmsg,false); 
}
            
        }
        firstRun=false;
    }
    
    // Method to update Account SDR on account
    public void updateSDR( list<Account> newAccounts, map<Id, Account> oldAccountsMap, boolean isInsert ){
        
        Map<id,account> mapOwner = new Map<id,account>();
        Map<id,user> mapUsers;
         Set<String> sdrRole = GetEligibleRoleNames.returnLikeRoleList(accountRolesUsed.get('AccTrig-SDR'));
        
        Schema.DescribeFieldResult fieldResult;
        List<Schema.PicklistEntry> ple;
        Set<string> setSDR = new Set<string>(); 
        
        try{
            
            for(account acc: newAccounts)
            {
                if( isInsert ||acc.ownerid<>oldAccountsMap.get(acc.id).ownerid)
                {
                    mapOwner.put(acc.ownerid,acc);
                }     
            }
            
            if(mapOwner.size()>0)
            {                    
                mapUsers = new Map<id,user>([select Id,name,profile.name,userRole.Name from user where id in :mapOwner.keyset() and userRole.Name like: sdrRole]);
                if(mapUsers.size()>0)
                {
                    
                    fieldResult = Account.Sales_Development_Rep__c.getDescribe();
                    ple = fieldResult.getPicklistValues();
                    for( Schema.PicklistEntry f : ple)
                    {
                        setSDR.add(f.getLabel().toLowercase());
                    } 
                    
                    for(account acc: mapOwner.values())
                    {
                        if(mapUsers.get(acc.ownerid)<>null)
                        { 
                            if(setSDR.contains(mapUsers.get(acc.ownerid).name.toLowerCase()))
                            {
                                acc.Sales_Development_Rep__c=mapUsers.get(acc.ownerid).Id;
                            }
                        }
                    }
                }
            }
            
        }
        catch(Exception e)
        {                
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > AccountTriggerhandler.updateSDR\n', e.getStackTraceString());
            Log.get().add(e, 'AccountTriggerHandler.updateSDR');
        }    
    }    
    
    /*public void afterUpdate( list<Account> newAccounts, list<Account> oldAccounts, map<Id, Account> newAccountsMap, map<Id, Account> oldAccountsMap ){

set<Id> productsAdoptedAccounts = new set<id>();
for( Account acc : newAccounts ){
if( String.isNotBlank( acc.Account_Adoption_TEXT__c ) && acc.Account_Adoption_TEXT__c != oldAccountsMap.get(acc.id).Account_Adoption_TEXT__c
&& acc.Account_Adoption_TEXT__c == 'Pass' ){
productsAdoptedAccounts.add( acc.Id );
}
}
System.debug('---> Account Id : '+productsAdoptedAccounts);
if( productsAdoptedAccounts.size() > 0 ){
//Code Deprecated as a part of BIRDEYE-99405 - Sushant Singh - 28 April 2022 
//closeAdoptionFailedCases( productsAdoptedAccounts );
}

}*/    
    
    //end 93006
    
    //Code Deprecated as a part of BIRDEYE-99405 - Sushant Singh - 28 April 2022
    /*private void closeAdoptionFailedCases( set<Id> accountIds ){
list<Case> casesToClose = new list<Case>();
for( Case caseObj : [SELECT Id, Status FROM Case WHERE AccountId in:accountIds AND Reason='Adoption Fail' AND IsClosed=false]){
caseObj.Status = 'Closed';
casesToClose.add( caseObj );
}

if( casesToClose.size() > 0 ){

list<CaseComment> caseComments = new list<CaseComment>();
for( Case caseObj : casesToClose ){
caseComments.add( new CaseComment( ParentId = caseObj.Id, CommentBody='Closing case since Product Adoption is Pass'));
}

if( caseComments.size() > 0 ){
insert caseComments;    
}
update casesToClose;
}
}
    
    //Method to copy value from parent to child account
    public void copyValuefromParent(list<Account> newAccounts,map<Id, Account> oldAccountsMap){
        if(Label.Copy_From_Parent_Enabled!=null && Label.Copy_From_Parent_Enabled=='True'){
            if(!isrunAlready){
                Set<Id> accIds = new Set<Id>();
                Set<Id> parIds = new Set<Id>();
                String queryFlds;
                List<String> fldNms = new List<String>();
                Map<Id,String> mapfldAccId = new Map<Id,String>();
                
                List<Copy_Parent_Values__mdt> lstCopy = [select field_name__c from Copy_Parent_Values__mdt];
                
                for(Copy_Parent_Values__mdt objCP : lstcopy)
                {
                    queryFlds=queryFlds==null?objCP.field_name__c+','+'parent.'+objCP.field_name__c:queryFlds+','+objCP.field_name__c+','+'parent.'+objCP.field_name__c;  
                    fldNms.add(objCP.field_name__c); 
                }   
                
                for(Account acc: newAccounts)
                {            
                    
                    if(acc.parentid<>null &&(oldAccountsMap==null||acc.parentid<>oldAccountsMap.get(acc.id).parentid))
                    {
                        accIds.add(acc.id);
                    }
                    else
                    {            
                        for(String fldNm : fldNms)
                        {
                            if(oldAccountsMap<>null && acc.get(fldNm)<>null && acc.get(fldNm)<>oldAccountsMap.get(acc.id).get(fldNm))
                            {
                                parIds.add(acc.id);
                                if(mapfldAccid.get(acc.id)<>null)
                                {
                                    mapfldAccid.put(acc.id,mapfldAccid.get(acc.id)+','+fldNm);
                                }
                                else
                                    mapfldAccId.put(acc.id,fldNm);
                            }   
                        }
                    }
                }
                
                if(!accIds.isempty() || !parIds.isempty())
                { 
                    try{
                        isrunAlready=true;
                        if(!System.iSQueueable() && AccountTriggerHandler.dontSkipCopyOnBatch){
                            System.enqueueJob(new CopyValfromParent(accIds,parIds,queryflds,fldNms,mapfldAccId,null));
                        }
                        
                    }Catch(Exception ex){
                        batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler:CopyValfromParent ', ex.getStackTraceString()+': '+ex.getMessage());
                        Log.get().add(ex, 'AccountTriggerHandler.copyValuefromParent');
                    }
                }        
            }
        }
    }
    //update Owner if engagement Status conatins downgrade   in before update event
 /*   public  void updateOwnerForDowngrade(List<Account> newAccount, map<Id, Account> oldMap){
        Boolean isDowngraded=false;
        Boolean isRecordTypeMatched=false;
        Id defaultOwner = Account_SDR_Assignment__c.getInstance('DefaultOwner').Value__c; 
        Id recTypeId = Account_SDR_Assignment__c.getInstance('RecordType').Value__c;
        for( Account accObj:newAccount){
            
            isDowngraded= accObj.Engagement_Status__c!= null ?  (accObj.Engagement_Status__c=='Downgrade' && accObj.Downgrade_Reason__c=='Bad Data/Test' ) && (accObj.Downgrade_Reason__c != oldMap.get(accObj.Id).Downgrade_Reason__c) : false;
            isRecordTypeMatched=accObj.recordtypeid==recTypeId;
            if(isDowngraded && isRecordTypeMatched){
                //	BIRDEYE-114997
                //  accObj.Apex_Context__c=true;
                accObj.ownerId=defaultOwner;
                accountToOwnerForDowngrade.put(accObj.Id,defaultOwner);
            }
        }
    }
    
    /*retreive filters like engagement status,subsegment
Update this method to public 
    
    public static List<string> retrieveFilter(Map<string,Account_SDR_Assignment__c> cusSett,string cusSettType){
        try{
            
            List<string> filter=new List<string>();            
            
            for(Account_SDR_Assignment__c objCus: cusSett.values() )
            {
                system.debug(objCus.Name+'`'+objCus.Value__c);
                if(objCus.Name.contains(cusSettType)){
                    filter.add(objCus.Value__c);
                }
            }
            return  filter;            
        }
        catch(Exception ex)
        {
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.retrieveFilter\n',ex.getmessage()+'\n'+ex.getStackTraceString() );  
            Log.get().add(ex, 'AccountTriggerHandler.retrieveFilter');
            return null;   
        }
    }
    
    //Retrieve subsegment manager
    public static Map<string,Id> retrieveSubSegmentManager(Map<string,Account_SDR_Manager__c> cusSett){
        try{
            
            Map<string,Id> filter=new Map<string,Id>();            
            
            for(Account_SDR_Manager__c objCus: cusSett.values())
            {
                system.debug(objCus.Name+'`'+objCus.Value__c);
                filter.put(objCus.Name,objCus.Value__c);
            }
            return  filter;            
            
        }
        catch(Exception ex)
        {
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.retrieveSubSegmentManager\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'AccountTriggerHandler.retrieveSubSegmentManager');
            return null;   
        }
    } 
    
    /*
Name:Faisal Khan
Date:21-12-2019
Userstory:BIRDEYE-58426
Change:New
Description:Update lead type on change of Account Engagement Status to Downgrade

    
    public void UpdateLeadForDowngradeAccount(List<Account> triggerNew, Map<Id,Account> oldMap){
        
        /* List of Lead to Update
        List<Lead> lstLeadToBeUpdate = new List<Lead>();      
        /*Set of Account associated with downgrade Status
        set<id> setOfAcc = new set<id>();
        
        try{
            
            for(Account acc : triggerNew){
                if(acc.Engagement_Status__c!=null && acc.Engagement_Status__c.startswith('Downgrade') && acc.Engagement_Status__c!=oldmap.get(acc.id).Engagement_Status__c)
                    setOfAcc.add(acc.Id);
            }
            
            if(setOfAcc.size()>0){
                for(Lead leadObj: [SELECT Id,Lead_Type__c,expired_date__c FROM LEAD WHERE ConvertedAccountId IN :setOfAcc]){
                    leadObj.Lead_Type__c='Expired';
                    leadObj.expired_date__c= datetime.now().date();
                    lstLeadToBeUpdate.add(leadObj);
                }
                if(lstLeadToBeUpdate.size()>0){
                    update lstLeadToBeUpdate;
                }
            }
        }
        
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.UpdateLeadForDowngradeAccount\n',ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().add(ex, 'AccountTriggerHandler.UpdateLeadForDowngradeAccount');
        }
        
    }
    public void Innovationfeeupdateonaccopp(List<Account> triggerNew,map<Id,Account> mapOldAccounts){
        Map<id,Account> AccMap =new Map<id,Account>();
        //list<Account> Accupddate =new list<Account>();
        List<opportunity> opplisttoupdate =new List<opportunity>();
        //List<opportunity> opplisttoupdate2 =new List<opportunity>();
        try{
            for(Account Obj:triggerNew){
                //if(mapOldAccounts!=null && mapOldAccounts.get(Obj.Id).Segment__c != Obj.Segment__c && (mapOldAccounts.get(Obj.Id).Segment__c =='Channel'|| mapOldAccounts.get(Obj.Id).Segment__c=='Small Business') &&(Obj.Segment__c =='Mid Market'|| Obj.Segment__c=='Commercial' || Obj.Segment__c=='Enterprise') ){
                //Remove the check as we are now implementing innovation for all segments BIRDEYE-107397 /BIRDEYE-106363
                if(mapOldAccounts!=null && mapOldAccounts.get(Obj.Id).Segment__c != Obj.Segment__c){
                    // To make the opportunity Innovation value not null
                    AccMap.put(obj.Id, obj); 
                }//else if (mapOldAccounts!=null && mapOldAccounts.get(Obj.Id).Segment__c != Obj.Segment__c && (mapOldAccounts.get(Obj.Id).Segment__c =='Mid Market'|| mapOldAccounts.get(Obj.Id).Segment__c=='Commercial' || mapOldAccounts.get(Obj.Id).Segment__c=='Enterprise') &&( Obj.Segment__c =='Channel'||Obj.Segment__c=='Small Business')) {
                //considering only null check as we are now implementing innovation for all segments BIRDEYE-107397 /BIRDEYE-106363
            }
            if(AccMap !=null && AccMap.size()>0){
                List<opportunity> opplist =[Select id, accountid,Type,Innovation_Fee__c from opportunity where Accountid in :AccMap.keySet() and (stagename!='Closed Won' OR stagename!='Closed Lost' OR stagename!='Dead' ) and (Type='New Business' OR Upsell_Type__c='Reactivation' OR Type='Renewal')];
                if(opplist !=null && opplist.size()>0){
                    for (opportunity opp : opplist){
                        
                        if(AccMap.get(opp.AccountId).Innovation_Fee__c !=null || AccMap.get(opp.AccountId).Innovation_Fee__c >0 ){
                            opp.Innovation_Fee__c=AccMap.get(opp.AccountId).Innovation_Fee__c;
                        }
                        else{
                            opp.Innovation_Fee__c=5;
                        }
                        opplisttoupdate.add(opp);
                    }
                }
            }
            if(opplisttoupdate !=null && opplisttoupdate.size()>0){
                update opplisttoupdate;
            }
            /*if(opplisttoupdate2 !=null && opplisttoupdate2.size()>0){
update opplisttoupdate2;
}
if(Accupddate !=null && Accupddate.size()>0)
{
update Accupddate;
}
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.Innovationfeeupdateonaccopp\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'AccountTriggerHandler.Innovationfeeupdateonaccopp');
        }        
        // End BIRDEYE-98744        
    } 
    /*
Name:Om Shankar
Date:24-08-2020
Userstory:BIRDEYE-73063
Change:Before update/before insert
Description: r

    public void AccountActivityReports(List<Account> triggerNew,map<Id,Account> mapOldAccounts){
        system.debug('InnovationFeenull1');
        for(Account Obj:triggerNew){
            if(Obj.OwnerId!=null && (mapOldAccounts==null || (mapOldAccounts!=null && Obj.OwnerId!=mapOldAccounts.get(Obj.Id).OwnerId ) )){
                //BIRDEYE-116142
                /*    if(Obj.Sales_Activity_Reports__c){
Obj.Sales_Activity_Reports__c=false;
                }
                //    else{
                if(Obj.First_Assigned_Date__c==null){
                    Obj.First_Assigned_Date__c=system.now();
                }
                Obj.Last_Assigned_Date__c=system.today();
                Obj.No_of_Calls__c=0;
                Obj.No_of_Emails__c=0;
                Obj.No_of_Email_Connected__c=0;
                Obj.No_of_Call_Connected__c=0;
                //ldObj.Last_Assigned_Date__c=null;
                //    }
            }
            if(mapOldAccounts!=null && (mapOldAccounts.get(Obj.Id).Engagement_Status__c!=null && mapOldAccounts.get(Obj.Id).Engagement_Status__c!=Obj.Engagement_Status__c && mapOldAccounts.get(Obj.Id).Engagement_Status__c.contains('Downgrade') && Obj.Engagement_Status__c=='New' )){
                Obj.Last_Assigned_Date__c=system.today();
                Obj.First_Assigned_Date__c=system.now();
                Obj.No_of_Calls__c=0;
                Obj.No_of_Emails__c=0;
                Obj.No_of_Email_Connected__c=0;
                Obj.No_of_Call_Connected__c=0;
                
                Obj.Total_No_of_Calls__c=0;
                Obj.Total_No_of_Emails__c=0;
                Obj.Total_No_of_Email_Connected__c=0;
                Obj.Total_No_of_Calls_Connected__c=0;
            }
            
            //BIRDEYE-115144
            if(mapOldAccounts!=null && mapOldAccounts.get(Obj.Id).Engagement_Status__c =='Downgrade' && Obj.Engagement_Status__c!='Downgrade' ){
                Obj.Downgrade_Description__c = null;
            }
            
            //BIRDEYE-105575 - 1 - Move WF to Code - Update Downgraded Date to Today
            //BIRDEYE-117137
            if((mapOldAccounts==null || (mapOldAccounts!=null && (mapOldAccounts.get(Obj.Id).Engagement_Status__c!=Obj.Engagement_Status__c || mapOldAccounts.get(Obj.Id).Type!=Obj.Type || mapOldAccounts.get(Obj.Id).Account_Status__c!=Obj.Account_Status__c || mapOldAccounts.get(Obj.Id).Downgrade_Reason__c!=Obj.Downgrade_Reason__c))) && Obj.Engagement_Status__c != null && Obj.Engagement_Status__c == 'Downgrade' && (Obj.Downgraded_Date__c == null || Obj.Downgraded_Date__c != System.today()) && (Obj.Type=='Prospect' || (Obj.Type=='Customer' && (Obj.Account_Status__c=='Demo' || Obj.Account_Status__c=='Inactive'))) ){
                Obj.Downgraded_Date__c = system.today();
            }
            //BIRDEYE-105575 - 1 - End            
            //BIRDEYE-105575 - 2 - Move WF to Code - Reset Downgraded Date
            //BIRDEYE-117137
            if((mapOldAccounts==null || (mapOldAccounts!=null && (mapOldAccounts.get(Obj.Id).Type!=Obj.Type || mapOldAccounts.get(Obj.Id).Account_Status__c!=Obj.Account_Status__c))) && Obj.Engagement_Status__c != null && Obj.Engagement_Status__c != 'Downgrade' && Obj.Downgraded_Date__c != null && (Obj.Type=='Prospect' || (Obj.Type=='Customer' && (Obj.Account_Status__c=='Demo' || Obj.Account_Status__c=='Inactive')))){
                Obj.Downgraded_Date__c = null;
            }
            //BIRDEYE-105575 - 2 - End
            
            //BIRDEYE-105575 - 3 - Move WF to Code - Update Last Verified Date
            if((mapOldAccounts== null || (mapOldAccounts!=null && mapOldAccounts.get(Obj.Id).Account_Verified__c!=Obj.Account_Verified__c)) && Obj.Account_Verified__c == true)
            {
                Obj.Last_Verified_Date__c = system.today();
            }
            //BIRDEYE-105575 - 3 - End
            
            if(Userinfo.getName() == 'Marketing User'){
                if((mapOldAccounts==null && Obj.Engagement_Status__c =='Downgrade') || (mapOldAccounts!=null && Obj.Engagement_Status__c =='Downgrade' && Obj.Engagement_Status__c!=mapOldAccounts.get(Obj.Id).Engagement_Status__c)){
                    Log.get().add('Marketing User downgrading account', 'AccountTriggerHandler.AccountActivityReports', Obj.Id);
                }
                
            }
           
        }
    }
    /*  
public static void autoAssignCSMForSmallBusiness(List<Account> triggerNew, Map<Id,Account> triggerOldMap){
try{
MAP<Id,Id> accMapIds = new MAP<Id,Id>();
for(Account acc: triggerNew){
if(acc.Customer_Segment__c!=null && acc.Customer_Segment__c=='Small Business' && acc.Account_Status__c!='Inactive' 
&& (triggerOldMap==null || (acc.ACV__c!=triggerOldMap.get(acc.Id).ACV__c &&  ((triggerOldMap.get(acc.Id).ACV__c<5000 && acc.ACV__c>=5000 && acc.ACV__c<=8000) || (acc.ACV__c<5000 && triggerOldMap.get(acc.Id).ACV__c>=5000 && triggerOldMap.get(acc.Id).ACV__c<=8000))))){
if(acc.ACV__c<5000){
accMAPIds.put(acc.Id,Label.Account_CSM_5k_Group_Name);
}else if(acc.ACV__c<=8000){
accMapIds.put(acc.Id,Label.Account_CSM_5k_to_8k_Group_Name);
}
}
}
Set<Id> onboardAccCase = new Set<Id>();
if(accMapIds!=null){
for(Case cas: [SELECT Id,AccountId FROM Case WHERE AccountId=:accMapIds.keySet() AND Case_Reason_dependent__c='Onboard' AND IsClosed=false]  ){
onboardAccCase.add(cas.AccountId);
}
}
AccountAssignmentAssistant assistant = new AccountAssignmentAssistant(accMAPIds,accMAPIds);
Map<Id, Id> newMapAssignments = assistant.newOwnerAssignments();
LIST<Account> updateAccount = new LIST<Account>();
if(newMapAssignments!=null){
for(Account acc: triggerNew){
if(newMapAssignments.containsKey(acc.Id) && !onboardAccCase.contains(acc.Id)){
updateAccount.add(new Account(CC_Rep__c = newMapAssignments.get(acc.Id), id=acc.Id));
}
}
if(updateAccount.size()>0){
update updateAccount;
update assistant.groupMembersToUpdate();
}
}
}catch (Exception ex){
batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.autoAssignCSMForSmallBusiness\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
}     
}
*/
    
    /*
public static void autoAssignCSMForSmallBusiness(List<Account> triggerNew, Map<Id,Account> oldMapAcc,String triggerType){
try{
if (memberId.size()==0)
{
for (Account_Assignment_Groups__c accountGroup: [Select User__c from Account_Assignment_Groups__c where Group_Name__c=:Label.Account_CSM_5k_to_8k_Group_Name])
{
memberId.add(accountGroup.User__c);
}
}

List<Account> accRecordsToUpdate = new List<Account>();
if (oldMapAcc == null)
{
accRecordsToUpdate = triggerNew;
}

else if (oldMapAcc != null)
{
for (Account accRecord : triggerNew)
{
if ((accRecord.Customer_Segment__c != oldMapAcc.get(accRecord.Id).Customer_Segment__c || accRecord.ACV__c != oldMapAcc.get(accRecord.Id).ACV__c || accRecord.Onboard_Status__c != oldMapAcc.get(accRecord.Id).Onboard_Status__c) && accRecord.Customer_Segment__c=='Small Business' && accRecord.Account_Status__c != 'InActive')
{
accRecordsToUpdate.add(accRecord);
}
}
}

MAP<Id,Id> accMapIds = new MAP<Id,Id>();
for(Account acc: accRecordsToUpdate)
{
if((acc.CC_Rep__c==null || (acc.CC_Rep__c != null && acc.CC_Rep__c == Label.Marketing_User)) && acc.Customer_Segment__c!=null && acc.Customer_Segment__c=='Small Business' && acc.Account_Status__c!='Inactive')
{
//if(acc.ACV__c< 5500)
if(acc.ACV__c< Integer.valueOf(Label.Account_CSM_5_5K))
{
accMAPIds.put(acc.Id,Label.Account_CSM_5k_Group_Name);
}

//acc.ACV__c <= 8000
else if(acc.ACV__c<=Integer.valueOf(Label.Account_CSM_8K))
{
accMapIds.put(acc.Id,Label.Account_CSM_5k_to_8k_Group_Name);
}
}

//acv is <5500
else if (acc.ACV__c<Integer.valueOf(Label.Account_CSM_5_5K) && acc.CC_Rep__c != Label.Marketing_User && acc.Customer_Segment__c!=null && acc.Customer_Segment__c=='Small Business' && acc.Account_Status__c!='Inactive')
{ 
accMAPIds.put(acc.Id,Label.Account_CSM_5k_Group_Name);
}

//acv is >=5500 and <8000
else if (acc.ACV__c>=Integer.valueOf(Label.Account_CSM_5_5K) && acc.ACV__c<Integer.valueOf(Label.Account_CSM_8K) && (acc.CC_Rep__c== null || !memberId.contains(acc.CC_Rep__c)) && acc.Customer_Segment__c!=null && acc.Customer_Segment__c=='Small Business' && acc.Account_Status__c!='Inactive')
{
accMapIds.put(acc.Id,Label.Account_CSM_5k_to_8k_Group_Name);
}
}

Set<Id> onboardAccCase = new Set<Id>();
if(accMapIds!=null && accMapIds.size()>0){
for(Case cas: [SELECT Id,AccountId FROM Case WHERE AccountId=:accMapIds.keySet() AND Case_Reason_dependent__c='Onboard' AND IsClosed=false]  ){
onboardAccCase.add(cas.AccountId);
}

AccountAssignmentAssistant assistant = new AccountAssignmentAssistant(accMAPIds,accMAPIds);
Map<Id, Id> newMapAssignments = assistant.newOwnerAssignments();
system.debug('newMapAssignments -' +newMapAssignments);
LIST<Account> updateAccount = new LIST<Account>();
if(newMapAssignments!=null){
for(Account acc: accRecordsToUpdate){
if(newMapAssignments.containsKey(acc.Id) && !onboardAccCase.contains(acc.Id) && triggerType=='TRIGGER'){
updateAccount.add(new Account(CC_Rep__c = newMapAssignments.get(acc.Id), id=acc.Id));
}

else if(newMapAssignments.containsKey(acc.Id) && onboardAccCase.contains(acc.Id) && triggerType=='BATCH'){
updateAccount.add(new Account(CC_Rep__c = newMapAssignments.get(acc.Id), id=acc.Id));
}
}
if(updateAccount.size()>0){
update updateAccount;
update assistant.groupMembersToUpdate();
}

}
}

}
catch (Exception ex)
{
batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.autoAssignCSMForSmallBusiness\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
Log.get().add(ex, 'AccountTriggerHandler.autoAssignCSMForSmallBusiness');
}     
}

    
    //BIRDEYE-109365-Account SB2 Enhancements - Sushant
    public static void autoAssignCSMForSmallBusiness(List<Account> triggerNew, Map<Id,Account> oldMapAcc)
    {
        try
        {
            if (memberId.size()==0)
            {
                for (Account_Assignment_Groups__c accountGroup: [Select User__c from Account_Assignment_Groups__c where Group_Name__c=:Label.Account_CSM_5k_to_8k_Group_Name and Active__c = 'True'])
                {
                    memberId.add(accountGroup.User__c);
                }
            }
            
            List<Account> accRecordsToUpdate = new List<Account>();
            
            for (Account accRecord : triggerNew)
            {
                if ((oldMapAcc == null || (oldMapAcc != null && (accRecord.Customer_Segment__c != oldMapAcc.get(accRecord.Id).Customer_Segment__c || accRecord.ACV__c != oldMapAcc.get(accRecord.Id).ACV__c || accRecord.Onboard_Status__c != oldMapAcc.get(accRecord.Id).Onboard_Status__c))) && accRecord.Customer_Segment__c=='Small Business' && accRecord.Account_Status__c != 'Inactive' && (accRecord.Onboard_Status__c =='In progress' || accRecord.Onboard_Status__c =='Implemented' || accRecord.Onboard_Status__c =='Could not onboard' || accRecord.Onboard_Status__c =='Self-onboarded' || accRecord.Onboard_Status__c =='Debooked - Held to Contract' || accRecord.Onboard_Status__c =='Implemented - Held to Contract' || accRecord.Onboard_Status__c =='Failed'))
                {
                    accRecordsToUpdate.add(accRecord);  
                }
            }
            
            MAP<Id,Id> accMapIds = new MAP<Id,Id>();
            
            for (Account acc: accRecordsToUpdate)
            {
                if (acc.ACV__c>=0 && acc.ACV__c<5500 && (acc.CC_Rep__c == null || memberId.contains(acc.CC_Rep__c)))
                {
                    accMAPIds.put(acc.Id,Label.Account_CSM_5k_Group_Name);  
                }
                //Deprecate as part of BIRDEYE-119183 - Sushant
                /*else if (acc.ACV__c>=5500 && acc.ACV__c<8000 && !memberId.contains(acc.CC_Rep__c)){
                    accMapIds.put(acc.Id,Label.Account_CSM_5k_to_8k_Group_Name);
                }
            }
            
            if(accMapIds!=null && accMapIds.size()>0)
            {
                AccountAssignmentAssistant assistant = new AccountAssignmentAssistant(accMAPIds,accMAPIds);
                Map<Id, Id> newMapAssignments = assistant.newOwnerAssignments();
                system.debug('newMapAssignments -' +newMapAssignments);
                LIST<Account> updateAccount = new LIST<Account>();
                if(newMapAssignments!=null)
                {
                    for(Account acc: accRecordsToUpdate)
                    {
                        if(newMapAssignments.containsKey(acc.Id))
                        {
                            updateAccount.add(new Account(CC_Rep__c = newMapAssignments.get(acc.Id), id=acc.Id));
                        }
                    }
                    
                    if(updateAccount.size()>0)
                    {
                        update updateAccount;
                        update assistant.groupMembersToUpdate();
                    }
                }
            }
        }
        catch (Exception ex)
        {
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.autoAssignCSMForSmallBusiness\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'AccountTriggerHandler.autoAssignCSMForSmallBusiness');
        }     
    }
    //BIRDEYE-109365-Account SB2 Enhancements - End
    
    @AuraEnabled
    public static void PopulateSocialinksOnAccounts(List<Account> lstAccounts){
        List<Account> accLinksToGets=new List<Account>();
        try {
            for(Account acc:lstAccounts){
                if(acc.accountNumber!=null &&(acc.Google_Invite__c==null||acc.Facebook_Invite__c==null||acc.Twitter_Invite__c==null||acc.LinkedIn_Invite__c==null||acc.Instagram_Invite__c==null)){
                    accLinksToGets.add(acc);
                }
            }
            if(!accLinksToGets.isEmpty() && !System.iSQueueable()){
                
                system.enqueueJob(new AccountSocialInviteGeneration(accLinksToGets));
                
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    /*
//// BIRDEYE-93008 -Attribution Process for Prospect Account Reassignment-Created from Lead=true
// provide Domain name from website
public String  convertWebsiteToDomain(String website){
String S1='';
If(website.containsIgnoreCase('https://WwW.')){
S1=website.removeStartIgnoreCase('https://www.');
System.debug('After removal S1 '+S1);
}
else if(website.containsIgnoreCase('http://www.')){
S1=website.removeStartIgnoreCase('http://www.');
System.debug('After removal S1--1> '+S1);   
}
else if(website.containsIgnoreCase('http://') ){
S1=website.removeStartIgnoreCase('http://');
System.debug('After removal S1-->1--->1 '+S1);   
}
else if(website.containsIgnoreCase('https://') ){
S1=website.removeStartIgnoreCase('https://');
System.debug('After removal S1-->1--->1 '+S1);   
}
else if(website.containsIgnoreCase('www.') ){
S1=website.removeStartIgnoreCase('www.');
System.debug('After removal S1-->1--->1 '+S1); 
}
else 
{
S1=website;
}        
String Finalstring=S1.substringbefore('/');
System.debug('Final String is'+Finalstring);
return Finalstring;
}
*/
    /*
    Name:Om Shankar
    Date:23-08-2021
    Userstory:BIRDEYE-93005
    Change:Before update/before insert
    Description: Lead Attribution
    */
    /*
    public  void LeadAttribution(List<account> newList,map<Id,Account> oldMap ){
        try{
            Map<Id,User> mapIdToUser;
            set<Id> setOfOwnerIds=new set<Id>();
            Map<id,Datetime> setaccountexitingaccount =new  Map<id,Datetime>();
            string roleName;
            for(Account acc:newList){
                if(acc.ownerId!=null && acc.Created_from_Lead__c==false && (oldMap==null || (oldMap!=null && acc.ownerId!=oldMap.get(acc.Id).ownerId))){
                    setOfOwnerIds.add(acc.ownerId);
                }
                //update
                //if(acc.Created_from_Lead__c ==true && oldmap != null && acc.Lead_Created_Date__c !=null && ((oldMap.get(acc.Id).Lead_Created_Date__c !=null && acc.Lead_Created_Date__c != oldMap.get(acc.Id).Lead_Created_Date__c) || (oldMap.get(acc.Id).Lead_Created_Date__c != acc.Lead_Created_Date__c ))){
                //setaccountexitingaccount.put(acc.id,acc.Lead_Created_Date__c);
                //}
            }
            if(!setOfOwnerIds.isEmpty()){
                mapIdToUser=new Map<Id,User> ([Select id,Name,Profile.Name,UserRole.Name from User where id IN :setOfOwnerIds]);
            }
            if(mapIdToUser!=null && !mapIdToUser.isEmpty()){
                for(Account acc:newList){
                    if(mapIdToUser.get(acc.ownerid)!= null && acc.isChannelAssigned__c ){ 
                        if( mapIdToUser.get(acc.ownerid).Userrole !=null){
                            if(mapIdToUser.get(acc.ownerId).UserRole.Name !=null){
                                roleName=mapIdToUser.get(acc.ownerId).UserRole.Name;
                              //BIRDEYE-107336 Start
                              if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-BDR') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-BDR'))){
                                    acc.Marketing_Channel__c = 'BDR Generated';
                                    acc.isChannelAssigned__c = false;                                       
                                }                                
                                else if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-AM') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-AM'))){
                                    acc.Marketing_Channel__c='AM Generated';
                                    acc.isChannelAssigned__c = false;                                       
                                }
                                else if(roleName!=null && accountRolesUsed!=null && ((accountRolesUsed.get('AccTrig-CSM') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-CSM'))) || (accountRolesUsed.get('AccTrig-Onboard') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-Onboard'))))){
                                    acc.Marketing_Channel__c='CSM Generated';
                                    acc.isChannelAssigned__c = false;                                       
                                }
                                
                                else if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-Sales') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-Sales'))){
                                    acc.Marketing_Channel__c='AE Generated';
                                    acc.isChannelAssigned__c = false;                                       
                                }
                                else{
                                    acc.Marketing_Channel__c= 'Other';                                                                          
                                }                                        
                                //BIRDEYE-107336 End
                                
                                //else if(roleName!=null && roleName.Contains('LDR')){
                                //acc.Marketing_Channel__c='LDR Generated';
                                //acc.Lead_Campaign__c='LDR_Generated';
                                //acc.Lead_Source__c ='Outbound Lead';
                                //}
                                //BIRDEYE-104501 -Lets remove this condition in total and lead attribution should NEVER BE null
                                
                                //else{
                                //acc.Marketing_Channel__c=null;
                                //acc.Lead_Campaign__c=null;
                                //acc.Lead_Source__c =null;                    
                                //}
                            }
                        }
                        //BIRDEYE-104501 -Lets remove this condition in total and lead attribution should NEVER BE null
                        // 93005 new change - Remove Null condition
                        //else{
                            //acc.Marketing_Channel__c=null;
                            //acc.Lead_Campaign__c=null;
                            //acc.Lead_Source__c =null;                    
                        //}
                    }
                }
            }
            
            // BIRDEYE-93008 -Attribution Process for Prospect Account Reassignment-Created from Lead=true 
            Map<Id,Boolean> taskmap = new Map<Id,Boolean>();
            Map<id,id> contactaccountmap =new map<id, id>();
            List<Task> tasklist =new List<task>();
            List<Account> Accountlisttoupdate =new List<Account>();
            set<id> accountids =new set<id>();
            set<Id> setOfOwnerIdsprospect=new set<Id>();
            set<string> Domainset = New set<string>();
            Map<Id,User> mapIdToUserlead;
            for(Account acc:newList){
                if(acc.ownerId!=null && (acc.type != null && acc.type == 'Prospect') && acc.Created_from_Lead__c==true && (oldMap!=null && acc.ownerId!=oldMap.get(acc.Id).ownerId)){
                    accountids.add(acc.id);
                    setOfOwnerIdsprospect.add(acc.ownerId);
                    Accountlisttoupdate.add(acc);
                    if(acc.Domain_Name__c != null){
                        //String domainsearch= '%'+ acc.Domain_Name__c +'%';
                        Domainset.add(acc.Domain_Name__c);
                    }
                }
                
            }
            if(setOfOwnerIdsprospect != null && setOfOwnerIdsprospect.size()>0){
                
                mapIdToUserlead=new Map<Id,User> ([Select id,Name,Profile.Name,UserRole.Name from User where id IN :setOfOwnerIdsprospect]);
                
            }
            if (accountids !=null && accountids.size()>0){
                list<opportunity> opplist =new list<opportunity>();
                Map<id,boolean> oppmap =new Map<id,boolean>();
                Map<string,id>  domainmap =new   Map<string,id>();
                
                Set<id> conset =new set<id>();
                List<account> acc2list =[Select id , (Select id,AccountId from contacts) from account where id in :accountids ];
                if(acc2list!= null && acc2list.size()>0){
                    for(account acc :acc2list){                        
                        
                        if(acc.contacts.size()>0){
                            for( contact con :acc.contacts){
                                contactaccountmap.put(con.id, con.AccountId);
                                
                            }
                        }
                    }
                }
                Set<String> systemUser = new Set<String>{'Marketing User', 'Integration User'};
                    if(accountids != null && accountids.size()>0){
                        tasklist =[Select id, createddate,whatid,WhoId from task where (whatid in :accountids OR whoid in:contactaccountmap.keySet()  ) And CreatedDate = LAST_N_DAYS:30 And Owner.Name NOT IN:systemUser];
                        system.debug('tasklist'+tasklist);             
                        if (tasklist != null && tasklist.size() >0 ){
                            for (Task ta :tasklist){
                                if(ta.whatid !=null ){
                                    taskmap.put(ta.whatid, true);
                                }
                                else if (ta.WhoId!= null){
                                    taskmap.put( contactaccountmap.get(ta.WhoId), true);
                                    
                                }
                                system.debug('Taskmap4'+taskmap);
                            }
                        }
                        
                        opplist =new list<opportunity>([Select id ,accountid from Opportunity  where (StageName != 'Closed Won'AND  StageName != 'Closed Lost' AND Stagename !='Dead')  AND accountid in : accountids   ]);
                        if(opplist != null && opplist.size()>0){
                            for(opportunity opp: opplist){
                                oppmap.put(opp.accountid,true);
                            }
                        }
                        
                        list<lead> leadlist = [Select id, Domain_name__c from lead where Domain_name__c in: Domainset and Open_Date__c = LAST_N_DAYS:30 and isconverted =false order by createddate desc];
                        system.debug('Leadlistdomain'+leadlist);
                        if(leadlist !=null && leadlist.size()>0){
                            for(lead le : leadlist){
                                // String websitedomainname=convertWebsiteToDomain(le.website);
                                domainmap.put(le.Domain_name__c,le.id);
                            }
                        }
                        
                        
                    }
                for(Account acc1 : Accountlisttoupdate){
                    if ((taskmap ==null || taskmap.get(acc1.Id) == null) &&(oppmap ==null || oppmap.get(acc1.Id)== null )){
                        //   system.debug('sahil43');
                        
                        
                        //matching lead 
                        if(domainmap !=null && domainmap.size()>0 && domainmap.containsKey(acc1.Domain_Name__c) ){
                            //Do not update Marketing Channel/Lead Campaign to match role (stays MKTGi)
                            //       system.debug('sahil53');
                        }
                        else {
                            // Update Marketing Channel/Lead Campaign to match owner role
                            //   system.debug('sahil63');
                            //    system.debug('mapIdToUserlead'+mapIdToUserlead);
                            if(mapIdToUserlead!=null && mapIdToUserlead.size()>0  ){
                                if(mapIdToUserlead.get(acc1.ownerid)!= null){
                                    if(mapIdToUserlead.get(acc1.ownerid).Userrole !=null){
                                        if(mapIdToUserlead.get(acc1.ownerId).UserRole.Name !=null){
                                            roleName=mapIdToUserlead.get(acc1.ownerId).UserRole.Name;
                                            if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-Sales') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-Sales'))){
                                                //acc1.Marketing_Channel__c='AE Generated';
                                                acc1.Lead_Campaign__c='AE_Generated';
                                                // acc1.Lead_Source__c ='Outbound Lead';
                                            }
                                            else if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-BDR') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-BDR'))){
                                                //acc1.Marketing_Channel__c='BDR Generated';
                                                acc1.Lead_Campaign__c='BDR_Generated';
                                                //  acc1.Lead_Source__c ='Outbound Lead';
                                            }
                                            else if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-AM') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-AM'))){
                                                //acc1.Marketing_Channel__c='AM Generated';
                                                acc1.Lead_Campaign__c='AM_Generated';
                                                //  acc1.Lead_Source__c ='Outbound Lead';
                                            }
                                            else if(roleName!=null && accountRolesUsed!=null && ((accountRolesUsed.get('AccTrig-CSM') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-CSM'))) || (accountRolesUsed.get('AccTrig-Onboard') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-Onboard'))))){
                                                //acc1.Marketing_Channel__c='CSM Generated';
                                                acc1.Lead_Campaign__c='CSM_Generated';
                                                //  acc1.Lead_Source__c ='Outbound Lead';
                                            }
                                        }
                                        //system.debug('Lead_Campaign__c'+acc1.Lead_Campaign__c);
                                        // system.debug('Lead_Campaign__c'+acc1.Marketing_Channel__c);
                                    }
                                }
                                
                            }
                        }
                    }
                }
            }
        }
        catch(exception e){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.leadattribution\n',e.getmessage()+'\n'+e.getStackTraceString() );
            Log.get().add(e, 'AccountTriggerHandler.LeadAttribution');
        }
    }*/
    //end 93008 
    
    /*
    Name:Om Shankar
    Date:01-03-2022
    Userstory:https://birdeye.atlassian.net/browse/BIRDEYE-95572
    Change:After insert
    Description:Freemium VA Team Case Creation  
    */
    
    //BIRDEYE-120530
/*    Public  static void CreateVATeamCases(List<Account> newList,Map<Id,Account> oldMap){
        List<Account> lstOfAccounts=new List<Account>();
        List<Case> listCases;
        try{
            for(Account accObj:newList){
                if(!vaCaseCreatedfor.contains(accObj.Id) && accObj.Account_Status__c!=null && accObj.Account_Status__c=='Freemium' && accObj.Account_Status__c!=oldMap.get(accObj.Id).Account_Status__c && accObj.Type!=null && accObj.Type=='Customer'){
                    lstOfAccounts.add(accObj);
                    vaCaseCreatedfor.add(accObj.Id);
                    
                }
            }
            if(!lstOfAccounts.isEmpty()){
                listCases = new List<Case>();
                for(Account acc : lstOfAccounts){
                    Case newCase=new case();
                    newCase.AccountId=acc.id;
                    newCase.Case_Reason_dependent__c='Task';
                    newCase.Modules__c='Settings';
                    newCase.Origin='System generated';
                    newCase.OwnerId=Master_Config__c.getInstance('FreemiumVACaseOwner')!=null?Master_Config__c.getInstance('FreemiumVACaseOwner').FieldValue__c:userinfo.getUserId();
                    newCase.Status='New';
                    newCase.Type='Support';
                    newCase.Subject='Please complete Setup for - '+acc.Name;
                    listCases.add(newCase);
                }
                if(listCases!=null && !listCases.isEmpty()){
                    insert listCases;
                }
            }
        }catch(exception e){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.CreateVATeamCases\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'AccountTriggerHandler.CreateVATeamCases');
        }
    }
    
    Public  static void CreateOnboardCases(List<Account> newList,Map<Id, Account> oldMap ){
        List<Account> lstOfAccounts=new List<Account>();
        List<Case> listCases;
        List<Account> lstAccountsToUpdate=new List<Account>();
        try{
            for(Account accObj:newList){
                if(!onboardcaseCreatedfor.contains(accObj.Id) && accObj.Account_Status__c!=null && accObj.Account_Status__c=='Freemium' && accObj.Type!=null && accObj.Type=='Customer' && accObj.Onboard_Rep__c!=null && accObj.Onboard_Rep__c!=oldMap.get(accObj.Id).Onboard_Rep__c && accObj.Onboard_Case_Created__c==false &&  accObj.Onboard_Status__c=='Scheduled' && accObj.Onboard_Status__c!=oldMap.get(accObj.Id).Onboard_Status__c){
                    lstOfAccounts.add(accObj);
                    onboardcaseCreatedfor.add(accObj.Id);
                }
            }
            if(!lstOfAccounts.isEmpty()){
                listCases = new List<Case>();
                for(Account acc : lstOfAccounts){
                    Case newCase=new case();
                    newCase.AccountId=acc.id;
                    newCase.Case_Reason_dependent__c='Onboard';
                    newCase.Modules__c='Free trial';
                    newCase.Origin='System generated';
                    
                    newCase.OwnerId=Master_Config__c.getInstance('FreemiumCaseOwner')!=null?Master_Config__c.getInstance('FreemiumCaseOwner').FieldValue__c:userinfo.getUserId();
                    newCase.Status='New';
                    newCase.Type='Support';
                    newCase.Subject='New Onboard - '+acc.Name+' - '+acc.Onboard_Scheduled_For__c;
                    newCase.Description=Label.Freemium_Onboard_Descriptions;
                    listCases.add(newCase);
                    Account tempAcc=new Account();
                    tempAcc.id=acc.Id;
                    tempAcc.Onboard_Case_Created__c=true;
                    lstAccountsToUpdate.add(tempAcc);
                }
                if(listCases!=null && !listCases.isEmpty()){
                    insert listCases;
                }
                if( !lstAccountsToUpdate.isEmpty()){
                    Update lstAccountsToUpdate;
                }
            }
        }catch(exception e){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.CreateOnboardCases\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'AccountTriggerHandler.CreateOnboardCases');
        }
    }

    Public static void ChildCalculation(List<Account> listAccount){
        Set<Id> accIdSet = new Set<id>();
        Set<String> billingType = new Set<String>{'Location Level Billing', 'Hybrid Level Billing'};
            if(listAccount != null && listAccount.size() >0){
                for(Account objAcc : listAccount){
                    if(objAcc.parentid != null){
                        accIdSet.add(objAcc.parentid);
                    }   
                }
            }
        /*
if( accIdSet.size() > 1 ){
ChildCalculationAccount objCCA = new ChildCalculationAccount();
objCCA.scheduleChildCalculationJob(accIdSet);
}
else{
        
        //ChildCalculationAccount.ChildCalculationProcess(accIdSet);            
        
        Map<id, Account> accMapToUpdate = new Map<id, Account >();
        List<Date> Acclist= new List<Date>();
        if (accIdSet != null && accIdSet.size()>0)
        {
                List <Account> lstAcctChildparent = [Select id,parentid,Child_Quantity_Count__c,of_Active_Child_Recurly_Accounts__c, Number_of_Children__c,of_Child_Integration_Not_Working__c,recordtype.name,billing_type__c,Min_Original_Contract_Start_from_Child__c,Min_of_Paid_Since_from_Child_Accounts__c, Quantity__c,Active_Subscription__c,Paid_Since__c,Integration_Status__c,Original_Contract_Start_Date__c, (Select id ,quantity__c,parentid,account_status__c,active_subscription__c,integration_status__c,recordtype.name,original_contract_start_date__c,of_active_recurly_accounts__c,accountnumber,paid_since__c from ChildAccounts where isDeleted = false ORDER BY original_contract_start_date__c ASC) from account  where  id IN :accIdSet];
            
            for (Account acc :lstAcctChildparent){
                integer count1 =0;
                integer count2 =0;
                Decimal Sum1 = 0;
                Decimal oldChildQuantityCount;
                date minDate =null;
                Date oldMinOriginalContractStartfromChild;
                Boolean Mindateboolean =true;
                List<Date> PaidsinceminiumList = new List<Date>();
                Date minPaidminDate =null;
                Date oldMinofPaidSincefromChildAccounts;
                Decimal Sum2Recurlychild =0;
                Decimal oldOfActiveChildRecurlyAccounts;
                for (account acc1 : acc.ChildAccounts ){
                    if(acc1.account_status__c == 'Active' && acc1.integration_status__c == 'Not Working'){
                        count1= count1 +1;
                    }
                    if ( (acc1.account_status__c == 'Active' &&  acc.recordtype.name =='Customer' && acc1.recordtype.name == 'Customer' ) || acc1.recordtype.name == 'Prospect'){
                        count2= count2 +1;   
                    }
                    if(acc1.active_subscription__c == true ){
                        if(acc1.Quantity__c !=null){
                            Sum1= Sum1 + acc1.Quantity__c;
                        }
                    }
                    if (Mindateboolean == true && acc1.account_status__c == 'Active' && acc1.original_contract_start_date__c !=null  && (acc.billing_type__c =='Hybrid Level Billing' ||acc.billing_type__c == 'Location Level Billing') ){
                        
                        minDate =acc1.original_contract_start_date__c;
                        Mindateboolean =false;
                    }
                    if(acc1.account_status__c == 'Active' && acc1.accountnumber != null && acc1.of_active_recurly_accounts__c !=null){
                        
                        Sum2Recurlychild= Sum2Recurlychild + acc1.of_active_recurly_accounts__c;
                        
                    }
                    // SELECT paid_since__c , parentid FROM Account WHERE isDeleted = false AND parent.billing_type__c IN ('Location Level Billing' , 'Hybrid Level Billing') AND paid_since__c != null AND account_status__c = 'Active' AND parentid != NULL ORDER BY Paid_Since__c ASC NULLS LAST LIMIT 1
                    if(acc1.account_status__c == 'Active' &&  (acc.billing_type__c =='Hybrid Level Billing' || acc.billing_type__c == 'Location Level Billing') && acc1.paid_since__c != null && acc1.parentid != NULL ) {
                        PaidsinceminiumList.add(acc1.paid_since__c);
                    }
                }
                if(PaidsinceminiumList !=null && PaidsinceminiumList.size()>0){                        
                    PaidsinceminiumList.sort();
                    minPaidminDate = PaidsinceminiumList.get(0);
                }
                oldChildQuantityCount = acc.Child_Quantity_Count__c;
                oldOfActiveChildRecurlyAccounts = acc.of_Child_Integration_Not_Working__c;
                oldMinOriginalContractStartfromChild = acc.Min_Original_Contract_Start_from_Child__c;
                oldMinofPaidSincefromChildAccounts = acc.Min_of_Paid_Since_from_Child_Accounts__c;
                
                acc.Min_of_Paid_Since_from_Child_Accounts__c=minPaidminDate;
                acc.Min_Original_Contract_Start_from_Child__c=minDate;
                acc.of_Child_Integration_Not_Working__c=count1;
                acc.Number_of_Children__c=count2;
                acc.Child_Quantity_Count__c=Sum1;
                acc.of_Active_Child_Recurly_Accounts__c =Sum2Recurlychild;
                
                if(acc.ParentId == null){
                    
                    if(billingType.contains(acc.Billing_Type__c)){
                        if(acc.Min_Original_Contract_Start_from_Child__c != oldMinOriginalContractStartfromChild){
                            acc.Original_Contract_Start_Date__c = acc.Min_Original_Contract_Start_from_Child__c != null ? ((acc.Original_Contract_Start_Date__c == null || acc.Min_Original_Contract_Start_from_Child__c < acc.Original_Contract_Start_Date__c) ? acc.Min_Original_Contract_Start_from_Child__c : acc.Original_Contract_Start_Date__c) : acc.Original_Contract_Start_Date__c;
                        }
                        if(acc.Min_of_Paid_Since_from_Child_Accounts__c != oldMinofPaidSincefromChildAccounts){
                            acc.Paid_Since__c = acc.Min_Original_Contract_Start_from_Child__c != null ? ((acc.Paid_Since__c == null || acc.Min_of_Paid_Since_from_Child_Accounts__c < acc.Paid_Since__c) ? acc.Min_of_Paid_Since_from_Child_Accounts__c : acc.Paid_Since__c) : acc.Paid_Since__c;
                        }
                    }
                    
                    if(acc.Child_Quantity_Count__c != oldChildQuantityCount){
                        acc.Quantity__c = acc.Active_Subscription__c == true ? ((acc.Quantity__c != null ?acc.Quantity__c:0)+ acc.Child_Quantity_Count__c) : acc.Quantity__c;
                    }
                    if(acc.of_Child_Integration_Not_Working__c != oldOfActiveChildRecurlyAccounts && 
                       acc.of_Child_Integration_Not_Working__c==0 && (acc.Integration_Status__c == 'Not Working' || acc.Integration_Status__c == null || acc.Integration_Status__c == '')){
                           acc.Integration_Status__c = 'Working';
                       }
                }                
                accMapToUpdate.put(acc.id, acc);                
            }
            
            try{
                if(accMapToUpdate !=null && accMapToUpdate.size()>0){
                    update accMapToUpdate.values();
                }
                
            }catch(DmlException de){
                System.debug(de);
            }
        }          
        /*}/* End of else
        
        
    }/* End of method
    
    public void updateRecordType(List<Account> newList,Map<Id, Account> oldMap)
    {
        try
        {
            for (Account acc : newList)
            {
                if (acc.Type == 'Prospect' && acc.RecordTypeId != Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId() && (oldMap==null || (oldMap!=null && acc.Type  != oldMap.get(acc.Id).Type)))
                {
                    acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId(); 
                }
                
                else if (acc.Type == 'Customer' && acc.RecordTypeId != Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId() && (oldMap==null || (oldMap!=null && acc.Type  != oldMap.get(acc.Id).Type)))
                {
                    acc.RecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
                }
            }
        }catch(exception e){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.updateRecordType\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'AccountTriggerHandler.updateRecordType');
        }
    }
    
    
    // Method will update Assigned Date, First Call Date, Total Call Count if new owner is assigned
    public static void updateActivityFields(List<Account> newVersions, List<Account> oldVersions){
        Integer i=0;
        for(i = 0 ; i < newVersions.size() ; i++){
            if( (!String.isBlank(newVersions[i].Type)) && newVersions[i].Type.equals('Prospect') && (oldVersions == null || (newVersions[i].OwnerId != oldVersions[i].OwnerId))){
                newVersions[i].Assigned_Date__c = System.today();
                newVersions[i].First_Call_Date__c = null;
                newVersions[i].Total_Call_Count__c = null;
            }
        }
    }
    
    // Method will update Populate Domain Name When Website is Changing
    // BIRDEYE-105946
    public static void updateDomainName(List<Account> newAccount, map<Id,Account> mapOldAccount){
        List<Account> accToUpdate = new List<Account>();
        String domainName;
        try{
            for(Account acc : newAccount){
                if( (acc.Website != null && trigger.IsInsert) || ( trigger.IsUpdate && acc.Website != mapOldAccount.get(acc.id).Website)){
                    accToUpdate.add(acc);
                }
            }
            if(accToUpdate.size() > 0){
                for(Account acc : accToUpdate){
                    domainName = acc.Website != null ? acc.Website : '';
                    if(domainName.contains('http://'))
                        domainName = domainName.replace( 'http://', '');
                    if(domainName.contains('https://'))
                        domainName = domainName.replace('https://', '');
                    if(domainName.contains('www.') )
                        domainName = domainName.replace( 'www.', '');
                    if(domainName.contains('/')){
                        List<String> parts = domainName.split('/');
                        domainName =  parts[0];
                    }
                    acc.Domain_Name__c = domainName;
                }                
            }
        }catch(exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.updateDomainName\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'AccountTriggerHandler.updateDomainName');
        }
    }
    
    // Method will Update Previous MRR and MRR Update Date, BIRDEYE-111014
    public static void updatePreviousMRRAndDate(List<Account> newAccount, map<Id,Account> mapOldAccount){
        try{
            for(Account acc : newAccount){
                if(acc.Type == 'Customer' && (trigger.IsInsert || (trigger.IsUpdate && acc.MRR__c != mapOldAccount.get(acc.id).MRR__c))){
                    acc.MRR_Change_Date__c = System.today();
                    acc.Previous_MRR__c = mapOldAccount != null? mapOldAccount.get(acc.id).MRR__c : null;
                }
            }
        }catch(exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.updatePreviousMRRAndDate\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'AccountTriggerHandler.updatePreviousMRRAndDate');
        }
    }
    public void updateCalConnectCounter(List<Account> newAccounts, map<Id,Account> mapOldAccount){
        try{
            for(Account acc : newAccounts){
                if((acc.All_Contact_Call_Counters__c != mapOldAccount.get(acc.Id).All_Contact_Call_Counters__c) ||
                   (acc.Account_Call_Connect_Counter__c !=mapOldAccount.get(acc.Id).Account_Call_Connect_Counter__c)){
                       acc.All_Contact_Call_Counters__c = acc.All_Contact_Call_Counters__c == null ? 0 :acc.All_Contact_Call_Counters__c;
                       acc.Account_Call_Connect_Counter__c = acc.Account_Call_Connect_Counter__c == null ? 0 : acc.Account_Call_Connect_Counter__c;
                       acc.Call_Connect_Counter__c = acc.All_Contact_Call_Counters__c + acc.Account_Call_Connect_Counter__c;
                       
                   }
            }
        }catch(exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.updateCalConnectCounter\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'AccountTriggerHandler.updateCalConnectCounter');
        }
    }
    
    //BIRDEYE-111596
    // Update Area Code WF move To Code
    public static void updateAreaCode(List<Account> newAccounts,Map<Id,Account> mapOldAccount){
        String areaCode;
        try{
            for(Account acc : newAccounts){
                if((Trigger.IsInsert && acc.Phone != null ) || (Trigger.IsUpdate && acc.Phone != mapOldAccount.get(acc.Id).Phone)){
                    areaCode = acc.Phone != null ? acc.Phone : '';
                    if(areaCode.contains(')'))
                        areaCode = areaCode.replace( ')', '');
                    if(areaCode.contains('('))
                        areaCode = areaCode.replace('(', '');
                    if(areaCode.contains(' ') )
                        areaCode = areaCode.replace( ' ', '');
                    if(areaCode.contains('-'))
                        areaCode = areaCode.replace( '-', '');
                    if(areaCode.contains('+'))
                        areaCode = areaCode.replace( '+', '');                    
                    
                    acc.Area_Code__c = areaCode.mid(0, 3);
                }
            }
        }catch(exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.updateDomainName\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'AccountTriggerHandler.updateAreaCode');
        }
    }
    
    public void updateWelComeEmailFlag(List<Account> accList,Map<Id,Account> oldAccounts){
        for(Account acc:accList){ 
            if(((oldAccounts != null && acc.Onboard_Rescheduled_For__c  != oldAccounts.get(acc.Id).Onboard_Rescheduled_For__c) || oldAccounts == null) && acc.Segment__c == 'Small Business' && acc.Account_Status__c =='Active' && acc.Onboard_Status__c != 'Implemented'){
                acc.Send_On_board_Scheduled_Email__c =true;
            }
        }
    }
    
    //BIRDEYE-101366
    //Method will update Opportunity Business Type Update
    /*   public static void updateOppBusinessType(List<Account> accList,Map<Id,Account> oldAccounts){
Set<String> setOfUpsellType = new Set<String>{'Upsell Location', 'Upsell Multiple'};
Set<Id> accIdSet = new Set<Id>();
List<Opportunity> oppDataToUpdate = new List<Opportunity>();
try{
Id devRecordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
for(Account acc: accList){
if(acc.Business_Type__c =='Single Location' && acc.RecordTypeId == devRecordTypeId && 
(trigger.isInsert || (Trigger.IsUpdate && 
( acc.Business_Type__c != oldAccounts.get(acc.Id).Business_Type__c || acc.RecordTypeId != oldAccounts.get(acc.Id).RecordTypeId)))){
accIdSet.add(acc.Id);
}
}
if(accIdSet.size() > 0){
System.debug('accIdSet : '+accIdSet);
List<Opportunity> oppData = [Select Id, Name From Opportunity Where AccountId In: accIdSet and Docusign_Status__c = 'Completed' and Type = 'Existing Business' and Upsell_Type__c in: setOfUpsellType];
System.debug('oppData : '+oppData);
if(oppData.size() > 0){
for(Opportunity opp: oppData){
opp.Business_Type__c = 'Multiple location';
oppDataToUpdate.add(opp);
}
}

if(oppDataToUpdate.size() > 0)
update oppDataToUpdate;
}
}catch(exception ex){
System.debug('Exception msg : '+ex.getmessage());
}

    }  *
    //Added as part of BIRDEYE-112037
    public void updateHealthScoreOnUpdate(List<Account> accList,Map<Id,Account> oldAccounts){
        try{//Update HealthScore and HealthPlan
            for(Account acc:accList){
                System.debug('HealthScore earlier: ' + acc.HealthScore__c);
                if(acc.Health_Score_Reporting__c != oldAccounts.get(acc.Id).Health_Score_Reporting__c ||
                   acc.Auto_Renew__c != oldAccounts.get(acc.Id).Auto_Renew__c ||
                   acc.Onboard_Status__c != oldAccounts.get(acc.Id).Onboard_Status__c ||
                   acc.Last_Customer_Activity_Mobile__c != oldAccounts.get(acc.Id).Last_Customer_Activity_Mobile__c ||
                   acc.Latest_Log_In_Time__c != oldAccounts.get(acc.Id).Latest_Log_In_Time__c ||
                   acc.OpenChargeback__c != oldAccounts.get(acc.Id).OpenChargeback__c ||
                   acc.Total_Past_Due__c != oldAccounts.get(acc.Id).Total_Past_Due__c ||
                   acc.Quantity__c != oldAccounts.get(acc.Id).Quantity__c ||
                   acc.Active_locations_in_Dashboard__c != oldAccounts.get(acc.Id).Active_locations_in_Dashboard__c
                  ){
                      acc.HealthScore__c = 0;
                      acc.HealthScorePlan__c = '';
                      Long locationsPercentage = 0;
                      if(acc.Customer_Segment__c == 'Channel' && acc.Active_locations_in_Dashboard__c != NULL && acc.Quantity__c != NULL && acc.Quantity__c > 0){
                          Decimal locationDecimal = (Decimal)acc.Active_locations_in_Dashboard__c/acc.Quantity__c * 100.0;
                          locationsPercentage = locationDecimal.round();
                      }
                      String strlastLogin ='';
                      DateTime lastLoginDt;
                      if(acc.Last_Customer_Activity_Mobile__c != NULL && acc.Latest_Log_In_Time__c != NULL){
                          lastLoginDt = acc.Last_Customer_Activity_Mobile__c < acc.Latest_Log_In_Time__c ? acc.Latest_Log_In_Time__c: acc.Last_Customer_Activity_Mobile__c;
                      }
                      if(acc.Last_Customer_Activity_Mobile__c == NULL && acc.Latest_Log_In_Time__c != NULL)lastLoginDt = acc.Latest_Log_In_Time__c;
                      if(acc.Last_Customer_Activity_Mobile__c != NULL && acc.Latest_Log_In_Time__c == NULL)lastLoginDt = acc.Last_Customer_Activity_Mobile__c;
                      if(lastLoginDt != NULL)strlastLogin = lastLoginDt.format('M/d/yyyy');
                      
                      String pastDue = acc.Total_Past_Due__c > 0 ?'Yes':'No';
                      String stAutoRenewal = acc.Auto_Renew__c == true ?'Yes':'No';
                      String stOnboardStatus = String.isNotEmpty(acc.Onboard_Status__c) ? acc.Onboard_Status__c:'';
                      String stOpenChargeBack = acc.OpenChargeback__c == true ?'Yes':'No';
                      Integer stAdoptionScore = acc.Health_Score_Reporting__c == NULL ? 0: Integer.valueOf(acc.Health_Score_Reporting__c);
                      //Integer stActiveLocations = acc.Active_locations_in_Dashboard__c == NULL ? 0: Integer.valueOf(acc.Active_locations_in_Dashboard__c);
                      
                      if(acc.Health_Score_Reporting__c != NULL && acc.Health_Score_Reporting__c >= 70 && acc.Customer_Segment__c != 'Channel'){
                          acc.HealthScore__c =acc.HealthScore__c + 35;
                      }
                      if(acc.Auto_Renew__c == true){
                          acc.HealthScore__c =acc.HealthScore__c + 20;
                      }
                      if(acc.Onboard_Status__c == 'Implemented'){
                          acc.HealthScore__c =acc.HealthScore__c + 15;
                      }
                      if((acc.Last_Customer_Activity_Mobile__c != NULL && acc.Last_Customer_Activity_Mobile__c > datetime.now().addDays(-60)) || (acc.Latest_Log_In_Time__c != NULL &&
                                                                                                                                                  acc.Latest_Log_In_Time__c > datetime.now().addDays(-60))){//Mobile Login - Last_Customer_Activity_Mobile__c   Web Login Latest_Log_In_Time__c
                                                                                                                                                      acc.HealthScore__c =acc.HealthScore__c + 15;
                                                                                                                                                  }
                      if((acc.Total_Past_Due__c == NULL || acc.Total_Past_Due__c <= 0) && acc.OpenChargeback__c == false){
                          acc.HealthScore__c =acc.HealthScore__c + 15;
                      }
                      /*if((acc.Customer_Segment__c == 'Channel' && acc.Quantity__c != NULL && acc.Quantity__c > 0 && (acc.Quantity__c*70*0.01) >= acc.Active_locations_in_Dashboard__c) ||
(acc.Active_locations_in_Dashboard__c == NULL && acc.Quantity__c != NULL)){//Purchased Locations - Quantity__c Active locations - Active_locations_in_Dashboard__c
acc.HealthScore__c =acc.HealthScore__c + 35;    
}*
                      if((acc.Customer_Segment__c == 'Channel' && acc.Active_locations_in_Dashboard__c != NULL && acc.Quantity__c != NULL && acc.Quantity__c > 0 && (acc.Active_locations_in_Dashboard__c/acc.Quantity__c)*100 >= 70)){//Purchased Locations - Quantity__c Active locations - Active_locations_in_Dashboard__c
                          acc.HealthScore__c =acc.HealthScore__c + 35;
                      }
                      acc.HealthScorePlan__c ='<ul>';
                      if(acc.Customer_Segment__c != 'Channel'){acc.HealthScorePlan__c =acc.HealthScorePlan__c + '<li>Adoption Score: '+stAdoptionScore+'%</li>';}
                      if(acc.Customer_Segment__c == 'Channel'){acc.HealthScorePlan__c =acc.HealthScorePlan__c + '<li>Active locations: '+locationsPercentage+'%</li>';}
                      acc.HealthScorePlan__c =acc.HealthScorePlan__c + '<li>Auto-Renewal: '+stAutoRenewal+'</li>'; 
                      acc.HealthScorePlan__c =acc.HealthScorePlan__c + '<li>Onboarding Status: '+stOnboardStatus+'</li>'; 
                      acc.HealthScorePlan__c =acc.HealthScorePlan__c + '<li>Last Login: '+strlastLogin+'\n';
                      acc.HealthScorePlan__c =acc.HealthScorePlan__c + '<li>Open Chargeback: '+stOpenChargeBack+'</li>'; 
                      acc.HealthScorePlan__c =acc.HealthScorePlan__c + '<li>Past Due: '+pastDue+'</li>'; 
                      acc.HealthScorePlan__c =acc.HealthScorePlan__c + '</ul>';
                  }
                //BIRDEYE-113867- Adding Account Score Change
                if ( UserInfo.getUserId()==Label.Integration_User  && acc.Account_Score__c !=null &&  oldAccounts.get(acc.Id).Account_Score__c >0 && oldAccounts.get(acc.Id).Account_Score__c >=acc.Account_Score__c){
                    acc.Account_Score__c =oldAccounts.get(acc.Id).Account_Score__c;
                }
            }
        }                     
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.updateHealthScoreOnUpdate\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'AccountTriggerHandler.updateHealthScoreOnUpdate');
            System.debug(ex.getmessage());
        }
    }
    //BIRDEYE-113621 before update
    public static void nextQBRUpdate(List<Account> newAccounts,Map<Id,Account> mapOldAccount){
        try{
            for(Account acc : newAccounts){
                if(mapOldAccount != null && 
                   (acc.ACV__c != mapOldAccount.get(acc.Id).ACV__c || (acc.Onboard_Status__c != mapOldAccount.get(acc.Id).Onboard_Status__c && acc.Onboard_Status__c == 'Implemented')) &&  acc.ACV__c <= 8000 && acc.ACV__c >= 5500
                   && acc.Customer_Segment__c == 'Small Business' && acc.Account_Status__c == 'Active' && acc.Type == 'Customer' && acc.Next_QBR_Date__c == NULL){
                       acc.Next_QBR_Date__c = acc.Current_Contract_Start_Date__c.adddays(90);
                   }
                if(mapOldAccount != null && acc.ACV__c != mapOldAccount.get(acc.Id).ACV__c &&  (acc.ACV__c > 8000 || acc.ACV__c < 5500) && acc.Customer_Segment__c == 'Small Business' && acc.Account_Status__c == 'Active' && acc.Type == 'Customer'){
                    acc.Next_QBR_Date__c = NULL;// updating to null if ACV falls out of range.
                }
            }
        }catch(exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.nextQBRUpdate\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'AccountTriggerHandler.nextQBRUpdate');
        }
    }
    public static void ABNnumbercondition(List<Account> newAccounts,Map<Id,Account> mapOldAccount){
        String userId = UserInfo.getUserId();
        if (!(userId==Label.Marketing_User || userId==Label.Integration_User)){
        for (Account obj : newAccounts) {
            string myABNnumber ='';
            if((mapOldAccount.get(obj.id).ABN_NZBN_VAT_Number__c !=null || mapOldAccount.get(obj.id).BillingCountry!= obj.BillingCountry) && obj.ABN_NZBN_VAT_Number__c ==null){
               if (obj.BillingCountry=='Australia'){
                    obj.ABN_NZBN_VAT_Number__c.addError('ABN number is Required');  
                   }
                 else if (obj.BillingCountry=='New Zealand'){
                     obj.ABN_NZBN_VAT_Number__c.addError('NZBN number is Required');    
                         }
            }
            if(obj.ABN_NZBN_VAT_Number__c !=null &&( mapOldAccount.get(obj.id).ABN_NZBN_VAT_Number__c ==null || mapOldAccount.get(obj.id).ABN_NZBN_VAT_Number__c!=obj.ABN_NZBN_VAT_Number__c || mapOldAccount.get(obj.id).BillingCountry!= obj.BillingCountry)){
            if(obj.ABN_NZBN_VAT_Number__c !=null) {  
                myABNnumber= obj.ABN_NZBN_VAT_Number__c.replaceAll('\\s+', '');
            }
            
            if (obj.ABN_NZBN_VAT_Number__c != null && !myABNnumber.isNumeric()) {
                 if (obj.BillingCountry=='United Kingdom'){
                     obj.ABN_NZBN_VAT_Number__c.addError('VAT number must contain only numbers');
                 }
                else if (obj.BillingCountry=='Australia'){
                  obj.ABN_NZBN_VAT_Number__c.addError('ABN number must contain only numbers');  
                }
                else if (obj.BillingCountry=='New Zealand'){
                     obj.ABN_NZBN_VAT_Number__c.addError('NZBN number must contain only numbers');    
                         }
                
            }
            else if (obj.ABN_NZBN_VAT_Number__c != null && myABNnumber.isNumeric()){
                if (obj.BillingCountry=='United Kingdom'){
                    if (myABNnumber.length() !=9){
                        obj.ABN_NZBN_VAT_Number__c.addError('VAT number must be 9 digit numbers');
                    }
                    else {
                        obj.ABN_NZBN_VAT_Number__c =myABNnumber;
                    }
                    
                    
                }
                else if (obj.BillingCountry=='Australia'){
                    if (myABNnumber.length() !=11){
                        obj.ABN_NZBN_VAT_Number__c.addError('ABN number must be 11 digit number');   
                        
                    }
                    else {
                        String ABNCOdeformat = myABNnumber.substring(0,2) + ' ' + myABNnumber.substring(2,5) + ' ' + myABNnumber.substring(5,8) + ' ' + myABNnumber.substring(8,11);
                        obj.ABN_NZBN_VAT_Number__c =ABNCOdeformat;
                    }
                    
                }
                else if (obj.BillingCountry=='New Zealand'){
                    if (myABNnumber.length() !=13){
                        obj.ABN_NZBN_VAT_Number__c.addError('NZBN number must be 13 digit number');
                        
                    }  
                    else {
                        obj.ABN_NZBN_VAT_Number__c =myABNnumber;
                    }
                }
            }
        }
    }
}
    }
    
    public static void updateDowngradedAccounts (List<Account> newAccounts, Map<Id,Account> mapOldAccount)
    {
        try
        {
            for (Account acc : newAccounts)
            {
                //BIRDEYE-119905 - Update Downgrade Reason & Downgrade description to Blank when Engagement status is updated from Downgrade to New
                if ((mapOldAccount== null || (mapOldAccount != null && acc.Engagement_Status__c != mapOldAccount.get(acc.Id).Engagement_Status__c && mapOldAccount.get(acc.Id).Engagement_Status__c == 'Downgrade')) && (acc.Engagement_Status__c == 'New' || acc.Engagement_Status__c == 'Working'))
                {
                    acc.Downgrade_Reason__c='';
                    acc.Downgrade_Description__c=''; 
                }
                //BIRDEYE-119507 - Update “Last Downgraded by" on Account records
                if ((mapOldAccount == null || (mapOldAccount != null && acc.Engagement_Status__c != mapOldAccount.get(acc.Id).Engagement_Status__c)) && acc.Engagement_Status__c == 'Downgrade')
                {
                    acc.Last_Downgraded_By__c =  acc.Last_Downgraded_By__c !=UserInfo.getUserId()? UserInfo.getUserId() : acc.Last_Downgraded_By__c;
                }
            }
            
        } catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler.updateDowngradedAccounts\n', ex.getmessage() + '\n' + ex.getStackTraceString());
            Log.get().add(ex, 'AccountTriggerHandler.updateDowngradedAccounts');
            System.debug(ex.getmessage());
        }
    }*/
    
    public static void testDummyCode(){
        integer i=0;
        i++;
    }
}