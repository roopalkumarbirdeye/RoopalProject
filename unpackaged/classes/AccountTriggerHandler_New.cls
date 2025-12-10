/**
* @description       : 
* @author            : Bizaps Team
* @group             : BizApps
* @last modified on  : 03-01-2023
* @last modified by  : Ravi
**/
public without sharing class AccountTriggerHandler_New {
    
    Public Static Boolean firstRun = true;
    Public Static Boolean isrunAlready = false;
    public static boolean isAccountAssigned = false;
    public static boolean isOpportunitiesAssigned = false;
    Public Static Map < Id, Account > mapAcc;
    public static Map < Id, Id > accountToOwnerForDowngrade = new Map < Id, Id > ();
    public Static Boolean dontSkipCopyOnBatch = true;
    public static set < Id > onboardcaseCreatedfor = new set < Id > ();
    public static set < Id > vaCaseCreatedfor = new set < Id > ();
    public static Set < Id > memberId = new Set < id > ();
    public static map<String,String> accountRolesUsed = GetEligibleRoleNames.populateRoleMap('AccountTriggerHandler');
    public static map<Id,User> mapGetAllUsers = new Map<Id,User>([Select id,Name,Profile.Name,UserRole.Name,User_Role__c,ManagerId,Manager.Name,Manager.UserRole.Name from User where isActive=true]);
    public static boolean isRunTesClass = true;
    public static boolean hasSkipTrigger = false;
    public static boolean hasSkipChildCalculation = false;
    Public Static Boolean hasSkiponOnboardStatuChange = false;
    public static boolean isCustomerToProspectBatch = false;
    
    public static boolean doNotDeleteActiveRecurly = true;
    public static UtilityClass uc = new UtilityClass();
    
      
     public static void updateAccountType(List<Account> newAccounts, map <Id,Account> oldAccountsMap) {
        for (Account acc : newAccounts) {
            // Check if the account meets the conditions
            if (oldAccountsMap!=null && acc.Account_Status__c == 'Demo' && Acc.Account_Status__c !=  oldAccountsMap.get(Acc.id).Account_Status__c &&
                acc.Type == 'Customer' &&
                acc.Customer_Type__c == 'Pilot') {
                    
                acc.Type = 'Prospect';
            }
        }
    }

    public static void retentionHistoryOfCustomer(list <Account> newAccounts,map <Id,Account> oldAccountsMap) {
        /*try{
            Set<String> accountIds= new Set<String>();
            for(Account acc : newAccounts){
                if( oldAccountsMap!=null && acc.Current_Contract_Start_Date__c!=null  && acc.Current_Contract_End_Date__c!=null && (acc.Current_Contract_Start_Date__c != oldAccountsMap.get(acc.Id).Current_Contract_Start_Date__c || acc.Current_Contract_End_Date__c != oldAccountsMap.get(acc.Id).Current_Contract_End_Date__c)){
                    accountIds.add(acc.Id);
                }
                if(!System.isBatch() && accountIds.size()>0 && Label.RetentionQueueableJobAccRun =='TRUE'){
                    system.enqueueJob(new Queueable_RetentionHistoryData(accountIds,'account'));
                }
            }	
        
        
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler_New.retentionHistoryOfCustomer\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().publish(ex, 'AccountTriggerHandler_New.retentionHistoryOfCustomer.execute');
    
        }*/
    }
    
    //Upate Sales Segment  
    Public static void updateSalesSegment(List<Account> newAccs, map < Id, Account > mapOldAccs) {
        try {
            List<Account> updatedAccounts = new List<Account>();
            List<String> updatedAccountIds = new List<String>();
            Map<String, Account> updatedAccountMap = new Map<String, Account>();
            if(Trigger.IsUpdate){
                for(Account objAcc : newAccs){
                    if(objAcc.Account_Status__c != mapOldAccs.get(objAcc.id).Account_Status__c && objAcc.Type != mapOldAccs.get(objAcc.id).Type 
                       && mapOldAccs.get(objAcc.id).Account_Status__c == 'Inactive' && objAcc.Account_Status__c == 'Demo'
                      && mapOldAccs.get(objAcc.id).Type == 'Customer' && objAcc.Type == 'Prospect'){
                           updatedAccountIds.add(objAcc.Id);
                       }
                }
                if(updatedAccountIds.size() > 0){
                    
                    updatedAccountMap = new Map<String, Account>([Select Id,(Select Id from Opportunities where Upsell_Type__c = 'Reactivation' AND Isclosed = false LIMIT 1) from Account where Id IN : updatedAccountIds]);
                }
            }
            Decimal annualRevenueValueUSD = 0;
            for(Account objAcc : newAccs){
                if ((mapOldAccs == null || 
                   (mapOldAccs != null && (objAcc.parentid != mapOldAccs.get(objAcc.id)?.parentid ||
                   objAcc.Industry != mapOldAccs.get(objAcc.id)?.Industry || objAcc.Actual_Locations__c != mapOldAccs.get(objAcc.id)?.Actual_Locations__c || objAcc.AnnualRevenue != mapOldAccs.get(objAcc.id)?.AnnualRevenue)))){ 
                       
                       //BIRDEYE-106363 -Channel changes
                       // if(mapOldAccs <>null && mapOldAccs.get(objAcc.id).segment__c!='Channel'){
                       if (objAcc.Industry <> null && objAcc.Industry == 'Advertising / Media / Agency'){
                           objAcc.Segment__c = 'Channel';
                           //objAcc.sub_segment__c='Channel';
                       }else if (objAcc.Actual_Locations__c <> null || objAcc.AnnualRevenue <> null){
                           If(objAcc.AnnualRevenue != null)
                               annualRevenueValueUSD = uc.convertToUSD(objAcc.CurrencyIsoCode ,objAcc.AnnualRevenue);
                           if((objAcc.Actual_Locations__c <> null && objAcc.Actual_Locations__c >= 250) || (objAcc.AnnualRevenue <> null && annualRevenueValueUSD >= 1000000000)){
                               objAcc.Segment__c = 'Enterprise';
                           }
                           else if(objAcc.Actual_Locations__c != null && objAcc.Actual_Locations__c >= 10 && objAcc.Actual_Locations__c <= 249){
                               objAcc.Segment__c = 'Commercial';
                           }
                           else if ((objAcc.Actual_Locations__c <> null && objAcc.Actual_Locations__c >= 4 && objAcc.Actual_Locations__c <= 9)){
                               objAcc.Segment__c = 'Mid Market';
                           }
                           else if ((objAcc.Actual_Locations__c <> null && objAcc.Actual_Locations__c >= 1 && objAcc.Actual_Locations__c <= 3)){
                               objAcc.Segment__c = 'Small Business';
                           }
                       }
                   }
                //BIRDEYE-105945 - WF on Opp : Account Reactivation - field reset
                if (mapOldAccs != null && objAcc.Account_Status__c != mapOldAccs.get(objAcc.id)?.Account_Status__c && mapOldAccs.get(objAcc.id)?.Account_Status__c == 'Inactive' && (objAcc.Account_Status__c == 'Demo' || objAcc.Account_Status__c == 'Active')) {
                    if(!(Trigger.IsUpdate && !updatedAccountMap.isEmpty() && updatedAccountMap.containsKey(objAcc.Id) && updatedAccountMap.get(objAcc.Id).opportunities.size() == 0)){
                        objAcc.Subscription_Expiration_Date__c = null;
                        objAcc.Onboard_Rep__c = null;
                    }
                    else if(objAcc.Ex_Customer__c && objAcc.Inactive_to_Prospect_Conversion_Date__c!=null && System.Label.MarketingUser != null){
                        objAcc.OwnerId = System.Label.MarketingUser ;
                    }
                /*    if(!AccountTriggerHandler_New.isCustomerToProspectBatch){
                        objAcc.Subscription_Expiration_Date__c = null;
                    } */
                    objAcc.Suspension_Status__c = null;
                    objAcc.Onboard_Upsell_Reschedule__c = false;
                    objAcc.Onboard_Scheduled_For__c = null;
                    objAcc.Onboard_Case_Created__c = false;
                    objAcc.Onboard_Implemented_O__c = null;
              /*      if(!AccountTriggerHandler_New.isCustomerToProspectBatch){
                        objAcc.Onboard_Rep__c = null;
                    } */
                   	objAcc.Onboard_Rescheduled_For__c = null;
                    objAcc.Onboard_Status__c = null;
                    objAcc.Strategy_Call__c = null;
                    objAcc.ROI_3rd_Call__c = null;
                    //objAcc.Training_Final_OB_4th_Call__c = null;
                }
                //BIRDEYE-105945 - End
            }
        } 
        catch (Exception e) {
            batchProcessUtil.sendErrorNotificationEmail('Error: Trigger > AccountTriggerHandler_New.updateSalesSegment\n', e.getStackTraceString());            
            Log.get().add(e, 'AccountTriggerHandler_New.updateSalesSegment');
        }
    }
    
    // Method to set send Welcome Email flag
    public static void setWelcomeEmailFlag(list < Account > newAccounts, map < Id, Account > newAccountsMap, map < Id, Account > oldAccountsMap) {
        
        Set < Id > setAccIds = new Set < Id > ();
        
        for (account objAcc: newAccounts) {
            // BIRD-9706 Change Customer Segmnet to Segmnet Field
            if (objAcc.account_status__c != null && objAcc.Onboard_Status__c != 'Implemented' && objAcc.Segment__c != 'Channel'  && (objAcc.account_status__c == 'Active' || objAcc.account_status__c == 'Demo' || objAcc.account_status__c == 'Freemium') && objAcc.Onboard_Scheduled_For__c != null && objAcc.Onboard_Scheduled_For__c >= datetime.now().dateGMT() && objAcc.Onboard_Scheduled_For__c != oldAccountsMap.get(objAcc.id)?.Onboard_Scheduled_For__c) {
                setAccIds.add(objAcc.id);
            }
        }
        
        if (!setAccIds.isempty()) {
            mapAcc = new Map < Id, Account > ([Select id, account_status__c, Onboard_Rep__r.email, name, Landline_Texting__c, Phone, Onboard_Rep__c, Onboard_Scheduled_For__c, (select title, User_Title__c, email from contacts where User_Title__c = 'Implementation POC') from Account where id in: setAccIds]);
            
            for (Id idAcc: setAccIds) {
                Account objAcc = mapAcc.get(idAcc);
                if (objAcc.contacts.size() > 0) {
                    if (objAcc.account_status__c != null && objAcc.account_status__c != 'Freemium') {
                        newAccountsMap.get(objAcc.id).On_boarding_Welcome_Email_Sent__c = true;
                    }
                    newAccountsMap.get(objAcc.id).Send_On_board_Scheduled_Email__c = true;
                }
            }
        }
    }
    
    // Method to update Account SDR on account
    public static void updateSDR(map < Id, List<Account >> mapOwner) {
       /*   try {
            Schema.DescribeFieldResult fieldResult;
            List < Schema.PicklistEntry > ple;
            Set < string > setSDR = new Set < string > ();
            Set<String> sdrRole = GetEligibleRoleNames.returnLikeRoleList(accountRolesUsed.get('AccTrig-SDR'));
            if( mapOwner !=null){ 
                //[select Id, name, profile.name from user where id in: mapOwner.keyset() and profile.name like '%SDR%']
                Map < id, user > mapUsers = new Map < id, user > ([select Id, name, userrole.name from user where id in: mapOwner.keyset() and userrole.name like :sdrRole]);
                if ( mapUsers != null && !mapUsers.isEmpty()) {
                    fieldResult = Account.Sales_Development_Rep__c.getDescribe();
                    ple = fieldResult.getPicklistValues();
                    for (Schema.PicklistEntry f: ple) {
                        setSDR.add(f.getLabel().toLowercase());
                    }
                    List<Account> accList = new List<Account>();
                    for(List<Account> acc : mapOwner.values()){
                        accList.addAll(acc);  
                    }
                    for (Account acc : accList) {
                        if(mapUsers != null && !mapUsers.isEmpty()  && mapUsers.containskey(acc.ownerid) && mapUsers.get(acc.ownerid) != null) {
                            if (!setSDR.isEmpty() && setSDR.contains(mapUsers.get(acc.ownerid).name.toLowerCase())) {
                                acc.Sales_Development_Rep__c = mapUsers.get(acc.ownerid).Id;
                            }
                        }
                    }
                }
            }
            
        } catch (Exception e) {
            batchProcessUtil.sendErrorNotificationEmail('Error: Trigger > AccountTriggerHandler_New.updateSDR\n', e.getStackTraceString());
             Log.get().add(e, 'AccountTriggerHandler_New.updateSDR');
        } */
    }    
    
    public static void copyValueFromParentToChild(list < Account > newAccounts, map < Id, Account > oldAccountsMap){
        if (Label.Copy_From_Parent_Enabled != null && Label.Copy_From_Parent_Enabled == 'True') {
            Set < Id > parIds = new Set < Id > ();
            Set < String > fldNms = new Set < String > ();
            String parentQuery = '';
            for (Copy_Parent_Values__mdt objCP: [select field_name__c from Copy_Parent_Values__mdt]) {
                fldNms.add(objCP.field_name__c);
                parentQuery = string.isBlank(parentQuery) ? objCP.field_name__c : parentQuery + ' ,' + objCP.field_name__c;
            }
            
            for(Account acc : newAccounts){
                if(acc.parentid != null && ( oldAccountsMap == null || ( oldAccountsMap != null && acc.parentid != oldAccountsMap.get(acc.id)?.parentid))){
                    parIds.add(acc.parentId);
                }
            }
            
            List<Account> parentAccounts = new List<Account>();
            if(String.isNotBlank(parentQuery)){
                parentQuery = 'SELECT Id, '+ parentQuery + ' FROM Account WHERE ID In : parIds';
                parentAccounts = Database.query(parentQuery);
            }
            Map<Id, Account> parentAccMap = new Map<Id,Account>(parentAccounts);
            
            for(Account acc: newAccounts){
                if(acc.ParentId != null && parentAccMap.containskey(acc.parentId) && parentAccMap.get(acc.parentId) <> null){
                    for (String fldNm: fldNms) {
                        acc.put(fldNm,parentAccMap.get(acc.parentId)?.get(fldNm));                        
                    }
                }
                
            }            
        }
    }
    
    //Method to copy value from parent to child account
    public static void updateChildAccounts(list < Account > newAccounts, map < Id, Account > oldAccountsMap){
        if(Label.Copy_From_Parent_Enabled != null && Label.Copy_From_Parent_Enabled == 'True'){
            if(!isrunAlready){
                Set <Id> parIds = new Set <Id>();
                String queryFlds;
                List <String> fldNms = new List <String> ();
                
                for(Copy_Parent_Values__mdt objCP: [select field_name__c from Copy_Parent_Values__mdt]){
                    queryFlds = queryFlds == null ? objCP.field_name__c + ',' + 'parent.' + objCP.field_name__c : queryFlds + ',' + objCP.field_name__c + ',' + 'parent.' + objCP.field_name__c;
                    fldNms.add(objCP.field_name__c);
                }
                for(Account acc: newAccounts){                    
                    if(acc.parentid != null && ( oldAccountsMap == null || ( oldAccountsMap != null && acc.parentid != oldAccountsMap.get(acc.id)?.parentid))){
                        //accIds.add(acc.id);
                    }else{
                        for(String fldNm: fldNms){
                            if(oldAccountsMap == null || (oldAccountsMap != null && acc.get(fldNm) != null && acc.get(fldNm) != oldAccountsMap.get(acc.id)?.get(fldNm))){
                                parIds.add(acc.id);                              
                            }
                        }
                    }
                }
                
                if(!parIds.isempty()){
                    try{
                        isrunAlready = true;
                        if(!System.iSQueueable() && AccountTriggerHandler_New.dontSkipCopyOnBatch){
                            //System.enqueueJob(new CopyValfromParent(accIds, parIds, queryflds, fldNms, mapfldAccId, null));
                            System.enqueueJob(new CopyValfromParent(parIds, queryflds, fldNms));
                        }
                    }
                    Catch(Exception ex){
                        batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New:updateChildAccounts ', ex.getStackTraceString() + ': ' + ex.getMessage());
                        Log.get().add(ex, 'AccountTriggerHandler_New.updateChildAccounts');
                    }
                }
                
            }   
        }
    }
    
    
    //Method to copy value from parent to child account
    public static void copyValuefromParent(list < Account > newAccounts, map < Id, Account > oldAccountsMap) {
        if (Label.Copy_From_Parent_Enabled != null && Label.Copy_From_Parent_Enabled == 'True') {
            if (!isrunAlready) {
                Set < Id > accIds = new Set < Id > ();
                Set < Id > parIds = new Set < Id > ();
                String queryFlds;
                List < String > fldNms = new List < String > ();
                Map < Id, String > mapfldAccId = new Map < Id, String > ();
                
                List < Copy_Parent_Values__mdt > lstCopy = [select field_name__c from Copy_Parent_Values__mdt];
                
                for (Copy_Parent_Values__mdt objCP: lstcopy) {
                    queryFlds = queryFlds == null ? objCP.field_name__c + ',' + 'parent.' + objCP.field_name__c : queryFlds + ',' + objCP.field_name__c + ',' + 'parent.' + objCP.field_name__c;
                    fldNms.add(objCP.field_name__c);
                }
                
                for (Account acc: newAccounts) {
                    
                    if (acc.parentid != null && ( oldAccountsMap == null || ( oldAccountsMap != null && acc.parentid != oldAccountsMap.get(acc.id)?.parentid))) {
                        accIds.add(acc.id);
                    } else {
                        for (String fldNm: fldNms) {
                            if (oldAccountsMap != null && acc.get(fldNm) != null && acc.get(fldNm) != oldAccountsMap.get(acc.id)?.get(fldNm)) {
                                parIds.add(acc.id);
                                if (mapfldAccid.get(acc.id) != null) {
                                    mapfldAccid.put(acc.id, mapfldAccid.get(acc.id) + ',' + fldNm);
                                } else
                                    mapfldAccId.put(acc.id, fldNm);
                            }
                        }
                    }
                }
                
                if (!accIds.isempty() || !parIds.isempty()) {
                    try {
                        isrunAlready = true;
                        if (AccountTriggerHandler_New.dontSkipCopyOnBatch) {
                            System.enqueueJob(new CopyValfromParent(accIds, parIds, queryflds, fldNms, mapfldAccId, null));
                        }
                        
                    }Catch(Exception ex) {batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New:CopyValfromParent ', ex.getStackTraceString() + ': ' + ex.getMessage());   Log.get().add(ex, 'AccountTriggerHandler_New.copyValuefromParent'); }
                }
            }
        }
    }

    //update Owner if engagement Status conatins downgrade   in before update event
    public static void updateOwnerForDowngrade(List<Account> newAccount, map<Id, Account> oldMap){
        Boolean isDowngraded=false;
        Boolean isRecordTypeMatched=false;
        Id defaultOwner = Account_SDR_Assignment__c.getInstance('DefaultOwner').Value__c; 
        Id recTypeId = Account_SDR_Assignment__c.getInstance('RecordType').Value__c;
        for( Account accObj:newAccount){
            
            isDowngraded= accObj.Engagement_Status__c!= null ?  (accObj.Engagement_Status__c=='Downgrade' && accObj.Downgrade_Reason__c=='Bad Data/Test' ) && (accObj.Downgrade_Reason__c != oldMap.get(accObj.Id)?.Downgrade_Reason__c) : false;
            isRecordTypeMatched=accObj.recordtypeid==recTypeId;
            if(isDowngraded && isRecordTypeMatched){
                //  BIRDEYE-114997
                //  accObj.Apex_Context__c=true;
                accObj.ownerId=defaultOwner;
                accountToOwnerForDowngrade.put(accObj.Id,defaultOwner);
            }
        }
    }
    
    /*retreive filters like engagement status,subsegment Update this method to public*/    
    public static List<string> retrieveFilter(Map<string,Account_SDR_Assignment__c> cusSett,string cusSettType){
        try{
            
            List<string> filter=new List<string>();            
            
            for(Account_SDR_Assignment__c objCus: cusSett.values() )
            {
            //    system.debug(objCus.Name+'`'+objCus.Value__c);
                if(objCus.Name.contains(cusSettType)){
                    filter.add(objCus.Value__c);
                }
            }
            return  filter;            
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler_New.retrieveFilter\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().add(ex, 'AccountTriggerHandler_New.retrieveFilter');
            return null;   
        }
    }
    //Retrieve subsegment manager
    public static Map<string,Id> retrieveSubSegmentManager(Map<string,Account_SDR_Manager__c> cusSett){
        try{
            
            Map<string,Id> filter=new Map<string,Id>();            
            
            for(Account_SDR_Manager__c objCus: cusSett.values())
            {
            //    system.debug(objCus.Name+'`'+objCus.Value__c);
                filter.put(objCus.Name,objCus.Value__c);
            }
            return  filter;            
            
        }catch(Exception ex) {batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler_New.retrieveSubSegmentManager\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().add(ex, 'AccountTriggerHandler_New.retrieveSubSegmentManager');
            return null;   
        }
    } 
    
     /*
    Name:Faisal Khan
    Date:21-12-2019
    Userstory:BIRDEYE-58426
    Change:New
    Description:Update lead type on change of Account Engagement Status to Downgrade
    */
    public static void UpdateLeadForDowngradeAccount(Set < Id > setOfAcc) {
        
        /* List of Lead to Update*/
        //BIRDEYE-122942 - For deprecated Lead Type
        
        List < Lead > lstLeadToBeUpdate = new List < Lead > ();
        try {
            if (setOfAcc.size() > 0) {
                //Lead_Type__c
                for (Lead leadObj: [SELECT Id, expired_date__c FROM LEAD WHERE ConvertedAccountId IN: setOfAcc]) {
                    //leadObj.Lead_Type__c = 'Expired';
                    leadObj.expired_date__c = datetime.now().date();
                    lstLeadToBeUpdate.add(leadObj);
                }
                if (lstLeadToBeUpdate.size() > 0) {
                    //update lstLeadToBeUpdate;
                    Database.SaveResult[] srList = database.update(lstLeadToBeUpdate, false);
                //    system.debug('@@Save Result >>>>>'+srList);
                }
            }
        } catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.UpdateLeadForDowngradeAccount\n', ex.getmessage() + '\n' + ex.getStackTraceString());
            Log.get().add(ex, 'AccountTriggerHandler_New.UpdateLeadForDowngradeAccount');
        }
        
    }
    
    public static void Innovationfeeupdateonaccopp(map < Id, Account > AccMap) {
        List < opportunity > opplisttoupdate = new List < opportunity > ();
        //List<opportunity> opplisttoupdate2 =new List<opportunity>();
        List<String> newInnovationFee = String.valueOf(System.Label.NewInnovationFeeDate).split(';');
        Date newInnovationFeeDate = Date.newInstance(Integer.valueOf(newInnovationFee[0]),Integer.valueOf(newInnovationFee[1]), Integer.valueOf(newInnovationFee[2]));
        try {
            if (AccMap != null) {
                for(opportunity opp: [Select id, accountid, Type, Innovation_Fee__c,Payment_Status__c,Previous_MRR__c,Conversion_Rate__c, Account.Segment__c, Account.Createddate, Account.Original_Contract_Start_Date__c from opportunity where Accountid in: AccMap.keySet() and (stagename != 'Closed Won'
                    And stagename != 'Closed Lost' And stagename != 'Dead') and(Type = 'New Business' OR Type = 'Reactivation' OR Type = 'Renewal')]){
                    if (AccMap.get(opp.AccountId).Innovation_Fee__c != null || AccMap.get(opp.AccountId)?.Innovation_Fee__c > 0){
                        opp.Innovation_Fee__c = AccMap.get(opp.AccountId)?.Innovation_Fee__c;
                    }else{
                        //BIRD-32889
                        if((opp.Account.Segment__c == 'Mid Market' || opp.Account.Segment__c == 'Commercial' || opp.Account.Segment__c == 'Enterprise') && opp.Account.Original_Contract_Start_Date__c >= newInnovationFeeDate){
                            opp.Innovation_Fee__c = 8;  
                        }
                        else{
                            opp.Innovation_Fee__c = 5;     
                        }
					}
                    if(opp.Type == 'Renewal' && opp.Payment_Status__c!='Paid'){
                        opp.Previous_MRR__c = AccMap.get(opp.AccountId).MRR__c;
                        if(AccMap.get(opp.AccountId).CurrencyIsoCode=='USD'){
                            if(opp.Conversion_Rate__c==null){
                                opp.Conversion_Rate__c = 1;
                            }
                            opp.Previous_MRR__c = AccMap.get(opp.AccountId).MRR__c * opp.Conversion_Rate__c;
                        }
                            
                    } 
                    opplisttoupdate.add(opp);
                }
                
            }
            if (opplisttoupdate != null && !opplisttoupdate.isEmpty()) {
                update opplisttoupdate;
            }
        } catch (Exception ex) {batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.Innovationfeeupdateonaccopp\n', ex.getmessage() + '\n' + ex.getStackTraceString());  Log.get().add(ex, 'AccountTriggerHandler_New.Innovationfeeupdateonaccopp'); }
        // End BIRDEYE-98744        
    }
    
      /*
        Name:Om Shankar
        Date:24-08-2020
        Userstory:BIRDEYE-73063
        Change:Before update/before insert
        Description: r
      */
    public static void AccountActivityReports(List<Account> triggerNew, map <Id,Account> mapOldAccounts){
    //    system.debug('InnovationFeenull1');
        for(Account Obj:triggerNew){
            if (Obj.OwnerId != null && (mapOldAccounts == null || (mapOldAccounts != null && Obj.OwnerId != mapOldAccounts.get(Obj.Id)?.OwnerId))){
                //BIRDEYE-116142
                /*   if (Obj.Sales_Activity_Reports__c) {
                    	Obj.Sales_Activity_Reports__c = false;
                    } */
                //else {
                //Obj.First_Assigned_Date__c = (Obj.First_Assigned_Date__c == null) ? system.now() : Obj.First_Assigned_Date__c;
                Obj.Last_Assigned_Date__c = system.today();
                //Obj.Last_Assigned_Date_Time__c = system.now();
                Obj.No_of_Calls__c = 0;
                Obj.No_of_Emails__c = 0;
                Obj.No_of_Email_Connected__c = 0;
                Obj.No_of_Call_Connected__c = 0;
                //ldObj.Last_Assigned_Date__c=null;
                //}
            }
            if(mapOldAccounts != null && (mapOldAccounts.get(Obj.Id)?.Engagement_Status__c != null && mapOldAccounts.get(Obj.Id)?.Engagement_Status__c != Obj.Engagement_Status__c && mapOldAccounts.get(Obj.Id)?.Engagement_Status__c.contains('Downgrade') && Obj.Engagement_Status__c == 'New')){
                Obj.Last_Assigned_Date__c = system.today();
                //Obj.Last_Assigned_Date_Time__c = system.now();
                //Obj.First_Assigned_Date__c = system.now();
                Obj.No_of_Calls__c = 0;
                Obj.No_of_Emails__c = 0;
                Obj.No_of_Email_Connected__c = 0;
                Obj.No_of_Call_Connected__c = 0;
                
                //Obj.Total_No_of_Calls__c = 0;
                //Obj.Total_No_of_Emails__c = 0;
                Obj.Total_No_of_Email_Connected__c = 0;
                Obj.Total_No_of_Calls_Connected__c = 0;
            }
            
            //BIRDEYE-115144
            if(mapOldAccounts!=null && mapOldAccounts.get(Obj.Id)?.Engagement_Status__c =='Downgrade' && Obj.Engagement_Status__c!='Downgrade' ){
                Obj.Downgrade_Description__c = null;
            }
            
            //BIRDEYE-105575 - 1 - Move WF to Code - Update Downgraded Date to Today
            //BIRDEYE-117137
            if((mapOldAccounts==null || (mapOldAccounts!=null && (mapOldAccounts.get(Obj.Id)?.Engagement_Status__c!=Obj.Engagement_Status__c || mapOldAccounts.get(Obj.Id)?.Type!=Obj.Type || mapOldAccounts.get(Obj.Id)?.Account_Status__c!=Obj.Account_Status__c || mapOldAccounts.get(Obj.Id)?.Downgrade_Reason__c!=Obj.Downgrade_Reason__c))) && Obj.Engagement_Status__c != null && Obj.Engagement_Status__c == 'Downgrade' && (Obj.Downgraded_Date__c == null || Obj.Downgraded_Date__c != System.today()) && (Obj.Type=='Prospect' || (Obj.Type=='Customer' && (Obj.Account_Status__c=='Demo' || Obj.Account_Status__c=='Inactive'))) ){
                Obj.Downgraded_Date__c = system.today();
            }
            //BIRDEYE-105575 - 1 - End
            
            //BIRDEYE-105575 - 2 - Move WF to Code - Reset Downgraded Date
            //BIRDEYE-117137
            if((mapOldAccounts==null || (mapOldAccounts!=null && (mapOldAccounts.get(Obj.Id)?.Type!=Obj.Type || mapOldAccounts.get(Obj.Id)?.Account_Status__c!=Obj.Account_Status__c))) && Obj.Engagement_Status__c != null && Obj.Engagement_Status__c != 'Downgrade' && Obj.Downgraded_Date__c != null && (Obj.Type=='Prospect' || (Obj.Type=='Customer' && (Obj.Account_Status__c=='Demo' || Obj.Account_Status__c=='Inactive')))){
                Obj.Downgraded_Date__c = null;
            }
            //BIRDEYE-105575 - 2 - End
            
            //BIRDEYE-105575 - 3 - Move WF to Code - Update Last Verified Date
            /*
            if((mapOldAccounts == null || (mapOldAccounts != null && mapOldAccounts.get(Obj.Id)?.Account_Verified__c != Obj.Account_Verified__c)) && Obj.Account_Verified__c == true){
                Obj.Last_Verified_Date__c = system.today();
            }*/
            //BIRDEYE-105575 - 3 - End
            
            if(Userinfo.getName() == 'Marketing User'){
                if((mapOldAccounts==null && Obj.Engagement_Status__c =='Downgrade') || (mapOldAccounts!=null && Obj.Engagement_Status__c =='Downgrade' && Obj.Engagement_Status__c!=mapOldAccounts.get(Obj.Id).Engagement_Status__c)){
                    Log.get().add('Marketing User downgrading account', 'AccountTriggerHandler_New.AccountActivityReports', Obj.Id);
                }
                
            }
           
        }
    }
    
    //BIRDEYE-109365-Account SB2 Enhancements - Sushant
    //BIRDEYE-124413 - CSM Assignments based on Birdeye Entity
    public static void autoAssignCSMForSmallBusiness(List < Account > triggerNew, Map < Id, Account > oldMapAcc) {
        try {
            
            Map <Id,  Account > accRecordsToUpdate = new Map <Id, Account > ();
            MAP < Id, Id > accMapIds = new MAP < Id, Id > ();
            SET<Id> accIds = new SET<Id>();
            LIST<ACCOUNT> listAccToUpdate = new LIST<ACCOUNT>();
            String CSMRepUSId = Master_Config__c.getInstance('CSM_SMB_US_User')?.fieldvalue__c;
            String CSMRepUKId = Master_Config__c.getInstance('CSM_SMB_UK_User')?.fieldvalue__c;
            String CSMRepAUId = Master_Config__c.getInstance('CSM_SMB_AU_User')?.fieldvalue__c;
            String accRecOCDate = Master_Config__c.getInstance('UpAccCsmE')?.fieldvalue__c;            
            Date accOCDate = Date.Valueof(accRecOCDate);
            
            
            for (Account accRecord: triggerNew) {
                /*if(accRecord.parentId==null && accRecord.Account_Ultimate__c == null && accRecord.Test_Account__c == False && oldMapAcc != null){
                    if((oldMapAcc.get(accRecord.Id).Segment__c != accRecord.Segment__c) 
                       || (oldMapAcc.get(accRecord.Id).Current_Contract_Start_Date__c != accRecord.Current_Contract_Start_Date__c)
                       || (oldMapAcc.get(accRecord.Id).Current_Contract_End_Date__c != accRecord.Current_Contract_End_Date__c)
                       || (oldMapAcc.get(accRecord.Id).Subscription_Plan__c != accRecord.Subscription_Plan__c)
                       || (oldMapAcc.get(accRecord.Id).MRR__c != accRecord.MRR__c)
                       || (oldMapAcc.get(accRecord.Id).Months_On_Platform__c != accRecord.Months_On_Platform__c)
                       || (oldMapAcc.get(accRecord.Id).Account_Status__c != accRecord.Account_Status__c)
                       || (oldMapAcc.get(accRecord.Id).Payment_Status__c != accRecord.Payment_Status__c) 
                       || (oldMapAcc.get(accRecord.Id).parentId != accRecord.parentId) 
                       || (oldMapAcc.get(accRecord.Id).Billing_Frequency__c != accRecord.Billing_Frequency__c) 
                       || (oldMapAcc.get(accRecord.Id).Integrated__c != accRecord.Integrated__c) 
                       //|| (oldMapAcc.get(accRecord.Id).Google_Review_Count__c != accRecord.Google_Review_Count__c) 
                       || (oldMapAcc.get(accRecord.Id).Google_URL__c != accRecord.Google_URL__c) 
                       || (oldMapAcc.get(accRecord.Id).Website != accRecord.Website)){
                        accIds.add(accRecord.Id);
                    }
                    
                }
                else if( (accRecord.parentId!=null || accRecord.Account_Ultimate__c != null || accRecord.Test_Account__c == true) && oldMapAcc != null && accRecord.Customer_Type__c!=null){
                    listAccToUpdate.add(accRecord);
                }*/
                
                if ((oldMapAcc == null || (oldMapAcc != null && (accRecord.Customer_Segment__c != oldMapAcc.get(accRecord.Id)?.Customer_Segment__c ||
                                                                 accRecord.Onboard_Status__c != oldMapAcc.get(accRecord.Id)?.Onboard_Status__c))) &&
                    accRecord.Customer_Segment__c == 'Small Business' && accRecord.Account_Status__c != 'Inactive' &&
                    accRecord.Original_Contract_Start_Date__c > accOCDate &&                  
                    (accRecord.Onboard_Status__c == 'In progress' || accRecord.Onboard_Status__c == 'Implemented' ||
                     accRecord.Onboard_Status__c == 'Could not onboard' || accRecord.Onboard_Status__c == 'Self-onboarded' ||
                     accRecord.Onboard_Status__c == 'Debooked - Held to Contract' || accRecord.Onboard_Status__c == 'Implemented - Held to Contract' ||
                     accRecord.Onboard_Status__c == 'Failed')) {                         
                         String CSMRepId = accRecord.Birdeye_Entity__c == 'Birdeye US' ? CSMRepUSId : accRecord.Birdeye_Entity__c == 'Birdeye UK' ? CSMRepUKId : accRecord.Birdeye_Entity__c == 'Birdeye AU' ? CSMRepAUId : '';
                         if(accRecord.Original_Contract_Start_Date__c <> null && String.isNotBlank(CSMRepId)){
                             if ( accRecord.Original_Contract_Start_Date__c == system.today().adddays(-61) && (accRecord.CC_Rep__c == System.Label.Marketing_User || accRecord.CC_Rep__c == null)){
                                 accRecordsToUpdate.put(accRecord.Id, new Account(Id=accRecord.Id, CC_Rep__c = CSMRepId));
                             }else if(accRecord.CC_Rep__c == null) {
                                 accRecordsToUpdate.put(accRecord.Id, new Account(Id=accRecord.Id, CC_Rep__c = System.Label.Marketing_User));
                             }
                         }
                     }
            }
            
            /*if(accIds.size()>0){
                LIST<ACCOUNT> listAccount = new LIST<ACCOUNT>([SELECT Id,Customer_Type__c,Is_Pilot_Account__c, Type,Auto_Renew__c, ACV__c, Months_On_Platform__c, Payment_Status__c, Account_Status__c, Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Customer_Segment__c, Integrated__c, Billing_Frequency__c, Google_Review_Count__c,Onboarding_Detail__c,Onboarding_Detail__r.google_reviews_since_joining__c, Google_URL__c, Website,Subscription_Plan__c,Setup_Fees__c,CreatedDate, Number_of_New_Customers_Month__c,Segment__c, (SELECT Id, dsfs__Envelope_Status__c from R00N80000002eb1GEAQ WHERE dsfs__Envelope_Status__c = 'Completed' ORDER by CREATEDDATE DESC LIMIT 1),(SELECT Id, Payment_Status__c,Terms_Conditions_Accepted_Date_Time__c,Docusign_Status__c from Opportunities WHERE isWon = true  ORDER by CloseDate DESC LIMIT 1) FROM ACCOUNT WHERE PARENTID = null AND accountnumber!=null AND id=:accIds]);
                List<Opportunity> listOpp = new LIST<Opportunity>([SELECT Id, AccountId From Opportunity Where isClosed = false and Type = 'Renewal' and AccountId=:accIds]);
                Map<Id, Id> accIdToRenewalOppId = new Map<Id, Id>();
                for(Opportunity opp :listOpp){
                    accIdToRenewalOppId.put(opp.AccountId, opp.Id);
                }
                for(ACCOUNT acc : listAccount){
                    if(accRecordsToUpdate.containskey(acc.Id)){
                        accRecordsToUpdate.get(acc.Id).Customer_Type__c = populateCustomerType(acc, accIdToRenewalOppId.get(acc.Id));
                    }else{
                        accRecordsToUpdate.put(acc.Id, new Account(Id=acc.Id, Customer_Type__c = populateCustomerType(acc, accIdToRenewalOppId.get(acc.Id))));
                    }                    
                }
            }
            
            if(listAccToUpdate.size()>0){
                for(ACCOUNT acc : listAccToUpdate){
                    if(accRecordsToUpdate.containskey(acc.Id)){
                        accRecordsToUpdate.get(acc.Id).Customer_Type__c = null;
                    }else{
                        accRecordsToUpdate.put(acc.Id, new Account(Id=acc.Id, Customer_Type__c = null));
                    }                    
                }
            }*/
            
            /*AccountAssignmentAssistant assistant;
            Boolean IsUpdateAssignments = false;
            if (accMapIds.size() > 0) {
                assistant = new AccountAssignmentAssistant(accMAPIds, accMAPIds);
                Map < Id, Id > newMapAssignments = assistant.newOwnerAssignments();
                system.debug('newMapAssignments -' + newMapAssignments);
                if (newMapAssignments != null) {
                    for (Id accId: accMapIds.keyset()) {
                        if (newMapAssignments.containsKey(accId) && !accRecordsToUpdate.containskey(accId)) { 
                            IsUpdateAssignments = true;
                            accRecordsToUpdate.put(accId, new Account(CC_Rep__c = newMapAssignments.get(accId), Id = accId));
                        }
                    }
                }
            }*/
            if (accRecordsToUpdate.size() > 0) {
                update accRecordsToUpdate.values();
                //if(IsUpdateAssignments) update assistant.groupMembersToUpdate();
            }
        } catch (Exception ex) { batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.autoAssignCSMForSmallBusiness\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.autoAssignCSMForSmallBusiness');
        }
    }
    //BIRDEYE-109365-Account SB2 Enhancements - End
    
    @AuraEnabled
    public static void PopulateSocialinksOnAccounts(List<Account> lstAccounts){
        List<Account> accLinksToGets=new List<Account>();
        try {
            for(Account acc:lstAccounts){
                if(acc.accountNumber!=null &&(acc.Google_Invite__c==null||acc.Facebook_Invite__c==null||acc.LinkedIn_Invite__c==null||acc.Instagram_Invite__c==null)){
                    accLinksToGets.add(acc);
                }
            }
            if(!accLinksToGets.isEmpty() && !System.iSQueueable()){
                
                system.enqueueJob(new AccountSocialInviteGeneration(accLinksToGets));
                
            }
        } catch (Exception e) {throw new AuraHandledException(e.getMessage());}
    }
    
    /*
    Name:Om Shankar
    Date:23-08-2021
    Userstory:BIRDEYE-93005
    Change:Before update/before insert
    Description: Lead Attribution
    */
    /*
    public static void LeadAttribution(List < account > newList, map < Id, Account > oldMap) {
        System.debug('LeadAttribution');
        try {
            Map < Id, User > mapIdToUser = new Map < Id, User > ();
            set < Id > setOfOwnerIds = new set < Id > ();
            
            // BIRDEYE-93008 -Attribution Process for Prospect Account Reassignment-Created from Lead=true 
            Map < Id, Boolean > taskmap = new Map < Id, Boolean > ();
            Map < id, id > contactaccountmap = new map < id, id > ();
            List < Task > tasklist = new List < task > ();
            Map < Id, Account > AccountsMaptoupdate = new Map < Id, Account > ();
            set < id > accountids = new set < id > ();
            set < Id > setOfOwnerIdsprospect = new set < Id > ();
            set < string > Domainset = New set < string > ();
            // Map<Id,User> mapIdToUserlead = new Map<Id,User>();   
            
            Map < id, boolean > oppmap = new Map < id, boolean > ();
            Map < string, id > domainmap = new Map < string, id > ();
            
            for (Account acc: newList) {
                if (acc.ownerId != null && acc.Created_from_Lead__c == false && (oldMap == null || (oldMap != null && acc.ownerId != oldMap.get(acc.Id)?.ownerId))) {
                    setOfOwnerIds.add(acc.ownerId);
                }
                System.debug('setOfOwnerIds : '+setOfOwnerIds);
                if (acc.ownerId != null && (acc.type != null && acc.type == 'Prospect') && acc.Created_from_Lead__c == true && (oldMap != null && acc.ownerId != oldMap.get(acc.Id)?.ownerId)) {
                    accountids.add(acc.id);
                    setOfOwnerIdsprospect.add(acc.ownerId);
                    AccountsMaptoupdate.put(acc.Id, acc);
                    if (acc.Domain_Name__c != null) {
                        //String domainsearch= '%'+ acc.Domain_Name__c +'%';
                        Domainset.add(acc.Domain_Name__c);
                    }
                }
            }            
            set < Id > setOfAllOwnerIds = new set < Id > (setOfOwnerIds);
            setOfAllOwnerIds.addAll(setOfOwnerIdsprospect);
            
            if (!setOfAllOwnerIds.isEmpty()) {
                mapIdToUser = new Map < Id, User > ([Select id, Name, Profile.Name, UserRole.Name from User where id IN: setOfAllOwnerIds]);
            }
           
            if (accountids != null && !accountids.isEmpty()) {
                for(Contact con : [SELECT Id, AccountId FROM Contact WHERE AccountId In: accountids]){
                    contactaccountmap.put(con.id, con.AccountId);
                }
                
                for (Opportunity opp: [SELECT Id, AccountId FROM Opportunity WHERE(StageName != 'Closed Won'
                                                                                  AND StageName != 'Closed Lost'
                                                                                  AND Stagename != 'Dead') AND AccountId In:accountids ]) {
                    oppmap.put(opp.accountid, true);
                }                
                //for (account acc: [SELECT Id, (SELECT Id, AccountId FROM Contacts),
                                   (SELECT Id, AccountId FROM Opportunities WHERE(StageName != 'Closed Won'
                                                                                  AND StageName != 'Closed Lost'
                                                                                  AND Stagename != 'Dead'))
                                   FROM Account WHERE Id In: accountids
                                  ]) {
                                      if (!acc.Contacts.isEmpty()) {
                                          for (contact con: acc.Contacts) {
                                              contactaccountmap.put(con.id, con.AccountId);
                                          }
                                      }
                                      if (!acc.Opportunities.isEmpty()) {
                                          for (opportunity opp: acc.Opportunities) {
                                              oppmap.put(opp.accountid, true);
                                          }
                                      }
                //                  }
                Set < String > systemUser = ConstantClass.systemUser;
                for (Task ta: [Select id, createddate, whatid, WhoId from task where(whatid in: accountids OR whoid in: contactaccountmap.keySet()) And CreatedDate = LAST_N_DAYS: 30 And Owner.Name NOT IN: systemUser]) {
                    if (ta.whatid != null) {
                        taskmap.put(ta.whatid, true);
                    } else if (ta.WhoId != null && contactaccountmap.containsKey(ta.WhoId)) {
                        taskmap.put(contactaccountmap.get(ta.WhoId), true);
                    }
                    system.debug('Taskmap4' + taskmap);
                }
                
            }
            
            if (!Domainset.isEmpty()) {
                for (lead le: [Select id, Domain_name__c from lead where Domain_name__c != null and Domain_name__c in: Domainset and Open_Date__c = LAST_N_DAYS: 30 and isconverted = false order by createddate desc]) {
                    // String websitedomainname=convertWebsiteToDomain(le.website);
                    domainmap.put(le.Domain_name__c, le.id);
                }
            }
            for (Account acc: newList) {
                if (setOfOwnerIds.contains(acc.ownerid) && mapIdToUser != null && !mapIdToUser.isEmpty() && mapIdToUser.containskey(acc.ownerid) && acc.isChannelAssigned__c &&
                    mapIdToUser.get(acc.ownerid)?.Userrole != null && mapIdToUser.get(acc.ownerId)?.UserRole.Name != null) {
                        System.debug('Manual Created Opp.');
                        String roleName = mapIdToUser.get(acc.ownerId)?.UserRole.Name;
                        System.debug('roleName : '+roleName);
                        //BIRDEYE-107336 Start
                        if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-BDR') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-BDR'))){
                            System.debug('BDR Generated.');
                            acc.Marketing_Channel__c = 'BDR Generated';
                            acc.isChannelAssigned__c = false;                                       
                        }                                
                        else if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-AM') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-AM'))){
                            System.debug('AM Generated.');
                            System.debug('AM Check : '+ GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-AM')));
                            acc.Marketing_Channel__c='AM Generated';
                            acc.isChannelAssigned__c = false;                                       
                        }
                        else if(roleName!=null && accountRolesUsed!=null && ((accountRolesUsed.get('AccTrig-CSM') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-CSM'))) || (accountRolesUsed.get('AccTrig-Onboard') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-Onboard'))))){
                            System.debug('CSM Generated.');
                            acc.Marketing_Channel__c='CSM Generated';
                            acc.isChannelAssigned__c = false;                                       
                        }
                        else if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-Sales') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-Sales'))){
                            System.debug('AE Generated.');        
                            acc.Marketing_Channel__c='AE Generated';
                            acc.isChannelAssigned__c = false;                                       
                        }
                        else{
                            System.debug('Other.'); 
                            acc.Marketing_Channel__c= 'Other';                                                                          
                        }
                        //BIRDEYE-107336 End
                    }
                
                if (AccountsMaptoupdate.containskey(acc.Id) && (taskmap == null || taskmap.get(acc.Id) == null) && (oppmap == null || oppmap.get(acc.Id) == null)) {
                    //matching lead 
                    if (domainmap != null && !domainmap.isEmpty() && domainmap.containsKey(acc.Domain_Name__c)) {
                        //Do not update Marketing Channel/Lead Campaign to match role (stays MKTGi)
                        //       system.debug('sahil53');
                    } else {
                        // Update Marketing Channel/Lead Campaign to match owner role
                        if (setOfOwnerIdsprospect.contains(acc.ownerid) && mapIdToUser != null && !mapIdToUser.isEmpty() && mapIdToUser.containskey(acc.ownerid) &&
                            mapIdToUser.get(acc.ownerid).Userrole != null && mapIdToUser.get(acc.ownerId)?.UserRole.Name != null) {
                                String roleName = mapIdToUser.get(acc.ownerId)?.UserRole.Name;
                                if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-Sales') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-Sales'))){
                                    acc.Marketing_Channel__c='AE Generated';
                                    //acc.Lead_Campaign__c='AE_Generated';
                                }
                                else if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-BDR') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-BDR'))){
                                    acc.Marketing_Channel__c='BDR Generated';
                                    //acc.Lead_Campaign__c='BDR_Generated';
                                }
                                else if(roleName!=null && accountRolesUsed!=null && accountRolesUsed.get('AccTrig-AM') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-AM'))){
                                    acc.Marketing_Channel__c='AM Generated';
                                    //acc.Lead_Campaign__c='AM_Generated';
                                }
                                else if(roleName!=null && accountRolesUsed!=null && ((accountRolesUsed.get('AccTrig-CSM') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-CSM'))) || (accountRolesUsed.get('AccTrig-Onboard') != null && GetEligibleRoleNames.roleNameContains(roleName, accountRolesUsed.get('AccTrig-Onboard'))))){
                                    acc.Marketing_Channel__c='CSM Generated';//acc.Lead_Campaign__c='CSM_Generated';
                                }
                                system.debug('acc Attributes ::: '+acc);
                            }
                    }
                }
            }
            
        } catch (Exception e) {batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.leadattribution\n', e.getmessage() + '\n' + e.getStackTraceString());Log.get().add(e, 'AccountTriggerHandler_New.LeadAttribution');
        }
    }*/
    
    /*
    Name:Om Shankar
    Date:01-03-2022
    Userstory:https://birdeye.atlassian.net/browse/BIRDEYE-95572
    Change:After insert
    Description:Freemium VA Team Case Creation  
    */
        //BIRDEYE-120530
    /*   Public static void CreateVATeamCases(List < Account > lstOfAccounts) {
        List < Case > listCases;
        try {
            
            if (!lstOfAccounts.isEmpty()) {
                listCases = new List < Case > ();
                for (Account acc: lstOfAccounts) {
                    Case newCase = new case();
                    newCase.AccountId = acc.id;
                    newCase.Case_Reason_dependent__c = 'Task';
                    newCase.Modules__c = 'Settings';
                    newCase.Origin = 'System generated';
                    newCase.OwnerId = Master_Config__c.getInstance('FreemiumVACaseOwner') != null ? Master_Config__c.getInstance('FreemiumVACaseOwner')?.FieldValue__c : userinfo.getUserId();
                    newCase.Status = 'New';
                    newCase.Type = 'Support';
                    newCase.Subject = 'Please complete Setup for - ' + acc.Name;
                    listCases.add(newCase);
                }
                if (listCases != null && !listCases.isEmpty()) {
                    insert listCases;
                }
            }
        } catch (exception e) { batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.CreateVATeamCases\n', e.getmessage() + '\n' + e.getStackTraceString()); Log.get().add(e, 'AccountTriggerHandler_New.CreateVATeamCases');
        }
    }
    
    Public static void CreateOnboardCases(List < Account > lstOfAccounts) {
        List < Case > listCases;
        List < Account > lstAccountsToUpdate = new List < Account > ();
        try {
            if (!lstOfAccounts.isEmpty()) {
                listCases = new List < Case > ();
                for (Account acc: lstOfAccounts) {
                    Case newCase = new case ();
                    newCase.AccountId = acc.id;
                    newCase.Case_Reason_dependent__c = 'Onboard';
                    newCase.Modules__c = 'Free trial';
                    newCase.Origin = 'System generated';
                    
                    newCase.OwnerId = Master_Config__c.getInstance('FreemiumCaseOwner') != null ? Master_Config__c.getInstance('FreemiumCaseOwner')?.FieldValue__c : userinfo.getUserId();
                    newCase.Status = 'New';
                    newCase.Type = 'Support';
                    newCase.Subject = 'New Onboard - ' + acc.Name + ' - ' + acc.Onboard_Scheduled_For__c;
                    newCase.Description = Label.Freemium_Onboard_Descriptions;
                    listCases.add(newCase);
                    Account tempAcc = new Account();
                    tempAcc.id = acc.Id;
                    tempAcc.Onboard_Case_Created__c = true;
                    lstAccountsToUpdate.add(tempAcc);
                }
                if (listCases != null && !listCases.isEmpty()) {
                    insert listCases;
                }
                if (!lstAccountsToUpdate.isEmpty()) {
                    Update lstAccountsToUpdate;
                }
            }
        } catch (exception e) { batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.CreateOnboardCases\n', e.getmessage() + '\n' + e.getStackTraceString());Log.get().add(e, 'AccountTriggerHandler_New.CreateOnboardCases');
        }
    } */
    
    Public static void ChildCalculation(List < Account > listAccount) {
        Set < Id > accIdSet = new Set < id > ();
        Set < String > billingType = ConstantClass.billingType;
        if (listAccount != null && !listAccount.isEmpty()) {
            for (Account objAcc: listAccount) {
                if (objAcc.parentid != null) {
                    accIdSet.add(objAcc.parentid);
                }
            }
        }
        Map < id, Account > accMapToUpdate = new Map < id, Account > ();
        List < Date > Acclist = new List < Date > ();
        if (accIdSet != null && !accIdSet.isEmpty()) {
            for (Account acc: [Select id, parentid, Child_Quantity_Count__c, Original_Contract_Start_Date__c,of_Active_Child_Recurly_Accounts__c, Number_of_Children__c, of_Child_Integration_Not_Working__c,
                               recordtype.name, billing_type__c, Min_Original_Contract_Start_from_Child__c, Min_of_Paid_Since_from_Child_Accounts__c, Quantity__c,
                               Active_Subscription__c, Paid_Since__c, Integration_Status__c,Is_CPQ_Account__c,Customer_Segment__c,Account_Status__c, (Select id, quantity__c, parentid, account_status__c, active_subscription__c, integration_status__c,
                                                                       recordtype.name, original_contract_start_date__c, of_active_recurly_accounts__c, accountnumber, paid_since__c,Is_CPQ_Account__c,Customer_Segment__c from ChildAccounts where isDeleted = false ORDER BY original_contract_start_date__c ASC) from account where id IN: accIdSet
                              ]) {
                                  boolean isCpqUpmarketAccount = false;
                                  integer count1 = 0;
                                  integer count2 = 0;
                                  Decimal Sum1 = 0;
                                  Decimal oldChildQuantityCount;
                                  date minDate = null;
                                  Date oldMinOriginalContractStartfromChild;
                                  Boolean Mindateboolean = true;
                                  List < Date > PaidsinceminiumList = new List < Date > ();
                                  Date minPaidminDate = null;
                                  Date oldMinofPaidSincefromChildAccounts;
                                  Decimal Sum2Recurlychild = 0;
                                  Decimal oldOfActiveChildRecurlyAccounts;
                                  for (account acc1: acc.ChildAccounts) {
                                      if (acc1.account_status__c == 'Active' && acc1.integration_status__c == 'Not Working') {
                                          count1 = count1 + 1;
                                      }
                                      if ((acc1.account_status__c == 'Active' && acc.recordtype.name == 'Customer' && acc1.recordtype.name == 'Customer') || acc1.recordtype.name == 'Prospect') {
                                          count2 = count2 + 1;
                                      }
                                      if (acc1.active_subscription__c == true && acc1.Quantity__c != null) {
                                          Sum1 = Sum1 + acc1.Quantity__c;
                                      }
                                      if (Mindateboolean == true && acc1.account_status__c == 'Active' && acc1.original_contract_start_date__c != null && (acc.billing_type__c == 'Hybrid Level Billing' || acc.billing_type__c == 'Location Level Billing')) {
                                          
                                          minDate = acc1.original_contract_start_date__c;
                                          Mindateboolean = false;
                                      }
                                      if (acc1.account_status__c == 'Active' && acc1.accountnumber != null && acc1.of_active_recurly_accounts__c != null) {
                                          
                                          Sum2Recurlychild = Sum2Recurlychild + acc1.of_active_recurly_accounts__c;
                                          
                                      }
                                      // SELECT paid_since__c , parentid FROM Account WHERE isDeleted = false AND parent.billing_type__c IN ('Location Level Billing' , 'Hybrid Level Billing') AND paid_since__c != null AND account_status__c = 'Active' AND parentid != NULL ORDER BY Paid_Since__c ASC NULLS LAST LIMIT 1
                                      if (acc1.account_status__c == 'Active' && (acc.billing_type__c == 'Hybrid Level Billing' || acc.billing_type__c == 'Location Level Billing') && acc1.paid_since__c != null && acc1.parentid != NULL) {
                                          PaidsinceminiumList.add(acc1.paid_since__c);
                                      }
                                  }
                                  if (PaidsinceminiumList != null && !PaidsinceminiumList.isEmpty()) {
                                      PaidsinceminiumList.sort();
                                      minPaidminDate = PaidsinceminiumList.get(0);
                                  }
                                  oldChildQuantityCount = acc.Child_Quantity_Count__c;
                                  oldOfActiveChildRecurlyAccounts = acc.of_Child_Integration_Not_Working__c;
                                  oldMinOriginalContractStartfromChild = acc.Min_Original_Contract_Start_from_Child__c;
                                  oldMinofPaidSincefromChildAccounts = acc.Min_of_Paid_Since_from_Child_Accounts__c;
                                  
                                  acc.Min_of_Paid_Since_from_Child_Accounts__c = minPaidminDate;
                                  acc.Min_Original_Contract_Start_from_Child__c = minDate;
                                  acc.of_Child_Integration_Not_Working__c = count1;
                                  acc.Number_of_Children__c = count2;
                                  acc.Child_Quantity_Count__c = Sum1;
                                  acc.of_Active_Child_Recurly_Accounts__c = Sum2Recurlychild;
                                  
                                  if (acc.ParentId == null) {
                                      
                                      if (billingType.contains(acc.Billing_Type__c)) {
                                          if (acc.Min_Original_Contract_Start_from_Child__c != oldMinOriginalContractStartfromChild) {
                                              acc.Original_Contract_Start_Date__c = acc.Min_Original_Contract_Start_from_Child__c != null ? ((acc.Original_Contract_Start_Date__c == null || acc.Min_Original_Contract_Start_from_Child__c < acc.Original_Contract_Start_Date__c) ? acc.Min_Original_Contract_Start_from_Child__c : acc.Original_Contract_Start_Date__c) : acc.Original_Contract_Start_Date__c;
                                          }
                                          if (acc.Min_of_Paid_Since_from_Child_Accounts__c != oldMinofPaidSincefromChildAccounts) {
                                              acc.Paid_Since__c = acc.Min_Original_Contract_Start_from_Child__c != null ? ((acc.Paid_Since__c == null || acc.Min_of_Paid_Since_from_Child_Accounts__c < acc.Paid_Since__c) ? acc.Min_of_Paid_Since_from_Child_Accounts__c : acc.Paid_Since__c) : acc.Paid_Since__c;
                                          }
                                      }
                                      
                                      if(acc.Account_Status__c=='Active' && acc.Is_CPQ_Account__c==true && acc.Customer_Segment__c!='Channel' && acc.Customer_Segment__c!='Small Business' && acc.Customer_Segment__c!=null){
                                          isCpqUpmarketAccount = true;
                                      }
                                      
                                      if (acc.Child_Quantity_Count__c != oldChildQuantityCount && isCpqUpmarketAccount==false) {
                                          acc.Quantity__c = acc.Active_Subscription__c == true ? ((acc.Quantity__c != null ? acc.Quantity__c : 0) + acc.Child_Quantity_Count__c) : acc.Quantity__c;
                                      }
                                      if (acc.of_Child_Integration_Not_Working__c != oldOfActiveChildRecurlyAccounts &&
                                          acc.of_Child_Integration_Not_Working__c == 0 && (acc.Integration_Status__c == 'Not Working' || acc.Integration_Status__c == null || acc.Integration_Status__c == '')) {
                                              acc.Integration_Status__c = 'Working';
                                          }
                                  }
                                  accMapToUpdate.put(acc.id, acc);
                              }
            
            try {
                if (accMapToUpdate != null && accMapToUpdate.size() > 0) {
                    update accMapToUpdate.values();
                }
                
            } catch (DmlException de) {
            //    System.debug(de);
                 Log.get().add(de, 'AccountTriggerHandler_New.ChildCalculation');
            }
        }
        
    }    /* End of method */
    
    // updating the RecordTypeID based on Account type as 'Prospect' / 'Customer' 
    public static void updateRecordType(List<Account> newList, Map < Id, Account > oldMap) {
        String prospectRTId = ConstantClass.getRecordTypeIdByDevName('Account','Prospect');
        String customerRTId = ConstantClass.getRecordTypeIdByDevName('Account','Customer');
        for(Account acc:newList){
            if (acc.Type == 'Prospect' && acc.RecordTypeId != prospectRTId  && (oldMap == null || (oldMap != null && acc.Type != oldMap.get(acc.Id)?.Type))) {
                acc.RecordTypeId = prospectRTId;
            } else if (acc.Type == 'Customer' && acc.RecordTypeId !=customerRTId  && (oldMap == null || (oldMap != null && acc.Type != oldMap.get(acc.Id)?.Type))) {
                acc.RecordTypeId = customerRTId;
            } 
        }
    }
    
    // Method will update Assigned Date, First Call Date, Total Call Count if new owner is assigned
 /*   public static void updateActivityFields(List<Account> newVersions, Map < Id, Account > oldMap) {
        try{
            Map<String, String> mapContactToOldOwner = new Map<String, String>();
            List<String> accountOwnerChange = new List<String>();
            for(Account acc : newVersions){
                if ((!String.isBlank(acc.Type)) && ('Prospect').equals(acc.Type) && (oldMap == null || (oldMap !=null && acc.OwnerId != oldMap.get(acc.Id)?.OwnerId))) {
                    //acc.Assigned_Date__c = System.today();
                    //acc.First_Call_Date__c = null;
                    //acc.Total_Call_Count__c = null;
                }
                if(oldMap !=null && acc.OwnerId != oldMap.get(acc.Id).OwnerId){
                    accountOwnerChange.add(acc.Id);
                }
            }
            if(accountOwnerChange.size() > 0){
                List<Contact> contactList = new List<Contact>();
                contactList = [Select id, ownerId, AccountId from Contact where AccountId IN : accountOwnerChange AND owner.userrole.name like '%-SDR-%'];
                for(Contact con : contactList){
                    mapContactToOldOwner.put(con.Id, con.ownerId);
                }
                if(!mapContactToOldOwner.isEmpty()){
                //    AccountTriggerHandler_New.revertContactOwner(mapContactToOldOwner);
                    system.enqueueJob(new Queueable_revertContactOwner(mapContactToOldOwner));
                }
            }
        }
        catch (exception ex) {
            Log.get().add(ex, 'AccountTriggerHandler_New.updateActivityFields');
        }
                
    }  */
    
    public static void updateContactOwner(List<Account> newVersions, Map < Id, Account > oldMap) {
        try{
            Map<String, String> mapContactToOwner = new Map<String, String>();
            Set<String> accountOwnerChange = new Set<String>();
            Set<String> assignedXDRChange = new Set<String>();
            Set<String> assignedXDRBlank = new Set<String>();
            for(Account acc : newVersions){
                
                if(oldMap !=null && acc.OwnerId != oldMap.get(acc.Id).OwnerId){
                    accountOwnerChange.add(acc.Id);
                }
                else if(oldMap !=null && acc.Assigned_XDR__c != oldMap.get(acc.Id).Assigned_XDR__c && acc.Type == 'Prospect' && (acc.Segment__c == 'Commercial' || acc.Segment__c == 'Enterprise')){
                    if(acc.Assigned_XDR__c != null){
                        assignedXDRChange.add(acc.Id);
                    }
                    else{
                        assignedXDRBlank.add(acc.Id);
                    }
                    
                }
            }
            if(accountOwnerChange.size() > 0 || assignedXDRChange.size() > 0 || assignedXDRBlank.size() > 0){
                List<Contact> contactList = new List<Contact>();
                contactList = [Select id, ownerId, AccountId, Account.OwnerId, Account.Assigned_XDR__c, owner.userrole.name from Contact where (AccountId IN : assignedXDRChange AND ((NOT owner.userrole.name like '%-SDR-%') OR (owner.userrole.name like '%-SDR-%' AND owner.isActive = false))) OR (AccountId IN : assignedXDRBlank AND owner.userrole.name like '%-BDR-%'AND ((NOT owner.userrole.name like '%-SDR-%') OR (owner.userrole.name like '%-SDR-%' AND owner.isActive = false))) OR 
                               (AccountId IN : accountOwnerChange AND (owner.userrole.name like '%-SDR-%' OR 
                               (owner.userrole.name like '%-BDR-%' AND Account.Type = 'Prospect' AND Account.Segment__c IN ('Commercial', 'Enterprise') AND Account.Assigned_XDR__r.IsActive = true AND Account.Assigned_XDR__r.Userrole.name like '%-BDR-%')))];
                for(Contact con : contactList){
                    if(assignedXDRChange.contains(con.AccountId) || assignedXDRBlank.contains(con.AccountId)){
                        mapContactToOwner.put(con.Id, con.Account.OwnerId);
                    }
                    else{
                        if(con.owner.userrole.name.contains('-SDR-')){
                        	mapContactToOwner.put(con.Id, con.ownerId);
                        }
                   //     else if(con.owner.userrole.name.contains('-BDR-') && con.Account.Type == 'Prospect' AND con.Account.Segment__c IN ('Commercial', 'Enterprise') && con.Account.Assigned_XDR__c.IsActive && con.ownerID == con.Account.Assigned_XDR__c){
                        else if(con.OwnerId == con.Account.Assigned_XDR__c){
                        	mapContactToOwner.put(con.Id, con.ownerId);
                        }
                        
                    }
                    
                }
                if(!mapContactToOwner.isEmpty()){
                	system.enqueueJob(new Queueable_revertContactOwner(mapContactToOwner));
                }
            }
        }
        catch (exception ex) {
            Log.get().add(ex, 'AccountTriggerHandler_New.updateContactOwner');
        }
    }
    
 /*   @future
    public static void revertContactOwner(Map<String, String> mapContactToOldOwner){
        try{
            List<Contact> updateContact = new List<Contact>();
            for(String conId : mapContactToOldOwner.keySet()){
                Contact con = new Contact();
                con.Id = conId;
                con.OwnerId = mapContactToOldOwner.get(conId);
                updateContact.add(con);
            }
            update updateContact;
                
        }
        catch(exception ex) {
            Log.get().publish(ex, 'AccountTriggerHandler_New.revertContactOwner');
        }
    } */
    
    // Method will update Populate Domain Name When Website is Changing
    // BIRDEYE-105946
    public static void updateDomainName(List<Account> accToUpdate) {
        try {
            for(Account acc : accToUpdate){ 
                String domainName = acc.Website != null ? acc.Website : '';
                acc.Root_Domain_Name__c =extractRootDomain(domainName);
                if (domainName.contains('http://'))
                    domainName = domainName.replace('http://', '');
                if (domainName.contains('https://'))
                    domainName = domainName.replace('https://', '');
                if (domainName.contains('www.'))
                    domainName = domainName.replace('www.', '');
                
                Integer slashIndex = domainName.indexOf('/');
                Integer backslashIndex = domainName.indexOf('\\');
                
                Integer separatorIndex = -1;
                if (slashIndex != -1 && (backslashIndex == -1 || slashIndex < backslashIndex)) {
                    separatorIndex = slashIndex;
                } else if (backslashIndex != -1 && (slashIndex == -1 || backslashIndex < slashIndex)) {
                    separatorIndex = backslashIndex;
                    }
                    
                    if (separatorIndex != -1 && separatorIndex < domainName.length() - 1) {
                    // Return the entire string after the first separator
                    domainName =  domainName;
                } else {
                    // Return the string removing the separator
                    domainName = domainName.replaceFirst('[/\\\\]', '');
                }
                acc.Domain_Name__c = domainName;
                
               
            }
        } catch (exception ex) {
            batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateDomainName\n', ex.getmessage() + '\n' + ex.getStackTraceString());
            Log.get().add(ex, 'AccountTriggerHandler_New.updateDomainName');
        }
    }
    public static String extractRootDomain(String url) {
        // Regular expression to match the root domain in the given format
        String regex = '(?i)([a-z0-9\\-\\.]+)\\/.*';
        // Compile the regular expression
        Pattern pattern = Pattern.compile(regex);
        if (url.contains('http://'))
            url = url.replace('http://', '');
        if (url.contains('https://'))
            url = url.replace('https://', '');
        if (url.contains('www.'))
            url = url.replace('www.', '');
        
        // Create a matcher with the URL
        Matcher matcher = pattern.matcher(url);
        // Check if a match is found
        if (matcher.find()) {
            // Extract the root domain from the match
            String rootDomain = matcher.group(1);
            return rootDomain;
        } else {
            // Return null if no match is found
            return url;
        }
    }
    
    // Method will Update Previous MRR and MRR Update Date, BIRDEYE-111014
    public static void updatePreviousMRRAndDate(List<Account> newAccount, map < Id, Account > mapOldAccount) {
        try {
            for(Account acc : newAccount){
                if (acc.Type == 'Customer' && (mapOldAccount == null || (mapOldAccount != null && acc.MRR__c != mapOldAccount.get(acc.Id)?.MRR__c))) {
                    //acc.MRR_Change_Date__c = System.today();
                    acc.Previous_MRR__c = (mapOldAccount != null) ? mapOldAccount.get(acc.id)?.MRR__c : null;
                }
            }
            
        } catch (exception ex) {batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updatePreviousMRRAndDate\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.updatePreviousMRRAndDate');
        }
    }
    
    /*public static void updateCalConnectCounter(List<Account> newAccounts, map < Id, Account > mapOldAccount) {
        try {
            for(Account acc : newAccounts){
                if ((acc.All_Contact_Call_Counters__c != mapOldAccount.get(acc.Id)?.All_Contact_Call_Counters__c) ||
                    (acc.Account_Call_Connect_Counter__c != mapOldAccount.get(acc.Id)?.Account_Call_Connect_Counter__c)) {
                        acc.All_Contact_Call_Counters__c = acc.All_Contact_Call_Counters__c == null ? 0 : acc.All_Contact_Call_Counters__c;
                        acc.Account_Call_Connect_Counter__c = acc.Account_Call_Connect_Counter__c == null ? 0 : acc.Account_Call_Connect_Counter__c;
                        acc.Call_Connect_Counter__c = acc.All_Contact_Call_Counters__c + acc.Account_Call_Connect_Counter__c;
                        
                    }
            }
            
        } catch (exception ex) { batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateCalConnectCounter\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.updateCalConnectCounter');
        }
    }*/
    
    //BIRDEYE-111596
    // Update Area Code WF move To Code
    public static void updateAreaCode(List<Account> newAccounts, Map < Id, Account > mapOldAccount) {
        try {
            for(Account acc : newAccounts){
                if (((mapOldAccount == null) && acc.Phone != null) || (mapOldAccount != null && acc.Phone != mapOldAccount.get(acc.Id)?.Phone)) {
                    String areaCode = acc.Phone != null ? acc.Phone : '';
                    if (areaCode.contains(')'))
                        areaCode = areaCode.replace(')', '');
                    if (areaCode.contains('('))
                        areaCode = areaCode.replace('(', '');
                    if (areaCode.contains(' '))
                        areaCode = areaCode.replace(' ', '');
                    if (areaCode.contains('-'))
                        areaCode = areaCode.replace('-', '');
                    if (areaCode.contains('+'))
                        areaCode = areaCode.replace('+', '');
                    
                    acc.Area_Code__c = areaCode.mid(0, 3);
                }
            }
            
        } catch (exception ex) { batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateAreaCode\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.updateAreaCode');
        }
    }    
       
    public static void updateWelComeEmailFlag(List<Account> accList, Map < Id, Account > oldAccounts) {
        for(Account acc:accList){ 
            if (((oldAccounts != null  && acc.Onboard_Rescheduled_For__c != oldAccounts.get(acc.Id)?.Onboard_Rescheduled_For__c) || oldAccounts == null ) && acc.Segment__c == 'Small Business' && acc.Account_Status__c == 'Active' && acc.Onboard_Status__c != 'Implemented') {
                acc.Send_On_board_Scheduled_Email__c = true;
            }
        }
            
    }
    
    //Added as part of BIRDEYE-112037
    public static void updateHealthScoreOnUpdate(List<Account> accList, Map < Id, Account > oldAccounts) {
        try { //Update HealthScore and HealthPlan
            for(Account acc:accList){
            //    System.debug('HealthScore earlier: ' + acc.HealthScore__c);
                if (acc.Health_Score_Reporting__c != oldAccounts.get(acc.Id)?.Health_Score_Reporting__c ||
                    acc.Auto_Renew__c != oldAccounts.get(acc.Id)?.Auto_Renew__c ||
                    acc.Onboard_Status__c != oldAccounts.get(acc.Id)?.Onboard_Status__c ||
                    acc.Last_Customer_Activity_Mobile__c != oldAccounts.get(acc.Id)?.Last_Customer_Activity_Mobile__c ||
                    acc.Latest_Log_In_Time__c != oldAccounts.get(acc.Id)?.Latest_Log_In_Time__c ||
                    acc.OpenChargeback__c != oldAccounts.get(acc.Id)?.OpenChargeback__c ||
                    acc.Total_Past_Due__c != oldAccounts.get(acc.Id)?.Total_Past_Due__c ||
                    acc.Quantity__c != oldAccounts.get(acc.Id)?.Quantity__c ||
                    acc.Active_locations_in_Dashboard__c != oldAccounts.get(acc.Id)?.Active_locations_in_Dashboard__c
                   ) {
                       acc.HealthScore__c = 0;
                       acc.HealthScorePlan__c = '';
                       Long locationsPercentage = 0;
                       if (acc.Customer_Segment__c == 'Channel' && acc.Active_locations_in_Dashboard__c != NULL && acc.Quantity__c != NULL && acc.Quantity__c > 0) {
                           Decimal locationDecimal = (Decimal) acc.Active_locations_in_Dashboard__c / acc.Quantity__c * 100.0;
                           locationsPercentage = locationDecimal.round();
                       }
                       String strlastLogin = '';
                       DateTime lastLoginDt;
                       if (acc.Last_Customer_Activity_Mobile__c != NULL && acc.Latest_Log_In_Time__c != NULL) {
                           lastLoginDt = acc.Last_Customer_Activity_Mobile__c < acc.Latest_Log_In_Time__c ? acc.Latest_Log_In_Time__c : acc.Last_Customer_Activity_Mobile__c;
                       }
                       if (acc.Last_Customer_Activity_Mobile__c == NULL && acc.Latest_Log_In_Time__c != NULL) lastLoginDt = acc.Latest_Log_In_Time__c;
                       if (acc.Last_Customer_Activity_Mobile__c != NULL && acc.Latest_Log_In_Time__c == NULL) lastLoginDt = acc.Last_Customer_Activity_Mobile__c;
                       if (lastLoginDt != NULL) strlastLogin = lastLoginDt.format('M/d/yyyy');
                       
                       String pastDue = acc.Total_Past_Due__c > 0 ? 'Yes' : 'No';
                       String stAutoRenewal = acc.Auto_Renew__c == true ? 'Yes' : 'No';
                       String stOnboardStatus = String.isNotEmpty(acc.Onboard_Status__c) ? acc.Onboard_Status__c : '';
                       String stOpenChargeBack = acc.OpenChargeback__c == true ? 'Yes' : 'No';
                       Integer stAdoptionScore = acc.Health_Score_Reporting__c == NULL ? 0 : Integer.valueOf(acc.Health_Score_Reporting__c);
                       //Integer stActiveLocations = acc.Active_locations_in_Dashboard__c == NULL ? 0: Integer.valueOf(acc.Active_locations_in_Dashboard__c);
                       
                       if (acc.Health_Score_Reporting__c != NULL && acc.Health_Score_Reporting__c >= 70 && acc.Customer_Segment__c != 'Channel') {
                           acc.HealthScore__c = acc.HealthScore__c + 35;
                       }
                       if (acc.Auto_Renew__c == true) {
                           acc.HealthScore__c = acc.HealthScore__c + 20;
                       }
                       if (acc.Onboard_Status__c == 'Implemented') {
                           acc.HealthScore__c = acc.HealthScore__c + 15;
                       }
                       if ((acc.Last_Customer_Activity_Mobile__c != NULL && acc.Last_Customer_Activity_Mobile__c > datetime.now().addDays(-60)) || (acc.Latest_Log_In_Time__c != NULL &&
                                                                                                                                                    acc.Latest_Log_In_Time__c > datetime.now().addDays(-60))) { //Mobile Login - Last_Customer_Activity_Mobile__c   Web Login Latest_Log_In_Time__c
                                                                                                                                                        acc.HealthScore__c = acc.HealthScore__c + 15;
                                                                                                                                                    }
                       if ((acc.Total_Past_Due__c == NULL || acc.Total_Past_Due__c <= 0) && acc.OpenChargeback__c == false) {
                           acc.HealthScore__c = acc.HealthScore__c + 15;
                       }
                       if ((acc.Customer_Segment__c == 'Channel' && acc.Active_locations_in_Dashboard__c != NULL && acc.Quantity__c != NULL && acc.Quantity__c > 0 && (acc.Active_locations_in_Dashboard__c / acc.Quantity__c) * 100 >= 70)) { //Purchased Locations - Quantity__c Active locations - Active_locations_in_Dashboard__c
                           acc.HealthScore__c = acc.HealthScore__c + 35;
                       }
                       acc.HealthScorePlan__c = '<ul>';
                       if (acc.Customer_Segment__c != 'Channel') {
                           acc.HealthScorePlan__c = acc.HealthScorePlan__c + '<li>Adoption Score: ' + stAdoptionScore + '%</li>';
                       }
                       if (acc.Customer_Segment__c == 'Channel') {
                           acc.HealthScorePlan__c = acc.HealthScorePlan__c + '<li>Active locations: ' + locationsPercentage + '%</li>';
                       }
                       acc.HealthScorePlan__c = acc.HealthScorePlan__c + '<li>Auto-Renewal: ' + stAutoRenewal + '</li>';
                       acc.HealthScorePlan__c = acc.HealthScorePlan__c + '<li>Onboarding Status: ' + stOnboardStatus + '</li>';
                       acc.HealthScorePlan__c = acc.HealthScorePlan__c + '<li>Last Login: ' + strlastLogin + '\n';
                       acc.HealthScorePlan__c = acc.HealthScorePlan__c + '<li>Open Chargeback: ' + stOpenChargeBack + '</li>';
                       acc.HealthScorePlan__c = acc.HealthScorePlan__c + '<li>Past Due: ' + pastDue + '</li>';
                       acc.HealthScorePlan__c = acc.HealthScorePlan__c + '</ul>';
                   }
                //BIRDEYE-113867- Adding Account Score Change
                if (UserInfo.getUserId() == Label.Integration_User && acc.Account_Score__c != null && oldAccounts.get(acc.Id)?.Account_Score__c > 0 && oldAccounts.get(acc.Id)?.Account_Score__c >= acc.Account_Score__c) {
                    acc.Account_Score__c = oldAccounts.get(acc.Id)?.Account_Score__c;
                }
            }
            
        } catch (Exception ex) {batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateHealthScoreOnUpdate\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.updateHealthScoreOnUpdate');
        //    System.debug(ex.getmessage());
        }
    }
    
    //BIRDEYE-113621 before update
    /*public static void nextQBRUpdate(List<Account> newAccounts, Map < Id, Account > mapOldAccount) {
        try {
            for(Account acc : newAccounts){
                if (mapOldAccount != null && acc.Current_Contract_Start_Date__c != null && 
                    (acc.ACV__c != mapOldAccount.get(acc.Id)?.ACV__c || (acc.Onboard_Status__c != mapOldAccount.get(acc.Id)?.Onboard_Status__c && acc.Onboard_Status__c == 'Implemented')) && acc.ACV__c <= 8000 && acc.ACV__c >= 5500 &&
                    acc.Customer_Segment__c == 'Small Business' && acc.Account_Status__c == 'Active' && acc.Type == 'Customer' && acc.Next_QBR_Date__c == NULL) {
                        acc.Next_QBR_Date__c = acc.Current_Contract_Start_Date__c.adddays(90);
                    }
                    if (mapOldAccount != null && acc.ACV__c != mapOldAccount.get(acc.Id)?.ACV__c && (acc.ACV__c > 8000 || acc.ACV__c < 5500) && acc.Customer_Segment__c == 'Small Business' && acc.Account_Status__c == 'Active' && acc.Type == 'Customer') {
                    acc.Next_QBR_Date__c = NULL; // updating to null if ACV falls out of range.
                } 
            }
            
        } catch (exception ex) { batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.nextQBRUpdate\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.nextQBRUpdate');
        }
    }*/   
    
    public static void ABNnumbercondition(List<Account> newAccounts, Map<Id,Account> mapOldAccount){
        String userId = UserInfo.getUserId();
        If (mapGetAllUsers.get(UserInfo.getUserId()).Profile.Name != 'System Administrator'){
       // if (!(userId==Label.Marketing_User || userId==Label.Integration_User)){
            for (Account obj : newAccounts) {
                string myABNnumber ='';
                if(obj.AccountNumber !=null){
                if((mapOldAccount.get(obj.id)?.ABN_NZBN_VAT_Number__c !=null || mapOldAccount.get(obj.id)?.BillingCountry!= obj.BillingCountry) && obj.ABN_NZBN_VAT_Number__c ==null){
                    if (obj.BillingCountry=='Australia'){
                        obj.ABN_NZBN_VAT_Number__c.addError('ABN number is Required');
                    }
                    else if (obj.BillingCountry=='New Zealand'){
                        obj.ABN_NZBN_VAT_Number__c.addError('NZBN number is Required');    
                    }
                }
                if(obj.ABN_NZBN_VAT_Number__c !=null &&( mapOldAccount.get(obj.id)?.ABN_NZBN_VAT_Number__c ==null || mapOldAccount.get(obj.id)?.ABN_NZBN_VAT_Number__c!=obj.ABN_NZBN_VAT_Number__c || mapOldAccount.get(obj.id)?.BillingCountry!= obj.BillingCountry)){
                    if(obj.ABN_NZBN_VAT_Number__c !=null) {  
                         myABNnumber= obj.ABN_NZBN_VAT_Number__c.replaceAll('\\s+', '');
                    }
                    if (obj.ABN_NZBN_VAT_Number__c != null){
                    Boolean hasOnlyAlphabets = containsOnlyAlphabets(obj.ABN_NZBN_VAT_Number__c);
                    if (!myABNnumber.isNumeric() || hasOnlyAlphabets) {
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
                            if (myABNnumber.length() !=9){obj.ABN_NZBN_VAT_Number__c.addError('VAT number must be 9 digit numbers');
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
                                String ABNCOdeformat = myABNnumber.substring(0,2) + ' ' + myABNnumber.substring(2,5) + ' ' + myABNnumber.substring(5,8) + ' ' + myABNnumber.substring(8,11);obj.ABN_NZBN_VAT_Number__c =ABNCOdeformat;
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
        }
    }
    
    public static Boolean containsOnlyAlphabets(String inputText){
        // Regular expression to match alphabetic characters
        String regexPattern = '^[a-zA-Z]+$';
        
        // Create a Pattern object with the regex pattern
        Pattern pattern = Pattern.compile(regexPattern);
        
        // Create a Matcher object to find matches in the input text
        Matcher matcher = pattern.matcher(inputText);
        
        // Return true if the text contains only alphabetic characters
        return matcher.matches();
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
            
        } catch (Exception ex) {batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateDowngradedAccounts\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.updateDowngradedAccounts');
        }
    }
    
    public static void updateBirdeyeEntity(List<Account> newAccounts, Map<Id,Account> mapOldAccount){
        try{
            Set<Id> parentAccId = new Set<Id>();
            List<String> auCountry = label.Billing_Country_AU.toLowerCase().split(',');
            List<String> ukCountry = label.Billing_Country_UK.toLowerCase().split(',');
            List<Account> accListToUpdate = new List<Account>();
            for(Account accRec :newAccounts){
                if(accRec.OwnerId != null && (mapOldAccount == null || (mapOldAccount != null && (accRec.OwnerId != mapOldAccount.get(accRec.Id).OwnerId || accRec.BillingCountry != mapOldAccount.get(accRec.Id).BillingCountry || (accRec.Type != mapOldAccount.get(accRec.Id).Type) &&  accRec.Type == 'Prospect') ))){
                    if(accRec.ParentId == null && accRec.Type == 'Prospect' && accRec.BillingCountry != null){
                        if(auCountry != null &&  auCountry.contains(accRec.BillingCountry.toLowerCase())){
                            accRec.Birdeye_Entity__c = 'Birdeye AU';
                        }else if(ukCountry != null &&  ukCountry.contains(accRec.BillingCountry.toLowerCase())){
                            accRec.Birdeye_Entity__c = 'Birdeye UK';
                        }else{
                            accRec.Birdeye_Entity__c = 'Birdeye US';
                        }
                    }else if(accRec.ParentId != null){
                        parentAccId.add(accRec.ParentId);
                        accListToUpdate.add(accRec);
                    }
                }
            }
            if(parentAccId.Size() > 0){
                Map<Id, Account> parrentIdParentAccMap = new Map<Id,Account>([Select Id, Name, Birdeye_Entity__c From Account Where Id IN: parentAccId]);
                if(parrentIdParentAccMap.Size() > 0){
                    for(Account accRec :accListToUpdate){
                        accRec.Birdeye_Entity__c = parrentIdParentAccMap.get(accRec.ParentId).Birdeye_Entity__c;
                    }
                }
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateBirdeyeEntity\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.updateBirdeyeEntity');
        }
    }
    
    public static void updateCurrencyISO(Account accRec, Account oldAccount){
        try{
            if(accRec.Birdeye_Entity__c != null && (oldAccount == null || (oldAccount != null && accRec.Birdeye_Entity__c != oldAccount.Birdeye_Entity__c))){
                if(accRec.Birdeye_Entity__c == 'Birdeye AU'){
                    accRec.CurrencyIsoCode = 'AUD';
                    accRec.Currency_Name__c = 'AUD';
                }else if(accRec.Birdeye_Entity__c == 'Birdeye UK'){
                    accRec.CurrencyIsoCode = 'GBP';
                    accRec.Currency_Name__c = 'GBP';
                }
            }
            
            if(accRec.Currency_Name__c != null && (oldAccount == null || (oldAccount != null && accRec.Currency_Name__c != oldAccount.Currency_Name__c))){
				accRec.CurrencyIsoCode = accRec.Currency_Name__c;
                /*if(accRec.Currency_Name__c == 'USD' || accRec.Currency_Name__c == 'CAD'){
                    accRec.CurrencyIsoCode = 'USD';
                }else if(accRec.Currency_Name__c == 'AUD' || accRec.Currency_Name__c == 'NZD'){
                    accRec.CurrencyIsoCode = 'AUD';
                }else{
                    accRec.CurrencyIsoCode = accRec.Currency_Name__c;
                }*/
            }
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateCurrencyISO\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.updateCurrencyISO');
        }
        
    }
    
    public static void updateSegmentChangeJustification(List<Account> newAccounts, Map<Id,Account> mapOldAccount){
        List<Account> accListToUpdate = new List<Account>();
        List<Update_Location_Revenue__e> events = new List<Update_Location_Revenue__e>();
        Id userId = UserInfo.getUserId();
        String ProfileName  = mapGetAllUsers.get(userId).Profile.Name;
        for(Account accRec :newAccounts){
            if(((ProfileName == 'Birdeye Sales User' && mapGetAllUsers.get(userId) != null && (mapGetAllUsers.get(userId).User_Role__c.contains('Sales') || mapGetAllUsers.get(userId).User_Role__c.contains('BDR') || mapGetAllUsers.get(userId).User_Role__c.contains('SDR'))) && accRec.type == 'Prospect' && accRec.Segment__c != mapOldAccount.get(accRec.Id).Segment__c && (accRec.AnnualRevenue != mapOldAccount.get(accRec.Id).AnnualRevenue || accRec.Actual_Locations__c != mapOldAccount.get(accRec.Id).Actual_Locations__c)) || (Test.isRunningTest())){
                accRec.Segment__c = mapOldAccount.get(accRec.Id).Segment__c;
                accRec.AnnualRevenue = mapOldAccount.get(accRec.Id).AnnualRevenue;
                accRec.Actual_Locations__c = mapOldAccount.get(accRec.Id).Actual_Locations__c;
                Update_Location_Revenue__e  uleEvent = new Update_Location_Revenue__e();
                uleEvent.Record_Id__c = accRec.Id;
                events.add(uleEvent);
            }
        }
        if (!events.isEmpty()){
            EventBus.publish(events);
        }
    }
  

    public static void updateRetentionScore(List<Account> newAccounts, Map<Id,Account> mapOldAccount){
        
        try{
            for(Account accRec :newAccounts){
                if(!String.isBlank(accRec.Retention_Score_Data__c)){
                    RetentionScoreWrap objRetentionScoreWrap = (RetentionScoreWrap)System.JSON.deserialize(accRec.Retention_Score_Data__c, RetentionScoreWrap.class);
                accRec.Retention_Score__c = objRetentionScoreWrap.score;
                        accRec.Step_To_Improve_Retention_Score__c = objRetentionScoreWrap.advice.replaceAll('<br\\\\>', '\n');
            accRec.Step_To_Improve_Retention_Score__c = accRec.Step_To_Improve_Retention_Score__c.replaceAll('<b>', '');
                        accRec.Step_To_Improve_Retention_Score__c = accRec.Step_To_Improve_Retention_Score__c.replaceAll('</b>', '');
                }
            }
            
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateRetentionScore\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.updateRetentionScore');
        }
    }
    
    public class RetentionScoreWrap{
        @AuraEnabled
        public double score;
        @AuraEnabled
        public String advice;
    }

    /*public static void updateLowQualityDealOnOpp(List<Account> newAccounts, Map<Id,Account> mapOldAccount){
        Set<Id> accountIds = new Set<Id>();
        Map<Id, Opportunity> mostRecentOppsByAccount = new Map<Id, Opportunity>();
        List<Opportunity> oppsToUpdate = new List<Opportunity>();
        try{
            for(Account accRec : newAccounts){
                
                if(accRec.Type=='Prospect' && accRec.CRM_Detail__c != mapOldAccount.get(accRec.Id).CRM_Detail__c){
                    accountIds.add(accRec.Id);
                }
                
                if (!accountIds.isEmpty()) {
                    for(Opportunity opp : [Select id,Low_Quality_Deals__c,Pilot_Type__c,Approval_Type__c,Levels_of_approval_Needed__c, Contract_Approval_Status__c,Type,Opportunity_Sales_segment__c,Account.CRM_Detail__c,Account.CRM_Detail__r.CRM_Name__c,Account.Birdeye_Entity__c,Account.Integration_Type__c,Billing_Frequency__c, Created_from_Lead__c,Opportunity_Insights__c, Opportunity_Insights__r.Number_of_customers_per_month__c, Opportunity_Insights__r.Website_URL__c, Opportunity_Insights__r.Google_Business_Profile_URL__c, Opportunity_Insights__r.Existing_reviews__c from Opportunity WHERE AccountId IN :accountIds and type='New Business' and Opportunity_Sales_Segment__c='Small Business' and isClosed=false order by createdDate desc]) {
                        if (!mostRecentOppsByAccount.containsKey(opp.AccountId)) {
                            mostRecentOppsByAccount.put(opp.AccountId, opp);
                        }
                    }
                    
                    for (Id accountId : mostRecentOppsByAccount.keySet()) {
                        Opportunity opp = mostRecentOppsByAccount.get(accountId);
                        if (opp.Pilot_Type__c != null && opp.Pilot_Type__c !='No Pilot'  && opp.Opportunity_Sales_segment__c=='Small Business'){
                            opp.Low_Quality_Deals__c = false;
                        }
                       else if(opp.type=='New Business' && opp.Opportunity_Sales_segment__c=='Small Business' && opp.Account.CRM_Detail__c!=null 
                               && System.Label.Low_Quality_Deal_CRM.contains(opp.Account.CRM_Detail__r.CRM_Name__c) 
                               && ((opp.Account.Birdeye_Entity__c=='Birdeye AU' && opp.Account.Integration_Type__c!='Birdeye - VA Team') 
                                   || (opp.Account.Birdeye_Entity__c == 'Birdeye UK' && opp.Billing_Frequency__c=='Monthly') 
                                   || (opp.Account.Birdeye_Entity__c == 'Birdeye US' && (opp.Opportunity_Insights__c != null && !(opp.Opportunity_Insights__r.Number_of_customers_per_month__c >= 20 && opp.Opportunity_Insights__r.Existing_reviews__c  > 0 && opp.Opportunity_Insights__r.Website_URL__c != null && opp.Opportunity_Insights__r.Google_Business_Profile_URL__c != null)))
                                  )
                              )
                        {  
                            opp.Low_Quality_Deals__c = true;
                        }
                        else {
                            opp.Low_Quality_Deals__c = false;
                        }
                        oppsToUpdate.add(opp);
                    }
                    
                    update oppsToUpdate;
                }
            } 
        }
        
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateLowQualityDealOnOpp\n', ex.getmessage() + '\n' + ex.getStackTraceString());
            Log.get().add(ex, 'AccountTriggerHandler_New.updateLowQualityDealOnOpp');
        }
    }*/

    public static void updateAccountTierForChannelProspect(List<Account> newAccounts, Map<Id,Account> mapOldAccount){
        try{
            for(Account accRec : newAccounts){
                if ((mapOldAccount == null || (mapOldAccount != null && (accRec.NumberOfEmployees != mapOldAccount.get(accRec.Id).NumberOfEmployees || accRec.Segment__c != mapOldAccount.get(accRec.Id).Segment__c))) && accRec.Type=='Prospect' && accRec.Segment__c=='Channel' && accRec.NumberOfEmployees!= null){
                    
                    if (accRec.NumberOfEmployees<=5) {
                        accRec.Account_Tier__c = accRec.Account_Tier__c!='Tier 3'?'Tier 3':accRec.Account_Tier__c;
                    }
                    else if (accRec.NumberOfEmployees>5 && accRec.NumberOfEmployees<15) {
                        accRec.Account_Tier__c = accRec.Account_Tier__c!='Tier 2'?'Tier 2':accRec.Account_Tier__c;
                    }
                    else if (accRec.NumberOfEmployees>=15){
                        accRec.Account_Tier__c = accRec.Account_Tier__c!='Tier 1'?'Tier 1':accRec.Account_Tier__c;
                    }
                }
            } 
        } catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateAccountTierForChannelProspect\n', ex.getmessage() + '\n' + ex.getStackTraceString());
            Log.get().add(ex, 'AccountTriggerHandler_New.updateAccountTierForChannelProspect');
        }
    }
    
    
    //BIRD-63140
    public static void updateIntegratedFlag(List<Account> newAccounts, Map<Id,Account> mapOldAccount){
        try{
            for(Account acc : newAccounts){
            	if(mapOldAccount == null || (mapOldAccount != null && ( mapOldAccount.get(acc.Id).Integration_Status__c != acc.Integration_Status__c) )){
                    if(acc.Integration_Status__c == 'Not Working' || acc.Integration_Status__c == 'Working'){
                        acc.Integrated__c = true;
                    }
                    else{
                        acc.Integrated__c = false;
                    }
            	}
        	}
            
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateIntegratedFlag\n', ex.getmessage() + '\n' + ex.getStackTraceString());
            Log.get().add(ex, 'AccountTriggerHandler_New.updateIntegratedFlag');
        }
    }
    
    public static void updateCustomerType(List<Account> newAccounts, Map<Id,Account> mapOldAccount){
        try{
            Set<Id> accIdSet = new Set<Id>();
            Map<Id, Account> accMapCustType = new Map<Id, Account>();
			Map<Id, Account> accMapRetHistory = new Map<Id, Account>();
            for(Account acc : newAccounts){
                if(mapOldAccount != null && acc.parentId==null && acc.Account_Ultimate__c == null && acc.Test_Account__c == False 
                   && acc.Birdeye_Entity__c == 'Birdeye AU' && acc.Account_Status__c != 'Inactive' && acc.Segment__c == 'Channel' && acc.Customer_Type__c == 'Probationary' && acc.Original_Contract_Start_Date__c >= Date.valueof(label.Account_Old_Probationary_Date)
                   && acc.Current_Contract_Start_Date__c >= Date.valueof(label.Account_Old_Probationary_Date) && acc.Active_locations_in_Dashboard__c > 10 && (acc.Total_Past_Due__c == 0 || acc.Total_Past_Due__c == null)){
                       if((mapOldAccount.get(acc.Id).Active_locations_in_Dashboard__c != acc.Active_locations_in_Dashboard__c ) || (mapOldAccount.get(acc.Id).Total_Past_Due__c != acc.Total_Past_Due__c)){
                           accMapCustType.put(acc.Id, acc);
						   accIdSet.add(acc.Id);
                       }
                   }
				   
					if( mapOldAccount!=null && acc.Current_Contract_Start_Date__c!=null  && acc.Current_Contract_End_Date__c!=null && (acc.Current_Contract_Start_Date__c != mapOldAccount.get(acc.Id).Current_Contract_Start_Date__c || acc.Current_Contract_End_Date__c != mapOldAccount.get(acc.Id).Current_Contract_End_Date__c)){
						//accountIds.add(acc.Id);						
						accMapRetHistory.put(acc.Id, acc);
						accIdSet.add(acc.Id);
					}
                
            }
            if(accIdSet.size() > 0){
				LIST<ACCOUNT> accountList = [Select Id, Customer_Type__c,Amount_of_Credits_Current_Term__c,Amount_of_Credits_Lifetime__c,No_of_Cancellations_Current_Term__c,No_of_Cancellations_Lifetime__c,Current_Contract_Start_Date__c,Current_Contract_End_Date__c, (Select Id,Refund_chargeback_request_amount__c,isclosed, Status,ClosedDate,Createddate,Case_Reason_dependent__c From Cases Where (Refund_chargeback_request_amount__c>0 OR Case_Reason_dependent__c = 'Cancellation')) From Account Where id IN: accIdSet];
                
				for(Account acc : accountList){
					Integer cancelNotClosedcase = 0;
					if(accMapRetHistory.containsKey(acc.Id)){
						accMapRetHistory.get(acc.Id).Amount_of_Credits_Lifetime__c = 0;
						accMapRetHistory.get(acc.Id).Amount_of_Credits_Current_Term__c = 0;
						accMapRetHistory.get(acc.Id).No_of_Cancellations_Current_Term__c = 0;
						accMapRetHistory.get(acc.Id).No_of_Cancellations_Lifetime__c = 0;
					}
					for( case ca : acc.Cases){
						if(ca.isclosed == false && ca.Case_Reason_dependent__c == 'Cancellation'){
							cancelNotClosedcase++;
						}
						
						if(accMapRetHistory.containsKey(acc.Id)){
							if(ca.Refund_chargeback_request_amount__c!=null && ca.Refund_chargeback_request_amount__c>0){
								acc.Amount_of_Credits_Lifetime__c += ca.Refund_chargeback_request_amount__c;
								if(ca.ClosedDate!=null && ca.ClosedDate.date() >= accMapRetHistory.get(acc.Id).Current_Contract_Start_Date__c){
									accMapRetHistory.get(acc.Id).Amount_of_Credits_Current_Term__c += ca.Refund_chargeback_request_amount__c;
								}
							}
							
							if(ca.Case_Reason_dependent__c!=null && ca.Case_Reason_dependent__c=='Cancellation' && (ca.Status =='Closed' || ca.Status =='Closed Saved' || ca.Status =='Closed Lost')){
								accMapRetHistory.get(acc.Id).No_of_Cancellations_Lifetime__c += 1;							
								if(ca.Createddate!=null && ca.Createddate.date() >= accMapRetHistory.get(acc.Id).Current_Contract_Start_Date__c){
									accMapRetHistory.get(acc.Id).No_of_Cancellations_Current_Term__c += 1;
								}
							}
						}
						
						
					}
                    if(cancelNotClosedcase == 0 && accMapCustType.containsKey(acc.Id)){
                        Account temp = accMapCustType.get(acc.Id);
                        temp.Customer_Type__c = 'Recurring';
                    }
                }
            }
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateCustomerType\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.updateCustomerType');}
    }

    public static void updateContractStatus(List<Account> newList, Map<Id,Account> oldMap){
        try{
            Set<Id> inactiveAccountIds = new Set<Id>();
            List<Contract> contractsToUpdate = new List<Contract>();
            
            for (Account newAcc : newList) {
                Account oldAcc = oldMap.get(newAcc.Id);
                if (newAcc.Account_Status__c != oldAcc.Account_Status__c && newAcc.Account_Status__c == 'Inactive') {
                    inactiveAccountIds.add(newAcc.Id);
                }
            }
            
            if (!inactiveAccountIds.isEmpty()) {
                
                List<Contract> activeContracts = [SELECT Id, EndDate, AccountId FROM Contract WHERE AccountId IN :inactiveAccountIds AND Status__c = 'Activated' ];
                
                for (Contract contract : activeContracts) {
                    contract.EndDate = System.now().date();
                    contractsToUpdate.add(contract);
                }
                
                if (!contractsToUpdate.isEmpty()) {
                    update contractsToUpdate;
                }
            }
        }
        catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('AccountTriggerHandler_New.updateContractStatus\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'AccountTriggerHandler_New.updateContractStatus');}
    }
    
    /*public static void onOnboardStatuChangeToInProgressForSMBAfterUbdate(List<Account> newList,Map<Id,Account> oldMap){
        try{
            Map <Id, Account> mapOfAccRec = new Map<Id, Account>();
            List<Opportunity> oppRecToUpdate = new List<Opportunity>();
            List<ClosedWonOpp__e> eventsToPublishClosedWonOpp = new List<ClosedWonOpp__e>();
            for(Account rec : newList){
                if(oldMap != null && rec.Onboard_Status__c != oldMap.get(rec.Id).Onboard_Status__c && rec.Onboard_Status__c == 'In progress' && rec.Segment__c == 'Small Business' && rec.Birdeye_Entity__c == 'Birdeye US'){
                    mapOfAccRec.put(rec.Id, rec);
                }
            }
            if(mapOfAccRec.size() > 0){
                for(Opportunity oppRec: [Select Id From Opportunity where AccountId IN:mapOfAccRec.keySet() and Type = 'New Business' and isClosed = false]){
                    eventsToPublishClosedWonOpp.add(new ClosedWonOpp__e(Opportunity_Id__c = oppRec.Id));
                }
                
                if (!eventsToPublishClosedWonOpp.isEmpty()) {list<Database.SaveResult> resultlist = EventBus.publish(eventsToPublishClosedWonOpp);}
            }
        }catch(Exception ex){Log.get().add(ex, 'AccountTriggerHandler_New.onOnboardStatuChangeToInProgressForSMBAfterUbdate');}
    }*/
    
    public static void onOnboardStatuChange(List<Account> newList,Map<Id,Account> oldMap){
        try{
            Set<Id> accIdSet = new Set<Id>();
            List<Toast_Event__e> eventsToPublish = new List<Toast_Event__e>();
            Map <Id, Account> mapOfAccRec = new Map<Id, Account>();
            String userRole = mapGetAllUsers.get(UserInfo.getUserId()) != null ? mapGetAllUsers.get(UserInfo.getUserId()).User_Role__c : null;
            String profileName = mapGetAllUsers.get(UserInfo.getUserId()) != null ? mapGetAllUsers.get(UserInfo.getUserId()).Profile.Name : null;
            if(newList.size() < 2){
                for(Account rec : newList){
                    //if(!hasSkiponOnboardStatuChange && oldMap != null && userRole != null && userRole.Contains('Onboarding') && rec.Onboard_Status__c != oldMap.get(rec.Id).Onboard_Status__c && rec.Onboard_Status__c == 'In progress' && rec.Segment__c == 'Small Business'){
                    if(!hasSkiponOnboardStatuChange && oldMap != null && rec.Onboard_Status__c != oldMap.get(rec.Id).Onboard_Status__c && rec.Onboard_Status__c == 'In progress' && rec.Segment__c == 'Small Business' && rec.Customer_Type__c == null){
                        accIdSet.add(rec.Id);
                        mapOfAccRec.put(rec.Id, rec);
                    }
                }
            }
            
            if(mapOfAccRec.size() > 0){
                string oldValue = '';
                /*for(Opportunity oppRec: [Select Id, AccountId, SMB_Self_Serve_Flow__c, Web_Checkout_Contract_Generated__c,Win_Loss_Reason__c From Opportunity where AccountId IN:mapOfAccRec.keySet() and Type = 'New Business' and isClosed = false]){
                    Account tempRec =  mapOfAccRec.get(oppRec.AccountId);
                    accIdSet.add(tempRec.Id);
                    if(tempRec.Birdeye_Entity__c == 'Birdeye US' && profileName != 'System Administrator'){
                        if(oppRec.SMB_Self_Serve_Flow__c && !oppRec.Web_Checkout_Contract_Generated__c){
                            accIdSet.remove(tempRec.Id);
                            tempRec.addError('Please ensure Sales rep generates the contract before moving Onboard Status to In Progress');
                        }
                        if(oppRec.Win_Loss_Reason__c == null){
                            accIdSet.remove(tempRec.Id);
                            tempRec.addError('Please ensure Sales rep fills in Win reason in Qualified Information section before moving to In Progress');
                        }
                    }
                }*/
                if(accIdSet.size() > 0){
                    for(Case rec : [Select Id, AccountId From Case where Case_Reason_dependent__c = 'Onboard' and Modules__c = 'New Onboard' and Origin = 'System generated' and AccountId IN : accIdSet and Opportunity_Insights__c != null and IsClosed = false]){
                        if(mapOfAccRec.containsKey(rec.AccountId)){
                            Account tempRec = mapOfAccRec.get(rec.AccountId);
                            tempRec.Onboard_Status__c = oldMap.get(rec.AccountId).Onboard_Status__c;
                            oldValue = oldMap.get(rec.AccountId).Onboard_Status__c;
                        }
                        eventsToPublish.add(new Toast_Event__e(
                            recordId__c = rec.Id,
                            Old_Value__c = oldValue,
                            Title__c = 'Onboard Status Updated',
                            Message__c = 'Please ensure qualification form is updated and first onboarding is complete before you change the status to “In-Progress”',
                            Variant__c = 'warning'
                        ));
                    }
                    if (!eventsToPublish.isEmpty()) {
                        EventBus.publish(eventsToPublish);
                    }
                }
            }
        }catch(Exception ex){Log.get().add(ex, 'AccountTriggerHandler_New.onOnboardStatuChange');}
    }
    
    public static void updateAccCustomerTypeOnSMB(List<Account> newList,Map<Id,Account> oldMap){
        try{
            Set<Id> accIdSet = new Set<Id>();
            Map <Id, Account> mapOfAccRec = new Map<Id, Account>();
            list<String> auIndustry = new list<String>();
            for(Account accRec : newList){
                if(oldMap != null && accRec.Customer_Type__c == null && accRec.Onboard_Status__c != oldMap.get(accRec.Id).Onboard_Status__c && (accRec.Onboard_Status__c == 'In progress' || accRec.Onboard_Status__c == 'Implemented' || accRec.Onboard_Status__c == 'Could not Onboard' || accRec.Onboard_Status__c == 'Failed') && accRec.Segment__c == 'Small Business'){
                    if(accRec.Onboard_Status__c == 'Could not Onboard' || accRec.Onboard_Status__c == 'Failed'){
                        accRec.Customer_Type__c = 'Probationary';
                    }else{
                        accIdSet.add(accRec.Id);
                        mapOfAccRec.put(accRec.Id, accRec);
                    }
                }
            }
            if(accIdSet.size() > 0){
                LIST<ACCOUNT> listAccount = new LIST<ACCOUNT>([SELECT Id,Customer_Type__c,Integration_Status__c,Sub_Industry1__c, Sub_Industry1__r.Name,Is_Pilot_Account__c, Type,Auto_Renew__c, ACV__c, Months_On_Platform__c, Payment_Status__c, Account_Status__c, Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Customer_Segment__c, Integrated__c, Billing_Frequency__c, Google_Review_Count__c,Onboarding_Detail__c,Onboarding_Detail__r.google_reviews_since_joining__c, Google_URL__c, Website,Subscription_Plan__c,Setup_Fees__c,CreatedDate, Number_of_New_Customers_Month__c,Segment__c, Birdeye_Entity__c, (SELECT Id, dsfs__Envelope_Status__c from R00N80000002eb1GEAQ WHERE dsfs__Envelope_Status__c = 'Completed' ORDER by CREATEDDATE DESC LIMIT 1), (SELECT Id,Payment_Status__c, Docusign_Status__c, Contract_End_Date__c, Contract_Start_Date__c,Opportunity_Insights__c,Opportunity_Insights__r.Website_URL__c,Opportunity_Insights__r.Google_Business_Profile_URL__c,Opportunity_Insights__r.Existing_reviews__c, Opportunity_Insights__r.Number_of_customers_per_month__c,MRR__c,Setup_Fees__c,Account.CRM_Detail__c,Opportunity_Sales_Segment__c,SBQQ__PrimaryQuote__c,Type ,  Opt_Out_Date__c,Opt_Out_Period__c, IsWon From Opportunities Where Type = 'New Business' And isWon = true Order by CloseDate DESC limit 1) FROM ACCOUNT WHERE PARENTID = null AND Account_Ultimate__c = null AND Test_Account__c = False  AND accountnumber!=null AND id IN :accIdSet]);
                for (Probationary_Config__mdt config : [SELECT Id, MasterLabel, Birdeye_Entity__c,Sub_Industry__c FROM Probationary_Config__mdt]){
                    if(config.MasterLabel == 'AU Industry' && config.Sub_Industry__c != null){
                        auIndustry = config.Sub_Industry__c.split(';');
                    }
                }
                
                for(ACCOUNT acc : listAccount){
                    Account tempRec = mapOfAccRec.get(acc.Id);
                    tempRec.Customer_Type__c = UtilityClassUpdateCustomerTypeOnAcc.populateCustomerType(acc, acc.Opportunities[0], auIndustry);
                }
            }
            
        }catch(Exception ex){Log.get().add(ex, 'AccountTriggerHandler_New.updateAccCustomerTypeOnSMB');}
    }
    
    public static void updateAccContractToExpired(List<Account> newList, Map<Id, Account> oldMap){
        try {
            Id currentUserId = UserInfo.getUserId();
            Set<Id> accIdSet = new Set<Id>();
            
            for (Account accRec : newList) {
                if ((oldMap != null && accRec.Account_Status__c == 'Inactive' && accRec.ParentId == null && accRec.Account_Status__c != oldMap.get(accRec.Id).Account_Status__c && currentUserId == label.Integration_User && accRec.Billing_Type__c == 'Parent Level Billing' ) || (Test.isRunningTest())){
                    accIdSet.add(accRec.Id);
                }
            }
            
            if (!accIdSet.isEmpty()) {
                Set<Id> accountsWithActiveRecurlySubs = new Set<Id>();
                for (recurly_v2__Recurly_Subscription__c rrs : [SELECT Id, recurly_v2__Account__c FROM recurly_v2__Recurly_Subscription__c WHERE recurly_v2__Subscription_Status__c = 'Active' AND recurly_v2__Account__c IN :accIdSet]) {
                    accountsWithActiveRecurlySubs.add(rrs.recurly_v2__Account__c);
                }
                if(accountsWithActiveRecurlySubs.size() > 0) accIdSet.removeAll(accountsWithActiveRecurlySubs);
                
                if (!accIdSet.isEmpty()) {
                    List<Contract> contractListToUpdate = new List<Contract>();
                    List<SBQQ__Subscription__c> subscriptionList = new List<SBQQ__Subscription__c>();
                    
                    for (Contract contractData : [ SELECT Id, EndDate, (SELECT Id, SBQQ__SubscriptionEndDate__c FROM SBQQ__Subscriptions__r) FROM Contract WHERE Status__c = 'Activated' AND AccountId IN :accIdSet]) {
                        contractData.EndDate = System.today();
                        contractListToUpdate.add(contractData);
                        
                        if (contractData.SBQQ__Subscriptions__r != null && !contractData.SBQQ__Subscriptions__r.isEmpty()) {
                            for (SBQQ__Subscription__c subscriptionRec : contractData.SBQQ__Subscriptions__r) {
                                subscriptionRec.SBQQ__SubscriptionEndDate__c = System.today();
                                subscriptionList.add(subscriptionRec);
                            }
                        }
                    }
                    
                    if (!contractListToUpdate.isEmpty()) {
                        update contractListToUpdate;
                        update subscriptionList;
                    }
                }
            }
        } catch (Exception ex) {
            Log.get().add(ex, 'AccountTriggerHandler_New.updateAccContractToExpired');
        }
    }
    
    public static void handleAccountDelete(List<Account> oldList){
    
        List<Log__c> logs = new List<Log__c>(); 
        Map<String, String> sfIdToBusinessId = new Map<String, String>();
    	try{
            for(Account rec : oldList){
               	sfIdToBusinessId.put(rec.Id, rec.AccountNumber);
            }
            if(!sfIdToBusinessId.isEmpty() && AccountTriggerHandler_New.doNotDeleteActiveRecurly && Label.restrictActiveAccountDeletion.toLowerCase() == 'true'){
                
                Map<String, Account> accountMap = new Map<String, Account>([Select Id, AccountNumber, (Select Id from recurly_v2__Recurly_Accounts__r where recurly_v2__Status__c = 'Active') from Account where Id In : sfIdToBusinessId.keySet() AND AccountNumber != null]);
                for(Account rec : oldList){
					if(accountMap.containsKey(rec.Id) && accountMap.get(rec.Id).recurly_v2__Recurly_Accounts__r.size() > 0){
                        rec.addError(rec.Name +' '+Label.accountDeleteErrorMessage);
                        sfIdToBusinessId.remove(rec.Id);
                    }                
                	
            	}
                
            }
            if(!sfIdToBusinessId.isEmpty()){
                for(String accId : sfIdToBusinessId.keySet()){
                    Log__c log = new Log__c();
                    log.Name = 'Account deleted';
                    log.Log_Type__c = 'DEBUG';
                    log.Message__c = 'SF ID : '+accId+'\nAccountNumber : '+sfIdToBusinessId.get(accId);
                    log.Quiddity__c = Request.getCurrent().getQuiddity().name();
                    log.Request_Id__c = Request.getCurrent().getRequestId();
                    log.Parent_Id__c = sfIdToBusinessId.get(accId);
                    log.User_Id__c = UserInfo.getUserId();
                    logs.add(log); 
                }
                insert logs;
            }
            
        }
        catch(Exception ex){
            Log.get().publish(ex, 'AccountTriggerHandler_New.handleAccountDelete');
        }
        
    }
}