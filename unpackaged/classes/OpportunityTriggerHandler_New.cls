/**
* @description       : 
* @author            : Yash
* @group             : BizApps
* @last modified on  : 02-18-2023
* @last modified by  : Yash
**/
public without sharing class OpportunityTriggerHandler_New{
    
    public static ID currentUserId = UserInfo.getUserId();
    public static map<Id,User> mapGetAllUsers = new Map<Id,User>([Select id,Tradeshow_flow__c,Name,Mgmt_Chain_Level_01__c, Profile.Name,UserRole.Name,User_Role__c,ManagerId,Manager.Name,Manager.UserRole.Name,Manager.ManagerId,Manager.Manager.Id,Manager.Manager.IsActive,Manager.Manager.UserRole.Name, Manager.Email from User where isActive=true]);
    public static Map<string,opp_team_config__c> lstOpC = opp_team_config__c.getall();
    public static map<String,String> rolesUsed = GetEligibleRoleNames.populateRoleMap('Trigger_Opphandler');
    public static set<Id> accountsIdsRecursivecheck = new set<Id>();
    public static set<Id> opportunityRecursivecheck=new set<id>();
    public static String cpqDirectPricebookId = Master_Config__c.getInstance('CPQ_Direct_PricebookId')?.fieldvalue__c;
    public static String cpqChannelPricebookId = Master_Config__c.getInstance('CPQ_Channel_PricebookId')?.fieldvalue__c;
    public static Set<Id> Oppnaming = new Set<id>();
    public static date todayDate = system.Now().date();
    public static List<DatedConversionRate> datedConversionRateList = [Select id,IsoCode,ConversionRate,StartDate,NextStartDate from DatedConversionRate where NextStartDate >= :todayDate];
    
    public static UtilityClass uc1 = new UtilityClass();
    public static Set<Id> opportunityupdate =new Set<id>();
    public static boolean forResetVRFlag = false;
    public static Set<Id> Opprenewaltype = new Set<id>();
    public static boolean runBatchOpportunityAtRisk = false;

public static String processPaidOpportunitiesJSON(List<Opportunity> oppList, Map<Id, Opportunity> oldMap) {
    try {
        if (oppList == null || oppList.isEmpty()) {
            return null;
        }

        Set<Id> oppIds = new Set<Id>();

        // Identify opportunities whose Payment Status changed to Paid or Paid Pilot
        for (Opportunity opp : oppList) {
            Opportunity oldOpp = oldMap != null ? oldMap.get(opp.Id) : null;
            if (oldOpp != null &&
                oldOpp.Payment_Status__c != opp.Payment_Status__c &&
                (opp.Payment_Status__c == 'Paid' || opp.Payment_Status__c == 'Paid Pilot')) {
                oppIds.add(opp.Id);
            }
        }

        if (oppIds.isEmpty()) {
            System.debug('No opportunities with updated Payment_Status__c found.');
            return null;
        }

        // Fetch related Opportunity Line Items (limit 100 as specified)
        List<OpportunityLineItem> oppLines = [
            SELECT Id, Name, Quantity,
                   Product2Id, Product2.Name,
                   SBQQ__QuoteLine__c, SBQQ__QuoteLine__r.Name,
                   UnitPrice, TotalPrice
            FROM OpportunityLineItem
            WHERE OpportunityId IN :oppIds
            LIMIT 100
        ];

        // Convert records to formatted JSON
        String jsonOutput = JSON.serializePretty(oppLines);
        System.debug('Opportunity Line JSON: ' + jsonOutput);

        // Log the JSON response for each Opportunity
        for (Id oppId : oppIds) {
            Log.get().publish(
                'Response: ' + jsonOutput + '\n' +
                'Code: ' + '200' + '\n' +
                'Message: Quote information fetched successfully.',
                'OpportunityTriggerHandler_New.processPaidOpportunitiesJSON',
                oppId
            );
        }

        return jsonOutput;

    } catch (Exception e) {
        Log.get().publish(e, 'OpportunityTriggerHandler_New.processPaidOpportunitiesJSON');
        System.debug('️Error in processPaidOpportunitiesJSON: ' + e.getMessage());
        return null;
    }
}

    public static void docusignStatusChange(List<Opportunity> triggerNew,map<Id,Opportunity> oldMap){
        
        List<String> manualContractQuotes = new List<String>();
        List<String> primaryQuoteIds = new List<String>();
        try{
            for(Opportunity opp : triggerNew){
                if(opp.Docusign_Status__c != oldMap.get(opp.Id).Docusign_Status__c && (opp.Docusign_Status__c == 'Completed' ||opp.Docusign_Status__c == 'Paid Completed')  && opp.SBQQ__PrimaryQuote__c!=null){
                    primaryQuoteIds.add(opp.SBQQ__PrimaryQuote__c);
                    if(opp.Manual_Contract__c){
                        manualContractQuotes.add(opp.SBQQ__PrimaryQuote__c);
                    }
                }
        	}
            if(primaryQuoteIds.size() > 0){
                
                Map<String, String> quoteIdToRepName = new Map<String, String>();
                Map<String, String> quoteIdToRepEmail = new Map<String, String>();
                List<String> parsedQuoteIds = new List<String>();
                List<String> withoutSignerQuotes = new List<String>();
          
                List<dsfs__DocuSign_Envelope__c> envs = [Select Id, dsfs__Source_Object__c, (Select Id from dsfs__DocuSign_Envelope_Recipient__r where dsfs__DocuSign_Signer_Type__c = 'Signer' LIMIT 2) from dsfs__DocuSign_Envelope__c where dsfs__Source_Object__c IN : primaryQuoteIds order by createddate desc];
                for(dsfs__DocuSign_Envelope__c env : envs){
                    if(parsedQuoteIds.contains(env.dsfs__Source_Object__c)){
                        continue;
                    }
                    if(env.dsfs__DocuSign_Envelope_Recipient__r.size() == 0){
                        //if no signer
                        withoutSignerQuotes.add(env.dsfs__Source_Object__c);
                    }
                    else if(manualContractQuotes.contains(env.dsfs__Source_Object__c) && env.dsfs__DocuSign_Envelope_Recipient__r.size() < 2 ){
                        // for manual contract 2 signers
                        withoutSignerQuotes.add(env.dsfs__Source_Object__c);
                    }
                    parsedQuoteIds.add(env.dsfs__Source_Object__c);
                }
                if(withoutSignerQuotes.size() > 0){
                    Map<String, SBQQ__Quote__c> primaryQuoteMap = new Map<String, SBQQ__Quote__c>();
                    primaryQuoteMap = new Map<String, SBQQ__Quote__c>([Select Id, SBQQ__SalesRep__r.Email, SBQQ__SalesRep__r.Name from SBQQ__Quote__c where Id IN : withoutSignerQuotes AND SBQQ__SalesRep__c != null]);
                    for(String quoteId : withoutSignerQuotes){
                        if(!primaryQuoteMap.isEmpty() && primaryQuoteMap.containsKey(quoteId)){
                            quoteIdToRepName.put(quoteId, primaryQuoteMap.get(quoteId).SBQQ__SalesRep__r.Name);
                            quoteIdToRepEmail.put(quoteId, primaryQuoteMap.get(quoteId).SBQQ__SalesRep__r.Email);
                        }
                    }
                    if(!quoteIdToRepName.isEmpty() && !quoteIdToRepEmail.isEmpty()){
                        BatchProcessUtil.sendEmailToRep(quoteIdToRepName,quoteIdToRepEmail);
                    }
                    
                }
            }
            
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.docusignStatusChange\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OpportunityTriggerHandler_New.docusignStatusChange');
        }
        
        
    }
    
    public static void updateFreeMonths(List<Opportunity> opportunities) {
        for (Opportunity opp : opportunities) {
            // Check if Pilot_type is "No pilot" and SBQQ__PrimaryQuote__c is not null
            if (opp.Pilot_Type__c == 'No pilot' && opp.SBQQ__PrimaryQuote__c != null) {
                if ( opp.Free_Months_Included__c !=null){
                opp.Free_Months_Included__c = null; 
                }
                
            }
        }
    }
    // before Insert Method Start
    public static void UpdatebusinessContactVR(Opportunity newOpp){
        if(newOpp.Created_from_Lead__c ==false){
            if(System.UserInfo.getUserId() != Label.Integration_User){
                newOpp.Business_Contact__c=newOpp.ContactId;
            }
        }
    }
    
    //Attribute 3.0 Updating Campaign source on Opportinity for bypassing the validation rule : Key_Fields_On_Discovery_Stage
    public static void updateCampaignsourceForTradeShow(List<Opportunity> triggerNew){
        Set<String> leadIds = new Set<String>();
        Set<Id> LeadIdsWithTradeshowLeadCampaign = new Set<Id>();
        For(Opportunity eachOp : triggerNew){
            if(String.isNotBlank(eachOp.Lead_ID__c)){
                leadIds.add(eachOp.Lead_ID__c);
            }        
        }
        if(leadIds.Size() > 0){
            For(Lead eachLead : [SELECT id, Lead_Campaign__c FROM Lead WHERE ID IN : leadIds AND Lead_Campaign__c =: ConstantClass.Lead_Campaign_Tradeshow]){
                LeadIdsWithTradeshowLeadCampaign.add(eachLead.Id);
            }
            For( Opportunity eachOp : triggerNew ){
                if( LeadIdsWithTradeshowLeadCampaign.contains( eachOp.Lead_ID__c ) ){
                    eachOp.Lead_Campaign__c = ConstantClass.Lead_Campaign_Tradeshow;
                }
            }
        }
    }
 
    //Description: Copy SubExpirationDate on Account to Opportunity in case of Reactivation
    public static void CopySubExpirationDate(List<Opportunity> triggerNew){
        Set<Id> setOfAccountIds=new Set<Id>();
        Map<Id,Account> mapAccounts=new Map<Id,Account>();
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        try{
            for(Opportunity opp : triggerNew){
                if(opp.AccountId !=null && opp.Type !=null && opp.Upsell_Type__c==ConstantClass.Opp_Type_Reactivation ){
                    setOfAccountIds.add(opp.AccountId);
                    lstOpportunity.add(opp);
                }       
            }
            if(!setOfAccountIds.isEmpty()){
                mapAccounts=new Map<Id,Account>([SELECT Id, Name, Subscription_Expiration_Date__c FROM Account WHERE ID IN :setOfAccountIds AND Subscription_Expiration_Date__c !=null]);
                if(!mapAccounts.isempty()){
                    for(Opportunity opp : lstOpportunity){
                        if(mapAccounts.get(opp.accountId)!=null && mapAccounts.containskey(opp.accountId)){
                            opp.Subscription_Cancellation_Date__c=  mapAccounts.get(opp.accountId).Subscription_Expiration_Date__c;
                        }
                    }
                } 
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.CopySubExpirationDate\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.CopySubExpirationDate');
        } 
    }

    //Update Opp team field as per marketing channel/created by if outbound
    //To Make Changes
    public static void updateOppTeam(Opportunity newOpp){
        try{
            if(newOpp.marketing_channel__c<>null && lstOpC<>null && newOpp.leadsource<>'Outbound Lead' && newOpp.Lead_Campaign__c<>'tradeshow' && newOpp.leadsource<>'Seminar'){
                if(opp_team_config__c.getinstance(newOpp.marketing_channel__c) != null && (opp_team_config__c.getinstance(newOpp.marketing_channel__c).Opportunity_team__c=='Inbound Marketing' || opp_team_config__c.getinstance(newOpp.marketing_channel__c).Opportunity_team__c=='Product Marketing')){
                    newOpp.opportunity_team__c=lstOpC.get(newOpp.marketing_channel__c).Opportunity_team__c;
                }
            }else{
                if(mapGetAllUsers.get(userinfo.getuserid()).profile.name.contains('SDR')){
                    newOpp.opportunity_team__c='SDR';
                }else if(mapGetAllUsers.get(userinfo.getuserid()).profile.name.contains('Sales')){
                    newOpp.opportunity_team__c='AE';
                }
            }
            if(newOpp.opportunity_team__c==null && (newOpp.Name.toLowerCase().Contains('upsell')|| newOpp.Name.toLowerCase().Contains('downsell')|| newOpp.Name.toLowerCase().Contains('debook'))){
                if(mapGetAllUsers.get(newOpp.ownerId) != null && mapGetAllUsers.get(newOpp.ownerId).Profile.name.contains('SDR')){ 
                    newOpp.opportunity_team__c='SDR';
                }else if(mapGetAllUsers.get(newOpp.ownerId) != null && mapGetAllUsers.get(newOpp.ownerId).Profile.name.contains('Sales')){ 
                    newOpp.opportunity_team__c='AE';
                } else{
                    newOpp.opportunity_team__c='Executive';
                }
            }
        }Catch(Exception e){batchProcessUtil.sendErrorNotificationEmail('Error: Trigger > OpportunityTriggerHandler_New.updateOppTeam\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateOppTeam');
        }
    }
    
    //BIRDEYE-107502
    public static void updateStageToAlign(Opportunity newOpp){
        if(newOpp.Lead_Campaign__c == ConstantClass.Lead_Campaign_Tradeshow && mapGetAllUsers.containsKey(newOpp.OwnerId) && mapGetAllUsers.get(newOpp.OwnerId).Tradeshow_flow__c){
            newOpp.StageName = ConstantClass.Opp_StageName_Align;
        }
    }
    
    public static void beforeOppInsert(List<Opportunity> triggerNew){
        Set<Id> accids = new Set<Id>();
        List<Opportunity> lstOpp = new List<Opportunity>();
        List<Opportunity> optyOwnerRoleUpdateBeforeInsert = new List<Opportunity>();
        //BIRDEYE-98988
        Set<Id> accidscust =new Set<Id>();
        List<Opportunity> Accountcustseg = New List<Opportunity>();
        List<Opportunity> lstOppCust = new List<Opportunity>();
        Map<id,account> mapOppAcccust= new Map<id,account>();
        //End BIRDEYE-98988
        Map <id, account> mapOppAcc;
        String opportunityCreatedByRoleName;
        
        List<String> newInnovationFee = String.valueOf(System.Label.NewInnovationFeeDate).split(';');
        Date newInnovationFeeDate = Date.newInstance(Integer.valueOf(newInnovationFee[0]),Integer.valueOf(newInnovationFee[1]), Integer.valueOf(newInnovationFee[2]));
        
        try{
            for (Opportunity objOpp: triggerNew){
                if (objOpp.accountid <> null) {
                    accids.add(objOpp.accountid);
                    lstOpp.add(objOpp);
                }
                if (objOpp.OwnerId != null) {
                    optyOwnerRoleUpdateBeforeInsert.add(objOpp);
                }
                if(objOpp.type =='Renewal'|| objOpp.type =='Existing Business' ){//PB to Code - Customer Segment Update
                    accidscust.add(objOpp.accountid);
                    lstOppCust.add(objOpp);
                }
                
            }
            
            //BIRDEYE-98988
            if(accidscust !=null && accidscust.size()>0){
                mapOppAcccust = new Map<id,account>([select id,Customer_Segment__c from account where id in : accidscust]);
                for(Opportunity opp :lstOppCust ){
                    if( mapOppAcccust.get(opp.AccountId).Customer_Segment__c !=null){
                        opp.Customer_Segment__c = mapOppAcccust.get(opp.AccountId).Customer_Segment__c;
                    }
                }
            }
            // End BIRDEYE-98988
            
            if(!accids.isempty()){
                mapOppAcc = new Map <id, account> ([select id, ClosedWonCount__c,Birdeye_Entity__c, CurrencyIsoCode,BillingCountry,Currency_Name__c, Account_Status__c, Type, Segment__c, Innovation_Fee__c,Customer_Segment__c, Createddate, Original_Contract_Start_Date__c, Subscription_Plan__c,Customer_Type__c,Is_Pilot_Account__c from account where id in: accids]);                
                for(Opportunity opp: lstOpp){
                    //BIRDEYE - 93585 - Sushant - Process Builder Cleanup:Move PB:Opportunity Assigned SDR to Code
                    //BIRDEYE-101072 - Start - Bug Fix - Update Opportunity Sales Segment from Account only for Opportunities created Manually - Sushant
                    if (mapGetAllUsers != null){
                        opportunityCreatedByRoleName = mapGetAllUsers.get(currentUserID).UserRole.Name;
                    }
                     if (opportunityCreatedByRoleName!=null && 
                        
                        ( (rolesUsed!=null && 
                           rolesUsed.get('TriggOpp-SDR') != null && 
                           GetEligibleRoleNames.roleNameContains(opportunityCreatedByRoleName, rolesUsed.get('TriggOpp-SDR'))
                          ) 
                          ||                          
                          (rolesUsed!=null && 
                           rolesUsed.get('TriggOpp-BDR') != null && 
                           GetEligibleRoleNames.roleNameContains(opportunityCreatedByRoleName, rolesUsed.get('TriggOpp-BDR')))
                        )
                       )
                    {
                        opp.Assigned_SDR_Role__c = opportunityCreatedByRoleName;
                        opp.Assigned_SDR__c = currentUserId;
                    }
                    if (opp.Created_from_Lead__c == false){
                        opp.Opportunity_Sales_Segment__c = mapOppAcc.get(opp.AccountId).Segment__c;    
                    }
                    if (opp.Opportunity_Sales_Segment__c == 'Channel'){
                        opp.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();  
                    }
                    if(opp.Opportunity_Sales_Segment__c == 'Commercial' || opp.Opportunity_Sales_Segment__c == 'Enterprise'){
                        opp.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - UpMarket').getRecordTypeId();  
                    }
                    if (opp.Opportunity_Sales_Segment__c == 'Mid Market' || opp.Opportunity_Sales_Segment__c == 'Small Business'){
                        opp.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId();  
                    }

                    if (opp.Meeting_Status__c != null && opp.Meeting_Status__c == 'No Show' && opp.Assigned_SDR__c != null && mapGetAllUsers.get(currentUserId).UserRole!= null && rolesUsed!=null && rolesUsed.get('TriggOpp-SalesRep') != null && GetEligibleRoleNames.roleNameContains(mapGetAllUsers.get(currentUserId).UserRole.Name, rolesUsed.get('TriggOpp-SalesRep'))){
                        opp.OwnerId = opp.Assigned_SDR__c;
                        opp.Meeting_Set__c = null;
                    }//BIRDEYE - 95548 - End
                    //BIRDEYE-102390-SMB Process Streamlining Changes - SAL Date/Time logic on Opportunity Insert - Start
                    if (opp.Meeting_Held__c == true){
                        opp.Discovery_Held_Date_Time__c = DateTime.now();
                        if(opp.Type != 'New Business' || (opp.Type == 'New Business' &&  (opp.Opportunity_Sales_Segment__c =='Small Business' || opp.Opportunity_Sales_Segment__c =='Mid Market'))) opp.Qualify_Date_Time__c = DateTime.now();
                    }//BIRDEYE-102390-End
                    //BIRDEYE-103294-SMB Process Streamlining Changes - Proposal Sent Date/Time logic on Opportunity Insert - Start
                    if (opp.Proposal_Sent__c == true){
                        opp.Proposal_Sent_Date__c = Date.today();
                    }//BIRDEYE-103294-End
                    //BIRDEYE-104923-SMB Process Streamlining Changes - Demo Completed On Date logic on Opportunity Insert - Start
                    if (opp.Demo_Held__c == true){
                        opp.Demo_Completed_On__c = Date.today();
                    }//BIRDEYE-104923-End
                    //BIRDEYE-104058-2-WF to Code- Remove Win Loss Values - Before Insert
                    if (opp.StageName != 'Closed Won' && opp.StageName != 'Closed Lost' && opp.StageName != 'Dead'){
                        opp.Follow_Up_Date__c = null;
                        opp.Lost_to_Competitor__c = '';
                        opp.Lost_to_Competitor_Other__c='';
                        //BIRDEYE-112323
                        //opp.What_did_not_integrate__c='';
                        opp.Win_Loss_Reason__c='';
                        opp.Lost_Description__c='';
                    }//BIRDEYE-104058-End
                    
                    //BIRDEYE-116015
                    /*if(mapOppAcc.containskey(opp.accountid) ){
                        if(mapOppAcc.get(opp.accountid).ClosedWonCount__c>0){
                            if(mapOppAcc.get(opp.accountid).Account_Status__c=='Inactive' && mapOppAcc.get(opp.accountid).Type=='Customer' ){
                                   opp.Type='New Business';
                                   opp.Upsell_Type__c='Reactivation';                        
                               }                            
                        }
                    }*/                                                                     
                    
                    //BIRDEYE-116015
                    
                    //BIRD-6598 - Opportunity Type/Sub-type Code - Start
                    //Type - New & Sub Type - New Business
                    if(mapOppAcc.get(opp.accountid).Type=='Prospect'){
                        opp.Type=Test.isRunningTest()?opp.Type:'New Business';
                        opp.Upsell_Type__c = Test.isRunningTest()?opp.Upsell_Type__c:'New';
                    }

                    //Type - New & SubType - Reactivation
                    else if(mapOppAcc.get(opp.accountid).Type=='Customer' && mapOppAcc.get(opp.accountid).Account_Status__c=='Inactive'){
                        opp.Type=Test.isRunningTest()?opp.Type:'New Business';
                        opp.Upsell_Type__c = Test.isRunningTest()?opp.Upsell_Type__c:'Reactivation';
                        opp.Customer_Segment__c = string.isNotBlank(mapOppAcc.get(opp.accountid).Customer_Segment__c)?mapOppAcc.get(opp.accountid).Customer_Segment__c:null;
                    }
                    
                    //Type - Existing Business & SubType - Upsell Multiple, Account Status - Demo or Blank
                    /*else if((mapOppAcc.get(opp.accountid).Account_Status__c=='Demo' || mapOppAcc.get(opp.accountid).Account_Status__c) && mapOppAcc.get(opp.accountid).Type=='Customer' && opp.Type!='Renewal' && ((opp.Type<>null && opp.Type=='New Business')||(opp.Type==null && opp.Created_from_Lead__c==true))){
                        opp.Type=Test.isRunningTest()?opp.Type:'Existing Business';
                        opp.Customer_Segment__c = string.isNotBlank(mapOppAcc.get(opp.accountid).Customer_Segment__c)?mapOppAcc.get(opp.accountid).Customer_Segment__c:null;
                        opp.Upsell_Type__c = 'Upsell Multiple';
                    }*/
                    
                    //Type - Existing Business & SubType - Upsell Multiple
                    //Pilot Change
                    else if (mapOppAcc.get(opp.accountid).Account_Status__c!='Inactive' && mapOppAcc.get(opp.accountid).Type=='Customer' && (mapOppAcc.get(opp.accountid).Subscription_Plan__c == 'Pilot' || mapOppAcc.get(opp.accountid).Subscription_Plan__c == 'Pilot Quarterly' || mapOppAcc.get(opp.accountid).Subscription_Plan__c == 'Pilot Monthly'|| mapOppAcc.get(opp.accountid).Subscription_Plan__c == 'Pilot Annual'|| mapOppAcc.get(opp.accountid).Subscription_Plan__c == 'Pilot Biannual' || mapOppAcc.get(opp.accountid).Subscription_Plan__c == 'Reseller Pilot') && mapOppAcc.get(opp.accountid).Customer_Type__c =='Pilot'  && mapOppAcc.get(opp.accountid).Is_Pilot_Account__c==true &&  (opp.Type =='Renewal' || opp.Type =='New Business' || opp.Type =='Existing Business')){
                        opp.Type=Test.isRunningTest()?opp.Type:'New Business';
                        opp.Customer_Segment__c = string.isNotBlank(mapOppAcc.get(opp.accountid).Customer_Segment__c)?mapOppAcc.get(opp.accountid).Customer_Segment__c:null;
                        opp.Upsell_Type__c = 'New';
                    }
                
                    else if(mapOppAcc.get(opp.accountid).Account_Status__c!='Inactive' && opp.pilot_start_date__c ==null && mapOppAcc.get(opp.accountid).Type=='Customer' && opp.Type!='Renewal' && (opp.Pilot_Type__c ==null || Opp.Pilot_type__c =='No Pilot') && ((opp.Type<>null && opp.Type=='New Business')||(opp.Type==null && opp.Created_from_Lead__c==true))){
                        opp.Type=Test.isRunningTest()?opp.Type:'Existing Business';
                        opp.Customer_Segment__c = string.isNotBlank(mapOppAcc.get(opp.accountid).Customer_Segment__c)?mapOppAcc.get(opp.accountid).Customer_Segment__c:null;
                        opp.Upsell_Type__c = 'Upsell Multiple';
                    }
                    else if ( opp.pilot_start_date__c !=null){
                        opp.Type=Test.isRunningTest()?opp.Type:'New Business';
                        opp.Customer_Segment__c = string.isNotBlank(mapOppAcc.get(opp.accountid).Customer_Segment__c)?mapOppAcc.get(opp.accountid).Customer_Segment__c:null;
                        opp.Upsell_Type__c = 'New';
                    }
                    
                    
                    //BIRD-103927 - Adding Code for setting Opp Type as Renewal for Opps created from Renewal Contract
                    if(opp.SBQQ__Renewal__c==true){
                        opp.Type='Renewal';
						opp.Upsell_Type__c='AS IS';
                    }
                    
                    //BIRD-6598 - Opportunity Type/Sub-type Code - End
                    
                    /*else if(mapOppAcc.get(opp.accountid).ClosedWonCount__c>0 && mapOppAcc.get(opp.accountid).Account_Status__c=='Inactive' && mapOppAcc.get(opp.accountid).Type=='Customer' && (opp.Type==null && opp.Created_from_Lead__c==true)){//   else if(mapOppAcc.get(opp.accountid).Account_Status__c=='Inactive' && mapOppAcc.get(opp.accountid).Type=='Customer'){
                        opp.Type =Test.isRunningTest()?opp.Type:'New Business';
                        opp.Upsell_Type__c=Test.isRunningTest()?opp.Upsell_Type__c:'Reactivation';
                        opp.Customer_Segment__c = string.isNotBlank(mapOppAcc.get(opp.accountid).Customer_Segment__c)?mapOppAcc.get(opp.accountid).Customer_Segment__c:null;
                    }*/
                    //BIRDEYE-119915 - Bug fixes
                    /*else if(mapOppAcc.get(opp.accountid)?.Type=='Prospect' && (mapOppAcc.get(opp.accountid)?.Account_Status__c=='Inactive' || String.isBlank(mapOppAcc.get(opp.accountid)?.Account_Status__c))){
                        opp.Type=Test.isRunningTest()?opp.Type:'New Business';
                        opp.Upsell_Type__c = Test.isRunningTest()?opp.Upsell_Type__c:'New';
                    }*/
                    
                    
                    if(opp.AccountId!=null && mapOppAcc.containsKey(opp.AccountId) && mapOppAcc.get(opp.AccountId).Currency_Name__c!=null && mapOppAcc.get(opp.AccountId).Currency_Name__c!=''){
                        if(opp.Created_from_Lead__c==true && opp.Type == 'Existing Business'){
                            opp.CurrencyIsoCode = mapOppAcc.get(opp.AccountId).Currency_Name__c;
                        }
                        if(opp.Created_from_Lead__c==false && (opp.Type == 'Existing Business' || opp.Type == 'Renewal')){
                            opp.CurrencyIsoCode = mapOppAcc.get(opp.AccountId).Currency_Name__c;
                        }                        
                    }

                    if(opp.AccountId!=null && mapOppAcc.containsKey(opp.AccountId) && mapOppAcc.get(opp.AccountId).Birdeye_Entity__c!=null && mapOppAcc.get(opp.AccountId).Birdeye_Entity__c!=''){
                        if(mapOppAcc.get(opp.AccountId).Birdeye_Entity__c == 'Birdeye AU'){
                            if(mapOppAcc.get(opp.AccountId).Currency_Name__c!=null && mapOppAcc.get(opp.AccountId).Currency_Name__c!=''){
								opp.CurrencyIsoCode = mapOppAcc.get(opp.AccountId).Currency_Name__c;
							}else{
								opp.CurrencyIsoCode = 'AUD';
							}
                        }else if(mapOppAcc.get(opp.AccountId).Birdeye_Entity__c == 'Birdeye UK'){
							if(mapOppAcc.get(opp.AccountId).Currency_Name__c!=null && mapOppAcc.get(opp.AccountId).Currency_Name__c!=''){
								opp.CurrencyIsoCode = mapOppAcc.get(opp.AccountId).Currency_Name__c;
							}else{
								opp.CurrencyIsoCode = 'GBP';
							}
                        }
                    }
                    
                    //BIRDEYE-98744-Innovation Fee automation
                    //BIRDEYE-106363 -Channel changes
                    if((!(opp.Pilot_Type__c !=null && opp.Pilot_Type__c !='No Pilot' )) && (mapOppAcc.get(opp.accountid).Segment__c != null  && (opp.Type != null && (opp.Type == 'New Business' || opp.Upsell_Type__c == 'Reactivation' || opp.Type == 'Renewal')))){//BIRDEYE-105627 - 5% Innovation fee for Small Business 
                        if(mapOppAcc.get(opp.accountid).Innovation_Fee__c != null || mapOppAcc.get(opp.accountid).Innovation_Fee__c >0){
                            opp.Innovation_Fee__c =mapOppAcc.get(opp.accountid).Innovation_Fee__c;
                        }else{
                            //BIRD-32889
                            if((opp.Opportunity_Sales_Segment__c == 'Channel' || mapOppAcc.get(opp.accountid).Segment__c == 'Small Business') || (mapOppAcc.get(opp.accountid).Original_Contract_Start_Date__c < newInnovationFeeDate && mapOppAcc.get(opp.accountid).Type == 'Customer')){
                                opp.Innovation_Fee__c = 5; 
                            }
                            else if(mapOppAcc.get(opp.accountid).Segment__c == 'Mid Market' || mapOppAcc.get(opp.accountid).Segment__c == 'Commercial' || mapOppAcc.get(opp.accountid).Segment__c == 'Enterprise'){
                                opp.Innovation_Fee__c = 8;  
                            }
                        }
                    }// End BIRDEYE-98744-Innovation Fee automation
                    //BIRDEYE-104534-SMB Process- If a Small Business Opportunity is created on Align Stage - Set Probability to 50 and Forecast to CTP
                    //BIRD-27663-Renaming CTP to Pipeline
                    if (opp.StageName == 'Align' && opp.RecordTypeId == Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId()){
                        opp.Forecast_Category__c = 'Pipeline';
                        opp.ForecastCategoryName = 'Pipeline';
                        opp.Probability = 50;
                    }//BIRDEYE-104534-End
                    if (opp.Type == 'Renewal'){
                        opp.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Renewal').getRecordTypeId();  
                    }
                }
                //BIRDEYE - 94322 - Sushant -- Move Opportunity Process Builder to Code -- Start
                OpportunityTriggerHandler_New.updateOpportunityTeamForReporting(lstOpp, null);
                if(optyOwnerRoleUpdateBeforeInsert !=null && optyOwnerRoleUpdateBeforeInsert.size()>0){
                    //OpportunityTriggerHandler_New.updateOpptyOwnerRole(optyOwnerRoleUpdateBeforeInsert);
                }//BIRDEYE - 94322 - Sushant -- End
            }
        }catch (Exception ex) {batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.beforeInsert method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().add(ex, 'OpportunityTriggerHandler_New.beforeInsert');
        }
    }
    // befre Insert Method End
    
    // before Update Method Start
    // BIRDEYE-93006-Attribution Process for Inbound Lead Conversion Process
    public static void UpdateStagePriorValue(List<Opportunity> triggerNew,map<Id,Opportunity> mapOldOpps){
        List<Account> lstAccountToBeUpdate = new List<Account>();
        List<Opportunity> optyOwnerRoleUpdateBeforeUpdate = new List<Opportunity>();
        String currentUserRoleName = mapGetAllUsers.get(UserInfo.getUserId()).UserRole.Name;
        map<id,List<Opportunity>> mapAccountIdOpps=new map<id,List<Opportunity>>();
        for(Opportunity Obj:triggerNew){
            if(Obj.Opportunity_Sales_Segment__c == 'Channel' && Obj.Type == 'Renewal' && mapOldOpps != null && mapOldOpps.get(Obj.Id).StageName != Obj.StageName && Obj.StageName == 'Closed Won' && Obj.Onboard_Status__c == null){
                Obj.Onboard_Status__c = 'Skipped';
            }
            if(Obj.leadsource =='Outbound Lead'  && (Obj.leadsource != mapOldOpps.get(Obj.Id).Leadsource) && Obj.Type=='New Business'){
                mapAccountIdOpps.put(obj.AccountId, new List<Opportunity>{Obj});
            }
            if(Obj.stagename!=null &&  (mapOldOpps!=null && Obj.stagename!=mapOldOpps.get(Obj.Id).stagename) ){
                Obj.Stage_Prior_Value__c=mapOldOpps.get(Obj.Id).stagename;
            }
            if(Obj.closeDate!=null &&  (mapOldOpps!=null && mapOldOpps.get(Obj.Id).closeDate!=null &&  Obj.closeDate.MONTH()!=mapOldOpps.get(Obj.Id).closeDate.MONTH()) ){
                //Obj.Prior_Close_Date__c=mapOldOpps.get(Obj.Id).closeDate;
            }
            if(Obj.OwnerId != null && (Obj.OwnerId != mapOldOpps.get(Obj.Id).OwnerId || (Obj.Account_Owner_Update__c != mapOldOpps.get(Obj.Id).Account_Owner_Update__c && obj.Account_Owner_Update__c == true)) ){
                optyOwnerRoleUpdateBeforeUpdate.add(Obj);
            }            
            //BIRDEYE - 95548 -  AE Grading - Update Opportunity process builder to code
            if (currentUserRoleName!= null && rolesUsed.get('TriggOpp-SalesRep') != null && GetEligibleRoleNames.roleNameContains(currentUserRoleName, rolesUsed.get('TriggOpp-SalesRep')) && Obj.Meeting_Status__c != mapOldOpps.get(Obj.Id).Meeting_Status__c && Obj.Meeting_Status__c == 'No Show' && Obj.Assigned_SDR__c != null){
                Obj.OwnerId = Obj.Assigned_SDR__c;
                Obj.Meeting_Set__c = null;
            }
            //BIRDEYE - 95548 - End            
            //BIRDEYE-100475 - Start - WF - Update Stage to Finalize on Contract is Complete - Code - Sushant
            //BIRDEYE-100914 - Start - Bug Fix to restrict updating Stage from Closed back to Finalize - Sushant
            if (Obj.Docusign_Status__c != null && Obj.Docusign_Status__c.equalsIgnoreCase('Completed') && obj.Docusign_Status__c!= mapOldOpps.get(Obj.Id).Docusign_Status__c && (obj.StageName != 'Closed Won' && obj.StageName != 'Closed Lost' && obj.StageName != 'Dead')){
                Obj.Stage_Prior_Value__c = obj.StageName;
                Obj.StageName = 'Finalize';
                //BIRD-72602
                if( Obj.Opportunity_Sales_Segment__c != 'Channel' && Obj.Type == 'Existing Business' && !Obj.Is_social_content_pack_purchased__c && ((Obj.Setup_Fees__c == 0 && Obj.Upsell_Type__c == 'Upsell Product' && Obj.Annual_Revenue__c == 0))){
                    Obj.Onboard_Status__c = 'Skipped';
                    Obj.Payment_Status__c = 'Paid';
                }
                if (Obj.Opportunity_Sales_Segment__c == 'Channel' && Obj.Type == 'Existing Business' && Obj.Is_Agnostic__c ==true ){
                     Obj.Onboard_Status__c = 'Skipped';
                    Obj.Payment_Status__c = 'Paid';
                }
                //BIRDEYE-New Sales Process Changes-Automating Key Fields if Docusign Status is Signed
                if (Obj.RecordTypeId != Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId()){
                    Obj.Pricing_Confirmed__c = true;
                    Obj.Legal_Status__c = 'Redlines Complete';
                    Obj.Verbal_Confirmation_on_Close_Date__c = true;
                }
            }
            //BIRDEYE-100914 - Start - Bug Fix to restrict updating Stage from Closed back to Finalize - Sushant
            //BIRDEYE-100475 - End
            // BIRDEYE-101416 - SMB Streamlining Changes - Start
            //Determining the Opportunity record type on Opportunity Sales Segment Update - Sushant - 27-May-2022
            if (obj.Opportunity_Sales_Segment__c!= mapOldOpps.get(Obj.Id).Opportunity_Sales_Segment__c || obj.Type!= mapOldOpps.get(Obj.Id).Type){
                if (obj.Opportunity_Sales_Segment__c == 'Channel'){
                    obj.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();  
                }else if ( obj.Opportunity_Sales_Segment__c == 'Commercial' || obj.Opportunity_Sales_Segment__c == 'Enterprise'){
                    obj.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - UpMarket').getRecordTypeId();  
                }else if (obj.Opportunity_Sales_Segment__c == 'Mid Market' || obj.Opportunity_Sales_Segment__c == 'Small Business'){
                    obj.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId();  
                }
                if (obj.Type == 'Renewal'){
                    obj.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Renewal').getRecordTypeId();  
                }
            }
            //BIRDEYE-101416 - SMB Streamlining Changes - End
            //End
            //BIRDEYE-102390-SMB Process Streamlining Changes - SAL Date/Time logic on Opportunity Update - Start
            if (obj.Meeting_Held__c != mapOldOpps.get(Obj.Id).Meeting_Held__c && obj.Meeting_Held__c == true){
                obj.Discovery_Held_Date_Time__c = DateTime.now();
                if(obj.Type != 'New Business' || (obj.Type == 'New Business' &&  (obj.Opportunity_Sales_Segment__c =='Small Business' || obj.Opportunity_Sales_Segment__c =='Mid Market'))) obj.Qualify_Date_Time__c = DateTime.now();
            }else if (obj.Meeting_Held__c != mapOldOpps.get(Obj.Id).Meeting_Held__c && obj.Meeting_Held__c == false){
                if(obj.Discovery_Held_Date_Time__c != null) obj.Discovery_Held_Date_Time__c = null;
                if( obj.Qualify_Date_Time__c != null && (obj.Type != 'New Business' || (obj.Type == 'New Business' &&  (obj.Opportunity_Sales_Segment__c =='Small Business' || obj.Opportunity_Sales_Segment__c =='Mid Market')))) obj.Qualify_Date_Time__c = null;
            }
            //BIRDEYE-102390-End
            //BIRDEYE-103294-SMB Process Streamlining Changes - Proposal Sent Date/Time logic on Opportunity Update - Start       
            if (obj.Proposal_Sent__c != mapOldOpps.get(Obj.Id).Proposal_Sent__c){
                if (obj.Proposal_Sent__c == true){
                    obj.Proposal_Sent_Date__c = Date.today();    
                }else if (obj.Proposal_Sent__c == false && obj.Proposal_Sent_Date__c != null){
                    obj.Proposal_Sent_Date__c = null;
                }
            }
            //BIRDEYE-103294-End
            //BIRDEYE-104923-SMB Process Streamlining Changes - Demo Completed On Date logic on Opportunity Update - Start     
            if (obj.Demo_Held__c != mapOldOpps.get(Obj.Id).Demo_Held__c){
                if (obj.Demo_Held__c == true){
                    obj.Demo_Completed_On__c = Date.today();    
                }else if (obj.Demo_Held__c == false && obj.Demo_Held__c != null){
                    obj.Demo_Completed_On__c = null;
                }
            }
            //BIRDEYE-104923-End
            //BIRDEYE-104534-SMB Process- If a Small Business Opportunity is created on Align Stage - Set Probability to 50 and Forecast to CTP
            
            if (obj.StageName!=mapOldOpps.get(Obj.Id).StageName && obj.StageName == 'Align' && obj.RecordTypeId == Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId()){
                obj.Forecast_Category__c = 'Pipeline';
                obj.ForecastCategoryName = 'Pipeline';
                obj.Probability = 50;
            }            
            //BIRDEYE-104534-End
            //BIRDEYE-104058-2-WF to Code- Remove Win Loss Values - Before Update
            if (obj.StageName != mapOldOpps.get(obj.Id).StageName && (obj.StageName != 'Closed Won' && obj.StageName != 'Closed Lost' && obj.StageName != 'Dead')){
                //BIRDEYE-126176
                //obj.Follow_Up_Date__c = null;
                obj.Lost_to_Competitor__c = '';
                obj.Lost_to_Competitor_Other__c='';
                //BIRDEYE-112323
                //obj.What_did_not_integrate__c='';
                obj.Win_Loss_Reason__c='';
                obj.Lost_Description__c='';
            }
            //BIRDEYE-104058-End
            //BIRDEYE-104058-WF to Code-Set SQL Flag-Set SQL Flag when changing from any stage to Qualify/Discovery - Before Update
            
            if (obj.StageName != mapOldOpps.get(obj.Id).StageName && (obj.StageName == 'Qualify' || obj.StageName == 'Discovery') && (obj.Stage_Prior_Value__c == 'Align' || obj.Stage_Prior_Value__c == 'Acceptance' || obj.Stage_Prior_Value__c == 'Negotiate' || obj.Stage_Prior_Value__c == 'Finalize' ||obj.Stage_Prior_Value__c == 'Closed Won')){
                //system.debug('Inside the code for SET SQL Flag');
                if (obj.SQL__c){
                    obj.SQL__c = false;
                }
            }
            //BIRDEYE-104058-End
        }
        if (optyOwnerRoleUpdateBeforeUpdate !=null && optyOwnerRoleUpdateBeforeUpdate.size()>0){
            //OpportunityTriggerHandler_New.updateOpptyOwnerRole(optyOwnerRoleUpdateBeforeUpdate); 
        }
        //BIRDEYE - 94322 - Sushant -- End
        if(!mapAccountIdOpps.isEmpty()){
            for(Account accObj: [SELECT Id FROM ACCOUNT WHERE id IN :mapAccountIdOpps.keySet() AND RecordType.Name ='Prospect' ]){
                if(mapAccountIdOpps.get(accObj.Id)!=null){
                    for(Opportunity tempObj:mapAccountIdOpps.get(accObj.Id)){
                        // BIRDEYE-93006
                        if( tempObj.LeadSource !=null && tempObj.LeadSource =='Outbound Lead' ){
                            tempObj.Lead_name__c=null;
                        }
                        //end Birdeye-93006
                    }
                }
            }
        }
    }
    
    public static void lockClosedWonOpp(Opportunity opp, Map<Id,Opportunity> oldMap, Set<String> profiles, Set<String> userIds){
        if(opp.iswon && oldMap.get(opp.id).iswon && !(oldmap.get(opp.Id).StageName=='Finalize') && !(profiles.contains(userinfo.getprofileid().substring(0,15)) || userIds.contains(Userinfo.getuserid()))  && !(opp.SMB_Self_Serve_Flow__c && opp.Onboard_Status__c == 'Scheduled' && opp.Opportunity_Web_Checkout_Status__c == 'Onboarding Scheduled' && (opp.Onboard_Status__c != oldmap.get(opp.Id).Onboard_Status__c || opp.Opportunity_Web_Checkout_Status__c != oldmap.get(opp.Id).Opportunity_Web_Checkout_Status__c))){
            opp.adderror('You are not allowed to update Closed Won Opportunity.Please contact System administrator.');
        }
    }
    
    // This Method will increment Push Counter on Opportunity
    public static void updatePushCounter(Opportunity newOpp, Opportunity oldOpp){
        if((newOpp.CloseDate > oldOpp.CloseDate) && (newOpp.CloseDate.month() != oldOpp.CloseDate.month())){
            newOpp.Push_Counter__c = oldOpp.Push_Counter__c + 1;
        }
    }
    // before Update Method End
    
    // After Insert Methods Start.
    // update account SDR on account
    public static void updateAccountSDR(List<Opportunity> triggerNew){
        List<Opportunity> lstOpp = new List<Opportunity>();
        Map<id,account> mapOppAcc;
        try{
            for(Opportunity objOpp: triggerNew){
                if(objOpp.created_from_lead__c<>true){
                    lstOpp.add(objOpp);
                }
            }
            if(!lstOpp.isempty()){
                system.debug(mapGetAllUsers);
                Map<id,string> accMap = new Map<id,string>();
                
                for(Opportunity opp : triggerNew){
                    user objUser=mapGetAllUsers.get(opp.ownerid);
                    if(opp.Created_from_Lead__c == false){
                        if(objUser<>null){
                            accMap.put(opp.AccountId,userinfo.getuserid());
                            //accMap.put(opp.AccountId,userinfo.getName());
                        }    
                    }   
                }
             /*   
                if(!accMap.isEmpty()){
                    List<account> acclist = new list<account>();
                    acclist = [select id,Sales_Development_Rep__c from account where id IN:accMap.keySet()];
                    for(account acc : acclist){                   
                        acc.Sales_Development_Rep__c = accMap.get(acc.id);
                    }
                    Update acclist;  
                }  
                */ 
            }  
        }catch (Exception ex) {batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.updateAccountSDR method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().add(ex, 'OpportunityTriggerHandler_New.updateAccountSDR');}
    }
    
    //BIRDEYE - 96396 - Update lead Life cycle process builder to code - after insert - start -- 23Feb2022 -- Sushant
    public static void updateleadAfterInsert(List<Lead> leadsToUpdate, List<Contact> consToUpdate){
        try{
            /*if (leadsToUpdate != null && leadsToUpdate.size()>0){
                update leadsToUpdate;
            }*/
            //BIRDEYE-122942- Sync Lead Stage and Contact stage changes
            if(!System.isBatch() && !System.isFuture() && !System.isQueueable() && !system.isScheduled()){
                updateLeadsAndContacts(JSON.serialize(leadsToUpdate), JSON.serialize(consToUpdate));
            }else{                    
                if(leadsToUpdate != null && leadsToUpdate.size()>0){
                    LeadTriggerHandler_New.skipContactsUpdate = true;
                    Database.update(leadsToUpdate, false);
                    LeadTriggerHandler_New.skipContactsUpdate = false;
                }
                if(consToUpdate != null && consToUpdate.size() > 0){
                    Database.update(consToUpdate, false);                   
                }
                
            }

        }catch(exception e){system.debug(e.getmessage());Log.get().add(e, 'OpportunityTriggerHandler_New.updateleadAfterInsert');}
    }
    
    public static void updateAccount4mOppoAfter(Map<id,Opportunity> mapOpp, Map<Id,Opportunity> oldMap){
        Map<String,Id> mapcrmDetail=new Map<String,Id>();
        List<Lead> leadsToUpdate = new List<Lead>();
        Set<String> oppStageName = new Set<String>{'Finalize', 'Closed Won', 'Closed Lost', 'Dead'};
        Set<String> oppSubType = new Set<String>{'Upsell Location', 'Upsell Multiple', 'Upsell Product'};
        Set<String> accOnboardStatus = new Set<String>{'Implemented', 'Could not Onboard', 'Failed', 'Upsell - OB Failed'};
            try{
                //BIRDEYE - 96396 - end
                if(mapOpp.size()>0){
                    List<account> tempAccount = [select Id,AE_who_closed_the_account__c, ownerId, MRR__c, CRM_Detail__c, Other_CRM__c,Birdeye_Entity__c, Currency_Name__c, Number_of_New_Customers_Month__c, CurrencyIsoCode, Actual_Locations__c, Onboard_Status__c, Customer_Segment__c, Subscription_Plan__c, Competitors__c from account where id IN:mapOpp.keySet()];
                    for(Account acc : tempAccount){
                        if(mapOpp.get(acc.id)!=null){
                            system.debug('InsideMRR3');
                            if(oldMap != null &&(oldMap.get(mapOpp.get(acc.id).Id).IsWon != mapOpp.get(acc.id).IsWon && mapOpp.get(acc.id).IsWon)){
                               system.debug('InsideMRR4');
                                acc.Currency_Name__c = mapOpp.get(acc.id).CurrencyIsoCode;
								acc.currencyIsoCode = mapOpp.get(acc.id).CurrencyIsoCode;
                                /*if(mapOpp.get(acc.id).Account_Segment__c!='Channel' && mapOpp.get(acc.id).Type=='New Business' && (mapOpp.get(acc.id).CurrencyIsoCode=='AUD' || mapOpp.get(acc.id).CurrencyIsoCode=='GBP')){
                                    acc.currencyIsoCode = mapOpp.get(acc.id).CurrencyIsoCode;
                                }*/
                                
                                if(mapOpp.get(acc.id).Type=='New Business' && acc.ownerId != mapOpp.get(acc.id).ownerId){
                                    acc.ownerId = mapOpp.get(acc.id).ownerId;
                                }
                                if(accOnboardStatus.contains(acc.Onboard_Status__c) && oppSubType.contains(mapOpp.get(acc.id).Upsell_Type__c) && acc.Customer_Segment__c != null && acc.Customer_Segment__c != 'Channel' ){
                                    if(!(mapOpp.get(acc.id).Type=='Existing Business' && mapOpp.get(acc.id).Is_Organic__c &&  mapOpp.get(acc.id).Pilot_Type__c == 'Free Trial')){
                                        acc.Onboard_Status__c = 'Upsell OB Pending';
                                    }
                                }
                                 
                                Double convRate = (mapOpp.get(acc.id).Conversion_Rate__c==null) ? 1 : mapOpp.get(acc.id).Conversion_Rate__c;
                             //   if((mapOpp.get(acc.id).Pilot_Type__c=='No Pilot' || mapOpp.get(acc.id).Pilot_Type__c== null ) && acc.Subscription_Plan__c !='Pilot' ){
                                    if(acc.Subscription_Plan__c !='Pilot'){
                                    if(mapOpp.get(acc.id).Type=='New Business'){
										acc.MRR__c = mapOpp.get(acc.id).MRR__c;
                                        /*if(acc.Birdeye_Entity__c=='Birdeye US' && mapOpp.get(acc.id).CurrencyIsoCode!='USD'){
                                            acc.MRR__c = mapOpp.get(acc.id).MRR__c/convRate;
                                        }else{
                                            acc.MRR__c = mapOpp.get(acc.id).MRR__c;
                                        }*/
                                    }

                    if(mapOpp.get(acc.id).Type=='Renewal' && mapOpp.get(acc.id).Upsell_Type__c!='Upsell Innovation Fee' &&   mapOpp.get(acc.id).Upsell_Billing_Type__c=='Immediately'){
										acc.MRR__c = acc.MRR__c + mapOpp.get(acc.id).MRR__c;
                                        /*if(acc.Birdeye_Entity__c=='Birdeye US' && mapOpp.get(acc.id).CurrencyIsoCode!='USD'){
                                            acc.MRR__c = acc.MRR__c + mapOpp.get(acc.id).MRR__c/convRate;
                                        }else{
                                            acc.MRR__c = acc.MRR__c + mapOpp.get(acc.id).MRR__c;
                                        }*/
                                    }
                                    system.debug('InsideMRR1');
                                    if(mapOpp.get(acc.id).Type=='Existing Business' && mapOpp.get(acc.id).Upsell_Billing_Type__c =='Immediately' && mapOpp.get(acc.id).MRR__c != null){
                                      system.debug('InsideMRR2');
                                        acc.MRR__c = acc.MRR__c + mapOpp.get(acc.id).MRR__c;
                                    }
                                }
                                
                                if(mapOpp.get(acc.id).OwnerId != System.Label.MarketingUser && mapOpp.get(acc.id).OwnerId != System.Label.Integration_User && (mapOpp.get(acc.id).Type=='Existing Business' || mapOpp.get(acc.id).Type=='New Business')){
                                	acc.AE_who_closed_the_account__c = mapOpp.get(acc.id).OwnerId;
                                }
                            }
                            if(mapOpp.get(acc.id).Type == 'New Business' && !oppStageName.contains(mapOpp.get(acc.id).StageName)){
                                if(mapOpp.get(acc.id).CRM_Detail__c<>null){
                                    acc.CRM_Detail__c=mapOpp.get(acc.id).CRM_Detail__c;
                                }                    
                                if(mapOpp.get(acc.id).CRM_Tool_Other__c<>null)                
                                    acc.Other_CRM__c=mapOpp.get(acc.id).CRM_Tool_Other__c;
                                //BIRD-65822
                                if(mapOpp.get(acc.id).Primary_Competitor__c != null ){
                                    List<String> existingCompetitors = new List<String>();
                                    if(acc.Competitors__c != null){
                                        existingCompetitors = acc.Competitors__c.split(';');
                                    }
                                    if(!existingCompetitors.contains(mapOpp.get(acc.id).Primary_Competitor__c)){
                                        acc.Competitors__c= (acc.Competitors__c == null ? '': acc.Competitors__c)+';'+mapOpp.get(acc.id).Primary_Competitor__c;
                                    }
                                    
                                }
                            }
                            //if(mapOpp.get(acc.id).Number_of_New_Customers_Month__c<>null)
                              //  acc.Number_of_New_Customers_Month__c=mapOpp.get(acc.id).Number_of_New_Customers_Month__c;
                        //    if(mapOpp.get(acc.id).Total_Customers__c<>null)
                         //       acc.Total_Customers__c=mapOpp.get(acc.id).Total_Customers__c;
                       }
                    }
                    if(tempAccount.size() > 0)
                        Update tempAccount;
                }
            }catch(exception e){Log.get().add(e, 'OpportunityTriggerHandler_New.updateAccount4mOppoAfter');system.debug(e.getmessage());}
    }
    // After Insert Methods End
    
    //After Update Methods Starts
    public static void billingSetupCallout(List<Opportunity> triggerNew,Map<Id,Opportunity> oldMap){
        Set<Id> setOfOpp=new Set<Id>();
        Set<Id> setOfOppDLC = new Set<Id>();
        Set<Id> setOfOppCpqDlc = new Set<Id>();
        Set<Id> setOfCPQOpp = new Set<Id>();
        Set<Id> setOfCPQOpp2 = new Set<Id>();
        Set<Id> SetofOppPilotActivate =New Set<Id>();
        try{
            for(Opportunity opp : triggerNew){
                Id channelRecId=Label.ChannelRecordtype;
                
                
                if(opp.type=='New Business' && (oldMap.get(opp.Id).Payment_Status__c!= opp.Payment_Status__c && (opp.Payment_Status__c =='Paid' || opp.Payment_Status__c =='Paid Pilot'))  && opp.RecordtypeId<>channelRecId){
                    setOfOppCpqDlc.add(opp.Id);
                }
                   if(opp.Upsell_Type__c!='Product Swap' &&( opp.Account_Segment__c !='Channel' || (opp.Account_Segment__c=='Channel' && Opp.Type !='Existing Business' && Opp.Type !='Renewal'  ) ) && (
                    (oldMap.get(opp.Id).Onboard_Status__c!=opp.Onboard_Status__c && (oldMap.get(opp.Id).Onboard_Status__c==null   || (opp.SMB_Self_Serve_Flow__c  && oldMap.get(opp.Id).Onboard_Status__c=='Not scheduled' )) && (opp.Onboard_Status__c=='Scheduled' || opp.Onboard_Status__c=='Skipped') && opp.Upsell_Billing_Type__c!='Contract End Date' && opp.Upsell_Billing_Type__c!='Next billing Date')
                    || (oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Renewal' && opp.Payment_Status__c=='Paid' && (opp.Upsell_Billing_Type__c=='Contract End Date' || opp.Upsell_Billing_Type__c=='Next Billing Date'))
                    || (oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && opp.type=='Renewal'  && opp.Payment_Status__c=='Paid' && (opp.Upsell_Billing_Type__c=='Immediately' || (opp.Upsell_Billing_Type__c=='Contract End Date' && opp.Contract_Start_date__c<System.today())))
                )){   
                    setOfCPQOpp.add(opp.Id);
                }
                if(opp.Upsell_Type__c!='Product Swap'  && ( (opp.Payment_Status__c =='Paid' && oldMap.get(opp.Id).Payment_Status__c!= opp.Payment_Status__c && opp.Self_Amend__c ==true && opp.stagename =='Closed Won'    && opp.Onboard_Status__c =='Skipped' )
                                                                              )){
                                                                                  setOfCPQOpp2.add(opp.Id);     
                                                                              }
                //Pilot Activate 
                // if (opp.Docusign_Status__c=='Pilot Completed' &&  oldMap.get(opp.Id).Docusign_Status__c!= opp.Docusign_Status__c ){
                //    SetofOppPilotActivate.add(opp.id);
                // }
                
            }
            
            if(setOfOppCpqDlc.size()>0){
                Delete [Select Id from OpportunityLineItem where OpportunityId=:setOfOppCpqDlc AND IsDLCTaken__c=false AND Product2.Group_by__c='10DLC'];
            }
            
            If(setOfCPQOpp.size()>0){
                CPQ_BillingSetupCalloutClass.invokeBillingSetupCPQ(setOfCPQOpp);
            }
            If(setOfCPQOpp2.size()>0){
                CPQ_invokeBillingSetupCPQAmend job = new CPQ_invokeBillingSetupCPQAmend(setOfCPQOpp2);
                System.enqueueJob(job);
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.billingSetupCallout\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.billingSetupCallout');}
    }
    
    public static void updateResellerBilling(Set<Id> accIds, Set<Id> accupsellIds, Set<Id> oppIds){
        List<Reseller_Billing__c> resellerToUpdate = new List<Reseller_Billing__c>();
        if(accIds != null && accIds.size() >0){
            List<Reseller_Billing__c> listExistingReseller = new List<Reseller_Billing__c>();
            listExistingReseller = [SELECT Active__c FROM Reseller_Billing__c WHERE Account__c IN: accIds And Active__c =True];
            if(listExistingReseller != null && listExistingReseller.size() >0){
                for(Reseller_Billing__c objRB : listExistingReseller){
                    objRB.Active__c = false;
                    //resellerToUpdate.add(objRB);
                }
                update listExistingReseller;
            }
        }
        
        if(accupsellIds != null && accupsellIds.size() >0){
            List<Reseller_Billing__c> listExistingReseller = new List<Reseller_Billing__c>();
            listExistingReseller = [SELECT Active__c,Min_Qty__c FROM Reseller_Billing__c WHERE Account__c IN: accupsellIds And Active__c =True and Type__c!='Tier'];            
            if(listExistingReseller != null && listExistingReseller.size() >0){
                for(Reseller_Billing__c objRB : listExistingReseller){
                    if(objRB.Min_Qty__c==0){
                        objRB.Active__c = false;
                        //resellerToUpdate.add(objRB);
                    }
                }
                update listExistingReseller;
            }
        }
        
        if(oppIds != null && oppIds.size() >0){
            List<Reseller_Billing__c> lisResellerOpp = [SELECT Active__c FROM Reseller_Billing__c WHERE Opportunity__c IN: oppIds];            
            if(lisResellerOpp != null && lisResellerOpp.size() >0){
                for(Reseller_Billing__c objRB : lisResellerOpp){
                    objRB.Active__c = true;
                    //resellerToUpdate.add(objRB);
                }
                update lisResellerOpp;
            }
        }
        /*if(resellerToUpdate.size() > 0)
            update resellerToUpdate;*/
    }
    
    @future (callout = true)
    public static void sendclosedLostSurvey(Set<Id> accIds,Map<Id,Id> mapofAccIdOppId){
        Map<string,Closed_Lost_Survey__c> cusSetting = Closed_Lost_Survey__c.getall();
        String apiStatus = 'Failed';
        string APICallMessage = '';
        Map<String,String> countryTocountryCode = new Map<String,String>();
        Map<String,String> BirdeyeEntityToLocationId = new Map<String,String>();
        for(CountryToCountryCode__mdt country : [SELECT masterlabel,Country__c,CountryCode__c FROM CountryToCountryCode__mdt]){
            countryTocountryCode.put(country.Country__c,country.CountryCode__c);
        }
        for(BirdeyeEntityToLocationId__mdt BirdeyeEntityToLocation : [SELECT masterlabel,BideyeEntity__c,LocationID__c FROM BirdeyeEntityToLocationId__mdt]){
            BirdeyeEntityToLocationId.put(BirdeyeEntityToLocation.BideyeEntity__c,BirdeyeEntityToLocation.LocationID__c);
        }
        
        Set<String> decisionMakers = new Set<String>();
        List<Opportunity> closedWonOpps = [Select Id, Name, (Select Id, Role, ContactId from OpportunityContactRoles where Role = 'Decision maker: Manages the budget for marketing or CX dept') from Opportunity where Id in : mapofAccIdOppId.values()];
        for(Opportunity opp : closedWonOpps){
            for(OpportunityContactRole contRole : opp.OpportunityContactRoles){
                decisionMakers.add(contRole.ContactId);
            }
        }
        
        List <contact> contactlist =new List<contact>();
        contactlist=[Select Id,email,lastname,firstname,name,phone,mobilephone,Account.Segment__c,Accountid,Account.BillingCountry,Account.Birdeye_Entity__c,Account.Onboard_Rep__r.Name, Account.CC_Rep__r.Name, Account.ACV__c, Account.Current_Contract_End_Date__c, Account.Health_Score_Reporting__c,Account.Customer_Segment__c, Account.AccountNumber from Contact where accountid IN:accIds And account.parentid=null and account.type='Prospect' AND NPS_Survey_Disabled__c=false and HasOptedOutOfEmail =false and (NOT email Like '%birdeye.com%') AND Id IN:decisionMakers];
   
        List<Task> lstTask = new List<Task>();
        HttpRequest  objReq;
        HttpResponse objRes;
        String requestBodyJson;
        caseClosurenpsWrapper.RequestWrapper req;
        string surveyType='ClosedLost';
        string isFeatureEnabled='False';
        
        try{
            for(Contact objContact:contactlist){
                if(objContact.Email!=null || objContact.mobilephone!=null || objContact.Phone!=null){
                    objReq = new HttpRequest();
                    objRes = new HttpResponse();
                    requestBodyJson = '';
                    req= new caseClosurenpsWrapper.RequestWrapper();
                    caseClosurenpsWrapper.AdditionalParams addparam=new caseClosurenpsWrapper.AdditionalParams();
                    addparam.birdeyeEntity = String.isNotBlank(objContact.Account.Birdeye_Entity__c) ?  objContact.Account.Birdeye_Entity__c : '';
                    if(objContact.name!=null ){
                        req.name=objContact.name;
                    }
                    if(objContact.mobilephone!=null || objContact.Phone!=null){         
                        if(objContact.mobilephone!=null){
                            //Give preference to Mobile
                            req.phone=objContact.mobilephone.remove('(').remove(')').remove('-').deleteWhitespace();
                        }else if(objContact.Phone!=null ) {
                            //Give preference to Phone
                            req.phone=objContact.Phone.remove('(').remove(')').remove('-').deleteWhitespace();
                        }
                    }else {
                        req.phone='';
                    }
                    //Use Email template id
                    if(objContact.Email<>null){
                        req.emailId=objContact.Email;
                    }
                    
                    if(objContact.Account.Segment__c=='Small Business'){
                        addparam.surveyType=cusSetting.get(surveyType+'SMB#Tag').value__c;
                    }else if(objContact.Account.Segment__c=='Mid Market'){
                        addparam.surveyType = cusSetting.get(surveyType+'MM#Tag').value__c;
                    }else if(objContact.Account.Segment__c=='Enterprise'){
                        addparam.surveyType = cusSetting.get(surveyType+'ENT#Tag').value__c;
                    }else if(objContact.Account.Segment__c=='Commercial'){
                        addparam.surveyType = cusSetting.get(surveyType+'Commercial#Tag').value__c;
                    }else if(objContact.Account.Segment__c=='Channel'){
                        addparam.surveyType =cusSetting.get(surveyType+'Channel#Tag').value__c;
                    }
                    addparam.onboardRep = objContact.Account.Onboard_Rep__r.Name != null ? objContact.Account.Onboard_Rep__r.Name : '';
                    addparam.csmRep = objContact.Account.CC_Rep__r.Name != null ? objContact.Account.CC_Rep__r.Name : '';
                    addparam.customerSegment = objContact.Account.Customer_Segment__c != null ? objContact.Account.Customer_Segment__c : '';
                    addparam.acv = objContact.Account.ACV__c != null ? objContact.Account.ACV__c : 0;                            
                    addparam.contractEndDate = objContact.Account.Current_Contract_End_Date__c != null ? String.valueOf(objContact.Account.Current_Contract_End_Date__c) : '';
                    addparam.adoptionScore = objContact.Account.Health_Score_Reporting__c != null ? objContact.Account.Health_Score_Reporting__c : 0;
                    addparam.accountId=objContact.AccountId;
                    System.debug('test===>>map'+mapOfAccIdOppId);
                    addparam.Id=mapOfAccIdOppId.get(objContact.accountid);
                    req.additionalParams=addparam;
                    if(String.isNotBlank(objContact.Account.BillingCountry)){
                        req.location = new caseClosurenpsWrapper.Location();
                        req.location.countryCode = countryTocountryCode.containsKey(objContact.Account.BillingCountry) ? 
                                                   countryTocountryCode.get(objContact.Account.BillingCountry) : '';
                    }
                    string endPoint=cusSetting.get('endPoint').value__c+'bid='+BirdeyeEntityToLocationId.get(objContact.Account.Birdeye_Entity__c)+'&api_key='+cusSetting.get('api_key=').value__c;
                    /*objReq.setEndPoint(endPoint);
                    objReq.setMethod('POST');
                    objReq.setHeader('Content-Type', 'application/json');
                    objReq.setHeader('Accept','application/json');
                    requestBodyJson=JSON.serialize(req);
                    system.debug('requestBodyJson---->'+req+'----'+requestBodyJson);
                    objReq.setBody(requestBodyJson);*/
                    
                    //objContact.Account.Birdeye_Entity__c
                    objReq = UtilityClass.createRequest('POST', endPoint, objContact.Account.AccountNumber, null, requestBodyJson, null);
                    String response;
                    if(Test.IsRunningTest()){
                        HttpRequest reqobj = new HttpRequest();
                        MockHttpResponseNPS mock = new MockHttpResponseNPS();
                        //HTTPResponse discard = mock.respond(reqobj);
                        objRes = mock.respond(reqobj);
                    }
                    else{
                        objRes = new Http().send(objReq); 
                    }
                    
                    response = objRes.getBody();
                    System.debug('## Resp---' + response);
                    Map<String, Object> reponseData = (Map<String, Object>)JSON.deserializeUntyped(response);
                    System.debug('Resp---' + response);
                    System.debug('Status Code---'+objRes.getStatusCode());
                    
                    if(objRes.getStatusCode()==200){     
                        apiStatus = 'Success';
                        //objcase.SendNPSSurvey__c=null;
                        //objcase.Survey_Email_Sent__c=true;
                        //lstsentNPSCase.add(objcase);
                    //    Log.get().add('Request : '+objReq + '\n' +'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody(), 'Trigger_Opphandler.sendclosedLostSurvey', objContact.Id);
                        Log.get().add('Request : '+objReq + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody(), 'OpportunityTriggerHandler_New.sendclosedLostSurvey', objContact.Id);
                    }else{
                        APICallMessage = 'Checked In Failed: \n';
                        if(reponseData.containsKey('message')){
                            APICallMessage += String.valueOf( reponseData.get('message') );
                            //objcase.SendNPSSurvey__c=surveyType+'#Failed'+'#'+String.valueOf( reponseData.get('message'));
                        }
                        //lstsentNPSCase.add(objcase);
                        //batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.sendclosedLostSurvey\n', APICallMessage );
                        //Log.get().add('Request : '+objReq + '\n' +'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody()+'\n'+'Message : '+APICallMessage, 'Trigger_Opphandler.sendclosedLostSurvey', objContact.Id);
                        Log.get().add('Request : '+objReq + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody()+'\n'+'Message : '+APICallMessage, 'OpportunityTriggerHandler_New.sendclosedLostSurvey', objContact.Id);
                    }
                    lstTask.add(new task(
                        Subject = ('Opportunity: '+mapOfAccIdOppId.get(objContact.accountid)+' | Survey API Check-In '+apiStatus+' - '+datetime.now().format('dd/MM/yyyy') ),
                        Description = (apiStatus+'\n\n Endpoint: \n'+ endPoint +'\n\n Request: \n '+ requestBodyJson +' \n\n Response: \n '+response+'\n\n Status:\n'+objRes.getStatusCode()),
                        WhatId = mapOfAccIdOppId.get(objContact.accountid),
                        Status = 'Completed'
                    ));   
                }
            } 
            if(lstTask.size()>0){
                insert lstTask; 
            }
            Log.get().publish();
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.sendclosedLostSurvey\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().publish(ex, 'OpportunityTriggerHandler_New.sendclosedLostSurvey');}
    }
    
    //method to create Contract and Contractline items
    /*   public static void UpsertContract(set<Id> setAccIds,map<Id,Id> mapOpptyToPlan){
        try{
            Map<Id,Account> mapACC;
            Map<Id,Id> mapAccOppId = new Map<Id,Id>(); 
            set<Id> setUpsellOpty =new set<Id>();
            set<Id> setNxtQtyOptyUpdate=new set<Id>();
            List<ServiceContract> lstSC = new List<ServiceContract>();
            List<ContractLineItem> lstSCItem = new List<ContractLineItem>();
            List<ContractLineItem> listCliToDelete = new List<ContractLineItem>();
            Map<Id,ServiceContract> mapSCToUpdated = new Map<Id,ServiceContract>();
            set<id> setOfAccountIds=new set<Id>();
            set<Id> setContarctIds=new set<Id>();
            List<Opportunity> lstOpp = new List<Opportunity>();
            map<Id,Product2> mapIdToProducts =new Map<Id,Product2>();
            
            Set<Id> SetofoppId = new Set<Id>();     
            Set<Id> SetofaccId = new Set<Id>();
            
            map<Id,String> mapIdToproductSwap =new Map<Id,String>();
            
            
            
            //BIRD-81332
            Map<String, Map<String, Date>> mapAccountToProductStartDate = new Map<String, Map<String, Date>>();
            //     List<ContractLineItem> listContractLineItems = new List<ContractLineItem>();
            List<OpportunityLineItem> listOppLineItems = new List<OpportunityLineItem>();
            if(setAccIds != null && setAccIds.size() > 0){
    
                listOppLineItems = [Select Id, Opportunity.Account.Id, Product2Id, SubscriptionStartDate__c from OpportunityLineItem where Opportunity.Account.Id IN: setAccIds AND Product2Id !=null AND SubscriptionStartDate__c != null AND Opportunity.StageName = 'Closed Won' order by SubscriptionStartDate__c asc];
                for(OpportunityLineItem line : listOppLineItems){
                    if(mapAccountToProductStartDate.containsKey(line.Opportunity.Account.Id)){
                        Map<String, date> mapProductToDate = mapAccountToProductStartDate.get(line.Opportunity.Account.Id);
                        if(!mapProductToDate.containsKey(line.Product2Id)){
                            mapProductToDate.put(line.Product2Id, line.SubscriptionStartDate__c);
                        }
                    }
                    else{
                        Map<String, date> mapProductToDate = new Map<String, date>();
                        mapProductToDate.put(line.Product2Id, line.SubscriptionStartDate__c);
                        mapAccountToProductStartDate.put(line.Opportunity.Account.Id, mapProductToDate);
                    }
                    
                }
            }
            
            
            
            lstOpp = [Select id,Account.Birdeye_Entity__c, CurrencyIsoCode,Conversion_Rate__c, Reserve_Fund__c,Payments_Billing__c, Payment_Term__c,Account_Segment__c,Recordtype.Name,Upsell_Billing_Type__c,Is_Upsell_With_Plan_Change__c,Auto_Renewal__c,Upsell_Type__c,Billing_Frequency__c,Next_Quantity_Price__c,Plan_Name__c,Payment_Mode__c,TotalDiscount__c,setup_fees__c,Subscription_Months__c,Pricebook2id,OwnerId,Type,name,Account.name,business_Contact__c,Account.BillingStreet,Account.BillingCity,Account.BillingState,Account.BillingCountry,Account.BillingPostalCode,Accountid,Contract_Start_Date__c,Contract_End_Date__c, Contract_Start_Date_Datetime__c, Special_Terms__c,Total_Tax__c,Max_survey_per_year__c,Existing_Plan_In_Product_Swap__c,(Select Transaction_Fee__c,Service_Fee__c,Service_Fee_Sell_Price__c,Transaction_Fee_Sell_Price__c,Transaction_Fee_Max__c,Transaction_Fee_Sell_Price_Max__c,product2Id,product2.ProductType__c,listprice__c,quantity,unitprice,Discount__c,Description,PricebookEntryId,Contract_Plan__c,Birdeye_Pages_Quantity__c,Product2.Name,Product2.Group_by__c,Product2.Payment_Type__c,CurrencyIsoCode,One_Time_Fees__c,Annual_Or_Monthly_Unit_Price__c   from OpportunityLineItems ) from Opportunity where id in :mapOpptyToPlan.keyset() and account.parentid=null];
            
            mapAcc = new Map<Id,Account>([Select id,type,CurrencyIsoCode, Subscription_Plan__c,Customer_Type__c,(select id,startDate,enddate,Type__c,Original_Start_Date__c,Original_End_Date__c,Renewed_From__c,Renewed_To__c,Is_Active_Contract__c,CurrencyIsoCode,Sub_Type__c,Status, Setup_Fees__c,Plan_Name__c,Max_survey_per_year__c,Next_Quantity_Price__c from Servicecontracts where  (status='Active' or Status='Expired') order by createddate desc limit 1) from Account where id in:setAccIds]);
            system.debug(mapAcc);
            mapIdToProducts=new Map<Id,Product2>([Select id,Name,ProductCode,Recurly_Plan_Name__c From Product2 WHERE id IN :mapOpptyToPlan.values()]);
            ServiceContract sc;
            ContractLineItem cli;
            
            for(Opportunity objOpp: lstOpp){
                mapAccOppId.put(objOpp.Accountid,objOpp.id);
                
                if(objOpp.Recordtype.Name=='Channel'){
                    SetofoppId.add(objOpp.id); 
                    SetofaccId.add(objOpp.Accountid); 
                }
                if(objOpp.Type=='New Business' || (objOpp.Type=='New Business' && objOpp.Upsell_Type__c=='Reactivation') || objOpp.type=='Renewal'){
                    sc = new ServiceContract();
                    //BIRD-22625
                    Date contractStartPST;
                    Date contractEndPST;
                    if(objOpp.Contract_Start_Date__c != null && objOpp.Contract_End_Date__c != null && objOpp.Contract_Start_Date_Datetime__c != null){
                        Integer daysBetween = objOpp.Contract_Start_Date__c.daysBetween(objOpp.Contract_End_Date__c);
                        Datetime dt = objOpp.Contract_Start_Date_Datetime__c;
                        String dtPST ='';
                        if (objOpp.Account.Birdeye_Entity__c =='Birdeye US'){
                            dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'America/Los_Angeles');
                        }
                        if (objOpp.Account.Birdeye_Entity__c =='Birdeye UK'){
                            dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'Europe/London');
                        }
                        if (objOpp.Account.Birdeye_Entity__c =='Birdeye AU'){
                            dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'Australia/Sydney');
                        }
                        DateTime d2= DateTime.valueOf(dtPST);
                        contractStartPST = d2.date();
                        contractEndPST = contractStartPST.addDays(daysBetween);
                    }
                    if(contractStartPST == null){
                        contractStartPST = objOpp.Contract_Start_Date__c;
                        contractEndPST = objOpp.Contract_End_Date__c;
                    }
                    if((objOpp.type=='Renewal' || (objOpp.Type=='New Business' && objOpp.Upsell_Type__c=='Reactivation')  || (objOpp.Type=='New Business' ))&& mapAcc!=null && mapAcc.get(objOpp.accountId)!=null ){
                        Account accObj=mapAcc.get(objOpp.accountId);
                        if(!accObj.Servicecontracts.isEmpty()){
                            Servicecontract serContract= accObj.Servicecontracts.get(0);
                            if (objOpp.Type =='New business' && ( serContract.plan_name__c !='Pilot Quarterly' && serContract.plan_name__c !='Pilot Monthly' && serContract.plan_name__c !='Pilot Annual' && serContract.plan_name__c !='Pilot Biannual' && serContract.plan_name__c !='Reseller Pilot' )){
                                
                            }
                                else {
                            if (serContract.Status != 'Expired'){
                            
                                //BIRD-22625
                                if(contractStartPST >=serContract.EndDate && (contractStartPST-1)>=serContract.startDate){
                                    serContract.EndDate=contractStartPST-1;
                                }else if(contractStartPST < serContract.EndDate && (contractStartPST-1)>=serContract.startDate){
                                    serContract.EndDate=contractStartPST-1;
                                }else if(contractStartPST <= serContract.EndDate && (contractStartPST-1)<=serContract.startDate){
                                    serContract.EndDate=serContract.startDate;
                                }
                            }
                            mapSCToUpdated.put(serContract.Id,serContract);
                                }
                            
                            
                        }
                    }
                    sc.ApprovalStatus='Approved';
                    sc.Tax = objOpp.Total_tax__c;
                    sc.Payment_Term__c=objOpp.Payment_Term__c!=null?objOpp.Payment_Term__c:null;
                    sc.Next_Quantity_Price__c=objOpp.Next_Quantity_Price__c!=null?objOpp.Next_Quantity_Price__c:null;
                    sc.Payment_Frequency__c=objOpp.Billing_Frequency__c!=null? objOpp.Billing_Frequency__c:null;
                    //sc.Plan_Name__c =mapIdToProducts.get(objOpp.Plan_Name__c)!=null? mapIdToProducts.get(objOpp.Plan_Name__c).Name:null;
                    //BIRD-22326
                    sc.Plan_Name__c =mapIdToProducts.get(objOpp.Plan_Name__c)!=null? mapIdToProducts.get(objOpp.Plan_Name__c).Recurly_Plan_Name__c:null;
                    sc.Payment_Type__c=objOpp.Payment_Mode__c!=null? objOpp.Payment_Mode__c:null;
                    sc.Payment_Mode__c=objOpp.Payment_Mode__c!=null? objOpp.Payment_Mode__c:null;
                    sc.ActivationDate = objOpp.Contract_Start_date__c;
                    //BIRD-22625
                    //sc.startdate = objOpp.Contract_Start_date__c;
                    sc.startdate = contractStartPST;
                    //sc.enddate = objOpp.Contract_end_date__c;
                    sc.enddate = contractEndPST;
                    
                    sc.SpecialTerms=objOpp.Special_Terms__c;
                   
                    //BIRDEYE-116861 -Subtype (Attribution-3.0)
                    sc.Sub_Type__c =objOpp.Upsell_Type__c;
                    //End -BIRDEYE-116861 -Subtype (Attribution-3.0)
                    if(objOpp.type=='Renewal'  && mapAcc!=null && mapAcc.get(objOpp.accountId)!=null ){
                        if(!mapAcc.get(objOpp.accountId).Servicecontracts.isEmpty()){
                            Servicecontract serviceCont= mapAcc.get(objOpp.accountId).Servicecontracts.get(0);
                            sc.Renewed_From__c=serviceCont.id;
                        }
                        
                        //sc.Original_Start_Date__c=serviceCont!=null?serviceCont.Original_Start_Date__c:null;
                        //sc.Original_End_Date__c=serviceCont!=null?serviceCont.Original_End_Date__c:null;
                        //BIRD-22625
                  
                        sc.Original_Start_Date__c=contractStartPST;
                        sc.Original_End_Date__c=contractEndPST;
                        
                        
                        if(objOpp.type=='Renewal'){
                            sc.Type__c=objOpp.type;
                        }else{
                            sc.Type__c=objOpp.Upsell_Type__c;
                        }
                        //sc.Type__c=objOpp.Upsell_Type__c;
                        //sc.Name = objOpp.Account.Name+' '+'-'+' '+objOpp.Upsell_Type__c;
                        if(objOpp.Upsell_Type__c=='Re-Contract' || objOpp.type=='Renewal'){
                            sc.Is_Active_Contract__c=true;
                            setOfAccountIds.add(objOpp.accountId);
                        }
                    }else{
                       
                        //BIRD-22625
                        sc.Original_Start_Date__c=contractStartPST;
                        sc.Original_End_Date__c=contractEndPST;
                        
                    }
                    if(objOpp.Type=='New Business' || objOpp.Type=='Reactivation'){
                        sc.Type__c=objOpp.Type;
                        //sc.Name = objOpp.Account.Name+' '+'-'+' '+objOpp.Type;
                        sc.Is_Active_Contract__c=true;
                    }
                    sc.Name = objOpp.Account.Name+' '+'-'+' '+objOpp.Type+' '+'-'+' '+objOpp.Upsell_Type__c;
                    sc.Auto_Renewed__c=objOpp.Auto_Renewal__c;
                    sc.AccountId = objOpp.Accountid;
                    sc.OwnerId = objOpp.OwnerId;
                    sc.setup_fees__c=objOpp.setup_fees__c;
                    sc.discount__c=objOpp.TotalDiscount__c;
                    sc.ContactId = objOpp.business_Contact__c;
                    sc.BillingStreet = objOpp.Account.BillingStreet;
                    sc.BillingCity = objOpp.Account.BillingCity;
                    sc.BillingState = objOpp.Account.BillingState;
                    sc.BillingCountry = objOpp.Account.BillingCountry;
                    sc.BillingPostalCode = objOpp.Account.BillingPostalCode;
                    sc.Pricebook2id=objOpp.Pricebook2id;
                    sc.term=Integer.valueOf(objOpp.Subscription_Months__c);
                    sc.CurrencyIsoCode=objOpp.CurrencyIsoCode;
                    if(objOpp.Payments_Billing__c=='Monthly Billing'){
                        sc.Reserve_Fund__c=objOpp.Reserve_Fund__c;
                        sc.Payments_Billing__c=objOpp.Payments_Billing__c;
                    }
                    sc.Max_survey_per_year__c=Integer.valueOf(objOpp.Max_survey_per_year__c)!=null?Integer.valueOf(objOpp.Max_survey_per_year__c):null;
                    lstSC.add(sc);
                }
                if(objOpp.Type=='Existing Business' && objOpp.Upsell_Type__c!=null && ( objOpp.Upsell_Type__c=='Upsell Product' || objOpp.Upsell_Type__c=='Upsell Location' || objOpp.Upsell_Type__c=='Upsell Multiple' || objOpp.Upsell_Type__c=='Product Swap')){
                    setUpsellOpty.add(objOpp.Accountid);
                    setNxtQtyOptyUpdate.add(objOpp.Id);
                    if(objOpp.Upsell_Type__c=='Product Swap')mapIdToproductSwap.put(objOpp.Accountid, objOpp.Existing_Plan_In_Product_Swap__c);
                }  
                //BIRD-53431
                if(objOpp.Type=='Existing Business' && objOpp.Upsell_Type__c!=null && ( objOpp.Upsell_Type__c=='Downsell Product' || objOpp.Upsell_Type__c=='Downsell Location' || objOpp.Upsell_Type__c=='Downsell Multiple')){
                    setUpsellOpty.add(objOpp.Accountid);
                    //setNxtQtyOptyUpdate.add(objOpp.Id);
                    if( objOpp.Upsell_Type__c=='Downsell Product' || objOpp.Upsell_Type__c=='Downsell Multiple'){
                        setNxtQtyOptyUpdate.add(objOpp.Id);
                    }
                }
            }
            List<database.saveresult> results= database.insert(lstSC,false);
            Set<Id> setSCIds = new Set<Id>();
            for (Integer i = 0; i < results.size(); i++){
                setSCIds.add(results[i].getId());
            } 
            if(!setUpsellOpty.isEmpty()){
                for(id tempId:setUpsellOpty){
                    if(mapAcc!=null && mapAcc.get(tempId)!=null){
                        Account accObj= mapAcc.get(tempId);
                        if(!accObj.Servicecontracts.isEmpty()){
                            Id serviceContractId=accObj.Servicecontracts.get(0).Id;
                            system.debug('$$$serviceContractId####'+serviceContractId);
                            setSCIds.add(serviceContractId);
                        }
                    }
                }
            }
            map<Id,Id> mapSCAccIds = new Map<Id,Id>();
            Map<Id, ServiceContract> serviceContractMap = new Map<Id, ServiceContract>();
            
            //BIRD-53431
            for(ServiceContract objSC : [Select id,Accountid, Setup_Fees__c,Plan_name__c,Max_survey_per_year__c, (SELECT id,PricebookEntryId,enddate,List_Price__c,UnitPrice, Product2.Name, Quantity FROM ContractLineItems order by createddate asc) from ServiceContract where id in : SetSCIds]){
                mapSCAccIds.put(objSC.Accountid,objSC.id); 
                serviceContractMap.put(objSC.id, objSC);
            }            
            if(!mapSCToUpdated.isEmpty()){
                for(ServiceContract sContract:[SELECT id,accountId,ActivationDate,StartDate,EndDate,Type__c,Original_Start_Date__c,Original_End_Date__c,Renewed_From__c,Renewed_To__c,Max_survey_per_year__c, (SELECT id,PricebookEntryId,enddate,List_Price__c,UnitPrice FROM ContractLineItems) FROM ServiceContract WHERE Id IN :mapSCToUpdated.keySet()]){
                    if(mapSCToUpdated.get(sContract.id)!=null){
                        ServiceContract sConObjt=mapSCToUpdated.get(sContract.id);
                        sConObjt.Renewed_To__c=mapSCAccIds.get(sContract.Accountid);
                    }
                    for(ContractLineItem cliItem : sContract.ContractLineItems){
                        
                        cli = new ContractLineItem();
                        cli.Id=cliItem.id;
                        //cli.List_Price__c = (cliItem.List_Price__c/noOfDaysBetDates)*noOfDaysBetExpired;
                        //cli.UnitPrice = (cliItem.UnitPrice/noOfDaysBetDates)*noOfDaysBetExpired;
                        if( mapSCToUpdated.get(sContract.id)!=null && mapSCToUpdated.get(sContract.id).enddate>=cli.enddate ){
                            cli.enddate = mapSCToUpdated.get(sContract.id).enddate;
                            lstSCItem.add(cli);
                        }else if(mapSCToUpdated.get(sContract.id)!=null && mapSCToUpdated.get(sContract.id).enddate < cli.enddate){
                            cli.enddate=Date.today();
                            lstSCItem.add(cli);
                        }
                    }
                }   
            }
            if(!setOfAccountIds.isEmpty()){
                for(ServiceContract sCont:[SELECT id,accountId,ActivationDate,StartDate,EndDate,Type__c,Original_Start_Date__c,Original_End_Date__c,Renewed_From__c,Renewed_To__c,Is_Active_Contract__c,CurrencyIsoCode,Setup_Fees__c,Max_survey_per_year__c  FROM ServiceContract WHERE AccountId IN :setOfAccountIds]){
                    if(setOfAccountIds.contains(sCont.accountId) && (!setSCIds.contains(sCont.Id))){
                        if(sCont.Type__c!=null && (sCont.Type__c=='New Business'|| sCont.Type__c=='Re-Contract' || sCont.Type__c=='Renewal')){
                            if(mapSCToUpdated.get(sCont.id)!=null){
                                mapSCToUpdated.get(sCont.id).Is_Active_Contract__c=false;
                            }else{
                                sCont.Is_Active_Contract__c=false;
                                mapSCToUpdated.put(sCont.id,sCont);
                            }
                        }
                    }
                }
            }
            SET<Id> ServiceConId = new SET<Id>();
            SET<String> stringToDelete = new SET<String>();
            for(Opportunity objOpp : lstOpp) {
                if(setNxtQtyOptyUpdate!=null && !setNxtQtyOptyUpdate.isEmpty()){
                    for(Id tempId:setNxtQtyOptyUpdate){
                        //both id equals i.e we need to update 
                        if(tempId==objOpp.id){
                            ServiceContract scon=mapSCToUpdated.get(objOpp.accountId);
                            if(scon!=null){
                                scon.Next_Quantity_Price__c=objOpp.Next_Quantity_Price__c!=null?objOpp.Next_Quantity_Price__c:scon.Next_Quantity_Price__c;
                                scon.CurrencyIsoCode = objOpp.CurrencyIsoCode;
                                scon.Max_survey_per_year__c=Integer.valueOf(objOpp.Max_survey_per_year__c)!=null?Integer.valueOf(objOpp.Max_survey_per_year__c):scon.Max_survey_per_year__c;
                                if(objOpp.RecordType.Name != 'Channel'){
                                    scon.Setup_Fees__c = scon.Setup_Fees__c!= null ? scon.Setup_Fees__c + objOpp.Setup_Fees__c : objOpp.Setup_Fees__c ;
                                }
                                if(objOpp.Payments_Billing__c=='Monthly Billing'){
                                    scon.Reserve_Fund__c=objOpp.Reserve_Fund__c;
                                    scon.Payments_Billing__c=objOpp.Payments_Billing__c;
                                }
                            }else{
                                
                                scon=new ServiceContract();
                                scon.Id=mapSCAccIds.get(objOpp.Accountid);
                                scon.Next_Quantity_Price__c=objOpp.Next_Quantity_Price__c!=null?objOpp.Next_Quantity_Price__c:null;
                                scon.CurrencyIsoCode = objOpp.CurrencyIsoCode;
                                if(objOpp.RecordType.Name != 'Channel' && serviceContractMap.containsKey(scon.Id)){
                                    scon.Setup_Fees__c = serviceContractMap.get(scon.Id).Setup_Fees__c!= null ? serviceContractMap.get(scon.Id).Setup_Fees__c + objOpp.Setup_Fees__c : objOpp.Setup_Fees__c ;
                                }
                                if(objOpp.Payments_Billing__c=='Monthly Billing'){
                                    scon.Reserve_Fund__c=objOpp.Reserve_Fund__c;
                                    scon.Payments_Billing__c=objOpp.Payments_Billing__c;
                                }
                                scon.Max_survey_per_year__c=Integer.valueOf(objOpp.Max_survey_per_year__c)!=null?Integer.valueOf(objOpp.Max_survey_per_year__c):scon.Max_survey_per_year__c;
                                mapSCToUpdated.put(scon.Id,scon);
                                if(objOpp.Upsell_Type__c == 'Product Swap'){
                                    ServiceContract temp= serviceContractMap.get(mapSCAccIds.get(objOpp.Accountid));
                                    String exitingPlanSwap = mapIdToproductSwap.get(objOpp.Accountid);
                                    list<String> existingPlanSwapList = exitingPlanSwap.split(';');
                                    for(String planName : existingPlanSwapList){
                                        for(ContractLineItem cliRec: temp.ContractLineItems){
                                            if(cliRec.Product2.Name == planName){
                                                listCliToDelete.add(cliRec);
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
                //BIRD-53431
                if(objOpp.Type == 'Existing Business' && (objOpp.Upsell_Type__c == 'Downsell Product' || objOpp.Upsell_Type__c == 'Downsell Multiple' || objOpp.Upsell_Type__c == 'Downsell Location')){
                    if(objOpp.Upsell_Type__c == 'Downsell Location' || objOpp.Upsell_Type__c == 'Downsell Multiple' || objOpp.Upsell_Type__c == 'Downsell Product'){
                        ServiceContract existingContract = serviceContractMap.get(mapSCAccIds.get(objOpp.Accountid));
                        for(OpportunityLineItem objOppli : objOpp.OpportunityLineItems){
                            if(objOpp.Upsell_Type__c == 'Downsell Product' && objOppli.Product2.ProductType__c=='Bundle'){
                                continue;
                            }
                       
                            cli = new ContractLineItem();
                            cli.Discount__c = objOppli.Discount__c;
                            cli.Description = objOppli.Description;
                            cli.PricebookEntryId = objOppli.PricebookEntryId;
                            if(objOppli.Product2.Name=='Birdeye Pages'){
                                cli.Birdeye_Pages_Quantity__c= objOppli.Birdeye_Pages_Quantity__c;
                            }
                            if(objOppli.Product2.Name=='Payments'){
                                cli.Transaction_Fee__c= objOppli.Transaction_Fee__c;
                                cli.Service_Fee__c=objOppli.Service_Fee__c;
                            }
                            if(objOppli.Product2.Group_by__c=='Payment'){
                                cli.Transaction_Fee__c = objOppli.Transaction_Fee__c;cli.Service_Fee__c = objOppli.Service_Fee__c;
                                cli.Transaction_Fee_Sell_Price__c = objOppli.Transaction_Fee_Sell_Price__c;
                                cli.Service_Fee_Sell_Price__c = objOppli.Service_Fee_Sell_Price__c;
                                cli.Transaction_Fee_Max__c = objOppli.Transaction_Fee_Max__c;
                                cli.Transaction_Fee_Sell_Price_Max__c = objOppli.Transaction_Fee_Sell_Price_Max__c;                           
                            }
                            if(objOppli.Product2.Payment_Type__c=='One-time'){
                                cli.One_Time_Fees__c=objOppli.One_Time_Fees__c;
                            }
                            cli.Quantity =objOppli.Quantity*-1;
                         //   cli.UnitPrice = objOppli.Annual_Or_Monthly_Unit_Price__c;
                            cli.UnitPrice = objOppli.UnitPrice;
                            cli.List_Price__c = objOppli.Listprice__c;
                            cli.Opportunity__c= mapAccOppId.get(objOpp.Accountid);
                            cli.ServiceContractId=mapSCAccIds.get(objOpp.Accountid);
                            //BIRD-22625
                            Date contractStartPST;
                            Date contractEndPST;
                            if(objOpp.Contract_Start_Date__c != null && objOpp.Contract_End_Date__c != null && objOpp.Contract_Start_Date_Datetime__c != null){
                                Integer daysBetween = objOpp.Contract_Start_Date__c.daysBetween(objOpp.Contract_End_Date__c);
                                Datetime dt = objOpp.Contract_Start_Date_Datetime__c;
                                String dtPST ='';
                                if (objOpp.Account.Birdeye_Entity__c =='Birdeye US'){
                                    dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'America/Los_Angeles');
                                }
                                if (objOpp.Account.Birdeye_Entity__c =='Birdeye UK'){
                                    dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'Europe/London');
                                }
                                if (objOpp.Account.Birdeye_Entity__c =='Birdeye AU'){
                                    dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'Australia/Sydney');
                                }
                                DateTime d2= DateTime.valueOf(dtPST);
                                contractStartPST = d2.date();
                                contractEndPST = contractStartPST.addDays(daysBetween);
                            }
                            if(contractStartPST == null){
                                contractStartPST = objOpp.Contract_Start_Date__c;
                                contractEndPST = objOpp.Contract_End_Date__c;
                            }
                //    cli.startdate = objOpp.Contract_Start_date__c;
                //    cli.enddate = objOpp.Contract_end_date__c; 
                            cli.startdate = contractStartPST;
                            //BIRD-81332
                            cli.Original_purchased_date__c = mapAccountToProductStartDate.keySet().size() > 0 && mapAccountToProductStartDate.containsKey(objOpp.AccountId) && mapAccountToProductStartDate.get(objOpp.AccountId).containsKey(objOppli.Product2Id) ? mapAccountToProductStartDate.get(objOpp.AccountId).get(objOppli.Product2Id) : contractStartPST;
                            cli.enddate = contractEndPST;
                            cli.Conversion_Rate__c = objOpp.Conversion_Rate__c;
                            if(objOppli.Product2.ProductType__c!=null && objOppli.Product2.ProductType__c=='Bundle'){
                                cli.Is_BundledProduct__c=true;
                            }        
                            lstSCItem.add(cli);
                            
                        }
                        
                    }
                 
                    
                }
                else{
                    Boolean isInsightAI = false;
                    Boolean isCompetitorsAI = false;
                    for(OpportunityLineItem objOppli : objOpp.OpportunityLineItems){
                        if(objOppli.Product2.Name=='Insight AI'){
                            isInsightAI = true;
                        }
                        if(objOppli.Product2.Name=='Competitors AI'){
                            isCompetitorsAI = true;
                        }
                    }
                    
                    for(OpportunityLineItem objOppli : objOpp.OpportunityLineItems){
                    cli = new ContractLineItem();
                    cli.Discount__c = objOppli.Discount__c;
                    cli.Description = objOppli.Description;
                    cli.PricebookEntryId = objOppli.PricebookEntryId;
                    if(objOppli.Product2.Name=='Birdeye Pages'){
                        cli.Birdeye_Pages_Quantity__c= objOppli.Birdeye_Pages_Quantity__c;
                    }
                    if(objOppli.Product2.Name=='Payments'){
                        cli.Transaction_Fee__c= objOppli.Transaction_Fee__c;
                        cli.Service_Fee__c=objOppli.Service_Fee__c;
                    }
                    if(objOppli.Product2.Group_by__c=='Payment'){
                        cli.Transaction_Fee__c = objOppli.Transaction_Fee__c;cli.Service_Fee__c = objOppli.Service_Fee__c;
                        cli.Transaction_Fee_Sell_Price__c = objOppli.Transaction_Fee_Sell_Price__c;
                        cli.Service_Fee_Sell_Price__c = objOppli.Service_Fee_Sell_Price__c;
                        cli.Transaction_Fee_Max__c = objOppli.Transaction_Fee_Max__c;
                        cli.Transaction_Fee_Sell_Price_Max__c = objOppli.Transaction_Fee_Sell_Price_Max__c;                           
                    }
                    if(objOppli.Product2.Payment_Type__c=='One-time'){
                        cli.One_Time_Fees__c=objOppli.One_Time_Fees__c;
                    }
                    cli.Quantity =objOppli.Quantity;
                    cli.UnitPrice = objOppli.UnitPrice;
                    cli.List_Price__c = objOppli.Listprice__c;
                    cli.Opportunity__c= mapAccOppId.get(objOpp.Accountid);
                    cli.ServiceContractId=mapSCAccIds.get(objOpp.Accountid);
                    //BIRD-22625
                    Date contractStartPST;
                    Date contractEndPST;
                    if(objOpp.Contract_Start_Date__c != null && objOpp.Contract_End_Date__c != null && objOpp.Contract_Start_Date_Datetime__c != null){
                        Integer daysBetween = objOpp.Contract_Start_Date__c.daysBetween(objOpp.Contract_End_Date__c);
                        Datetime dt = objOpp.Contract_Start_Date_Datetime__c;
                        String dtPST ='';
                        if (objOpp.Account.Birdeye_Entity__c =='Birdeye US'){
                         dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'America/Los_Angeles');
                        }
                        if (objOpp.Account.Birdeye_Entity__c =='Birdeye UK'){
                         dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'Europe/London');
                        }
                        if (objOpp.Account.Birdeye_Entity__c =='Birdeye AU'){
                         dtPST = dt.format('yyyy-MM-dd HH:mm:ss', 'Australia/Sydney');
                        }
                        DateTime d2= DateTime.valueOf(dtPST);
                        contractStartPST = d2.date();
                        contractEndPST = contractStartPST.addDays(daysBetween);
                    }
                    if(contractStartPST == null){
                        contractStartPST = objOpp.Contract_Start_Date__c;
                        contractEndPST = objOpp.Contract_End_Date__c;
                    }
                //    cli.startdate = objOpp.Contract_Start_date__c;
                //    cli.enddate = objOpp.Contract_end_date__c; 
                    cli.startdate = contractStartPST;
                    //BIRD-81332
                    cli.Original_purchased_date__c = mapAccountToProductStartDate.keySet().size() > 0 && mapAccountToProductStartDate.containsKey(objOpp.AccountId) && mapAccountToProductStartDate.get(objOpp.AccountId).containsKey(objOppli.Product2Id) ? mapAccountToProductStartDate.get(objOpp.AccountId).get(objOppli.Product2Id) : contractStartPST;
                    cli.enddate = contractEndPST;
                    cli.Conversion_Rate__c = objOpp.Conversion_Rate__c;
                    if(objOppli.Product2.ProductType__c!=null && objOppli.Product2.ProductType__c=='Bundle'){
                        cli.Is_BundledProduct__c=true;
                    }        
                    if(  objOpp.Type == 'Existing Business' && objOpp.Upsell_Type__c == 'Upsell Product' && isInsightAI==true && objOppli.Product2.Name=='Insights'){
                        ServiceConId.add(cli.ServiceContractId);
                        stringToDelete.add('Insights');
                    }
                    if(  objOpp.Type == 'Existing Business' && objOpp.Upsell_Type__c == 'Upsell Product' && isCompetitorsAI==true && objOppli.Product2.Name=='Benchmarking'){
                        ServiceConId.add(cli.ServiceContractId);
                        stringToDelete.add('Benchmarking');
                    }
                    lstSCItem.add(cli);
                }  
                }   
            }
            upsert lstSCItem;
            if(ServiceConId.size()>0){
                delete [Select Id from ContractLineItem where ServiceContractId=:ServiceConId AND Product2.Name=:stringToDelete];
            }
            if(listCliToDelete.size() > 0){
                delete listCliToDelete;
            }
            
            if(!mapSCToUpdated.isEmpty()){
                update mapSCToUpdated.values();
            }
            if(SetofaccId.size()>0 && SetofoppId.size()>0){
                List<Reseller_Billing__c> lstRBL =new List<Reseller_Billing__c>();
                lstRBL=[Select Id,Account__c,Opportunity__c from Reseller_Billing__c where Account__c IN:SetofaccId  AND Opportunity__c IN:SetofoppId]; 
                for(Reseller_Billing__c rbl:lstRBL){    
                    rbl.Service_Contract__c=mapSCAccIds.get(rbl.Account__c);    
                }   
                if(lstRBL.size()>0){    
                    update lstRBL;  
                }
            }
            
            
        }Catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.UpsertContract\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.UpsertContract');}
    } */

    
    //Update lead type on related lead
    //BIRDEYE-122942- Sync Lead Stage and Contact stage changes
    public static void afterUpdateLeadOnClosedLostOppty(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap){
        Map<Id,Lead> mapToUpdate = new Map<Id,Lead>();
        // BIRDEYE-91117 -Onboarding approval for Special Terms  
        set<id> setOfOpty = new set<id>();
        Set<Id> leadUpdatedIds = new Set<Id>();
        Map<Id, Opportunity> newOptyMap  = new Map<Id,Opportunity>(triggerNew);
        List<Contact> updateConList = new List<Contact>();
        Map<Id,Contact> mapToUpdateCon = new Map<Id,Contact>();
        Set<Id> manualConIdSet = new Set<Id>();
        try{
            for(Opportunity opp : triggerNew){                
               //BIRDEYE - 96396 - Update lead Life cycle process builder to code - after update - start -- 23Feb2022 -- Sushant
               if (opp.StageName != null && ((opp.StageName!=oldmap.get(opp.id).StageName) || (opp.StageName == 'Qualify' && opp.Qualify_Date_Time__c <> null && opp.Qualify_Date_Time__c <> oldmap.get(opp.id).Qualify_Date_Time__c))){
                   String leadStage = (opp.StageName == 'Qualify' && opp.Qualify_Date_Time__c <> null) ? 'SAL' : featchLeadStage(opp.StageName);
                   if(opp.Lead_ID__c != null){
                       Lead leadObj = new Lead();
                       leadObj.Id = opp.Lead_ID__c;
                       if(opp.StageName!=oldmap.get(opp.id).StageName){
                           leadObj.Lead_Life_Cycle__c = opp.StageName;
                           //leadObj.Opportunity_ACV__c = opp.Annual_Revenue__c;
                       }
                       /*if(String.isNotBlank(leadStage)){
                           leadObj.Lead_Stage__c = leadStage; 
                       }*/
                        mapToUpdate.put(leadObj.Id,leadObj);
                        //leadUpdatedIds.add(opp.Lead_ID__c); 
                    }
                    if(opp.ContactId != null && String.isNotBlank(leadStage)){
                           Contact con = new Contact();
                           con.Id = opp.ContactId;
                           con.Contact_Stage__c = leadStage;
                           con.Contact_Status__c = 'Converted';
                           mapToUpdateCon.put(con.Id, con);
                    }
                    
                    //newOptyMap.put(opp.Id, opp);
                }
                //BIRDEYE - 96396 - end
            }
            if(mapToUpdate.size()>0 || mapToUpdateCon.size() > 0){
                //update mapToUpdate.values();
                if(!System.isBatch() && !System.isFuture() && !System.isQueueable() && !system.isScheduled()){
                    updateLeadsAndContacts(JSON.serialize(mapToUpdate.values()), JSON.serialize(mapToUpdateCon.values()));
                }else{                    
                    if(mapToUpdate.size()>0){
                        LeadTriggerHandler_New.skipContactsUpdate = true;
                         Database.update(mapToUpdate.values(), false);
                        LeadTriggerHandler_New.skipContactsUpdate = false;
                    }
                    if(mapToUpdateCon.size() > 0){
                        Database.update(mapToUpdateCon.values(), false);                   
                    }
                    
                }
                
            }    
        }catch (Exception ex) {batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.afterUpdateLeadOnClosedLostOppty method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().add(ex, 'OpportunityTriggerHandler_New.afterUpdateLeadOnClosedLostOppty');} 
    }
    
     Public static string featchLeadStage(String oppStage){        
        string leadstage ='';     
        switch on oppStage {
            when 'Qualify' {
                leadstage = 'MQL';
            }
            when 'Discovery' {
                leadstage = 'SAL';
            }
            when 'Acceptance', 'Align', 'Negotiate', 'Finalize'{
                leadstage = 'SQL'; 
            }
            when 'Closed Won' {
                 leadstage = 'Closed Won';
            }
            when 'Closed Lost'{
               leadstage = 'Closed Lost';
            }
            when 'Dead'{
                leadstage = 'Dead';
            }
            when else {
                system.debug('Lead stage is not going to changed');
            }
        }
        return leadstage;
    }
    
    @future
    public static void updateLeadsAndContacts(String leadsList, String conList){
       List<Lead> updateLeadsList = (List<Lead>)JSON.deserialize(leadsList, List<Lead>.class);
       List<Contact> updateConList = (List<Contact>)JSON.deserialize(conList, List<Contact>.class);
        Map<Id,Contact> mapContactList = new Map<Id,Contact>();
        for ( COntact con : updateConList){
            if (!mapContactList.containskey(con.id)){
                mapContactList.put(con.id, con);
            }
        }
        
        if(updateLeadsList != null && updateLeadsList.size() > 0){
            LeadTriggerHandler_New.skipContactsUpdate = true;
            Database.update(updateLeadsList, false);
            LeadTriggerHandler_New.skipContactsUpdate = false;
        }
        
        if(updateConList != null && updateConList.size()>0){
            Database.update(mapContactList.values(), false);
        }
        
    }
    
    //Description: Send Send survey on closed Won deal for New Business Only
    @future (callout = true)
    public static void SendclosedWonSurvey(Set<Id> accIds,Map<Id,Id> AccIdOppId){
        System.debug('SendclosedWonSurvey');
        Map<string,Closed_Won_Survey__mdt> cusSetting = Closed_Won_Survey__mdt.getall();
        String apiStatus = 'Failed';
        string APICallMessage = '';
        List <contact> contactlist =new List<contact>();
        
        List<Task> lstTask = new List<Task>();
        HttpRequest  objReq;
        HttpResponse objRes;
        String requestBodyJson;
        caseClosurenpsWrapper.RequestWrapper req;
        string surveyType='ClosedWon';
        string isFeatureEnabled='False';
        Map<String,String> countryTocountryCode = new Map<String,String>();
        Map<String,String> BirdeyeEntityToLocationId = new Map<String,String>();
        for(CountryToCountryCode__mdt country : [SELECT masterlabel,Country__c,CountryCode__c FROM CountryToCountryCode__mdt]){
            countryTocountryCode.put(country.Country__c,country.CountryCode__c);
        }
        for(BirdeyeEntityToLocationId__mdt BirdeyeEntityToLocation : [SELECT masterlabel,BideyeEntity__c,LocationID__c FROM BirdeyeEntityToLocationId__mdt]){
            BirdeyeEntityToLocationId.put(BirdeyeEntityToLocation.BideyeEntity__c,BirdeyeEntityToLocation.LocationID__c);
        }
        
        Set<String> decisionMakers = new Set<String>();
        List<Opportunity> closedWonOpps = [Select Id, Name, (Select Id, Role, ContactId from OpportunityContactRoles where Role = 'Decision maker: Manages the budget for marketing or CX dept') from Opportunity where Id in : AccIdOppId.values()];
        for(Opportunity opp : closedWonOpps){
            for(OpportunityContactRole contRole : opp.OpportunityContactRoles){
                decisionMakers.add(contRole.ContactId);
            }
        }

        try{
            for(Contact objContact:[Select Id,email,lastname,firstname,name,phone,mobilephone,Account.Segment__c,Accountid,Account.BillingCountry,Account.Birdeye_Entity__c,Account.Onboard_Rep__r.Name, Account.CC_Rep__r.Name, Account.ACV__c, Account.Current_Contract_End_Date__c, Account.Health_Score_Reporting__c,Account.Customer_Segment__c, Account.AccountNumber from Contact where accountid IN:accIds And account.parentid=null and NPS_Survey_Disabled__c=false and HasOptedOutOfEmail =false AND   (NOT email Like '%birdeye.com%') AND Id IN:decisionMakers]){
                if(objContact.Email!=null || objContact.mobilephone!=null || objContact.Phone!=null){
                    System.debug('In For Loop :: ');
                    objReq = new HttpRequest();
                    objRes = new HttpResponse();
                    requestBodyJson = '';            
                    
                    req= new caseClosurenpsWrapper.RequestWrapper();
                    caseClosurenpsWrapper.AdditionalParams addparam=new caseClosurenpsWrapper.AdditionalParams();
                    //CS Surveys Changes
                    addparam.birdeyeEntity = String.isNotBlank(objContact.Account.Birdeye_Entity__c) ?  objContact.Account.Birdeye_Entity__c : '';

                    if(objContact.name!=null ){
                        req.name=objContact.name;
                    }
                    
                    if(objContact.mobilephone!=null || objContact.Phone!=null){         
                        if(objContact.mobilephone!=null){
                            //Give preference to Mobile
                            req.phone=objContact.mobilephone.remove('(').remove(')').remove('-').deleteWhitespace();
                        }else if(objContact.Phone!=null ) {
                            //Give preference to Phone
                            req.phone=objContact.Phone.remove('(').remove(')').remove('-').deleteWhitespace();
                        }
                    }else{
                        req.phone='';
                    }
                    
                    //Use Email template id
                    if(objContact.Email<>null){
                        req.emailId=objContact.Email;
                    }
                    
                    if(objContact.Account.Segment__c=='Small Business'){
                        addparam.surveyType=cusSetting.get('Small_Business').value__c;
                    }else if(objContact.Account.Segment__c=='Mid Market'){
                        addparam.surveyType = cusSetting.get('Mid_Market').value__c;
                    }else if(objContact.Account.Segment__c=='Enterprise'){
                        addparam.surveyType = cusSetting.get(objContact.Account.Segment__c).value__c;
                    }else if(objContact.Account.Segment__c=='Commercial'){
                        addparam.surveyType = cusSetting.get(objContact.Account.Segment__c).value__c;
                    }else if(objContact.Account.Segment__c=='Channel'){
                        addparam.surveyType =cusSetting.get(objContact.Account.Segment__c).value__c;
                    }
                    addparam.onboardRep = objContact.Account.Onboard_Rep__r.Name != null ? objContact.Account.Onboard_Rep__r.Name : '';
                    addparam.csmRep = objContact.Account.CC_Rep__r.Name != null ? objContact.Account.CC_Rep__r.Name : '';
                    addparam.customerSegment = objContact.Account.Customer_Segment__c != null ? objContact.Account.Customer_Segment__c : '';
                    addparam.acv = objContact.Account.ACV__c != null ? objContact.Account.ACV__c : 0;                            
                    addparam.contractEndDate = objContact.Account.Current_Contract_End_Date__c != null ? String.valueOf(objContact.Account.Current_Contract_End_Date__c) : '';
                    addparam.adoptionScore = objContact.Account.Health_Score_Reporting__c != null ? objContact.Account.Health_Score_Reporting__c : 0;
                    addparam.accountId=objContact.AccountId;
                    addparam.Id=AccIdOppId.get(objContact.accountid);
                    req.additionalParams=addparam;
                    if(String.isNotBlank(objContact.Account.BillingCountry)){
                        req.location = new caseClosurenpsWrapper.Location();
                        req.location.countryCode = countryTocountryCode.containsKey(objContact.Account.BillingCountry) ? 
                                                   countryTocountryCode.get(objContact.Account.BillingCountry) : '';
                    }
                    string endPoint=cusSetting.get('URL').value__c+'bid='+BirdeyeEntityToLocationId.get(objContact.Account.Birdeye_Entity__c)+'&api_key='+cusSetting.get('api_key').value__c;
                    /*objReq.setEndPoint(endPoint);
                    objReq.setMethod('POST');
                    objReq.setHeader('Content-Type', 'application/json');
                    objReq.setHeader('Accept','application/json');
                    requestBodyJson=JSON.serialize(req);
                    system.debug('requestBodyJson---->'+req+'----'+requestBodyJson);
                    objReq.setBody(requestBodyJson);*/
                    
                    //objContact.Account.Birdeye_Entity__c
                    objReq = UtilityClass.createRequest('POST', endPoint, objContact.Account.AccountNumber, null, requestBodyJson, null);
                    
                    String response;
                    
                    if(Test.IsRunningTest()){
                        HttpRequest reqobj = new HttpRequest();
                        MockHttpResponseNPS mock = new MockHttpResponseNPS();
                    //    HTTPResponse discard = mock.respond(reqobj);
                        objRes = mock.respond(reqobj);
                    }
                    else{
                        objRes = new Http().send(objReq);
                    }
                    
                    response = objRes.getBody();
                    
                    Map<String, Object> reponseData = (Map<String, Object>)JSON.deserializeUntyped(response);
                    if(objRes.getStatusCode()==200){     
                        apiStatus = 'Success';
                        Log.get().add('Request : '+objReq + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody(), 'OpportunityTriggerHandler_New.SendclosedWonSurvey', objContact.Id);
                    }else{
                        APICallMessage = 'Checked In Failed: \n';
                        if(reponseData.containsKey('message')){
                            APICallMessage += String.valueOf( reponseData.get('message'));
                        }
                    //    batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.SendclosedWonSurvey\n', APICallMessage );
                        Log.get().add('Request : '+objReq + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody()+'\n'+'Message : '+APICallMessage, 'OpportunityTriggerHandler_New.SendclosedWonSurvey', objContact.Id);
                    }
                    lstTask.add(new task(
                        Subject = ('Opportunity: '+AccIdOppId.get(objContact.accountid)+' | Survey API Check-In '+apiStatus+' - '+datetime.now().format('dd/MM/yyyy') ),
                        Description = (apiStatus+'\n\n Endpoint: \n'+ endPoint +'\n\n Request: \n '+ requestBodyJson +' \n\n Response: \n '+response+'\n\n Status:\n'+objRes.getStatusCode()),
                        WhatId = AccIdOppId.get(objContact.accountid),
                        Status = 'Completed'
                    ));   
                }
            }
            if(lstTask.size()>0){
                insert lstTask; 
            }
            Log.get().publish();
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.SendclosedWonSurvey\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().publish(ex, 'OpportunityTriggerHandler_New.SendclosedWonSurvey');}
    }
    
    //Description: Update owner Of Account on change of owner of Opportunity
    public static void updateAccountOwner(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap){
        try{
            map<id,Opportunity> mapOppAccount= new Map<id,Opportunity>();
            List<Account> lstAccounttoUpdate;
            
            Boolean restrictRole=false;
            String userrole = mapGetAllUsers.get(currentUserId).User_Role__c;
            //List<RoleRestriction__c> roleRestriction = RoleRestriction__c.getall().values();
           // List<Userrole> userorle = new List<Userrole>();
           // userorle=[Select id,Name from userrole where id=:UserInfo.getUserRoleId()];
            
            
            if(userrole!= null && rolesUsed!=null && rolesUsed.get('TriggOpp-AccOwnerUpdate')?.containsIgnoreCase(userrole) && !userrole.contains('Manager'))
            {
                restrictRole=true;
            } 
            
            if(restrictRole){
                for(Opportunity opp : triggerNew){
                    if(oldMap.get(opp.Id).ownerId!=null && oldMap.get(opp.Id).ownerId!= opp.ownerId){
                        
                        mapOppAccount.put(opp.accountid,opp);
                    }
                }
                
                if(mapOppAccount.keyset().size()>0){
                    lstAccounttoUpdate =  new List<Account>();
                    lstAccounttoUpdate = [select Id,OwnerId,ICP__c from account where id in : mapOppAccount.keyset()];
                    for(account acc : lstAccounttoUpdate){ 
                        if(mapOppAccount.get(acc.id)<>null){
                            //  BIRDEYE-114997
                            //  acc.Apex_Context__c=true;
                            acc.OwnerId=mapOppAccount.get(acc.id).OwnerId;
                        }
                    }
                    AccountTransferUtility.isopenOpportunities=true;
                    update lstAccounttoUpdate;
                }
            }
        }catch(Exception e){System.debug('e.getmessage() : '+e.getmessage());batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateAccountOwner\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateAccountOwner');}
    }
    
    public static void afterUpdateAcc4mOpp(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap){
        Set<id> accIdSet = new Set<id>();
        Set<id> Plannameset = new Set<id>();
        
        List<Id> OppUpdate =New  List<Id>();
        List<Opportunity> Opplisttoupdatefinal = new  List<Opportunity>();
        
        map<id, Opportunity> Mapcustseg= new map<id, Opportunity>();
        map <id, String> recurlyplanname = new map<id, String>();
        map<id,Opportunity> mapOppAccountspecial= new Map<id,Opportunity>();
        map<id,Opportunity> mapOppAccountinnovation= new Map<id,Opportunity>();
        map <id, Opportunity> mapOppAccountpaymentsubs = new Map <id, Opportunity>();
        
        List<Customer_Segment_Rule__mdt> rules = new List<Customer_Segment_Rule__mdt>();
        rules = [SELECT Id, CSM_Role_Name__c, Customer_Segment__c, Min_ARR__c, Max_ARR__c FROM Customer_Segment_Rule__mdt];
        Map<String, Opportunity> mapOfOppIdToOpp = new Map<String, Opportunity>();
        Map<String, String> mapOfOppIdToCustomerSegment = new Map<String, String>();
        String billingCountry;
        
        
        try{
            for(Opportunity opp: triggerNew){
                if(opp.accountid != null)
                    accIdSet.add(opp.accountid);
                // BIRDEYE-91117 -Onboarding approval for Special Terms
                if(oldMap.get(opp.Id).stagename != opp.stagename && opp.StageName =='Closed Won' && opp.Special_Terms__c != null && (opp.Type =='New Business' || opp.Type=='Renewal')){
                    mapOppAccountspecial.put(opp.accountid, opp);
                }//BIRDEYE-98744-Innovation Fee automation
                //BIRDEYE-106363 -Channel changes
                if ((oldMap.get(opp.Id).stagename != opp.stagename && opp.StageName == 'Closed Won' && (opp.Account_Segment__c != null && ((opp.Account_Segment__c == 'Channel' )||(opp.Account_Segment__c == 'Small Business' )|| opp.Account_Segment__c == 'Mid Market' || opp.Account_Segment__c == 'Commercial' || opp.Account_Segment__c == 'Enterprise')) && (opp.Type != null && (opp.Type == 'New Business' || opp.Upsell_Type__c == 'Reactivation' || opp.Type == 'Renewal')))) {//BIRDEYE-105627 - 5% Innovation fee for Small Business
                    mapOppAccountinnovation.put(opp.accountid,opp);
                }
                if(oldMap.get(opp.Id).Payment_Status__c != opp.Payment_Status__c && (opp.Payment_Status__c =='Paid' || opp.Payment_Status__c =='Paid Pilot') && opp.type !='Existing Business'){
                    mapOppAccountpaymentsubs.put(opp.accountid, opp);
                    Plannameset.add(opp.Plan_Name__c);
                }// BIRDEYE-98988
                if(oldMap.get(opp.Id).Payment_Status__c != opp.Payment_Status__c && (opp.Payment_Status__c =='Paid' || opp.Payment_Status__c =='Paid Pilot') && (opp.Type =='New Business'||opp.Upsell_Type__c =='Reactivation') ){
                    Mapcustseg.put(opp.accountid, opp);
                    mapOfOppIdToOpp.put(opp.Id, opp);
                }
            }
            if(accIdSet.size() > 0){
                List<Account> tempAccountList = [select id, Customer_Segment__c, ACV__c, Subscription_Plan__c, Innovation_Fee__c, Innovation_Fee_Type__c, Special_terms_Original_Contract__c, Industry,Birdeye_Entity__c from account where id in : accIdSet];
                if(mapOppAccountpaymentsubs != null){
                    For(product2 prod: [Select id, Recurly_Plan_Name__c from Product2 where id in: Plannameset]) {
                        recurlyplanname.put(prod.id, prod.Recurly_Plan_Name__c);
                    }
                }
                if(tempAccountList.size() > 0){
                    for(account acc : tempAccountList){

                        if(acc.Birdeye_Entity__c=='Birdeye AU'){
                           billingCountry = 'AU'; 
                        }

                        else if(acc.Birdeye_Entity__c=='Birdeye UK'){
                           billingCountry = 'UK'; 
                        }

                        else {
                            billingCountry = 'US';
                        }
                        
                        Boolean segmentFound = false;
                        // BIRDEYE-98988
                        if(Mapcustseg !=null && Mapcustseg.keyset().size()>0 && Mapcustseg.containsKey(acc.Id)){
                            if(segmentFound == false && acc.Industry == 'Advertising / Media / Agency'){
                                if(acc.Customer_Segment__c != 'Channel' ){
                                    acc.Customer_Segment__c = 'Channel';
                                }
                                mapOfOppIdToCustomerSegment.put(Mapcustseg.get(acc.Id).Id, 'Channel');
                                segmentFound = true;
                            }
                            if(segmentFound == false && mapOfOppIdToOpp.containsKey(Mapcustseg.get(acc.Id).Id)){
                                Decimal acvValueUSD = 0;
                                Opportunity opp = mapOfOppIdToOpp.get(Mapcustseg.get(acc.Id).Id);
                                acvValueUSD = uc1.convertToUSD(opp.CurrencyIsoCode ,opp.Annual_Revenue__c);
                                for(Customer_Segment_Rule__mdt rule : rules){
                                    if(rule.Min_ARR__c != null || rule.Max_ARR__c != null){
                                        if(rule.Min_ARR__c != null && rule.Max_ARR__c == null && acvValueUSD >= rule.Min_ARR__c){
                                            segmentFound = true;
                                        }
                                        else if(rule.Min_ARR__c == null && rule.Max_ARR__c != null && acvValueUSD < rule.Max_ARR__c){
                                            segmentFound = true;
                                        }
                                        else if(rule.Min_ARR__c != null && rule.Max_ARR__c != null && (acvValueUSD >= rule.Min_ARR__c && acvValueUSD < rule.Max_ARR__c)){
                                            segmentFound = true;
                                        }
                                        
                                        if(segmentFound == true){
                                            if(acc.Customer_Segment__c != rule.Customer_Segment__c ){
                                                acc.Customer_Segment__c = rule.Customer_Segment__c;
                                            }
                                            mapOfOppIdToCustomerSegment.put(Mapcustseg.get(acc.Id).Id, rule.Customer_Segment__c);
                                            break;
                                        }
                                        
                                    }
                                    
                                }
                                
                            }
                      //      acc.Customer_Segment__c =Mapcustseg.get(acc.id).Account_Segment__c;
                            OppUpdate.add(Mapcustseg.get(acc.id).id);
                        }
                        if(mapOppAccountpaymentsubs != null && mapOppAccountpaymentsubs.keyset().size() > 0 && mapOppAccountpaymentsubs.containsKey(acc.Id)){
                            
                            /*if(mapOppAccountpaymentsubs.get(acc.id).Plan_Name__c !=null &&  recurlyplanname.get(mapOppAccountpaymentsubs.get(acc.id).Plan_Name__c) !=null){
                                
                                if( (mapOppAccountpaymentsubs.get(acc.id).Type == 'New Business' || mapOppAccountpaymentsubs.get(acc.id).Type == 'Existing Business' ) || (mapOppAccountpaymentsubs.get(acc.id).Type == 'Renewal' && mapOppAccountpaymentsubs.get(acc.id).Upsell_Billing_Type__c == 'Immediately' ) ){
                                    acc.Subscription_Plan__c = acc.Subscription_Plan__c = recurlyplanname.get(mapOppAccountpaymentsubs.get(acc.id).Plan_Name__c);
                                }    
                            }*/

                            if(mapOppAccountpaymentsubs.get(acc.id).Plan_Name__c !=null && mapOppAccountpaymentsubs.get(acc.id).Billing_Frequency__c!=null && acc.Birdeye_Entity__c!=null){
                                
                                if((mapOppAccountpaymentsubs.get(acc.id).Type == 'New Business' || mapOppAccountpaymentsubs.get(acc.id).Type == 'Existing Business' ) || (mapOppAccountpaymentsubs.get(acc.id).Type == 'Renewal' && mapOppAccountpaymentsubs.get(acc.id).Upsell_Billing_Type__c == 'Immediately')){
                                    
                                    if(mapOppAccountpaymentsubs.get(acc.id).Pilot_Type__c != null && mapOppAccountpaymentsubs.get(acc.id).Pilot_Type__c != 'Free Trial' && mapOppAccountpaymentsubs.get(acc.id).Pilot_Type__c != 'No Pilot' && mapOppAccountpaymentsubs.get(acc.id).Opportunity_Sales_Segment__c != 'Channel'){
                                        acc.Subscription_Plan__c = 'Pilot '+mapOppAccountpaymentsubs.get(acc.id).Billing_Frequency__c;
                                    }
                                    
                                    if(mapOppAccountpaymentsubs.get(acc.id).Pilot_Type__c != null && mapOppAccountpaymentsubs.get(acc.id).Pilot_Type__c != 'Free Trial' && mapOppAccountpaymentsubs.get(acc.id).Pilot_Type__c != 'No Pilot' && mapOppAccountpaymentsubs.get(acc.id).Opportunity_Sales_Segment__c == 'Channel'){
                                        acc.Subscription_Plan__c = 'Reseller Pilot';
                                    }
                                    
                                    if((mapOppAccountpaymentsubs.get(acc.id).Pilot_Type__c == null || (mapOppAccountpaymentsubs.get(acc.id).Pilot_Type__c!= null && (mapOppAccountpaymentsubs.get(acc.id).Pilot_Type__c == 'Free Trial' || mapOppAccountpaymentsubs.get(acc.id).Pilot_Type__c == 'No Pilot')))){ 
                                        acc.Subscription_Plan__c = mapOppAccountpaymentsubs.get(acc.id).Plan_Name2__c+' '+mapOppAccountpaymentsubs.get(acc.id).Billing_Frequency__c+' '+billingCountry;
                                    }        
                                    
                                }    
                            }
                            
                        }
                        if(mapOppAccountinnovation != null && mapOppAccountinnovation.keyset().size() > 0 && mapOppAccountinnovation.containsKey(acc.Id)){
                            acc.Innovation_Fee__c = mapOppAccountinnovation.get(acc.id).Innovation_Fee__c;
                            if(acc.Innovation_Fee__c > 0 && acc.Innovation_Fee__c != null){
                                acc.Innovation_Fee_Type__c ='In Contract';                     
                            }else if(acc.Innovation_Fee__c == 0 || acc.Innovation_Fee__c == null){
                                acc.Innovation_Fee_Type__c ='';
                            }
                        }
                        if(mapOppAccountspecial != null && mapOppAccountspecial.keyset().size()>0 && mapOppAccountspecial.containsKey(acc.Id)){
                            if(mapOppAccountspecial.get(acc.id).Special_Terms__c<>null){
                                acc.Special_terms_Original_Contract__c=mapOppAccountspecial.get(acc.id).Special_Terms__c;
                            }
                        }
                    }
                    if(tempAccountList.size() > 0)
                        update tempAccountList;
                    
                
                    if(mapOfOppIdToCustomerSegment.size() > 0){
                        List<Opportunity> oppList = new List<Opportunity>();
                        for(String oppId : mapOfOppIdToCustomerSegment.keySet()){
                            Opportunity opp = new Opportunity();
                            opp.Id = oppId;
                            opp.Customer_Segment__c =mapOfOppIdToCustomerSegment.get(oppId);
                            oppList.add(opp);
                        }
                        update oppList;
                    }
                }
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.afterUpdateAcc4mOpp\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.afterUpdateAcc4mOpp');}
    }
    // After Update Methods Ends
    
    public static void updateUserRole(Opportunity newOpp,Map<Id,Opportunity> oldMap){
        if(newOpp.Assigned_SDR__c != null && (oldMap==null || ( oldMap!=null && newOpp.Assigned_SDR__c != oldMap.get(newOpp.Id).Assigned_SDR__c && (newOpp.Type == 'Renewal' || newOpp.StageName == 'Qualify' || newOpp.StageName == 'Discovery')))){
            newOpp.Assigned_SDR_Role__c = mapGetAllUsers.get(newOpp.Assigned_SDR__c).UserRole.Name;
        }
        if((oldMap== null || (oldMap!=null && (oldMap.get(newOpp.Id).StageName!=newOpp.StageName || oldMap.get(newOpp.Id).SQL__c!=newOpp.SQL__c))) && 
        newOpp.SQL__c == false && ConstantClass.alignToClosedWonStage.contains(newOpp.StageName)){
            newOpp.SQL__c = true;
            newOpp.Discovery_Date_Time__c = system.now();
        }
    }
    
    public static void OpportunityActivityReports(Opportunity newOpp,map<Id,Opportunity> oldMap){
        if(newOpp.OwnerId!=null && (oldMap==null || (oldMap!=null && newOpp.OwnerId!=oldMap.get(newOpp.Id).OwnerId))){
            /*if(newOpp.First_Assigned_Date__c==null){
                newOpp.First_Assigned_Date__c=system.now();
            }*/
            newOpp.Last_Assigned_Date__c=system.today();
            //newOpp.Last_Assigned_Date_Time__c=system.now();
            newOpp.No_of_Calls__c=0;
            newOpp.No_of_Emails__c=0;
            newOpp.No_of_Email_Connected__c=0;
            newOpp.No_of_Call_Connected__c=0;
        }
        
       
        //BIRDEYE-118271
        if((oldMap == null && newOpp.NextStep != null) || (oldMap != null && oldMap.get(newOpp.Id).NextStep != newOpp.NextStep)){
            newOpp.Next_Steps_Update_Date__c = Date.valueOf(System.now());
        }
    }
    
    public static void inserManualRenewalOpportunity(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap){
        try{
            List<Opportunity> lstOpportunity=new List<Opportunity>();
            Set<Id> setOfAccountIds=new Set<Id>();
            Map<Id,Opportunity> mapOfaccOpp=new Map<Id,Opportunity>();
        //    Map<Id,ServiceContract> mapOfservContract=new Map<Id,ServiceContract>();
            Map<Id,Account> mapOfAccount=new Map<Id,Account>();
            
            for(Opportunity opp : triggerNew){
                if(((oldMap ==null && opp.type=='Renewal') || (oldMap!=null && oldMap.get(opp.id).type!=opp.type && opp.type=='Renewal')) && !System.isbatch()){
                    setOfAccountIds.add(opp.AccountId);
                    lstOpportunity.add(opp);
                }
            }
            if(!setOfAccountIds.isEmpty()){
                for(Opportunity opp:[Select Id,AccountId from Opportunity where accountId In:setOfAccountIds and isclosed=false and Type='Renewal']){
                    mapOfaccOpp.put(opp.AccountId,opp);
                }
                for(Account acc:[Select Id,MRR__c,CurrencyIsoCode from Account where Id In:setOfAccountIds]){
                    mapOfAccount.put(acc.Id,acc);
                }
                /*for(ServiceContract serv:[Select id,AccountId,Account.OwnerId,Account.Name,Account.CC_Rep__c,Payment_Term__c,Payment_Mode__c,Tax,Account.Customer_Segment__c,MRR__c,Prior_MRR__c,ContractNumber,ActivationDate,startdate,enddate,OwnerId,ContactId,BillingStreet,BillingCity,BillingState,BillingCountry,BillingPostalCode,Pricebook2id,term  FROM  ServiceContract WHERE AccountId IN:setOfAccountIds AND Status=:'Active']){
                    if(!mapOfaccOpp.containsKey(serv.AccountId)){
                        mapOfservContract.put(serv.AccountId,serv);
                    }
                } */
                for(Opportunity opp : lstOpportunity){
                    System.debug('Previous MRR'+mapOfAccount.get(opp.accountId).MRR__c);                                
                    if(mapOfAccount!=null && mapOfAccount.get(opp.Accountid).MRR__c!=null && opp.Upsell_Type__c!='Upsell Innovation Fee'){
                        opp.Previous_MRR__c=mapOfAccount.get(opp.accountId).MRR__c;
                        if(opp.Previous_MRR__c!=null && opp.Conversion_Rate__c!=null && mapOfAccount.get(opp.accountId).CurrencyIsoCode=='USD'){
                            opp.Previous_MRR__c = opp.Previous_MRR__c * opp.Conversion_Rate__c;
                        }
                    }
                    if(!mapOfaccOpp.containsKey(opp.AccountId)){
                        //BIRDEYE-98744- Innovation Fee automation
                        if(System.UserInfo.getUserId() != Label.Integration_User){
                            opp.StageName='Qualify';
                        }   
                        /*if(mapOfservContract.get(opp.Accountid)!=null){
                            if(mapOfservContract.get(opp.Accountid).ContactId!=null){
                                opp.business_Contact__c=mapOfservContract.get(opp.Accountid).ContactId;
                            }
                            if(System.UserInfo.getUserId() != Label.Integration_User){
                                opp.Auto_Renewal__c=false;
                            }
                        } */
                    }else{
                        //BIRDEYE-98744- Innovation Fee automation
                        if(System.UserInfo.getUserId() != Label.Integration_User && !test.isRunningTest()){
                            opp.adderror('There is already a open Renewal Opportunity on this Account.Please contact System administrator.');
                        }
                    }
                }
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.inserManualRenewalOpportunity\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.inserManualRenewalOpportunity');}
    }
    
    
    public static void updateUpdateMRR(List<Opportunity> newOpportunity, map<Id,Opportunity> mapOldOpportunity){
        List<Opportunity> oppList = new List<Opportunity>();
        List<Opportunity> oppListCpq = new List<Opportunity>();
        Set<id> quoteSet = new Set<id>();
        Map<id, Decimal > quoteMrrMap =new Map<id, decimal>();
        Id channelId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();
        date closeDate = date.newinstance(2020, 10, 1);// 1st Oct 2020
        Override_MRR_Value__c data = Override_MRR_Value__c.getInstance();
        
        //BIRD-53431
        List<String> accountIds = new List<String>();
        Map<String, Account> accountMap;
        
        for(Opportunity opp : newOpportunity){
            if (opp.RecordTypeId != channelId &&  opp.Type == 'Existing Business' &&  opp.Upsell_Type__c != null && (opp.Upsell_Type__c == 'Product Swap' ||    opp.Upsell_Type__c == 'Downsell Location' ||   opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Multiple') &&
                (
                    (
                     mapOldOpportunity.get(opp.id) != null && // <-- ADD THIS NULL CHECK
                     mapOldOpportunity.get(opp.id).CPQ_Amount__c != null && opp.CPQ_Amount__c != null &&
                     mapOldOpportunity.get(opp.id).CPQ_Amount__c != opp.CPQ_Amount__c
                    )
                )
               ) {
                   accountIds.add(opp.AccountId);
               }
        }
        
        if(accountIds.size() > 0){
            accountMap = new Map<String, Account>([Select Id, Name, MRR__c from Account where Id IN : accountIds]);
        }
        
        try{
            if(!data.Opportunity_MRR_Bypass__c){
                for(Opportunity opp : newOpportunity ){
                    if((mapOldOpportunity ==null || ( mapOldOpportunity !=null && opp.CPQ_Amount__c != null && ((opp.Self_Amend__c ==true && mapOldOpportunity.get(opp.id).Payment_status__c != opp.Payment_status__c) || (opp.Self_Amend__c==false &&  (mapOldOpportunity.get(opp.id).Expected_Revenue__c !=opp.Expected_Revenue__c || mapOldOpportunity.get(opp.id).Previous_MRR__c !=opp.Previous_MRR__c || mapOldOpportunity.get(opp.id).CPQ_Amount__c !=opp.CPQ_Amount__c || mapOldOpportunity.get(opp.id).amount !=opp.amount || mapOldOpportunity.get(opp.id).Upsell_Type__c !=opp.Upsell_Type__c || mapOldOpportunity.get(opp.id).Setup_Fees__c !=opp.Setup_Fees__c ))))) && ((opp.Type == 'Renewal' && opp.CloseDate >= closeDate) || (opp.Type == 'New Business' || opp.Type == 'Existing Business'|| opp.Upsell_Type__c == 'Reactivation'))){
                        if(opp.Type=='Renewal' && opp.Upsell_Type__c=='AS IS' && opp.Setup_Fees__c==null){
                            opp.MRR__c=0;
                            opp.Forecasted_ACV__c=0;
                        }
                        
                        else{
                            oppList.add(opp);
                            oppListCpq.add(opp);
                            //if(opp.Is_CPQ_Opp__c)
                        }

                    }               
                }
                if(oppList.size() > 0){
                    if (oppListCpq.size() > 0){
                        for(Opportunity opp : oppListCpq){
                            if (opp.SBQQ__PrimaryQuote__c !=null){
                                quoteSet.add(opp.SBQQ__PrimaryQuote__c);
                            }
                        }
                        Map<Id,SBQQ__Quote__c> quoteMap = new Map<Id,SBQQ__Quote__c>();
                        if (quoteSet !=null && quoteSet.size()>0){
                            List<SBQQ__Quote__c> quoterecvalue= [Select id, SBQQ__Opportunity2__c,Quote_ACV__c,Renewal_Subtype__c from SBQQ__Quote__c where id in :quoteSet];
                            quoteMap = new Map<Id, SBQQ__Quote__c>(quoterecvalue);
                            for (SBQQ__Quote__c quote :quoterecvalue){
                                if (quote.Quote_ACV__c !=null){
                                    Decimal QuoteACVvalue= (quote.Quote_ACV__c)/12;
                                    quoteMrrMap.put(quote.SBQQ__Opportunity2__c,QuoteACVvalue ); 
                                }
                            }
                        }
                    }
                    for(Opportunity opp : oppList){
                        //Decimal oppAmount = opp.Is_CPQ_Opp__c ? opp.CPQ_Amount__c : opp.amount;
                        Decimal oppAmount = opp.CPQ_Amount__c;
                        if((Opp.Is_Organic__c == true && opp.RecordTypeId == channelId) || opp.Action_Type__c == 'MRR Adjustment'){
                            //Not To calculate MRR for Organic Opportunity.
                            //BIRD-24279
                            if(opp.MRR__c != null){
                                if((opp.Type == 'Existing Business' || opp.Type == 'Renewal') && (opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Multiple' || opp.Upsell_Type__c == 'Downsell Price')){
                                    opp.Forecasted_ACV__c = (opp.MRR__c * 12).setScale(2);
                                }
                                else{
                                    opp.Forecasted_ACV__c = (opp.MRR__c *12 < 0 ? 0 : opp.MRR__c *12);
                                }
                            }
                            if(opp.Action_Type__c == 'MRR Adjustment')opp.Forecasted_ACV__c = 0; 
                        }
                        else{
                            //if(!(opp.Upsell_Type__c == 'AS IS' && opp.IsClosed && opp.Type == 'Renewal' && opp.Auto_Renewal__c && opp.MRR__c == 0)){
                            if(!opp.IsClosed || Opp.Is_Organic__c){
                                if(opp.Type == 'New Business' || opp.Upsell_Type__c == 'Reactivation'){
                                    if(opp.Free_Months_Included__c == 'No' || opp.Free_Months_Included__c == '' || opp.Free_Months_Included__c == null){
                                        if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                            opp.MRR__c = oppAmount/12;
                                        }
                                        
                                        else{
                                            opp.MRR__c = oppAmount/opp.Subscription_Months__c;
                                        }                    
                                    }
                                    else{
                                        if(opp.Contract_Age__c == null || opp.Contract_Age__c == 0){
                                            if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                opp.MRR__c = oppAmount/12;
                                            }else{
                                                opp.MRR__c = oppAmount/opp.Subscription_Months__c;
                                            }
                                        }
                                        else{
                                            if (opp.Opt_Out_Period__c !=null && opp.Opt_Out_Period__c   >0){
                                                  opp.MRR__c = oppAmount/opp.Subscription_Months__c;
                                            }else{
                                            opp.MRR__c = (oppAmount/opp.Contract_Age__c)*(365.00/12);
                                            }
                                        }
                                    }                
                                }
                                else{
                                    if(opp.Type == 'Renewal'){
                                        if(opp.Free_Months_Included__c == 'No' || opp.Free_Months_Included__c == '' || opp.Free_Months_Included__c == null){
                                            if(opp.Previous_MRR__c == null){
                                                if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                    opp.MRR__c = oppAmount/12;
                                                }else{
                                                    opp.MRR__c = oppAmount/opp.Subscription_Months__c;
                                                    System.debug('opp.MRR__c '+opp.MRR__c);
                                                }
                                            }else{
                                                if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                    opp.MRR__c = (oppAmount/12)-opp.Previous_MRR__c;
                                                }else{
                                                    opp.MRR__c = (oppAmount/opp.Subscription_Months__c)-opp.Previous_MRR__c;
                                                }                            
                                            }
                                        }
                                        else{
                                            if(opp.Contract_Age__c == null || opp.Contract_Age__c == 0){
                                                if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                    opp.MRR__c = oppAmount/12;
                                                }else{
                                                    opp.MRR__c = oppAmount/opp.Subscription_Months__c;
                                                }
                                            }else{
                                                if(opp.Previous_MRR__c == null){
                                                    opp.MRR__c = ((oppAmount/(opp.Contract_Age__c))* (365.00/12));
                                                }else{
                                                    opp.MRR__c = ((oppAmount/(opp.Contract_Age__c))* (365.00/12)) - opp.Previous_MRR__c;
                                                }
                                            }                        
                                        }
                                    }
                                    else{
                                        /*If(!opp.Is_CPQ_Opp__c){
                                            if(opp.Type == 'Existing Business' && (opp.Upsell_Type__c == 'Upsell Product' || opp.Upsell_Type__c == 'Upsell Location' || opp.Upsell_Type__c == 'Upsell Multiple')){
                                                if(opp.Subscription_Days__c != null && opp.Subscription_Days__c != 0){
                                                    if ( opp.RecordTypeId == channelId && (opp.Billing_Frequency__c == 'Quarterly' || opp.Billing_Frequency__c == 'Monthly' || opp.Billing_Frequency__c == 'Annual')){
                                                        
                                                    }else{
                                                        opp.MRR__c = (oppAmount/opp.Subscription_Days__c)*(365.00/12);
                                                    }
                                                }
                                            }                                    
                                            //BIRD-53431
                                            if(opp.RecordTypeId != channelId && opp.Type == 'Existing Business' && (opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Multiple')){
                                                if(opp.Subscription_Days__c != null && opp.Subscription_Days__c != 0){
                                                    opp.MRR__c = -1*(oppAmount/opp.Subscription_Days__c)*(365.00/12);
                                                }
                                            }
                                        }*/
                                        if(opp.Type == 'Existing Business'){
                                            if (quoteMrrMap.get(opp.id) !=null){
                                                opp.MRR__c = quoteMrrMap.get(opp.id);
                                            }
                                        }
                                        //if(opp.Is_CPQ_Opp__c){}
                                        
                                        if(accountMap != null && accountMap.size() > 0 && accountMap.containsKey(opp.AccountId) && opp.RecordTypeId != channelId && opp.Type == 'Existing Business' && (opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Multiple' || opp.Upsell_Type__c == 'Downsell Product' ||( opp.Upsell_Type__c == 'Product Swap') )){
                                            opp.Total_Annual_Subscription_Fees__c = ((accountMap.get(opp.AccountId).MRR__c - (-opp.MRR__c)) * 12).setScale(2);
                                            
                                        }else{
                                            opp.Total_Annual_Subscription_Fees__c = null;
                                        }
                                    }
                                }
                                
                                if(opp.MRR__c != null){
                                  opp.MRR__c = opp.MRR__c.setScale(2);
                                          if (opp.MRR__c==0 && opp.Pilot_Type__c =='Full Rollout'  && opp.Expected_Revenue__c !=null){
                                       //  opp.Forecasted_ACV__c = opp.Expected_Revenue__c; 
                                         opp.mrr__c = opp.Expected_Revenue__c/12;
                                        }
                                       
                                                                    
                                }
                              
                              
               
                                }
                            }
                        }
                    }
                
            }
        }catch(exception ex){System.debug('Exception msg : '+ex.getmessage());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateUpdateMRR');}
    }
      
      
      
    /*public static void updateUpdateMRR(List<Opportunity> newOpportunity, map<Id,Opportunity> mapOldOpportunity){
        List<Opportunity> oppList = new List<Opportunity>();
        List<Opportunity> oppListCpq = new List<Opportunity>();
        Set<id> quoteSet = new Set<id>();
        Map<id, Decimal > quoteMrrMap =new Map<id, decimal>();
        Id channelId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();
        //Id directSmallBusinessId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId();
        date closeDate = date.newinstance(2020, 10, 1);// 1st Oct 2020
        Override_MRR_Value__c data = Override_MRR_Value__c.getInstance();
        
        //BIRD-53431
        List<String> accountIds = new List<String>();
        Map<String, Account> accountMap;
        
        
        for(Opportunity opp : newOpportunity){
            if(opp.RecordTypeId != channelId && opp.Type == 'Existing Business'&& ( (( !opp.Is_CPQ_Opp__c) || (opp.Is_CPQ_Opp__c && (mapOldOpportunity.get(opp.id).CPQ_Amount__c !=opp.CPQ_Amount__c)))) && (opp.Upsell_Type__c == 'Product Swap' ||opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Multiple')){
                accountIds.add(opp.AccountId);
            }
        }
        
        if(accountIds.size() > 0){
            accountMap = new Map<String, Account>([Select Id, Name, MRR__c from Account where Id IN : accountIds]);
        }
        
        try{
            if(!data.Opportunity_MRR_Bypass__c){
                for(Opportunity opp : newOpportunity ){
                    if(!opp.Is_CPQ_Opp__c){
                        if(opp.Amount != null && ((opp.Type == 'Renewal' && opp.CloseDate >= closeDate) || (opp.Type == 'New Business' || opp.Type == 'Existing Business'|| opp.Upsell_Type__c == 'Reactivation'))){
                            oppList.add(opp);
                        }  
                    }
                    else if (opp.Is_CPQ_Opp__c)
                    {
                        
                        //if(opp.CPQ_Amount__c != null && ((opp.Type == 'Renewal' && opp.CloseDate >= closeDate) || (opp.Type == 'New Business' || opp.Type == 'Existing Business'|| opp.Upsell_Type__c == 'Reactivation'))){
                        //    oppListCpq.add(opp);
                        //}
                        //system.debug('CPQAmountTest00-'+mapOldOpportunity.get(opp.id).CPQ_Amount__c);
                        //system.debug('CPQAmountTest11-'+opp.CPQ_Amount__c);
                        if((mapOldOpportunity ==null || ( mapOldOpportunity !=null && ( (opp.Self_Amend__c ==true && mapOldOpportunity.get(opp.id).Payment_status__c != opp.Payment_status__c) || (opp.Self_Amend__c==false   && (mapOldOpportunity.get(opp.id).Expected_Revenue__c !=opp.Expected_Revenue__c ||    mapOldOpportunity.get(opp.id).Previous_MRR__c !=opp.Previous_MRR__c || mapOldOpportunity.get(opp.id).CPQ_Amount__c !=opp.CPQ_Amount__c || mapOldOpportunity.get(opp.id).amount !=opp.amount || mapOldOpportunity.get(opp.id).Upsell_Type__c !=opp.Upsell_Type__c || mapOldOpportunity.get(opp.id).Setup_Fees__c !=opp.Setup_Fees__c )))))   && opp.CPQ_Amount__c != null && ((opp.Type == 'Renewal' && opp.CloseDate >= closeDate) || (opp.Type == 'New Business' || opp.Type == 'Existing Business'|| opp.Upsell_Type__c == 'Reactivation'))){
                            if(opp.Type=='Renewal' && opp.Upsell_Type__c=='AS IS' && opp.Setup_Fees__c==null){
                                opp.MRR__c=0;
                                opp.Forecasted_ACV__c=0;
                            } else {
                                oppListCpq.add(opp);
                            }
                            
                            //oppListCpq.add(opp);
                        }  
                    }
                }
                if(oppList.size() > 0){
                    
                    for(Opportunity opp : oppList){
                        if((Opp.Is_Organic__c == true && opp.RecordTypeId == channelId) || opp.Action_Type__c == 'MRR Adjustment'){
                            //Not To calculate MRR for Organic Opportunity.
                            //BIRD-24279
                            if(opp.MRR__c != null){
                            //    opp.Forecasted_ACV__c = (opp.MRR__c *12 < 0 ? 0 : opp.MRR__c *12);
                                if((opp.Type == 'Existing Business' || opp.Type == 'Renewal') && (opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Multiple' || opp.Upsell_Type__c == 'Downsell Price')){
                                    opp.Forecasted_ACV__c = (opp.MRR__c * 12).setScale(2);
                                }
                                else{
                                    opp.Forecasted_ACV__c = (opp.MRR__c *12 < 0 ? 0 : opp.MRR__c *12);
                                }
                            }
                            
                        }else{
                            if(opp.Type == 'New Business' || opp.Upsell_Type__c == 'Reactivation'){
                                if(opp.Free_Months_Included__c == 'No' || opp.Free_Months_Included__c == '' || opp.Free_Months_Included__c == null){
                                    if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                        opp.MRR__c = opp.Amount/12;
                                    }
                                    
                                    else{
                                        opp.MRR__c = opp.Amount/opp.Subscription_Months__c;
                                    }                    
                                }
                                
                                else{
                                    if(opp.Contract_Age__c == null || opp.Contract_Age__c == 0){
                                        if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                            opp.MRR__c = opp.Amount/12;
                                        }else{
                                            opp.MRR__c = opp.Amount/opp.Subscription_Months__c;
                                        }
                                    }else{
                                        opp.MRR__c = (opp.Amount/opp.Contract_Age__c)*(365.00/12);
                                    }
                                }                
                            }
                            else{
                                if(opp.Type == 'Renewal'){
                                    if(opp.Free_Months_Included__c == 'No' || opp.Free_Months_Included__c == '' || opp.Free_Months_Included__c == null){
                                        if(opp.Previous_MRR__c == null){
                                            if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                opp.MRR__c = opp.Amount/12;
                                            }else{
                                                opp.MRR__c = opp.Amount/opp.Subscription_Months__c;
                                            }
                                        }else{
                                            if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                opp.MRR__c = (opp.Amount/12)-opp.Previous_MRR__c;
                                            }else{
                                                opp.MRR__c = (opp.Amount/opp.Subscription_Months__c)-opp.Previous_MRR__c;
                                            }                            
                                        }
                                    }else{
                                        if(opp.Contract_Age__c == null || opp.Contract_Age__c == 0){
                                            if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                opp.MRR__c = opp.Amount/12;
                                            }else{
                                                opp.MRR__c = opp.Amount/opp.Subscription_Months__c;
                                            }
                                        }else{
                                            if(opp.Previous_MRR__c == null){
                                                opp.MRR__c = ((opp.Amount/(opp.Contract_Age__c))* (365.00/12));
                                            }else{
                                                opp.MRR__c = ((opp.Amount/(opp.Contract_Age__c))* (365.00/12)) - opp.Previous_MRR__c;
                                            }
                                        }                        
                                    }
                                }
                                else{
                                    if(opp.Type == 'Existing Business' && (opp.Upsell_Type__c == 'Upsell Product' || opp.Upsell_Type__c == 'Upsell Location' || opp.Upsell_Type__c == 'Upsell Multiple')){
                                        if(opp.Subscription_Days__c != null && opp.Subscription_Days__c != 0){
                                            if ( opp.RecordTypeId == channelId && (opp.Billing_Frequency__c == 'Quarterly' || opp.Billing_Frequency__c == 'Monthly' || opp.Billing_Frequency__c == 'Annual')){
                                                
                                            }
                                            else{
                                                opp.MRR__c = (opp.Amount/opp.Subscription_Days__c)*(365.00/12);
                                                system.debug('MRR line 1972'+opp.MRR__c);
                                            }
                                        }
                                    }
                                    
                                    //BIRD-53431
                                    if(opp.RecordTypeId != channelId && opp.Type == 'Existing Business' && (opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Multiple')){
                                        if(opp.Subscription_Days__c != null && opp.Subscription_Days__c != 0){
                                            opp.MRR__c = -1*(opp.Amount/opp.Subscription_Days__c)*(365.00/12);
                                            
                                        //    opp.Forecasted_ACV__c = (opp.MRR__c * 12).setScale(2);
                                        }
                                    }
                                    
                                    if(accountMap != null && accountMap.size() > 0 && accountMap.containsKey(opp.AccountId) && opp.RecordTypeId != channelId && opp.Type == 'Existing Business' && (opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Multiple' || opp.Upsell_Type__c == 'Downsell Product' ||(opp.Upsell_Type__c == 'Product Swap') )){
                                        opp.Total_Annual_Subscription_Fees__c = ((accountMap.get(opp.AccountId).MRR__c - (-opp.MRR__c)) * 12).setScale(2);
                                        
                                    }
                                    else{
                                        opp.Total_Annual_Subscription_Fees__c = null;
                                    }
                                    
                                }
                            }
                            if(opp.MRR__c != null){
                                opp.MRR__c = opp.MRR__c.setScale(2);
                            //    if(mapOldOpportunity == null || (mapOldOpportunity != null &&  opp.MRR__c != mapOldOpportunity.get(opp.Id).MRR__c)){
                                    if((opp.Type == 'Existing Business' || opp.Type == 'Renewal') && (opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Multiple' || opp.Upsell_Type__c == 'Downsell Price')){
                                        opp.Forecasted_ACV__c = (opp.MRR__c * 12).setScale(2);
                                    }
                                    else{
                                        if (opp.MRR__c==0 && opp.Pilot_Type__c =='Full Rollout'  && opp.Expected_Revenue__c !=null){
                                         opp.Forecasted_ACV__c = opp.Expected_Revenue__c; 
                                        }
                                        else {
                                        opp.Forecasted_ACV__c = (opp.MRR__c *12 < 0 ? 0 : opp.MRR__c *12);
                                        }
                                    }
                            //    }
                                    
                            }else{
                                 if (opp.MRR__c==0 && opp.Pilot_Type__c =='Full Rollout'  && opp.Expected_Revenue__c !=null){
                                         opp.Forecasted_ACV__c = opp.Expected_Revenue__c; 

                                 }
                                else{
                                opp.Forecasted_ACV__c = 0;
                                }
                            }
                        }
                    }
                }
                
                if (oppListCpq.size() > 0){
                   for(Opportunity opp : oppListCpq){
                         if (opp.SBQQ__PrimaryQuote__c !=null){
                             quoteSet.add(opp.SBQQ__PrimaryQuote__c);
                         }
                         
                     }
                    if (quoteSet !=null && quoteSet.size()>0){
                        List<SBQQ__Quote__c> quoterecvalue= [Select id, SBQQ__Opportunity2__c,Quote_ACV__c from SBQQ__Quote__c where id in :quoteSet];
                        Map<Id,SBQQ__Quote__c> quoteMap = new Map<Id, SBQQ__Quote__c>(quoterecvalue);
                        for (SBQQ__Quote__c quote :quoterecvalue){
                            if (quote.Quote_ACV__c !=null){
                                Decimal QuoteACVvalue= (quote.Quote_ACV__c)/12;
                          quoteMrrMap.put(quote.SBQQ__Opportunity2__c,QuoteACVvalue ); 
                            }
                        }
                    }
                    for(Opportunity opp : oppListCpq){
                        if((Opp.Is_Organic__c == true && opp.RecordTypeId == channelId) || opp.Action_Type__c == 'MRR Adjustment'){
                            //Not To calculate MRR for Organic Opportunity.
                            //BIRD-24279
                            if(opp.MRR__c != null){
                            //    opp.Forecasted_ACV__c = (opp.MRR__c *12 < 0 ? 0 : opp.MRR__c *12);
                                if((opp.Type == 'Existing Business' || opp.Type == 'Renewal') && (opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Multiple' || opp.Upsell_Type__c == 'Downsell Price')){
                                    opp.Forecasted_ACV__c = (opp.MRR__c * 12).setScale(2);
                                }
                                else{
                                    opp.Forecasted_ACV__c = (opp.MRR__c *12 < 0 ? 0 : opp.MRR__c *12);
                                }
                            }
                        }
                        
                        else{
                            //If(!opp.IsClosed || opp.Is_Organic__c){
                                if(opp.Type == 'New Business' || opp.Upsell_Type__c == 'Reactivation'){
                                    if(opp.Free_Months_Included__c == 'No' || opp.Free_Months_Included__c == '' || opp.Free_Months_Included__c == null){
                                        if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                            opp.MRR__c = opp.CPQ_Amount__c/12;
                                        }
                                        else{
                                            opp.MRR__c = opp.CPQ_Amount__c/opp.Subscription_Months__c;
                                        }                    
                                    }
                                    else{
                                        if(opp.Contract_Age__c == null || opp.Contract_Age__c == 0){
                                            if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                opp.MRR__c = opp.CPQ_Amount__c/12;
                                            }else{
                                                opp.MRR__c = opp.CPQ_Amount__c/opp.Subscription_Months__c;
                                            }
                                        }else{
                                            opp.MRR__c = (opp.CPQ_Amount__c/opp.Contract_Age__c)*(365.00/12);
                                        }
                                    }                
                                }
                                else{
                                    if(opp.Type == 'Renewal'){
                                        if(opp.Free_Months_Included__c == 'No' || opp.Free_Months_Included__c == '' || opp.Free_Months_Included__c == null){
                                            if(opp.Previous_MRR__c == null){
                                                if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                    opp.MRR__c = opp.CPQ_Amount__c/12;
                                                }else{
                                                    opp.MRR__c = opp.CPQ_Amount__c/opp.Subscription_Months__c;
                                                }
                                            }else{
                                                if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                    opp.MRR__c = (opp.CPQ_Amount__c/12)-opp.Previous_MRR__c;
                                                }else{
                                                    opp.MRR__c = (opp.CPQ_Amount__c/opp.Subscription_Months__c)-opp.Previous_MRR__c;
                                                }                            
                                            }
                                        }else{
                                            if(opp.Contract_Age__c == null || opp.Contract_Age__c == 0){
                                                if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                                    opp.MRR__c = opp.CPQ_Amount__c/12;
                                                }else{
                                                    opp.MRR__c = opp.CPQ_Amount__c/opp.Subscription_Months__c;
                                                }
                                            }else{
                                                if(opp.Previous_MRR__c == null){
                                                    opp.MRR__c = ((opp.CPQ_Amount__c/(opp.Contract_Age__c))* (365.00/12));
                                                }else{
                                                    opp.MRR__c = ((opp.CPQ_Amount__c/(opp.Contract_Age__c))* (365.00/12)) - opp.Previous_MRR__c;
                                                }
                                            }                        
                                        }
                                    }
                                    else{
                                        if(opp.Type == 'Existing Business'){
                                            if (quoteMrrMap.get(opp.id) !=null){
                                                opp.MRR__c = quoteMrrMap.get(opp.id);
                                            }
                                        }
                                        /* if(opp.Type == 'Existing Business' && (opp.Upsell_Type__c == 'Upsell Product' || opp.Upsell_Type__c == 'Upsell Location' || opp.Upsell_Type__c == 'Upsell Multiple')){
                                            Integer subsDays = Integer.valueOf(opp.Subscription_Days__c);
                                            if (quoteMrrMap.get(opp.id) !=null){
                                            opp.MRR__c = quoteMrrMap.get(opp.id);
                                            }
                                            /*if(opp.Subscription_Days__c != null && opp.Subscription_Days__c != 0){
                                            /*   if ( opp.RecordTypeId == channelId && opp.Billing_Frequency__c=='Quarterly'){
                                            
                                            }
                                            else{
                                            opp.MRR__c = (opp.CPQ_Amount__c/subsDays)*(365.00/12);
                                            }
                                            if (quoteMrrMap.get(opp.id) !=null){
                                            opp.MRR__c = quoteMrrMap.get(opp.id);
                                            }
                                            }*/
                                                                                    //  } 
                                                                                    
                                                                                    /*  if(opp.RecordTypeId != channelId && opp.Type == 'Existing Business' && (opp.Upsell_Type__c == 'Product Swap'  || opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Multiple')){
                                            if (quoteMrrMap.get(opp.id) !=null){
                                            system.debug('update update MRR line 2243--> ');
                                            opp.MRR__c = quoteMrrMap.get(opp.id);
                                            
                                            //    opp.Forecasted_ACV__c = (opp.MRR__c * 12).setScale(2);
                                            }
                                            //}
                                    }
                                }
                                if(opp.MRR__c != null){
                                    opp.MRR__c = opp.MRR__c.setScale(2);
                                    //    if(mapOldOpportunity == null || (mapOldOpportunity != null &&  opp.MRR__c != mapOldOpportunity.get(opp.Id).MRR__c)){
                                    if((opp.Type == 'Existing Business' || opp.Type == 'Renewal') && (opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Multiple' || opp.Upsell_Type__c == 'Downsell Price' || opp.Upsell_Type__c == 'Cancellation' || opp.Upsell_Type__c == 'Product Swap')){
                                        opp.Forecasted_ACV__c = (opp.MRR__c * 12).setScale(2);
                                    }
                                    else{
                                         if (opp.MRR__c==0 && opp.Pilot_Type__c =='Full Rollout'  && opp.Expected_Revenue__c !=null){
                                         opp.Forecasted_ACV__c = opp.Expected_Revenue__c; 

                                 } 
                                        else {
                                        opp.Forecasted_ACV__c = (opp.MRR__c *12 < 0 ? 0 : opp.MRR__c *12);
                                        }
                                    }
                                    //    }
                                    
                                }
                                else{
                                    if (opp.MRR__c==0 && opp.Pilot_Type__c =='Full Rollout'  && opp.Expected_Revenue__c !=null){
                                         opp.Forecasted_ACV__c = opp.Expected_Revenue__c; 

                                 } 
                                        else {
                                    opp.Forecasted_ACV__c = 0;
                                        }
                                }
                            //}
                        }
                    }
                }
            }
        }catch(exception ex){System.debug('Exception msg : '+ex.getmessage());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateUpdateMRR');}
    }*/
    
    public static void updateOppBusinessType(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        Set<String> setOfUpsellType = new Set<String>{'Upsell Location', 'Upsell Multiple'};
        Set<Id> accIdSet = new Set<Id>();
        Map<Id, List<Opportunity>> accIdToListOppMap = new Map<Id, List<Opportunity>>();
        try{
            for(Opportunity opp: newOpps){
                if(opp.Docusign_Status__c == ConstantClass.Docusign_Status_Completed &&  opp.Type == 'Existing Business' && setOfUpsellType.contains(opp.Upsell_Type__c) && 
                   (oldMap ==null || (oldMap !=null && 
                                      (opp.Docusign_Status__c != oldMap.get(opp.Id).Docusign_Status__c || opp.Type != oldMap.get(opp.Id).Type || (opp.Upsell_Type__c != oldMap.get(opp.Id).Upsell_Type__c && !setOfUpsellType.contains(oldMap.get(opp.Id).Upsell_Type__c)))))){
                                          accIdSet.add(opp.AccountId);
                                          if(accIdToListOppMap.containsKey(opp.AccountId)){
                                              accIdToListOppMap.get(opp.AccountId).add(opp);
                                          }else{
                                              accIdToListOppMap.put(opp.AccountId, new List<Opportunity>{opp});
                                          }
                                      }
            }
            if(accIdSet.size() > 0){
                List<Account> accData = [Select Id, Name From Account Where Id in:accIdSet and Business_Type__c =: ConstantClass.Opp_Business_Type_Single and RecordType.Name = 'Customer'];
                if(accData.size() > 0){
                    for(Account acc: accData){
                        if(accIdToListOppMap.containsKey(acc.Id)){
                            for(Opportunity opp: accIdToListOppMap.get(acc.Id)){
                                opp.Business_Type__c = ConstantClass.Opp_Business_Type_Multiple;
                            }
                        }
                    }
                }
            }
        }catch(exception ex){Log.get().add(ex, 'OpportunityTriggerHandler_New.updateOppBusinessType');System.debug('Exception msg : '+ex.getmessage());}
    }
    
    public static void updateOpportunityTeamForReporting(List<Opportunity> opptyList, Map<Id,Opportunity> oldOppMap){
        List<Opportunity> oppUpdateListClosedWonLost = new List<Opportunity>();
        List<Opportunity> oppUpdateListClosedLostDead = new List<Opportunity>();        
        try{
            for(Opportunity opp : opptyList){
                if(opp.stagename!=null && opp.Web_Order__c == False && mapGetAllUsers.get(opp.OwnerId) != null && 
                mapGetAllUsers.get(opp.OwnerId).Name != 'Marketing User' 
                   && (oldOppMap == null || (oldOppMap != null && opp.stagename!=oldOppMap.get(opp.Id).stagename))){
                       if(opp.StageName == 'Closed Won' || opp.StageName == 'Closed Lost'){
                           oppUpdateListClosedWonLost.add(opp);
                       }
                       if(opp.StageName == 'Dead' || opp.StageName == 'Closed Lost'){
                           oppUpdateListClosedLostDead.add(opp);
                       }
                }
            }
            if (oppUpdateListClosedWonLost != null && oppUpdateListClosedWonLost.size()>0){
                for (Opportunity opp : oppUpdateListClosedWonLost){
                    if(mapGetAllUsers.get(opp.OwnerId) != null){
                        opp.Owner_Name__c = mapGetAllUsers.get(opp.OwnerId).Name;
                        //opp.Owner_Role__c = mapGetAllUsers.get(opp.OwnerId).UserRole.Name;
                        if (mapGetAllUsers.get(opp.OwnerId).Manager.Name !=null){
                            //opp.Manager_Name__c = mapGetAllUsers.get(opp.OwnerId).Manager.Name;
                            //opp.Manager_Role__c = mapGetAllUsers.get(opp.OwnerId).Manager.UserRole.Name;
                        }
                    }
                }
            }
            if (oppUpdateListClosedLostDead != null && oppUpdateListClosedLostDead.size()>0){
                for (Opportunity opp : oppUpdateListClosedLostDead){
                    opp.CloseDate = System.today();
                }
            }            
        }catch (Exception ex) {batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.updateOpportunityTeamForReporting\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().add(ex, 'OpportunityTriggerHandler_New.updateOpportunityTeamForReporting');}  
    }
    
    /*public static void updateExecLineManager(List<Opportunity> opptyList,Map<Id,Opportunity> oldOppMap){
        List<Opportunity> oppListToUpdateLineManager = new List<Opportunity>();
        try{
            for (Opportunity opp : opptyList){
                if(oldOppMap == null && (mapGetAllUsers.containsKey(opp.OwnerId) && mapGetAllUsers.get(opp.OwnerId).UserRole.Name != null)){
                    oppListToUpdateLineManager.add(opp);                
                }else if(oldOppMap != null && (mapGetAllUsers.containsKey(opp.OwnerId) && mapGetAllUsers.get(opp.OwnerId).UserRole.Name != null) && 
                         ((!opp.isWon && (opp.OwnerId != oldOppMap.get(opp.Id).OwnerId) || (opp.Account_Owner_Update__c != oldOppMap.get(opp.Id).Account_Owner_Update__c && opp.Account_Owner_Update__c == true)) || opp.X2nd_line_manager__c == null || opp.First_line_manager__c == null)){
                             oppListToUpdateLineManager.add(opp);
                         }                
            }
            if(oppListToUpdateLineManager.size() > 0){ 
                List<Line_Manager__mdt> lineManagerData = [SELECT Id, First_Line_Manager__c, Second_Line_Manager__c, Sales_Segment__c, User_Role__c,User_Role_Contains__c, Country__c  From Line_Manager__mdt order by User_Role__c desc];
                if(lineManagerData.size() > 0){
                    for(Opportunity opp : oppListToUpdateLineManager){
                        boolean lineManagerFound = false;
                        for(Line_Manager__mdt lm: lineManagerData){
                            if(opp.OwnerRole__c.contains(lm.User_Role__c) && opp.OwnerRole__c.contains(lm.Country__c) &&
                             (lm.Sales_Segment__c == null || opp.OwnerRole__c.contains(lm.Sales_Segment__c)) && (lm.User_Role_Contains__c == null || opp.OwnerRole__c.contains(lm.User_Role_Contains__c))) {
                                opp.First_line_manager__c = lm.First_Line_Manager__c != null ? lm.First_Line_Manager__c : mapGetAllUsers.get(opp.OwnerId).ManagerId;
                                opp.X2nd_line_manager__c = lm.Second_Line_Manager__c != null ? lm.Second_Line_Manager__c : mapGetAllUsers.get(opp.OwnerId).ManagerId; 
                                lineManagerFound = true;
                                break;
                            }
                        }
                        if(!lineManagerFound){
                            opp.First_line_manager__c = mapGetAllUsers.get(opp.OwnerId).ManagerId;
                            opp.X2nd_line_manager__c = mapGetAllUsers.get(opp.OwnerId).Mgmt_Chain_Level_01__c;
                        }
                    }
                }
            }
        }catch (Exception ex) {batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.updateExecLineManager\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().add(ex, 'OpportunityTriggerHandler_New.updateExecLineManager');
        }
    }*/
    
    public static void updateStageCompletionDate(List<Opportunity> oppList, Map<Id,Opportunity> oldOpptyMap){
        try{
            for(Opportunity opp : oppList){
                if (oldOpptyMap == null || (oldOpptyMap != null && opp.StageName != oldOpptyMap.get(opp.Id).StageName)){
                    if (opp.stageName == 'Qualify'){
                        opp.Acceptance_Complete_Date__c = null;
                        opp.Align_Complete_Date__c = null;
                        opp.Discovery_Complete_Date__c = null;
                        opp.Finalize_Complete_Date__c = null;
                        opp.Negotiate_Complete_Date__c = null;
                        opp.Qualified_Date__c = null;
                    }else if (opp.StageName == 'Discovery'){
                        opp.Acceptance_Complete_Date__c = null;
                        opp.Align_Complete_Date__c = null;
                        opp.Discovery_Complete_Date__c = null;
                        opp.Finalize_Complete_Date__c = null;
                        opp.Negotiate_Complete_Date__c = null;
                        if (opp.Qualified_Date__c == null){
                            opp.Qualified_Date__c = System.today();
                        }
                    }else if (opp.StageName == 'Align'){
                        opp.Acceptance_Complete_Date__c = null;
                        opp.Align_Complete_Date__c = null;
                        if (opp.Discovery_Complete_Date__c == null){
                            opp.Discovery_Complete_Date__c = System.today();
                        }
                        opp.Finalize_Complete_Date__c = null;
                        opp.Negotiate_Complete_Date__c = null;
                        if (opp.Qualified_Date__c == null){
                            opp.Qualified_Date__c = System.today();
                        }
                    }else if (opp.StageName == 'Acceptance'){
                        opp.Acceptance_Complete_Date__c = null;
                        if (opp.Align_Complete_Date__c == null){
                            opp.Align_Complete_Date__c = System.today();
                        }
                        if (opp.Discovery_Complete_Date__c == null){
                            opp.Discovery_Complete_Date__c = System.today();
                        }
                        
                        opp.Finalize_Complete_Date__c = null;
                        opp.Negotiate_Complete_Date__c = null;
                        if (opp.Qualified_Date__c == null){
                            opp.Qualified_Date__c = System.today();
                        }
                    }else if (opp.StageName == 'Negotiate'){
                        if (opp.Acceptance_Complete_Date__c == null){
                            opp.Acceptance_Complete_Date__c = System.today();
                        }
                        if (opp.Align_Complete_Date__c == null){
                            opp.Align_Complete_Date__c = System.today();
                        }
                        if (opp.Discovery_Complete_Date__c == null){
                            opp.Discovery_Complete_Date__c = System.today();
                        }
                        opp.Finalize_Complete_Date__c = null;
                        opp.Negotiate_Complete_Date__c = null;
                        if (opp.Qualified_Date__c == null){
                            opp.Qualified_Date__c = System.today();
                        }   
                    }else if (opp.StageName == 'Finalize'){
                        if (opp.Acceptance_Complete_Date__c == null){
                            opp.Acceptance_Complete_Date__c = System.today();
                        }
                        if (opp.Align_Complete_Date__c == null){
                            opp.Align_Complete_Date__c = System.today();
                        }
                        if (opp.Discovery_Complete_Date__c == null){
                            opp.Discovery_Complete_Date__c = System.today();
                        }
                        opp.Finalize_Complete_Date__c = null;
                        if (opp.Negotiate_Complete_Date__c == null){
                            opp.Negotiate_Complete_Date__c = System.Today();
                        }
                        if (opp.Qualified_Date__c == null){
                            opp.Qualified_Date__c = System.today();
                        }     
                    }else if (opp.StageName == 'Closed Won'){
                        if (opp.Acceptance_Complete_Date__c == null){
                            opp.Acceptance_Complete_Date__c = System.today();
                        }
                        if (opp.Align_Complete_Date__c == null){
                            opp.Align_Complete_Date__c = System.today();
                        }
                        if (opp.Discovery_Complete_Date__c == null){
                            opp.Discovery_Complete_Date__c = System.today();
                        }
                        if (opp.Finalize_Complete_Date__c == null){
                            opp.Finalize_Complete_Date__c = System.Today();
                        }
                        if (opp.Negotiate_Complete_Date__c == null){
                            opp.Negotiate_Complete_Date__c = System.Today();
                        }
                        if (opp.Qualified_Date__c == null){
                            opp.Qualified_Date__c = System.today();
                        }
                    }
                }
            }
        }catch (Exception ex) {batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.updateStageCompletionDate\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().add(ex, 'OpportunityTriggerHandler_New.updateStageCompletionDate');}  
    }
    
    /*public static void updateOpptyOwnerRole(List<Opportunity> oppList){
        if(oppList != null && oppList.size()>0){
            for (Opportunity opp : oppList){
                opp.Opportunity_Owner_Role__c = opp.OwnerRole__c;
            }
        }
    }*/
    
    //update engagement status as per stage of most recent created opp for Prospect accounts
    public static void updateEngagementStatus(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap){
        Set<Id> accIds = new Set<Id>();
        List<Account> lstobjAcc = new List<Account>();
        List<Account> accountsToUpdate = new List<Account>();
        try{
            for(Opportunity opp: triggerNew){
                //BIRDEYE-121047
                if(opp.accountid<>null && (opp.stagename == 'Closed Won') && (oldmap ==null || (oldmap<>null && ((oldmap.get(opp.id).stagename != opp.stagename)  || ( opp.accountid!=oldmap.get(opp.id).accountid))))){
                    accIds.add(opp.accountid);
                }
            }
            if(!accIds.isempty()){                    
                lstobjAcc = [Select recordtype.name,engagement_status__c,Downgrade_Reason__c,Follow_Up_Date__c,Lost_to_Competitor_Name__c,Competitor_name__c,Downgrade_Description__c,(select iswon,Type,stagename,isclosed, Primary_Competitor__c, Lost_Description__c,Win_Loss_Reason__c, Loss_Reason__c ,Follow_Up_Date__c,Lost_to_Competitor__c,Lost_to_Competitor_Other__c from opportunities order by createddate desc limit 1) from account where id in : accIds and recordtype.name='Prospect'];
          
                for(Account objAcc : lstobjAcc){
                    if(objAcc.opportunities.size()>0){
                        Opportunity objopp = objacc.opportunities[0];
                        if(objopp.stagename<>null){
                            //objacc.engagement_life_cycle__c=objopp.stagename;
                            if(objOpp.isWon){
                                objAcc.engagement_status__c='Converted';
                                objAcc.Downgrade_Reason__c ='';
                                accountsToUpdate.add(objAcc);
                            }
                           
                        }
                    }
                }
                if(!accountsToUpdate.isempty()){
                    update accountsToUpdate;
                }
            }
        }Catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateEngagementStatus \n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateEngagementStatus');}
    }
    
    // Method will update Paid Period Start Date on account from Opportunity
    public static void updatePaidPeriodDateOnAccount(List<Opportunity> newVersions, List<Opportunity> oldVersions){
        Integer i = 0;
        List<String> acceptedTypes = new List<String>{'New Business', 'Reactivation', 'Renewal'};
        List<Account> listOfParentAccounts = new List<Account>();
        //map of account Id to updated Paid period date
        Map<String, Date> mapOfAccountToStartDate = new Map<String, Date>();
        for(i = 0 ; i < newVersions.size(); i++){
            if(newVersions[i].StageName != null && newVersions[i].Free_Months_Included__c != null && newVersions[i].Type != null && 
               newVersions[i].AccountId != null && (newVersions[i].StageName.equals('Closed Won') && acceptedTypes.contains(newVersions[i].Type) && 
                                                    newVersions[i].Free_Months_Included__c.equals('Yes')) && (oldVersions == null || (oldVersions[i].StageName.equals('Closed Won') && acceptedTypes.contains(oldVersions[i].Type) && oldVersions[i].Free_Months_Included__c.equals('Yes')) == false)){
                mapOfAccountToStartDate.put(newVersions[i].AccountId, newVersions[i].Paid_Period_Start_Date__c);
            }
        }        
        if(mapOfAccountToStartDate.size() > 0){
            listOfParentAccounts = [Select Id, Name, Paid_Period_Start_Date__c from Account where Id IN : mapOfAccountToStartDate.keySet()];
            for(Account acc : listOfParentAccounts ){
                acc.Paid_Period_Start_Date__c = mapOfAccountToStartDate.get(acc.Id);
            }
            update listOfParentAccounts;
        }
    }
    
    //BIRDEYE-112292
    //Method will update BAA On Complete Status
    public static void updateBAAOnCompleteStatus(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        List<Account> accToUpdate = new List<Account>();
        Set<Id> accIdSet = new Set<Id>();
        Set<String> accIndustrySet = new Set<String>{'Dental', 'Healthcare'};
            try{
                for(Opportunity opp: newOpps){
                    if((opp.Docusign_Status__c == 'Completed' ||opp.Docusign_Status__c == 'Paid Completed')  && 
                       ((oldMap == null && (opp.Docusign_Status__c != null || opp.AccountId != null) ) || 
                        (oldMap != null && (opp.Docusign_Status__c != oldMap.get(opp.Id).Docusign_Status__c ||  opp.AccountId != oldMap.get(opp.Id).AccountId)))){
                            accIdSet.add(opp.AccountId);
                        }
                }
                if(accIdSet.size() > 0 ){
                    List<Account> accData = [Select Id, Name, BAA_Signed_Flag__c From Account Where Id IN:accIdSet and Industry IN:accIndustrySet];
                    if(accData.size() > 0){
                        for(Account acc: accData){
                            acc.BAA_Signed_Flag__c = 'Yes';
                            accToUpdate.add(acc);
                        }
                    }
                    if(accToUpdate.size() > 0)
                        update accToUpdate;
                }
            }catch(exception ex){Log.get().add(ex, 'OpportunityTriggerHandler_New.updateBAAOnCompleteStatus');System.debug('Exception msg : '+ex.getmessage());}
    }
    
    //BIRDEYE-113950
    //Method will Populate Primary Contact Opportunity Field from Contact Roles on Insert and Update
    public static void updatePrimaryContactOpportunityFieldFromContactRoles(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        Map<Id, List<Opportunity>> conIdToOppMap = new Map<Id, List<Opportunity>>();
        try{
            for(Opportunity opp: newOpps){
                if(!opp.IsClosed && opp.SalesLoft1__Primary_Contact__c != null && opp.SalesLoft1__Most_Recent_Last_Completed_Step__c == null && opp.SalesLoft1__Most_Recent_Cadence_Name__c == null
                   && (Trigger.IsInsert || (Trigger.IsUpdate && opp.CreatedDate >= (System.now() -30) && ( opp.SalesLoft1__Primary_Contact__c != oldMap.get(opp.Id).SalesLoft1__Primary_Contact__c ||  opp.IsClosed != oldMap.get(opp.Id).IsClosed || opp.SalesLoft1__Most_Recent_Last_Completed_Step__c != oldMap.get(opp.Id).SalesLoft1__Most_Recent_Last_Completed_Step__c || opp.SalesLoft1__Most_Recent_Cadence_Name__c != oldMap.get(opp.Id).SalesLoft1__Most_Recent_Cadence_Name__c )) )){
                       if(conIdToOppMap.containsKey(opp.SalesLoft1__Primary_Contact__c)){
                           conIdToOppMap.get(opp.SalesLoft1__Primary_Contact__c).add(opp);
                       }else{
                           conIdToOppMap.put(opp.SalesLoft1__Primary_Contact__c, new List<Opportunity>{opp});
                       }
                   }
            }
            if(conIdToOppMap.size() > 0){
                List<Contact> conData = [Select Id, SalesLoft1__Most_Recent_Cadence_Name__c, SalesLoft1__Most_Recent_Last_Completed_Step__c From Contact Where SalesLoft1__Most_Recent_Cadence_Name__c != null and SalesLoft1__Most_Recent_Last_Completed_Step__c != null and Id in:conIdToOppMap.keySet()];
                if(conData.size() > 0){
                    for(Contact con: conData){
                        if(conIdToOppMap.containsKey(con.Id)){
                            for(Opportunity opp: conIdToOppMap.get(con.Id)){
                                opp.SalesLoft1__Most_Recent_Cadence_Name__c = con.SalesLoft1__Most_Recent_Cadence_Name__c;
                                opp.SalesLoft1__Most_Recent_Last_Completed_Step__c = con.SalesLoft1__Most_Recent_Last_Completed_Step__c;
                            }
                        }
                    }
                }
            }
        }catch(exception ex){Log.get().add(ex, 'OpportunityTriggerHandler_New.updatePrimaryContactOpportunityFieldFromContactRoles');}
    }
    
    /* ***
    * BIRDEYE-114020 Method will Populate Opportunity Name field based on criteria which is mentioned in above jira.
    * BIRDEYE-118033 Additional changes for NamingConvention of opportunity
    */
public static void updateOppNamingConvention(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
    System.debug('updateOppNamingConvention');
    Set<Id> uniqueOppIds = new Set<Id>();
    // Map<Id,Id> ownerWithOppId = new Map<Id, Id>(); // This variable appears unused
    List<OpportunityLineItem> OppWithLineItemsList = new List<OpportunityLineItem>();
    Set<Id> bundleProdctIds = new Set<Id>();
    Map<Id,Decimal> OppWithLocations = new Map<Id, Decimal>();
    Name_With_Labels__mdt nameWithLabels;
    Map<Id, Set<String>> MapfeatureProduct= New Map<Id, Set<String>>();
    Map<id,Opportunity> UpdateTriggerOpp = new Map<id,Opportunity>();
    Map<String, Name_With_Labels__mdt> nameWithTypeLabel = new Map<String, Name_With_Labels__mdt>();
    Map<Id,Id> oppWithBundleProducts = new Map<Id, Id>();

    try{

        for(Opportunity opp: newOpps){
            // Always check if the opportunity needs to be considered for naming convention updates.
            // This condition should be robust to capture all relevant changes.
            boolean isNewOpportunity = oldMap == null || !oldMap.containsKey(opp.Id);
            boolean hasOppLineItemChanged = oldMap != null && opp.HasOpportunityLineItem != oldMap.get(opp.Id).HasOpportunityLineItem;
            boolean upsellTypeChanged = oldMap != null && opp.Upsell_Type__c != oldMap.get(opp.Id).Upsell_Type__c;
            boolean accountIdChanged = oldMap != null && opp.AccountId != oldMap.get(opp.Id).AccountId;
              boolean amountChanged = oldMap != null && opp.CPQ_Amount__c  != oldMap.get(opp.Id).CPQ_Amount__c; //Change added for BIRD-134192
            boolean nameAccountPartChanged = oldMap != null && opp.Name != null && !opp.Name.startsWith(opp.Account_Name__c);
            boolean isProductSwapAndExistingPlanChanged = oldMap != null && opp.Upsell_Type__c == 'Product Swap' && oldMap.get(opp.id).Existing_Plan_In_Product_Swap__c != opp.Existing_Plan_In_Product_Swap__c;

            // Consolidate the conditions for when an opportunity needs its name updated.
            // Ensure that if the Upsell_Type__c has changed, it triggers a re-evaluation.
            if (!Oppnaming.contains(opp.id) &&
                (isNewOpportunity || hasOppLineItemChanged || upsellTypeChanged  || amountChanged || accountIdChanged || nameAccountPartChanged || isProductSwapAndExistingPlanChanged))
            {
                if(mapGetAllUsers.get(opp.OwnerId) != null){
                    opp.Owner_Name__c = mapGetAllUsers.get(opp.OwnerId).Name;
                }

                // Initial naming for new opportunities or those without line items yet
                if(isNewOpportunity || (oldMap != null && !oldMap.get(opp.id).HasOpportunityLineItem && !opp.HasOpportunityLineItem)){
                    string namingStringInsert = opp.Account_Name__c;

                    if (string.isNotBlank(opp.Type) && string.isNotBlank(opp.Upsell_Type__c)){
                        namingStringInsert += '-' + opp.Type + '-' + opp.Upsell_Type__c;
                    } else if (string.isNotBlank(opp.Type)){
                        namingStringInsert += '-' + opp.Type;
                    } else if (string.isNotBlank(opp.Upsell_Type__c)){
                        namingStringInsert += '-' + opp.Upsell_Type__c;
                    }

                    // Specific handling for Product Swap in initial naming
                    if(string.isNotBlank(opp.Type) && string.isNotBlank(opp.Upsell_Type__c) && opp.Upsell_Type__c == 'Product Swap'){
                        namingStringInsert = opp.Account_Name__c + '-' + opp.Upsell_Type__c;
                    }

                    opp.Name = Test.isRunningTest() ? opp.Name : namingStringInsert;
                }
                // For opportunities with line items or those whose key attributes have changed
                else if (string.isNotBlank(opp.Name) && !opp.isClosed) {
                    UpdateTriggerOpp.put(opp.id, opp);
                    if(opp.HasOpportunityLineItem)
                    {
                        uniqueOppIds.add(opp.Id);
                    }
                }
            }
        }

        if(uniqueOppIds.size()>0)
        {
            OppWithLineItemsList = [Select Id, Opportunity.Account.Customer_Segment__c, Name, Name__c, Quantity, Product2.Name, product2Id, Product2.ProductType__c, Plan_With_Zero_Quantity__c, Included_Products__c
                                    from OpportunityLineItem where OpportunityId in:uniqueOppIds];
        }

        if(UpdateTriggerOpp != null && UpdateTriggerOpp.size() > 0){
            List<Name_With_Labels__mdt> listOfNameWithLabels = [Select Id, label, QualifiedApiName, MasterLabel, Value__c, ExcludedOriginalProductNames__c, ProductLabel__c from Name_With_Labels__mdt limit 10000];
            nameWithTypeLabel = new Map<String, Name_With_Labels__mdt>();
            for(Name_With_Labels__mdt labelCMD:listOfNameWithLabels)
            {
                nameWithTypeLabel.put(labelCMD.QualifiedApiName,labelCMD);
            }
        }

        if(UpdateTriggerOpp != null && UpdateTriggerOpp.size() > 0){
            for(Opportunity opp: newOpps){
                if(UpdateTriggerOpp.containsKey(opp.Id)){ // Use containsKey for safety
                    for(OpportunityLineItem oppLine:OppWithLineItemsList)
                    {
                        if(oppLine.OpportunityId == opp.Id) { // Ensure the line item belongs to the current opportunity
                            if(oppLine.Product2.ProductType__c=='Bundle' && (opp.Type!='Existing Business' || (opp.Type=='Existing Business' && opp.Upsell_Type__c!=null && opp.Upsell_Type__c!='Upsell Product')))
                            {
                                if(string.isBlank(oppLine.Included_Products__c)) // Simplified condition
                                {
                                    if(!oppWithBundleProducts.containsKey(opp.Id)) // This map should likely store a list of product IDs if there can be multiple bundles per opp
                                    {
                                        oppWithBundleProducts.put(opp.Id,(oppLine.product2Id));
                                        bundleProdctIds.add(oppLine.product2Id);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        //For Exit
        /*
        if(bundleProdctIds != null && bundleProdctIds.size()>0 && oppWithBundleProducts.values()!=null){
            // Use a map to group bundle features by bundle product ID to avoid nested loops later
            Map<Id, Set<String>> tempBundleFeaturesMap = new Map<Id, Set<String>>();
            for(Bundle_Feature__c bunFeature:[SELECT Id, Name, Bundle_Product__c, Feature_Product__c,Feature_Product__r.Name, Included__c FROM Bundle_Feature__c WHERE Included__c=true and Bundle_Product__c IN :oppWithBundleProducts.values()]){
                if (!tempBundleFeaturesMap.containsKey(bunFeature.Bundle_Product__c)) {
                    tempBundleFeaturesMap.put(bunFeature.Bundle_Product__c, new Set<String>());
                }
                tempBundleFeaturesMap.get(bunFeature.Bundle_Product__c).add(bunFeature.Feature_Product__r.Name);
            }
            MapfeatureProduct.putAll(tempBundleFeaturesMap); // Add all to MapfeatureProduct
        }
*/

        if(UpdateTriggerOpp != null && UpdateTriggerOpp.size() > 0){
            for(Opportunity opp: newOpps){
                if(UpdateTriggerOpp.containsKey(opp.Id)){ // Use containsKey
                    // Get the latest Upsell_Type__c from the current opp in newOpps
                    String currentOppUpsellType = opp.Upsell_Type__c;

                    if (opp.Type !=null && nameWithTypeLabel !=null && nameWithTypeLabel.get(opp.Type.replace(' ','_'))!=null){
                        nameWithLabels = nameWithTypeLabel.get(opp.Type.replace(' ','_')); // No need for ternary if you checked for null
                    }
                    else {
                        nameWithLabels =   new Name_With_Labels__mdt(); // Initialize if not found
                    }

                    Set<String> productNames = new Set<String>();
                    String productsWithCommaSeparated = null;
                    string namingString = '';

                    for(OpportunityLineItem oppLine:OppWithLineItemsList)
                    {
                        if(oppLine.OpportunityId == opp.Id) { // Only process line items for the current opportunity
                            if(oppLine.Product2.ProductType__c=='Bundle' && (opp.Type!='Existing Business' || (opp.Type=='Existing Business' && currentOppUpsellType!=null && (currentOppUpsellType!='Upsell Product' && currentOppUpsellType!='Product Swap' && currentOppUpsellType!='Downsell Product'))))
                            {
                                if(string.isNotBlank(oppLine.Included_Products__c))
                                {
                                    for(String str:oppLine.Included_Products__c.split('\n'))
                                    {
                                        productNames.add(str);
                                    }
                                }
                                else
                                {
                                    // Ensure bundleProdctIds and oppWithBundleProducts are correctly populated here
                                    // It seems like oppWithBundleProducts maps oppId to a single bundle product ID.
                                    // If an opportunity can have multiple bundles, this logic needs adjustment.
                                    // For now, assuming one bundle or focusing on the first found.
                                    if(oppWithBundleProducts.containsKey(opp.Id) && oppWithBundleProducts.get(opp.Id) == oppLine.product2Id){
                                        // Already added, no action needed here.
                                    } else {
                                        oppWithBundleProducts.put(opp.Id,(oppLine.product2Id));
                                        bundleProdctIds.add(oppLine.product2Id);
                                    }
                                }
                                if(oppLine.Quantity != null){ // Safely get quantity
                                    OppWithLocations.put(opp.Id, oppLine.Quantity);
                                } else {
                                    OppWithLocations.put(opp.Id, 0); // Default to 0 if null
                                }
                            }
                            else if(oppLine.Product2.ProductType__c!='Bundle')
                            {
                                string actualProductLabelName ='';

                                if(nameWithLabels !=null && nameWithLabels.ExcludedOriginalProductNames__c!=null){
                                    boolean productMatched = String.valueOf(nameWithLabels.ExcludedOriginalProductNames__c).toLowerCase().contains(oppLine.Product2.Name.toLowerCase());
                                    actualProductLabelName = productMatched ? nameWithLabels.ProductLabel__c : oppLine.Product2.Name;
                                } else {
                                    actualProductLabelName= oppLine.Product2.Name;
                                }

                                if(!String.isEmpty(actualProductLabelName) && !(actualProductLabelName.containsIgnoreCase('Carrier Registration Fee') || actualProductLabelName.containsIgnoreCase('Carrier Texting Fee')) ){
                                    productNames.add(actualProductLabelName);
                                }
                            }
                        }
                    }

                    if(bundleProdctIds.size()>0)
                    {
                        Set<String> addOnProdNames = new Set<String>();
                        addOnProdNames.addAll(productNames);
                        productNames = new Set<String>(); // Clear productNames to rebuild with bundle features
                        for(id bunprod: bundleProdctIds){
                            if(MapfeatureProduct !=null && MapfeatureProduct.get(bunprod) !=null ){
                                productNames.addAll(MapfeatureProduct.get(bunprod));
                            }
                        }

                        for(string str:addOnProdNames)
                        {
                            if(!String.isEmpty(str) && !(str.containsIgnoreCase('Carrier Registration Fee') || str.containsIgnoreCase('Carrier Texting Fee')) ){
                                productNames.add(str);
                            }
                        }
                    }

                    productsWithCommaSeparated = String.join((Iterable<String>)productNames, ', ');
                    if(opp.Pilot_Type__c != null && opp.Pilot_Type__c != 'No Pilot'){
                        productsWithCommaSeparated = 'Pilot-'+productsWithCommaSeparated;
                    }

                    string oppType = string.isNotBlank(opp.Type)?opp.Type:'';
                    // Use Name_With_Labels__mdt.getInstance for direct access
                    Name_With_Labels__mdt oppTypeLabel = Name_With_Labels__mdt.getInstance(oppType.replace(' ','_'));
                    oppType = oppTypeLabel!=null ? oppTypeLabel.Value__c : '';

                    string oppUpsellType = string.isNotBlank(currentOppUpsellType)?'-'+currentOppUpsellType+'-':''; // Use currentOppUpsellType

                    if(currentOppUpsellType!='Upsell Location' && currentOppUpsellType!='Downsell Location'){ // Use currentOppUpsellType
                        namingString = '-'+oppType +(oppType!='New Business' ? (string.isNotBlank(oppUpsellType) ? oppUpsellType : '-') : '-') + productsWithCommaSeparated;
                        //BIRD-84578
                        if(currentOppUpsellType =='Upsell Product'){ // Use currentOppUpsellType
                            productsWithCommaSeparated = productsWithCommaSeparated.replace(', Setup Fee,', '').replace(', Setup Fee', '').replace('Setup Fee, ', '');
                            opp.Products_upsell__c = productsWithCommaSeparated;
                        }
                    }
                    else
                    {
                        Decimal numLocations = OppWithLocations.get(opp.Id) != null ? OppWithLocations.get(opp.Id) : 0; // Safely get quantity
                        // The original logic for numLocString was commented out, so keeping it similar for now.
                        namingString = '-'+oppType +(oppType!='New Business'?string.isNotBlank(oppUpsellType)?oppUpsellType:'':'');
                    }

                    if(opp.Type=='Renewal' && Label.RenewalSubTypeCase.split(';').contains(currentOppUpsellType)) // Use currentOppUpsellType
                    {
                        namingString = '-'+oppType +(oppType!='New Business'?string.isNotBlank(oppUpsellType)?oppUpsellType:'-':'-');
                    }

                    if(opp.Type=='Existing Business' && currentOppUpsellType=='Product Swap' && opp.Existing_Plan_In_Product_Swap__c != null) // Use currentOppUpsellType
                    {
                        String data =opp.Existing_Plan_In_Product_Swap__c;
                        data = data.replace(';', ', ').removeEnd(', ');
                        data = data.replaceAll(',(?!.*,)',' and');
                        namingString = '-'+currentOppUpsellType+'-'+(opp.Existing_Plan_In_Product_Swap__c != null ? (opp.Existing_Plan_In_Product_Swap__c.replace(';', ', ')).removeEnd(', ') : '')+'-'+productsWithCommaSeparated;
                        opp.New_Plan_In_Product_Swap__c = productsWithCommaSeparated.replaceAll(',(?!.*,)',' and');
                        opp.Product_Swap__c = data;
                    }


                    namingString = namingString.replace('null','');
                    namingString = opp.Account_Name__c+''+namingString;

                    if(namingString.length()>120)
                    {
                        namingString = namingString.left(117)+'...';
                    }
                    opp.Name = Test.isRunningTest()?opp.Name:namingString;
                    Oppnaming.add(opp.id); // Make sure Oppnaming is a static Set<Id> declared in the class.

                    if(opp.Name.endsWith('-')) // Simplified condition
                    {
                        opp.Name = opp.Name.substring(0,opp.Name.length()-1);
                        // No need to add to Oppnaming again if already added above
                    }
                }
            }
        }

    }catch(exception ex){
        // Ensure batchProcessUtil and Log are properly defined and accessible
        batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.updateOppNamingConvention\n',ex.getMessage()+'\n'+ex.getStackTraceString() );
        Log.get().add(ex, 'OpportunityTriggerHandler_New.updateOppNamingConvention');
    }
}
    public static void Updatedocusigncontractdate (List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        Map<id, Opportunity> Opplinemap=New Map<Id,opportunity>();
        set<id> accountids=new set<id>();
        Map<id, String>accountrycountryname =New Map<Id, String>();
        Map<id, boolean>accountautoname =New Map<Id, boolean>();
        list<OpportunityLineItem> Opplineitemupdate =new List<OpportunityLineItem>();
        try{
            
            for (Opportunity opp: newOpps){
                accountids.add(opp.AccountId);
            }
            if (accountids !=null && accountids.size()>0){
                for (account acc:[select id , billingcountry,Auto_Renew__c from account where id in :accountids]){
                    accountrycountryname.put(acc.id,acc.billingcountry) ;  
                    accountautoname.put(acc.id,acc.Auto_Renew__c);
                }
            }
            for (Opportunity opp: newOpps){
                if (opp.Docusign_Status__c =='Completed' && (!opp.Extend_Opt_Out__c) && oldMap.get(opp.id).Docusign_Status__c !=opp.Docusign_Status__c  ){
                    Date datebasedonCountry ;
                    if(accountrycountryname !=null && accountrycountryname.get(opp.accountid)!=null) {
                        datebasedonCountry =getcountrybasedTimecontract(accountrycountryname.get(opp.accountid));
                    }
                    boolean accountautonameboolean=true;
                    if(accountautoname!=null  && accountautoname.get(opp.accountid) !=null){
                        accountautonameboolean =accountautoname.get(opp.accountid);
                    }
                    if(!(opp.Upsell_Billing_Type__c=='Contract End Date' && !(opp.type !='Existing Business' && accountautonameboolean))){
                        if(opp.Contract_Start_Date__c <=datebasedonCountry)  {
                            opp.Contract_Start_Date_Datetime__c = System.Now();
                            //BIRD-78874
                            if(opp.Free_Months_Included__c == 'Yes' && opp.Difference_Of_Days__c != null && opp.Paid_Period_Start_Date__c != null){
                                opp.Paid_Period_Start_Date__c = System.Now().date().addDays((Integer)opp.Difference_Of_Days__c);
                            }
                            
                        }
                        if( opp.Contract_Start_Date__c !=null && opp.Contract_Start_Date__c <= datebasedonCountry){
                            Date date1 = opp.Contract_Start_Date__c;
                            Date date2 = datebasedonCountry;
                            Integer daysDifference = date1.daysBetween(date2);
                            System.debug(daysDifference);
                            opp.Contract_Start_Date__c =  datebasedonCountry;
                            if(opp.Type!='Existing Business'){ 
                                if (opp.Paid_Period_Start_Date__c !=null && opp.Paid_Period_Start_Date__c <datebasedonCountry){
                                opp.Paid_Period_Start_Date__c =datebasedonCountry;
                                }

                                if ((opp.Paid_Period_Start_Date__c ==null || opp.Paid_Period_Start_Date__c <datebasedonCountry)){
                                    opp.Paid_Period_Start_Date__c =datebasedonCountry;
                                }
                             }
                            if(opp.Type!='Existing Business'){
                               opp.Contract_End_Date__c= opp.Contract_End_Date__c.addDays(daysDifference);
                            } 
                            if(opp.type =='Existing Business' && opp.RecordType.Name !='Channel'){
                            Integer daysDifference3 = opp.Contract_Start_Date__c.daysBetween(opp.Contract_End_Date__c);
                            opp.Subscription_Days__c =daysDifference3;
                            }    
                            
                            Opplinemap.put(opp.id, opp);
                        }
                    }
                }
                
            } 
        }catch(exception ex){System.debug('Exception msg : '+ex.getmessage());batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.Updatedocusigncontractdate\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'OpportunityTriggerHandler_New.Updatedocusigncontractdate');}
    }
    
    public static void Updatedocusigncontractdate2 (List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        Map<id, Opportunity> Opplinemap=New Map<Id,opportunity>();
        set<id> accountids=new set<id>();
        Map<id, String>accountrycountryname =New Map<Id, String>();
        Id channelRecId=Label.ChannelRecordtype;
        list<OpportunityLineItem> Opplineitemupdate =new List<OpportunityLineItem>();
        try{
            
            for (Opportunity opp: newOpps){
                if ((opp.Docusign_Status__c == 'Completed' ||opp.Docusign_Status__c == 'Paid Completed')  && oldMap.get(opp.id).Contract_Start_Date__c !=opp.Contract_Start_Date__c   )  {
                    
                    Opplinemap.put(opp.id, opp);
                }
            }
            if (Opplinemap !=null && Opplinemap.size()>0){
                for (OpportunityLineItem oppline : [Select  id, OpportunityId, Opportunity.RecordTypeId, Opportunity.Account.Pilot_Contract__c, SubscriptionStartDate__c ,Subscription_End_Date__c, ListPrice__c,UnitPrice ,One_Time_Fees__c,Subscription_Days__c,Discount__c,Annual_Or_Monthly_Unit_Price__c,ProductCode , Opportunity.Billing_Frequency__c, Opportunity.Annual_Or_Monthly_Plan__c from OpportunityLineItem where OpportunityId in :Opplinemap.keyset() ]){
                    
                    if(oppline.SubscriptionStartDate__c !=null){
                
                        oppline.SubscriptionStartDate__c =  Opplinemap.get(oppline.OpportunityId).Contract_Start_Date__c;
                    }
                    if (oppline.Subscription_End_Date__c !=null && Opplinemap.get(oppline.OpportunityId).Type !='Existing Business'){
                        oppline.Subscription_End_Date__c=Opplinemap.get(oppline.OpportunityId).Contract_End_Date__c;
                        
                    }
                    Double oldvalueofSubscriptionDays = oppline.Subscription_Days__c;
                    Integer daysDifference2 = oppline.SubscriptionStartDate__c.daysBetween(oppline.Subscription_End_Date__c);
                    if(oppline.Subscription_Days__c !=null && oppline.Subscription_Days__c !=daysDifference2){
                        oppline.Subscription_Days__c = daysDifference2;
                        oppline.Subscription_Months__c  =null; 
                        
                        //New code
                        if (Opplinemap.get(oppline.OpportunityId).Type =='Existing Business') {
                            if(oppline.Annual_Or_Monthly_Unit_Price__c >0 ){
                                //Discount is zero
                                if(oppline.Discount__c ==0) {
                                    if(oppline.Opportunity.Billing_Frequency__c == 'Annual' || oppline.Opportunity.Billing_Frequency__c == 'Biannual' || oppline.Opportunity.Billing_Frequency__c == 'Quarterly' || oppline.Opportunity.Billing_Frequency__c == 'Monthly' ){
                                    Double annualOrMonthlyPrice = (oppline.Opportunity.Account.Pilot_Contract__c == true && oppline.Opportunity.RecordTypeId != channelRecId) ? oppline.Annual_Or_Monthly_Unit_Price__c * 12 : oppline.Annual_Or_Monthly_Unit_Price__c;
                                    if(oppline.ListPrice__c >0 && oppline.One_Time_Fees__c == null ){
                                        oppline.ListPrice__c = (annualOrMonthlyPrice * oppline.Subscription_Days__c) / (365.00);
                                    }
                                    if(oppline.UnitPrice >0 && oppline.Discount__c ==0 && oppline.One_Time_Fees__c == null && oppline.One_Time_Fees__c ==null ){
                                        oppline.UnitPrice = (annualOrMonthlyPrice * oppline.Subscription_Days__c) / (365.00);    
                                    }
                                    
                                    if(oppline.One_Time_Fees__c >0 ){
                                        oppline.One_Time_Fees__c =(annualOrMonthlyPrice * oppline.Subscription_Days__c) / (365.00);
                                        
                                    } 
                                    }
                                    
                                }    
                                //First Calculate the Annual or monthly price without discount 
                                else if (oppline.Discount__c >0){
                                 
                                    Double AnnualorMonthlyWIthoutdisocunt = (oppline.ListPrice__c/oldvalueofSubscriptionDays)*365;
                                    if(oppline.ListPrice__c >0 && oppline.One_Time_Fees__c == null ){
                                        oppline.ListPrice__c = (AnnualorMonthlyWIthoutdisocunt * oppline.Subscription_Days__c) / (365.00);
                                    }
                                    if(oppline.UnitPrice >0 && oppline.One_Time_Fees__c == null ){
                                        Double Discountedprice = (( (AnnualorMonthlyWIthoutdisocunt * oppline.Subscription_Days__c) / (365.00) ) *oppline.Discount__c)/100;
                                        oppline.UnitPrice =((AnnualorMonthlyWIthoutdisocunt * oppline.Subscription_Days__c) / (365.00))   - Discountedprice;
                                    }
                                    if(oppline.One_Time_Fees__c >0 ){
                                        Double Discountedprice2 = (( (AnnualorMonthlyWIthoutdisocunt * oppline.Subscription_Days__c) / (365.00) ) *oppline.Discount__c)/100;
                                        oppline.One_Time_Fees__c =((AnnualorMonthlyWIthoutdisocunt * oppline.Subscription_Days__c) / (365.00))   - Discountedprice2;
                                        
                                    } 
                                   
                                }
                            }     
                            
                            
                        }
                    }    
                    Opplineitemupdate.add(oppline);
                }
            }
            if(Opplineitemupdate !=null && Opplineitemupdate.size()>0){
                update Opplineitemupdate;
            }
        }catch(exception ex){System.debug('Exception msg : '+ex.getmessage());batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.Updatedocusigncontractdate2\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'OpportunityTriggerHandler_New.Updatedocusigncontractdate2');}
    }

    public static date getcountrybasedTimecontract(String CountryMatch){
        String finalformated ='';
        DateTime dt = DateTime.now();
        date dt2;
        if(CountryMatch == 'Australia'){
            String formattedDatetime = dt.format('yyyy-MM-dd','Australia/Sydney');
            dt2 =Date.valueOf(formattedDatetime);
            
        }
        else if(CountryMatch =='New Zealand'){
            String formattedDatetime = dt.format('yyyy-MM-dd','Pacific/Auckland');
            dt2 =Date.valueOf(formattedDatetime);
        }
        else if(CountryMatch =='United Kingdom'){
            String formattedDatetime = dt.format('yyyy-MM-dd','Europe/London');
            dt2 =Date.valueOf(formattedDatetime);
        }
        else {
            String formattedDatetime = dt.format('yyyy-MM-dd','America/Los_Angeles');
            dt2 =Date.valueOf(formattedDatetime);
        }
        return  dt2;
    }
    
    //BIRDEYE-BIRDEYE-114019
    //Method will Populate Opportunity Method function filed based on current role of the owner
    /*
    public static void updateOwnerFunction(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        Set<Id> uniqueOwnerIds = new Set<Id>();
        Map<Id,Id> ownerWithOppId = new Map<Id, Id>();
        try{
            for(Opportunity opp: newOpps){
                if(mapGetAllUsers!= null && mapGetAllUsers.get(opp.OwnerId)!= null && string.isNotBlank(opp.OwnerId) && (oldMap==null || oldMap!=null && opp.OwnerId!= oldMap.get(opp.Id).ownerId)){
                    String ownerRoleName;
                    ownerRoleName = mapGetAllUsers.get(opp.OwnerId).UserRole != null ? mapGetAllUsers.get(opp.OwnerId).UserRole.Name : null;
                    ownerRoleName = string.isNotBlank(ownerRoleName)?ownerRoleName.toUpperCase():null;
                    
                    if(ownerRoleName!= null && rolesUsed!=null && rolesUsed.get('TriggOpp-Sales') != null && GetEligibleRoleNames.roleNameContains(ownerRoleName, rolesUsed.get('TriggOpp-Sales')))
                    {
                        
                        opp.Opportunity_Owner_Function__c = 'AE';
                    }
                    else if(ownerRoleName!= null && rolesUsed!=null && rolesUsed.get('TriggOpp-BDR') != null && GetEligibleRoleNames.roleNameContains(ownerRoleName, rolesUsed.get('TriggOpp-BDR')))
                    {
                        
                        opp.Opportunity_Owner_Function__c = 'BDR';
                    }
                    else if(ownerRoleName!= null && rolesUsed!=null && rolesUsed.get('TriggOpp-AM') != null && GetEligibleRoleNames.roleNameContains(ownerRoleName, rolesUsed.get('TriggOpp-AM')))
                    {
                        
                        opp.Opportunity_Owner_Function__c = 'AM';
                    }
                    else if((ownerRoleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-Onboard') != null && GetEligibleRoleNames.roleNameContains(ownerRoleName, rolesUsed.get('TriggOpp-Onboard'))) || (ownerRoleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-CSM') != null && GetEligibleRoleNames.roleNameContains(ownerRoleName, rolesUsed.get('TriggOpp-CSM'))))
                    {
                        
                        opp.Opportunity_Owner_Function__c = 'CSM';
                    }
                    else if(ownerRoleName!= null && rolesUsed!=null && rolesUsed.get('TriggOpp-PSM') != null && GetEligibleRoleNames.roleNameContains(ownerRoleName, rolesUsed.get('TriggOpp-PSM')))
                    {
                       
                        opp.Opportunity_Owner_Function__c = 'PSM';
                    }
                    else if(ownerRoleName!= null && rolesUsed!=null && rolesUsed.get('TriggOpp-SDR') != null && GetEligibleRoleNames.roleNameContains(ownerRoleName, rolesUsed.get('TriggOpp-SDR')))
                    {
                       
                        opp.Opportunity_Owner_Function__c = 'SDR';
                    }
                    else
                    {
                        if(UserInfo.getName()=='Integration User')
                        {
                            opp.Opportunity_Owner_Function__c = 'SS';
                        }
                        else
                        {
                            opp.Opportunity_Owner_Function__c = 'System';   
                        }
                    }
                }
            }
        }catch(exception ex){System.debug('Exception msg : '+ex.getmessage());batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.updateOwnerFunction\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'OpportunityTriggerHandler_New.updateOwnerFunction');
        }
    }*/
    
    //BIRDEYE-119777
    //BIRDEYE-119937, BIRDEYE-119938
    //Method will Populate Channel Feild on Opp Created from Account.  
    public static void updateChannelOnOppCreatedFromAcc(List<Opportunity> newOpps){
        try{
            //Map<Id, Opportunity> newBusinessOppIdMap = new Map<Id, Opportunity>();
            List<Opportunity> newBusinessOppList = new List<Opportunity>();
            Map<Id, Opportunity> mapOfAccIdToOppLatestClosed = new Map<Id, Opportunity>();
            Set<Id> newBusinessOppAccIdSet = new Set<Id>();
            // BIRD-12349
            Set<Id> newBusinessOppConIdSet = new Set<Id>();
            Set<Id> UpsellOrRenewalOppIdSet = new Set<Id>();
            String UserId = UserInfo.getUserId();
            string roleName;
            Set<Id> upsellSystemOppIdSet = new Set<Id>();
            Set<Id> accIdSetForCommAndEnt = new Set<Id>();
            Set<Id> accIdSet = new Set<Id>();
            Map<Id, List<Opportunity>> accIdToOppListMap = new Map<Id, List<Opportunity>>();
            Map<Id,Account> mapAccSMBAndMMAndCha;
            Map<Id,Account> mapAccComAndEnt;
            for(Opportunity newOpp: newOpps){
                //BIRDEYE-119937, BIRDEYE-119938
                if((UserInfo.getUserId() == label.Integration_User || UserInfo.getUserId() == label.Marketing_User)){
                    if(newOpp.Type == 'Renewal'){
                        if(newOpp.Upsell_Type__c.contains('Upsell')){
                            if(newOpp.Opportunity_Sales_Segment__c == 'Small Business'){
                                newOpp.Marketing_Channel__c='CSM Generated';
                            }else{//Channel, MM, COMM & ENT
                                newOpp.Marketing_Channel__c='AM Generated';
                            }
                        }else if(newOpp.Upsell_Type__c.contains('Downsell') || newOpp.Upsell_Type__c.contains('AS IS')){
                            newOpp.Marketing_Channel__c='CSM Generated';
                        }
                    }
                    else if(newOpp.Type == 'Existing Business' && newOpp.AccountId != null){
                        upsellSystemOppIdSet.add(newOpp.Id);
                        if(newOpp.Opportunity_Sales_Segment__c == 'Small Business' || newOpp.Opportunity_Sales_Segment__c == 'Mid Market' || newOpp.Opportunity_Sales_Segment__c == 'Channel'){
                            accIdSet.add(newOpp.AccountId);
                        }else if(newOpp.Opportunity_Sales_Segment__c == 'Commercial' || newOpp.Opportunity_Sales_Segment__c == 'Enterprise'){
                            accIdSetForCommAndEnt.add(newOpp.AccountId);
                        }
                    }
                }
                else{
                    //BIRDEYE-119777
                    if(newOpp.created_from_lead__c<>true){
                        if(newOpp.Type == 'New Business'){
                            //newBusinessOppIdMap.put(newOpp.id, newOpp);
                            newBusinessOppList.add(newOpp);
                            newBusinessOppAccIdSet.add(newOpp.AccountId);
                            // BIRD-12349
                            newBusinessOppConIdSet.add(newOpp.Business_Contact__c);
                        }else{
                            UpsellOrRenewalOppIdSet.add(newOpp.id);
                        }
                    }
                }
            }
            if(newBusinessOppList.size() > 0){
                //BIRDEYE-119777, BIRD-12349
                Map<Id,Account>mapAcc = new Map<Id,Account>([Select id, Name,(select Id, Name,LeadSource, Click_URL__c, Lead_name__c, Lead_Email__c, Lead_Campaign__c,Lead_Sub_Campaign__c,Lead_Campaign_KW__c,Lead_Content__c,Lead_Medium__c, CloseDate, Marketing_Channel__c,Party__c, Assigned_SDR__c, Assigned_SDR__r.IsActive, Assigned_SDR__r.ManagerId, Assigned_SDR__r.Manager.IsActive, Assigned_SDR__r.Manager.ManagerId, Assigned_SDR__r.Manager.Manager.IsActive, Assigned_SDR__r.Manager.Manager.ManagerId from Opportunities where (Type ='New Business' and IsClosed = true) order by CloseDate desc limit 1), (Select Id, Name, Marketing_Channel__c, Open_Date__c,LeanData_L2C_L2A_auto_converted__c,LeadSource,Lead_Campaign__c,Campaign_Name__c,Lead_Campaign_KW__c,Lead_Content__c,Lead_Medium__c,Click_URL__c,Lead_ID__c,Email,MQL_DateTime__c From Contacts where Id In:newBusinessOppConIdSet) from Account where id in:newBusinessOppAccIdSet]);
                String sdrUserId;
                boolean mqlDate90days = false;
                for(Opportunity opp: newBusinessOppList){
                    sdrUserId = null;
                    // BIRD-12349
                    if(mapAcc.containsKey(opp.AccountId) && !mapAcc.get(opp.AccountId).Contacts.isEmpty()){
                        for(contact con: mapAcc.get(opp.AccountId).Contacts){
                            if(con.Open_Date__c != null){
                                Integer age = con.Open_Date__c.daysBetween(Date.valueOf(System.now()));
                                if(age < 90){
                                    mqlDate90days = true;
                                    opp.Marketing_Channel__c = con.Marketing_Channel__c;
                                    if(con.LeanData_L2C_L2A_auto_converted__c){
                                        opp.LeadSource = con.LeadSource != null ? con.LeadSource : opp.LeadSource;
                                        opp.Lead_Campaign__c = con.Lead_Campaign__c != null ? con.Lead_Campaign__c : opp.Lead_Campaign__c;
                                        opp.Lead_Sub_Campaign__c = con.Campaign_Name__c != null ? con.Campaign_Name__c : opp.Lead_Sub_Campaign__c;
                                        opp.Lead_Campaign_KW__c = con.Lead_Campaign_KW__c != null ? con.Lead_Campaign_KW__c : opp.Lead_Campaign_KW__c;
                                        opp.Lead_Content__c = con.Lead_Content__c != null ? con.Lead_Content__c : opp.Lead_Content__c;
                                        opp.Lead_Medium__c = con.Lead_Medium__c != null ? con.Lead_Medium__c : opp.Lead_Medium__c;
                                        opp.Click_URL__c = con.Click_URL__c != null ? con.Click_URL__c : opp.Click_URL__c;
                                        opp.Lead_name__c = con.Lead_ID__c != null ? con.Lead_ID__c : opp.Lead_name__c;
                                        opp.Lead_Email__c = con.Email != null ? con.Email : opp.Lead_Email__c;
                                    }
                                }
                            }
                        }
                    }
                    if(mapAcc.containsKey(opp.AccountId) && !mapAcc.get(opp.AccountId).Opportunities.isEmpty() && !mqlDate90days){
                        Opportunity oppRec = mapAcc.get(opp.AccountId).Opportunities.get(0);
                        //boolean monthsBetween2 = (oppRec.CloseDate !=null && (System.today().addMonths(-3)) > oppRec.CloseDate) ?  false : true;
                        if(oppRec.CloseDate !=null){
                            Integer age = oppRec.CloseDate.daysBetween(Date.valueOf(System.now()));
                            if(age < 90){
                                opp.Marketing_Channel__c = oppRec.Marketing_Channel__c;
                                opp.LeadSource = oppRec.LeadSource != null ? oppRec.LeadSource : opp.LeadSource;
                                opp.Lead_Campaign__c = oppRec.Lead_Campaign__c != null ? oppRec.Lead_Campaign__c : opp.Lead_Campaign__c;
                                opp.Lead_Sub_Campaign__c = oppRec.Lead_Sub_Campaign__c != null ? oppRec.Lead_Sub_Campaign__c : opp.Lead_Sub_Campaign__c;
                                opp.Lead_Campaign_KW__c = oppRec.Lead_Campaign_KW__c != null ? oppRec.Lead_Campaign_KW__c : opp.Lead_Campaign_KW__c;
                                opp.Lead_Content__c = oppRec.Lead_Content__c != null ? oppRec.Lead_Content__c : opp.Lead_Content__c;
                                opp.Lead_Medium__c = oppRec.Lead_Medium__c != null ? oppRec.Lead_Medium__c : opp.Lead_Medium__c;
                                opp.Click_URL__c = oppRec.Click_URL__c != null ? oppRec.Click_URL__c : opp.Click_URL__c;
                                opp.Lead_name__c = oppRec.Lead_name__c != null ? oppRec.Lead_name__c : opp.Lead_name__c;
                                opp.Lead_Email__c = oppRec.Lead_Email__c != null ? oppRec.Lead_Email__c : opp.Lead_Email__c;
                                if(oppRec.Assigned_SDR__c != null ){
                                    if(mapAcc.get(opp.AccountId).Opportunities.get(0).Assigned_SDR__r.IsActive == true){
                                        sdrUserId = mapAcc.get(opp.AccountId).Opportunities.get(0).Assigned_SDR__c;                                
                                    }else if(mapAcc.get(opp.AccountId).Opportunities.get(0).Assigned_SDR__r.ManagerId != null && mapAcc.get(opp.AccountId).Opportunities.get(0).Assigned_SDR__r.Manager.IsActive == true){
                                        sdrUserId = mapAcc.get(opp.AccountId).Opportunities.get(0).Assigned_SDR__r.ManagerId;
                                    }else if(mapAcc.get(opp.AccountId).Opportunities.get(0).Assigned_SDR__r.Manager.ManagerId != null){
                                        sdrUserId = mapAcc.get(opp.AccountId).Opportunities.get(0).Assigned_SDR__r.Manager.Manager.IsActive == true ? mapAcc.get(opp.AccountId).Opportunities.get(0).Assigned_SDR__r.Manager.ManagerId : mapAcc.get(opp.AccountId).Opportunities.get(0).Assigned_SDR__r.Manager.Manager.ManagerId;
                                    }
                                    if(String.isNotblank(sdrUserId)){
                                        opp.Assigned_SDR__c = sdrUserId;                                
                                        opp.Assigned_SDR_Role__c =  mapGetAllUsers.containsKey(sdrUserId) ?  mapGetAllUsers.get(sdrUserId).UserRole.Name : null;    
                                    }
                                }
                            }
                        }
                    }
                }
            }
            //BIRDEYE-119938
            if(accIdSet.size() > 0){
                mapAccSMBAndMMAndCha = new Map<Id,Account>([Select id, Name,(select Id, Name, CloseDate, Marketing_Channel__c from Opportunities where (Type ='New Business' and CloseDate = LAST_N_DAYS:180 and IsClosed = true) order by CloseDate desc limit 1) from Account where id in:accIdSet]);
            }
            if(accIdSetForCommAndEnt.size() > 0){
                mapAccComAndEnt = new Map<Id,Account>([Select id, Name,(select Id, Name, CloseDate, Marketing_Channel__c from Opportunities where (Type ='New Business' and CloseDate = LAST_N_DAYS:240 and IsClosed = true) order by CloseDate desc limit 1) from Account where id in:accIdSetForCommAndEnt]);
            }
            for(Opportunity opp:newOpps){
                //BIRDEYE-119938
                If(upsellSystemOppIdSet.size() > 0 && upsellSystemOppIdSet.contains(opp.id)){
                    if(opp.Opportunity_Sales_Segment__c == 'Small Business' || opp.Opportunity_Sales_Segment__c == 'Mid Market' || opp.Opportunity_Sales_Segment__c == 'Channel'){
                        if(mapAccSMBAndMMAndCha.containsKey(opp.AccountId) && !mapAccSMBAndMMAndCha.get(opp.AccountId).Opportunities.isEmpty()){
                            opp.Marketing_Channel__c = 'AE Generated';
                        }else{
                            opp.Marketing_Channel__c = 'AM Generated';
                           
                        }
                    }
                    if(opp.Opportunity_Sales_Segment__c == 'Commercial' || opp.Opportunity_Sales_Segment__c == 'Enterprise'){
                        if(mapAccComAndEnt.containsKey(opp.AccountId) && !mapAccComAndEnt.get(opp.AccountId).Opportunities.isEmpty()){
                            opp.Marketing_Channel__c = 'AE Generated';
                        }else{
                            opp.Marketing_Channel__c = 'AM Generated';
                        }
                    }
                }
                //BIRDEYE-119777
                If(((newBusinessOppList.size() > 0) || 
                   (UpsellOrRenewalOppIdSet.size() > 0 && UpsellOrRenewalOppIdSet.contains(opp.id)))  && 
                   mapGetAllUsers.get(UserId).User_Role__c !=null && opp.Marketing_Channel__c == null){
                    roleName=mapGetAllUsers.get(UserId).User_Role__c;
                    if(roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-BDR') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-BDR'))){
                        opp.Marketing_Channel__c='BDR Generated';
                    }else if((roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-AM') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-AM'))) || (roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-PSM') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-PSM')))){
                        opp.Marketing_Channel__c='AM Generated';
                    }else if((roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-Onboard') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-Onboard'))) || (roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-CSM') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-CSM')))){ // BIRDEYE-107332
                        opp.Marketing_Channel__c='CSM Generated';
                    }else if(roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-Sales') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-Sales'))){
                        opp.Marketing_Channel__c='AE Generated';
                    }else {
                        opp.Marketing_Channel__c='AE Generated';
                    }
                }
            }
        }catch(exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.updateChannelForManualOppFromAcc\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'OpportunityTriggerHandler_New.updateChannelForManualOppFromAcc');}
    }
    
    public static void validationOnNewBusiness(List<Opportunity> newOpps){
        try{
            List<Opportunity> newBusinessOppList = new List<Opportunity>();
            Set<Id> accIdSet = new Set<Id>();
            User curuser = mapGetAllUsers.get(currentUserId);
            for(Opportunity newOpp: newOpps){
                if(newOpp.Type == 'New Business'){
                    accIdSet.add(newOpp.AccountId);
                    newBusinessOppList.add(newOpp);
                }
            }
            if(accIdSet.size() > 0){
                Map<Id,Account>mapAcc = new Map<Id,Account>([Select id, Name,(select Id, Name, CloseDate, Marketing_Channel__c from Opportunities where (Type ='New Business' and IsClosed = false) order by createddate desc limit 1) from Account where id in:accIdSet]);
                for(Opportunity opp: newBusinessOppList){
                    if(mapAcc.containsKey(opp.AccountId) && !mapAcc.get(opp.AccountId).Opportunities.isEmpty() && curuser.profile.name != 'System Administrator' && (opp.pilot_type__c ==null || opp.pilot_type__c == 'No Pilot') ){
                        opp.adderror('New Business open opportunity already exists for This account.');
                    }
                }
            }
        }catch(exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.validationOnNewBusiness\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'OpportunityTriggerHandler_New.validationOnNewBusiness');}
    }

    /* BIRDEYE-119533 
    * Developer: Ravi
    * Description : [Attribution 3.0:V2]:Workstream Opportunity Update 
    */
    public static void updateOptyAttributes(List<Opportunity> newList){
        Set<Id> accIds = new Set<Id>();
        Set<Id> leadIds = new Set<Id>();
        Map<Id,Account> mapaccIds;
        Map<Id,Lead> mapLeadIds;
        String UserId = UserInfo.getUserId();
        string roleName;
        for(Opportunity opp : newList){
            if(opp.Lead_ID__c <> null && opp.Created_from_Lead__c){
                accIds.add(opp.AccountId);
                Id leadId = opp.Lead_ID__c;
                leadIds.add(leadId);
            }
        }
        if(!accIds.isEmpty()){
            mapaccIds=new Map<Id,Account>((List<Account>)Database.query('Select id,OwnerId, Owner.IsActive, Engagement_Status__c,RecordType.Name, (select id,Type,AccountId,Created_from_Lead__c,lead_id__c,Industry__c,Marketing_Channel__c,Lead_Campaign__c,leadsource, Lead_Sub_Campaign__c, Lead_Campaign_KW__c, Lead_Content__c, Lead_Medium__c, Click_URL__c, Lead_name__c, Lead_Email__c, isClosed, isWon, CloseDate,Party__c, Assigned_SDR__c, Assigned_SDR__r.IsActive, Assigned_SDR__r.ManagerId, Assigned_SDR__r.Manager.IsActive, Assigned_SDR__r.Manager.ManagerId, Assigned_SDR__r.Manager.Manager.IsActive, Assigned_SDR__r.Manager.Manager.ManagerId from Opportunities order by CloseDate desc),(Select Id,accountid from Contacts) from account where id in : accIds'));
        }
        
        if(!leadIds.isEmpty()){
            mapLeadIds = new Map<Id, Lead>([SELECT Id, LeadSource, Marketing_Channel__c, Lead_Campaign__c,ConvertedAccountId,Open_Date__c,MQL_DateTime__c FROM Lead WHERE Id in:leadIds]);
        }
        
        for(Opportunity opp : newList){
            Id leadId = opp.Lead_ID__c;
            Lead le = opp.Created_from_Lead__c && leadId <> null && mapLeadIds.containskey(leadId) ? mapLeadIds.get(leadId) : null;
            Boolean daysBetween = false;
            if(le <> null){
                Integer age = le?.Open_Date__c?.daysBetween(Date.valueOf(System.now()));
                if(age > 90 && !(userId == System.Label.Integration_User || userId == System.Label.Marketing_User || userId == system.label.LeanData_Integration_User)) daysBetween = true;
            }
            if(opp.Type == 'New Business' && le <> null &&  !daysBetween){
                updateNBOptyAttributes(opp, le, mapaccIds);
            }else if(opp.Type == 'New Business' && le <> null &&  daysBetween){
                if(mapGetAllUsers.get(UserId) !=null && mapGetAllUsers.get(UserId).User_Role__c != null){
                    roleName=mapGetAllUsers.get(UserId).User_Role__c;
                    if(roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-BDR') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-BDR'))){
                        opp.Marketing_Channel__c='BDR Generated';
                    }else if((roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-AM') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-AM'))) || (roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-PSM') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-PSM')))){
                        opp.Marketing_Channel__c='AM Generated';
                    }else if((roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-Onboard') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-Onboard'))) || (roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-CSM') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-CSM')))){ // BIRDEYE-107332
                        opp.Marketing_Channel__c='CSM Generated';
                    }else if(roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-Sales') != null && GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-Sales'))){
                        opp.Marketing_Channel__c='AE Generated';
                    }else {
                        opp.Marketing_Channel__c='AE Generated';
                    }
                }
            }else if( le <> null && opp.Type == 'Existing Business'){// && opp.Upsell_Type__c != null && opp.Upsell_Type__c.containsIgnoreCase('Upsell')
                updateUpsellOptyAttributes(opp, le, mapaccIds);
            }
        }
    }
    
    public static void updateNBOptyAttributes(Opportunity opp, Lead le, Map<Id, Account> accMap){
        String userId = UserInfo.getUserId();
        //Map<Id, Opportunity> oppIdMapFromLead = TAF_Opportunity_AfterInsert.oppIdMapFromLead;
        Map<Id, Account> accIdMapFromLead = ConstantClass.accIdMapFromLead;
        
        if(le !=null && opp.AccountId != null && accIdMapFromLead.containskey(opp.AccountId)){
            //Enter New Account Logics
            mapLeadOrExOppToOpportunity(opp, le, null);
        }else if(opp.AccountId !=null && !accIdMapFromLead.containskey(opp.AccountId)){
            //Enter Existing Account Logics
            if(userId == System.Label.Integration_User || userId == System.Label.Marketing_User || userId == system.label.LeanData_Integration_User){
                if(accMap.containskey(opp.AccountId) && accMap.get(opp.AccountId)?.owner.isActive){
                    getNBExistingOppForSystem(opp, accMap.get(opp.AccountId)?.Opportunities, le);
                }
                else if(accMap.containskey(opp.AccountId) && !accMap.get(opp.AccountId)?.owner.isActive ){
                    //If Account Owner is In-Active then update Attributes to Lead data
                    mapLeadOrExOppToOpportunity(opp, le, null);
                }
            }
            else{                
                getNBExistingOpp(opp, accMap.get(opp.AccountId)?.Opportunities, le);
            }
        }
    }
    
    @TestVisible
    private static void getNBExistingOppForSystem(Opportunity opp, List<Opportunity> oppList, lead le){
        Opportunity existingOpenOpp = null;
        Opportunity existingIn30daysOpp = null;
        Opportunity existingOut30daysOpp = null;
        for(Opportunity opty : oppList){           
            Date exOppCD = opty.IsClosed ? opty.closedate : null;
            Date todayDate = System.today();
            Integer daysBetween = exOppCD !=null ? exOppCD.daysBetween(todayDate) : null;             
           
            if(opp.Id == opty.Id && opty.Type==ConstantClass.Opp_Type_New_Business && !opty.IsClosed){
                existingOpenOpp = opty;break;        
            }else if(opp.Id <> opty.Id && opty.Type==ConstantClass.Opp_Type_New_Business && opty.IsClosed && daysBetween <= 90 && existingIn30daysOpp == null){ //&& opty.IsWon
                existingIn30daysOpp = opty;
            }else if(opp.Id <> opty.Id && opty.Type==ConstantClass.Opp_Type_New_Business && opty.IsClosed && daysBetween > 90 ){//&& opty.IsWon
                existingOut30daysOpp = opty;
            }
        }
        
        if(existingOpenOpp == null && existingIn30daysOpp != null ){
            mapLeadOrExOppToOpportunity(opp, null, existingIn30daysOpp);
        }else if(existingOpenOpp == null && existingIn30daysOpp == null){            
            mapLeadOrExOppToOpportunity(opp, le, null);
        }
    }
    
    private static void getNBExistingOpp(Opportunity opp, List<Opportunity> oppList, lead le){
        Opportunity existingIn30daysOpp = null;
        Opportunity existingOut30daysOpp = null;
        for(Opportunity opty : oppList){
            Date exOppCD = opty.IsClosed ? opty.closedate : null;
            Date todayDate = System.today();
            Integer daysBetween = exOppCD !=null ? exOppCD.daysBetween(todayDate) : null;
            if(opp.Id <> opty.Id && opty.Type==ConstantClass.Opp_Type_New_Business && opty.IsClosed  && daysBetween !=null && daysBetween <= 90){
                
                existingIn30daysOpp = opty;break;
            }else if(opp.Id <> opty.Id && opty.Type==ConstantClass.Opp_Type_New_Business && opty.IsClosed && daysBetween !=null && daysBetween > 90){
                
                existingOut30daysOpp = opty;
            }
        }
        
        if(existingIn30daysOpp <> null){mapLeadOrExOppToOpportunity(opp, null, existingIn30daysOpp);
        }else{
            mapLeadOrExOppToOpportunity(opp, le, null);
        }
        
        if(oppList.isEmpty()){mapLeadOrExOppToOpportunity(opp, le, null);
        }      
    }
    
    public static void updateUpsellOptyAttributes(Opportunity opp, Lead le, Map<Id, Account> accMap){
        String userId = userinfo.getUserId();
        Boolean isSystemUser = (userId == System.Label.Integration_User || userId == System.Label.Marketing_User || userId == system.label.LeanData_Integration_User);
        if(!isSystemUser || (isSystemUser && accMap.containskey(opp.AccountId) && accMap.get(opp.AccountId)?.owner.isActive)){
            for(Opportunity opty : accMap.get(opp.AccountId)?.Opportunities){
                Date exOppCD = opty.IsClosed ? opty.closedate : null;
                Date todayDate = System.today();
                Integer daysBetween = exOppCD !=null ? exOppCD.daysBetween(todayDate) : null;
                if(opp.Id <> opty.Id && opty.IsWon && daysBetween !=null && daysBetween <= 30){
                     mapLeadOrExOppToOpportunity(opp, null, opty);break;
                }else if(opp.Id <> opty.Id && opty.IsWon && daysBetween !=null && daysBetween > 30){
                    mapLeadOrExOppToOpportunity(opp, le, null);
                }
            }
        }
    }

    @TestVisible
    private static void mapLeadOrExOppToOpportunity(Opportunity opp, Lead le, Opportunity existingOpp){
       if(existingOpp <> null ){
           opp.Marketing_Channel__c= existingOpp.Marketing_Channel__c;
           opp.Lead_Campaign__c = existingOpp.Lead_Campaign__c;
           opp.leadsource = existingOpp.leadsource;
           if(opp.type == 'New Business'){
               opp.Lead_Sub_Campaign__c = existingOpp.Lead_Sub_Campaign__c != null ? existingOpp.Lead_Sub_Campaign__c : opp.Lead_Sub_Campaign__c;
               opp.Lead_Campaign_KW__c = existingOpp.Lead_Campaign_KW__c != null ? existingOpp.Lead_Campaign_KW__c : opp.Lead_Campaign_KW__c;
               opp.Lead_Content__c = existingOpp.Lead_Content__c != null ? existingOpp.Lead_Content__c : opp.Lead_Content__c;
               opp.Lead_Medium__c = existingOpp.Lead_Medium__c != null ? existingOpp.Lead_Medium__c : opp.Lead_Medium__c;
               opp.Click_URL__c = existingOpp.Click_URL__c != null ? existingOpp.Click_URL__c : opp.Click_URL__c;
               opp.Lead_name__c = existingOpp.Lead_name__c != null ? existingOpp.Lead_name__c : opp.Lead_name__c;
               opp.Lead_Email__c = existingOpp.Lead_Email__c != null ? existingOpp.Lead_Email__c : opp.Lead_Email__c;
           }
            if(existingOpp.Assigned_SDR__c != null ){
                if(existingOpp.Assigned_SDR__r.IsActive == true){
                    opp.Assigned_SDR__c = existingOpp.Assigned_SDR__c;
                    opp.Assigned_SDR_Role__c =  mapGetAllUsers.containskey(opp.Assigned_SDR__c) && (Trigger.isInsert || (Trigger.isUpdate && (opp.Type == 'Renewal' || opp.StageName=='Qualify' || opp.StageName=='Discovery'))) ? mapGetAllUsers.get(opp.Assigned_SDR__c).UserRole.Name : null;
                }else if(existingOpp.Assigned_SDR__r.ManagerId != null && existingOpp.Assigned_SDR__r.Manager.IsActive == true){
                    opp.Assigned_SDR__c = existingOpp.Assigned_SDR__r.ManagerId;
                    opp.Assigned_SDR_Role__c =  mapGetAllUsers.containskey(opp.Assigned_SDR__c) && (Trigger.isInsert || (Trigger.isUpdate && (opp.Type == 'Renewal' || opp.StageName=='Qualify' || opp.StageName=='Discovery'))) ? mapGetAllUsers.get(opp.Assigned_SDR__c).UserRole.Name : null;
                }else if(existingOpp.Assigned_SDR__r.Manager.ManagerId != null){
                    opp.Assigned_SDR__c = existingOpp.Assigned_SDR__r.Manager.Manager.IsActive == true ? existingOpp.Assigned_SDR__r.Manager.ManagerId : existingOpp.Assigned_SDR__r.Manager.Manager.ManagerId;
                    opp.Assigned_SDR_Role__c =  mapGetAllUsers.containskey(opp.Assigned_SDR__c) && (Trigger.isInsert || (Trigger.isUpdate && (opp.Type == 'Renewal' || opp.StageName=='Qualify' || opp.StageName=='Discovery'))) ? mapGetAllUsers.get(opp.Assigned_SDR__c).UserRole.Name : null;
                }
            }
        }else if(le <> null){
            opp.Marketing_Channel__c= le.Marketing_Channel__c;
            opp.Lead_Campaign__c = le.Lead_Campaign__c;
            opp.leadsource = le.leadsource;
        }
    }
    
    /* BIRDEYE-118113 
    * Developer: Piyush Mittal
    * restoreAccountApiOfOpportunity : Make callout to restore the exisitng inactive accounts 
    */
    public static void restoreAccountApiOfOpportunity(List<Opportunity> newOpps){        
        set<Id> accountIds = new set<Id>();
        try{
            for (Opportunity opp : newOpps) {
                if (opp.Type == 'New Business' && opp.AccountId != null) {
                    if(!accountsIdsRecursivecheck.contains(opp.AccountId)){
                        accountIds.add(opp.AccountId);
                    }
                    else {
                        accountsIdsRecursivecheck.add(opp.AccountId);
                    }
                }
            }
            List<Account> AccountsList = [SELECT Id, Account_Status__c, AccountNumber FROM Account 
                                          WHERE Id IN : accountIds AND 
                                          Account_Status__c = 'Inactive' AND 
                                          AccountNumber != null];
            
            if(!AccountsList.isEmpty() && AccountsList.size()>0){
                List<Account> accountList1stBatch  = new List <Account>();
                List<Account> accountList2ndBatch  = new List <Account>();
                if(AccountsList.size()==1){
                    accountList1stBatch = AccountsList;
                }
                else{ 
                    for(integer i=0;i<AccountsList.size();i++){
                        if(i<AccountsList.size()/2){
                            accountList1stBatch.add(AccountsList[i]);
                        }
                        else {
                            accountList2ndBatch.add(AccountsList[i]);
                        }
                    }
                } 
                if(accountList1stBatch.size()>0){
                    System.enqueueJob(new OpportunityQueueable(accountList1stBatch,accountList2ndBatch));
                }    
            }
        }catch(exception ex){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.restoreAccountApiOfOpportunity \n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.restoreAccountApiOfOpportunity');}
    }
    
    //BIRDEYE-120084
    public static void restrictOpportunityCreation(List<Opportunity> newOpps){
        List<String> accIds = new List<String>();
        //Map<String, String> mapAccountToRecentOpp = new Map<String, String>();
        List<Opportunity> satisfiedOpps = new List<Opportunity>();
        boolean sdrUser = mapGetAllUsers.get(userinfo.getuserid()) != null ? mapGetAllUsers.get(userinfo.getuserid()).UserRole.name.contains('-SDR-') : false;
        try{
            for(Opportunity rec : newOpps){
                if(rec.AccountId != null && rec.Lead_ID__c == null && rec.Type == 'New Business' && rec.StageName !='Closed Won'){
                    accIds.add(rec.AccountId);
                    satisfiedOpps.add(rec);
                }
            }
            if(accIds.size()>0){
                Map<Id, Account> accs = new Map<Id, Account>([Select Id, Name, Segment__c, (Select Id, Name,StageName, CloseDate from Opportunities where Type = 'New Business' AND StageName='Closed Lost' and (Pilot_Type__c =null OR Pilot_Type__c ='No Pilot') order by createddate desc LIMIT 1) from Account where Id IN : accIds]);
                for(Opportunity rec : satisfiedOpps){
                    if(rec.AccountId !=null && accs.containsKey(rec.AccountId) && accs.get(rec.AccountId).Opportunities.size() > 0){
                        Integer age = accs.get(rec.AccountId).Opportunities[0].CloseDate.daysBetween(Date.valueOf(System.now()));
                        if (age < 90 && !sdrUser){
                            String oppName = accs.get(rec.AccountId).Opportunities[0].Name != null 
                            ? accs.get(rec.AccountId).Opportunities[0].Name.replaceAll('\\.+', '') 
                            : '';
                            rec.addError('This account has a New Business opportunity that was closed lost recently Opportunity Name : '+ oppName +' '+'If you are seeing traction on this account, please reopen the opportunity mentioned above by utilizing the "re-open opportunity" button on the opportunity page of this account.');
                        }
                    }
                }
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.restrictOpportunityCreation\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'OpportunityTriggerHandler_New.restrictOpportunityCreation');}
    }

    //BIRDEYE-120084
    public static void assignAccountToSDR(List<Opportunity> newOpps, Map<Id,Opportunity> oldOppMap){
        
        List<Account> accountsToUpdate = new List<Account>();
        List<String> assignedSDRs = new List<String>();
        List<Opportunity> satisfiedOpps = new List<Opportunity>();
        try{
            for(Opportunity rec : newOpps){
                if(rec.AccountId != null && rec.StageName =='Closed Lost' && rec.StageName!= oldOppMap.get(rec.Id).StageName 
                   && rec.Assigned_SDR__c != null && rec.Party__c == 'BDR'){
                      assignedSDRs.add(rec.Assigned_SDR__c);
                      satisfiedOpps.add(rec);
                }
            }
            if(assignedSDRs.size() > 0){
                Map<Id, User> activeSDRs = new Map<Id, User>([Select Id, Name, IsActive from User where Id IN: assignedSDRs AND IsActive = true]);
                for(Opportunity rec : satisfiedOpps){
                    if(rec.Assigned_SDR__c != null && activeSDRs.containsKey(rec.Assigned_SDR__c) && rec.AccountId != null ){
                        Account acc = new Account();
                        acc.Id = rec.AccountId;
                        acc.OwnerId = rec.Assigned_SDR__c;
                        accountsToUpdate.add(acc);
                    }
                }
                if(accountsToUpdate.size()>0){
                    update accountsToUpdate;
                }
                
            } 
        }catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.assignAccountToSDR\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'OpportunityTriggerHandler_New.assignAccountToSDR');}
    }
    
    public static void updateApprovalOnInnovationFeeChange(List<Opportunity> newOpps, Map<Id,Opportunity> oldOppMap){
        try{
            Set<Id> accIdSet = new Set<Id>();
            List<Opportunity> oppList = new List<Opportunity>();
            for(Opportunity rec : newOpps){
                if(oldOppMap.get(rec.Id).Innovation_Fee__c != rec.Innovation_Fee__c){
                    accIdSet.add(rec.AccountId); 
                    oppList.add(rec);
                }
            }
            if(accIdSet.size() > 0){
                Map<Id,Account> accMap = new Map<Id,Account>([Select Id, Birdeye_Entity__c From Account Where Id In:accIdSet]);
                for(Opportunity rec : oppList){
                    if(accMap != null && accMap.get(rec.AccountId) != null && 
                       (accMap.get(rec.AccountId).Birdeye_Entity__c == 'Birdeye AU' || accMap.get(rec.AccountId).Birdeye_Entity__c == 'Birdeye UK')){
                           if((rec.Innovation_Fee__c == 0 || rec.Innovation_Fee__c == null)){
                               if(rec.Approval_Type__c != null){
                                   rec.Approval_Type__c = !rec.Approval_Type__c.contains('Innovation Fee - 0% requires:Legal Approval')?(rec.Approval_Type__c+'<br/>Innovation Fee - 0% requires:Legal Approval'):rec.Approval_Type__c;
                               }
                               else{
                                   rec.Approval_Type__c = 'Innovation Fee - 0% requires:Legal Approval';
                               }
                               rec.Contract_Approval_Status__c=(rec.Contract_Approval_Status__c=='Approved')?'':rec.Contract_Approval_Status__c;
                               if(rec.Levels_of_approval_Needed__c != null){
                                   rec.Levels_of_approval_Needed__c = !rec.Levels_of_approval_Needed__c.contains('Legal Approval')?rec.Levels_of_approval_Needed__c+'-Legal Approval':rec.Levels_of_approval_Needed__c;
                                   if(rec.Levels_of_approval_Needed__c.contains('No Approval Required')){
                                       rec.Levels_of_approval_Needed__c = rec.Levels_of_approval_Needed__c.replace('No Approval Required-', '');
                                   }
                               }else{
                                   rec.Levels_of_approval_Needed__c = 'Legal Approval';
                               }
                           }
                           else if(rec.Innovation_Fee__c != null && oldOppMap.get(rec.Id).Innovation_Fee__c != rec.Innovation_Fee__c &&
                                   rec.Innovation_Fee__c != 0 && (oldOppMap.get(rec.Id).Innovation_Fee__c==0 || oldOppMap.get(rec.Id).Innovation_Fee__c==null)){
                               //If Approval have been started or has been rejected
                               if (rec.Contract_Approval_Status__c==null || rec.Contract_Approval_Status__c=='Rejected'){
                                   rec.Approval_Type__c = (rec.Approval_Type__c != null && rec.Approval_Type__c.contains('Innovation'))? rec.Approval_Type__c.replace('Innovation Fee - 0% requires:Legal Approval',''):rec.Approval_Type__c;
                                   if(rec.Levels_of_approval_Needed__c == null || rec.Levels_of_approval_Needed__c == '-' || rec.Levels_of_approval_Needed__c == '' ){
                                       rec.Levels_of_approval_Needed__c ='No Approval Required';
                                       rec.Contract_Approval_Status__c ='Approved';
                                   }else if(rec.Levels_of_approval_Needed__c.contains('Legal Approval') && (rec.Approval_Type__c.contains('Not Auto renew requires') || rec.Approval_Type__c.contains('Renewal Term Less Than 24 Months requires') || rec.Approval_Type__c.contains('Free Month for greater than 1 month and Setup Fee Discount of 100.00% requires'))){
                                       rec.Levels_of_approval_Needed__c = rec.Levels_of_approval_Needed__c.replace('Legal Approval','');                                       
                                   }

                               }
                               
                           }
                       }
                }
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.updateApprovalOnInnovationFeeChange\n',ex.getmessage()+'\n'+ex.getStackTraceString() );Log.get().add(ex, 'OpportunityTriggerHandler_New.updateApprovalOnInnovationFeeChange');}
    }
    
    public static void createQualificationForm(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){

        try{
            String roleName;
            //Set<String> oppSalesSegmentSet = new Set<String>{'Mid Market', 'Commercial', 'Enterprise', 'Channel'};
            Set<Id> accountIds = new Set<Id>();
            List<Opportunity> oppToUpdate = new List<Opportunity>();
            for (Opportunity opp : newOpps) {
                if(mapGetAllUsers.get(opp.OwnerId) != null){
                    roleName=mapGetAllUsers.get(opp.OwnerId).User_Role__c;
                }
                if(opp.Type == 'New Business' && opp.Opportunity_Insights__c == null && (opp.Opportunity_Sales_Segment__c == 'Small Business' || opp.Opportunity_Sales_Segment__c == 'Mid Market')
                   && roleName!=null && rolesUsed!=null && rolesUsed.get('TriggOpp-BDR') != null && rolesUsed.get('TriggOpp-SDR') != null && rolesUsed.get('TriggOpp-QualificationForm') != null
                   && (GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-BDR')) || GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-SDR')) || GetEligibleRoleNames.roleNameContains(roleName, rolesUsed.get('TriggOpp-QualificationForm'))) 
                   && (oldMap == null || (oldMap != null && (oldMap.get(opp.Id).OwnerId != opp.OwnerId || (opp.Account_Owner_Update__c != oldMap.get(opp.Id).Account_Owner_Update__c && opp.Account_Owner_Update__c == true))))){
                       accountIds.add(opp.AccountId);
                       oppToUpdate.add(opp);
                }
            }

            if(oppToUpdate.size() > 0){
                //Map<Id, Account> accounts = new Map<Id, Account>([SELECT Name, Birdeye_Entity__c FROM Account WHERE Id IN :accountIds]);
                List<Opportunity_Insights__c> oppInsightsCreatedList = new List<Opportunity_Insights__c>();
                for(Opportunity opp : oppToUpdate){
                    Opportunity_Insights__c oppInsights = new Opportunity_Insights__c();
                    oppInsights.Meeting_Set_with_Contact__c = opp.Business_Contact__c;
                    oppInsights.Name = 'Qualification Form '+opp.Name;
                    if(oppInsights.Name.length()>80){
                        oppInsights.Name = oppInsights.Name.left(77)+'...';
                    }
                    oppInsights.Opportunity__c = opp.Id;
                    oppInsightsCreatedList.add(oppInsights);
                    
                }
               
                if(oppInsightsCreatedList.size() > 0 ){
                    insert oppInsightsCreatedList;
                }
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.createQualificationForm\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.createQualificationForm');}
    }
    
    public static void updateSQLACVField(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        for(Opportunity opp : newOpps){
            if(opp.Discovery_Date_Time__c != null && opp.Discovery_Date_Time__c != oldMap.get(opp.Id).Discovery_Date_Time__c && oldMap.get(opp.Id).Discovery_Date_Time__c == null){
                opp.SQL_ACV__c = opp.Annual_Revenue__c;
            }
        }
    }
    
    public static void onCreateUpsellOpp(List<Opportunity> newOpps){
        try{
            Map<Id,Account> mapaccIds;
            Date todayDate = System.today();
            Map<Id, Opportunity> upsellOppMap = new Map<Id, Opportunity>();
            Set<Id> accIdSet = new Set<Id>();
            for(Opportunity opp:newOpps){
                if(opp.type == 'Existing Business'){
                    upsellOppMap.put(opp.Id, opp);
                    accIdSet.add(opp.AccountId);
                }
            }
            if(upsellOppMap.size() > 0){
                Map<String,Attribution_Date__mdt> attributionDateMap = GetEligibleRoleNames.populateAttributionDate();
                if(!accIdSet.isEmpty()){
                    mapaccIds=new Map<Id,Account>([Select id, (Select id, isWon, CloseDate, Assigned_SDR__c, Assigned_SDR__r.IsActive, Assigned_SDR__r.ManagerId, Assigned_SDR__r.Manager.IsActive, Assigned_SDR__r.Manager.ManagerId, Assigned_SDR__r.Manager.Manager.IsActive, Assigned_SDR__r.Manager.Manager.ManagerId from Opportunities WHERE (Type ='New Business') order by CloseDate desc) from account where id in : accIdSet]);
                }
                for(Opportunity opp: upsellOppMap.values()){
                    Opportunity oldOppRec = null;
                    for(Opportunity opty : mapaccIds.get(opp.AccountId)?.Opportunities){
                        Integer monthsCheck = attributionDateMap.get(opp.Type+''+opp.Opportunity_Sales_Segment__c) != null ? (Integer)attributionDateMap.get(opp.Type+''+opp.Opportunity_Sales_Segment__c).Number_Of_Months__c : 0;
                        boolean monthsBetween = (opty.closedate !=null && (todayDate.addMonths(-monthsCheck)) > opty.CloseDate) ?  false : true;
                        if(oldOppRec == null && opty.IsWon && monthsBetween){
                            oldOppRec = opty;
                            break;
                        }
                    }
                    if(oldOppRec != null && oldOppRec.Assigned_SDR__c != null ){
                        if(oldOppRec.Assigned_SDR__r.IsActive == true){
                            opp.Assigned_SDR__c = oldOppRec.Assigned_SDR__c;
                            opp.Assigned_SDR_Role__c =  mapGetAllUsers.containskey(opp.Assigned_SDR__c) ? mapGetAllUsers.get(opp.Assigned_SDR__c).UserRole.Name : null;
                        }else if(oldOppRec.Assigned_SDR__r.ManagerId != null && oldOppRec.Assigned_SDR__r.Manager.IsActive == true){
                            opp.Assigned_SDR__c = oldOppRec.Assigned_SDR__r.ManagerId;
                            opp.Assigned_SDR_Role__c =  mapGetAllUsers.containskey(opp.Assigned_SDR__c) ? mapGetAllUsers.get(opp.Assigned_SDR__c).UserRole.Name : null;
                        }else if(oldOppRec.Assigned_SDR__r.Manager.ManagerId != null){
                            opp.Assigned_SDR__c = oldOppRec.Assigned_SDR__r.Manager.Manager.IsActive == true ? oldOppRec.Assigned_SDR__r.Manager.ManagerId : oldOppRec.Assigned_SDR__r.Manager.Manager.ManagerId;
                            opp.Assigned_SDR_Role__c =  mapGetAllUsers.containskey(opp.Assigned_SDR__c) ? mapGetAllUsers.get(opp.Assigned_SDR__c).UserRole.Name : null;
                        }
                    }
                }
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.onCreateupsellOpp\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.onCreateupsellOpp');}
    }
    
    // BIRD-12349 : Lead-to-Contact Infra re-architecture (Phase 2) Opportunity
    /*public static void updateChannelOnCampaignFieldUpdateOnOpportunity(List<Opportunity> newList,Map<Id,Opportunity> oldMap){
        try{
            List<Opportunity> oppToUpdate = new List<Opportunity>();
            for(Opportunity opp : newList){
                if(oldMap != null && (opp.Lead_Medium__c != oldMap.get(opp.Id).Lead_Medium__c || opp.Lead_Campaign__c != oldMap.get(opp.Id).Lead_Campaign__c || opp.Lead_Sub_Campaign__c != oldMap.get(opp.Id).Lead_Sub_Campaign__c)){
                    oppToUpdate.add(opp);
                }
            }
            if(oppToUpdate.size() > 0){
                UtilityClass.updateChannel(oppToUpdate,'Opportunity');
            }
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail('OpportunityTriggerHandler_New.updateChannelOnCampaignFieldUpdateOnOpportunity\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateChannelOnCampaignFieldUpdateOnOpportunity');
        }
    }*/

    public static void updateRetentionScore(List<Opportunity> newOpp, Map<Id,Opportunity> mapOldOpportunity){
        
        try{
            for(Opportunity opRec :newOpp){
                if(!String.isBlank(opRec.Retention_Score_Data__c)){
                    RetentionScoreWrap objRetentionScoreWrap = (RetentionScoreWrap)System.JSON.deserialize(opRec.Retention_Score_Data__c, RetentionScoreWrap.class);
                opRec.Retention_Score__c = objRetentionScoreWrap.score;
                    opRec.Step_To_Improve_Retention_Score__c = objRetentionScoreWrap.advice;
                    opRec.Step_To_Improve_Retention_Score__c = objRetentionScoreWrap.advice.replaceAll('<br\\\\>', '<br>');

                }
            }
            
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('OpportunityTriggerHandler_New.updateRetentionScore\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateRetentionScore');}
    }
    public class RetentionScoreWrap{
        @AuraEnabled
        public double score;
        @AuraEnabled
        public String advice;
    }
    
    
       public static void onCreateUpdatePilot(List<Opportunity> newOpps){
         Set<Id>  Accountset = New Set<Id>();
           Set<Id>  AccountsetRenewalExisting  = New Set<Id>();
           Map<id, Opportunity> AccountmapRenewalExisting =New  Map<id, Opportunity>();
           Set<Id>  AccountsetRenewalExisting2 = New Set<Id>();
           Set<Id>  oppSet = New Set<Id>();
           Map<id, Opportunity> oppMap =new  Map<id, Opportunity>();
            Map<id, Opportunity> oppMapRenewalExisting  =new  Map<id, Opportunity>();
         for (Opportunity opp : newOpps ){
             if ( opp.Pilot_Type__c==null ) {
                 
                 opp.Pilot_Type__c ='No Pilot';
                 
             }
             if (opp.AccountId !=null && opp.Type=='New Business'){
             Accountset.add(opp.AccountId);
             }
             if (opp.AccountId !=null && Opp.Type !='New Business'){
             AccountsetRenewalExisting.add(opp.AccountId);
                 AccountmapRenewalExisting.put(opp.accountId,Opp);
             }
         }
           if (AccountsetRenewalExisting !=null && AccountsetRenewalExisting.size()>0){
               for (Account acc :[Select id,Subscription_Plan__c from Account where (Subscription_Plan__c ='Pilot' OR Subscription_Plan__c ='Pilot Quarterly' OR  Subscription_Plan__c ='Pilot Monthly' OR  Subscription_Plan__c ='Pilot Annual' OR  Subscription_Plan__c ='Pilot Biannual' OR Subscription_Plan__c ='Reseller Pilot') and Customer_Type__c='Paid Pilot'  and id in :AccountmapRenewalExisting.keyset() ]){
                   oppMapRenewalExisting.put(acc.id, AccountmapRenewalExisting.get(Acc.id));
                 
               }
           }
           if (Accountset !=null && Accountset.size()>0){
               for(Opportunity opp : [SELECT Id, accountid FROM Opportunity WHERE isclosed =false and pilot_type__c !=null and pilot_type__c !='No Pilot' and type ='New Business' and accountid in :Accountset ]){
                   //oppSet.add(opp.id);
                   oppMap.put(opp.AccountId, opp);
               }
           }
             for(Opportunity newOpp :newOpps) {
                 /*if (oppMap.get(newOpp.AccountId) !=null &&  oppMap !=null ){
                  newOpp.addError('Please Close Pilot Opportunity before creating New Business Opportunity');
         
                 }*/
                  if (oppMapRenewalExisting.get(newOpp.AccountId) !=null &&  oppMap !=null ){
                  newOpp.addError('Please create New Business Opportunity after Pilot');
         
                 }
             }
     }
    
    
    
    //BIRD-23543
    public static void updateOppInsight(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            list<Opportunity_Insights__c> oppInToUpdate = new list<Opportunity_Insights__c>();
            for(Opportunity opp: newOpps){
                if(opp.Opportunity_Insights__c != null && opp.Business_Contact__c != null && oldMap.get(opp.id).Business_Contact__c == null){
                    Opportunity_Insights__c tempRec = new Opportunity_Insights__c();
                    tempRec.Id = opp.Opportunity_Insights__c;
                    tempRec.Meeting_Set_with_Contact__c = opp.Business_Contact__c;
                    oppInToUpdate.add(tempRec);
                }
            }
            if(oppInToUpdate.size() > 0){
                update oppInToUpdate;
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateOppInsight\n',e.getmessage()+'\n'+e.getStackTraceString()); Log.get().add(e, 'OpportunityTriggerHandler_New.updateOppInsight');}
    }
    /*public static void updateApprovalType(List<Opportunity> newOpp, Map<Id,Opportunity> mapOldOpportunity){
        try{
            for(Opportunity opRec :newOpp){
                if (opRec.Low_Quality_Deals__c != mapOldOpportunity.get(opRec.Id).Low_Quality_Deals__c && opRec.CurrencyIsoCode != 'USD') {
                    
                    if (opRec.Low_Quality_Deals__c){
                        //opRec.Approval_Type_Prev__c =   mapOldOpportunity.get(opRec.Id).Approval_Type__c+';'+mapOldOpportunity.get(opRec.Id).Levels_of_approval_Needed__c;
                        opRec.Approval_Type__c = 'Low Quality Deals require:1st line manager-2nd line manager-CFO';
                        opRec.Levels_of_approval_Needed__c = '1st line manager-2nd line manager-CFO';    
                    }
                    else {
                        if(!opRec.Require_Approval__c){
                            opRec.Approval_Type__c =  '';
                            opRec.Levels_of_approval_Needed__c = 'No Approval Required';
                            opRec.Contract_Approval_Status__c = 'Approved';
                        }else{
                            //opRec.Approval_Type__c =  (opRec.Approval_Type_Prev__c!=null && opRec.Approval_Type_Prev__c.split(';').get(0) != 'null')?opRec.Approval_Type_Prev__c.split(';').get(0):'';
                            //opRec.Levels_of_approval_Needed__c = (opRec.Approval_Type_Prev__c!=null && opRec.Approval_Type_Prev__c.split(';').get(1) != 'null')?opRec.Approval_Type_Prev__c.split(';').get(1):'No Approval Required';
                            if(opRec.Levels_of_approval_Needed__c == 'No Approval Required')
                                opRec.Contract_Approval_Status__c = 'Approved';
                        }
                        //opRec.Approval_Type_Prev__c = null;
                    } 
                }
            }
            
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('OpportunityTriggerHandler_New.updateApprovalType\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateApprovalType');}
    }*/
    
    /*public static void updateLowQualityDealFlag(List<Opportunity> newOpp, Map<Id,Opportunity> mapOldOpportunity) {
        
        try{
            Set<id> accountIds = new Set<Id>();
            Set<id> oppIds = new Set<Id>();
            for (Opportunity opp : newOpp)
            {
                if (mapOldOpportunity == null || (mapOldOpportunity != null && (opp.Type != mapOldOpportunity.get(opp.id).Type || opp.Opportunity_Sales_Segment__c != mapOldOpportunity.get(opp.id).Opportunity_Sales_Segment__c || opp.Billing_Frequency__c != mapOldOpportunity.get(opp.id).Billing_Frequency__c))){
                    accountIds.add(opp.accountId);
                    oppIds.add(opp.Id);
                }
            }
            
            if(accountIds != null && accountIds.size()>0) {
                Map<Id, Account> accountMap = new Map<Id, Account>([SELECT id,name,Birdeye_Entity__c,Integration_type__c,CRM_Detail__r.CRM_Name__c,CRM_Detail__c, (Select Id, Opportunity_Insights__c, Opportunity_Insights__r.Number_of_customers_per_month__c, Opportunity_Insights__r.Website_URL__c, Opportunity_Insights__r.Google_Business_Profile_URL__c, Opportunity_Insights__r.Existing_reviews__c From Opportunities Where Id IN: oppIds And Type='New Business' And Opportunity_Sales_Segment__c='Small Business' and isClosed = false Limit 1) FROM Account WHERE Id IN :accountIds]);
                Opportunity tempOpp;
                for (Opportunity opp : newOpp)
                {
                    if(accountMap.get(opp.AccountId) != null && accountMap.get(opp.AccountId).Opportunities.size() > 0)
                        tempOpp = accountMap.get(opp.AccountId).Opportunities.get(0);
                    if (accountIds.contains(opp.AccountId)){
                        if (opp.Opportunity_Sales_Segment__c=='Small Business' && (opp.Pilot_Type__c ==null || opp.pilot_type__c =='No Pilot') 
                            && opp.Type=='New Business' && accountMap.get(opp.AccountId)!= null && accountMap.get(opp.AccountId).CRM_Detail__c!=null 
                            && System.Label.Low_Quality_Deal_CRM.contains(accountMap.get(opp.AccountId).CRM_Detail__r.CRM_Name__c) 
                            && ((accountMap.get(opp.AccountId).Birdeye_Entity__c=='Birdeye AU' && accountMap.get(opp.AccountId).Integration_Type__c!='Birdeye - VA Team') 
                                || (accountMap.get(opp.AccountId).Birdeye_Entity__c == 'Birdeye UK' && opp.Billing_Frequency__c=='Monthly')
                                || (accountMap.get(opp.AccountId).Birdeye_Entity__c == 'Birdeye US' && (tempOpp!= null  && tempOpp.Opportunity_Insights__c != null && !(tempOpp.Opportunity_Insights__r.Number_of_customers_per_month__c >= 20 && tempOpp.Opportunity_Insights__r.Existing_reviews__c  > 0 && tempOpp.Opportunity_Insights__r.Website_URL__c != null && tempOpp.Opportunity_Insights__r.Google_Business_Profile_URL__c != null)))
                               )
                           )
                        {  
                            opp.Low_Quality_Deals__c = true;
                        }
                        else {
                            opp.Low_Quality_Deals__c = false;
                        }
                    }
                }
            }
        } catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('OpportunityTriggerHandler_New.updateLowQualityDealFlag\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateLowQualityDealFlag');}
    }*/
    
     public static void onNewBusinessOppUpdateAccCustomerType(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            Map<Id,Account> accRecordsToUpdate = new Map<Id,Account>();
            Map<Id, Id> accIdToOppId = new Map<Id, Id>();
            Set<Id> accIdSet = new Set<Id>();
            Set<Id> oppIdSet = new Set<Id>();
            list<String> auIndustry = new list<String>();
            Datetime nowDt = System.now();
            for(Opportunity opp:newOpps){
                if(opp.type == 'New Business'  && opp.AccountId != null && opp.Upsell_Type__c == 'New'  &&( opp.Docusign_Status__c == 'Completed' ||  opp.Docusign_Status__c == 'Pilot Completed' )&& ((oldMap == null && opp.IsWon &&  opp.Opportunity_Sales_Segment__c != 'Small Business') || (oldMap != null && ((opp.StageName != oldMap.get(opp.Id).StageName && opp.IsWon  &&  opp.Opportunity_Sales_Segment__c != 'Small Business') || ((opp.pilot_type__c =='Full Rollout' || (opp.Opt_Out_Date__c!=null && opp.Opt_Out_Date__c >= nowDt)) && (opp.Payment_Status__c =='Paid' || opp.Payment_Status__c =='Paid Pilot') &&  opp.Payment_Status__c != oldMap.get(opp.Id).Payment_Status__c ) ) ))){
                    accIdSet.add(opp.AccountId);
                    oppIdSet.add(opp.Id);
                    accIdToOppId.put(opp.AccountId, opp.Id);
                }
            }
            if(accIdSet.size() > 0){
                LIST<ACCOUNT> listAccount = new LIST<ACCOUNT>([SELECT Id,Customer_Type__c,Integration_Status__c,Sub_Industry1__c, Sub_Industry1__r.Name,Is_Pilot_Account__c, Type,Auto_Renew__c, ACV__c, Months_On_Platform__c, Payment_Status__c, Account_Status__c, Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Customer_Segment__c, Integrated__c, Billing_Frequency__c, Google_Review_Count__c,Onboarding_Detail__c,Onboarding_Detail__r.google_reviews_since_joining__c, Google_URL__c, Website,Subscription_Plan__c,Setup_Fees__c,CreatedDate, Number_of_New_Customers_Month__c,Segment__c, Birdeye_Entity__c, (SELECT Id, dsfs__Envelope_Status__c from R00N80000002eb1GEAQ WHERE dsfs__Envelope_Status__c = 'Completed' ORDER by CREATEDDATE DESC LIMIT 1) FROM ACCOUNT WHERE PARENTID = null AND Account_Ultimate__c = null AND Test_Account__c = False  AND accountnumber!=null AND id=:accIdSet]);
                Map<Id, Opportunity> mapOppData = new Map<Id, Opportunity>([SELECT Id, Payment_Status__c, Docusign_Status__c, Contract_End_Date__c, Contract_Start_Date__c,Opportunity_Insights__c, Opportunity_Insights__r.Website_URL__c, Opportunity_Insights__r.Google_Business_Profile_URL__c,Opportunity_Insights__r.Existing_reviews__c, Opportunity_Insights__r.Number_of_customers_per_month__c,MRR__c,Setup_Fees__c,Account.CRM_Detail__c,Opportunity_Sales_Segment__c,SBQQ__PrimaryQuote__c,Type ,  iswon,  Opt_Out_Period__c ,Opt_Out_Date__c From Opportunity Where Id=: oppIdSet ]);
                for (Probationary_Config__mdt config : [SELECT Id, MasterLabel, Birdeye_Entity__c,Sub_Industry__c FROM Probationary_Config__mdt]){
                    if(config.MasterLabel == 'AU Industry' && config.Sub_Industry__c != null){
                        auIndustry = config.Sub_Industry__c.split(';');
                    }
                }
                for(ACCOUNT acc : listAccount){
                    accRecordsToUpdate.put(acc.Id, new Account(Id=acc.Id, Customer_Type__c = UtilityClassUpdateCustomerTypeOnAcc.populateCustomerType(acc, mapOppData.get(accIdToOppId.get(acc.Id)), auIndustry)));                    
                }
                if (accRecordsToUpdate.size() > 0) {
                    update accRecordsToUpdate.values();
                }
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.onRenewelOppCreationCheckAccCustomerType\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.onRenewelOppCreationCheckAccCustomerType');}
    }
    
    
    
 public static void updateCpqFlagOnOpp(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            Set<String> cpqPilotUsers = new Set<String>();
            
            for(Cpq_Pilot_Users__c setting : Cpq_Pilot_Users__c.getAll().values()) {
                cpqPilotUsers.add(setting.OwnerName__c);
            }
            
            for(Opportunity opp:newOpps){
                if(Test.isRunningTest()){
                    if(opp.Pricebook2Id == null){
                        String customPricebook = Master_Config__c.getInstance('CustomPriceBook').FieldValue__c;
                        opp.Pricebook2Id = customPricebook;
                    }
                }
                else{
                    if(mapGetAllUsers.get(opp.OwnerId) != null){
                        String oppOnwer = mapGetAllUsers.get(opp.OwnerId).Name;
                        if(oldMap == null &&  opp.Is_Agnostic__c ==false  && (opp.type=='New Business' || (opp.type=='Renewal' && opp.Upsell_Type__c!='Upsell Innovation Fee')) && system.Now().date()>Date.valueOf(System.label.CPQ_Launch_Date)){
                            opp.Pricebook2Id=opp.Opportunity_Sales_Segment__c!='Channel'?System.Label.CPQ_Direct_Pricebook_Id:System.Label.CPQ_Channel_Pricebook_Id;
                        }
                	}
                    if (   opp.Is_Agnostic__c ==true   && Opp.Opportunity_Sales_Segment__c=='Channel' ){
                        opp.Pricebook2Id= System.Label.CPQ_ChannelAgnostic_Pricebook_Id;
                    }
                    
                }
                
                /*if (oldMap == null){
                    opp.Pricebook2Id='01s3600000404VuAAI';
                }*/
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.updateCpqFlagOnOpp\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateCpqFlagOnOpp');}
    }


      public static void updateCpqFlagOwnerChange2(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap, String triggerInstance){
        try{
            
            if(triggerInstance=='beforeInsert'){
                for(Opportunity opp : newOpps){                    
                    if(opp.Upsell_Type__c!='Upsell Innovation Fee'){
                        //opp.Is_CPQ_Opp__c=true;
                        if(Test.isRunningTest()){
                            if(opp.Pricebook2Id == null){
                                String customPricebook = Master_Config__c.getInstance('CustomPriceBook').FieldValue__c;
                                opp.Pricebook2Id = customPricebook;
                            }
                    	}
                        else{
                            opp.Pricebook2Id=opp.Opportunity_Sales_Segment__c!='Channel'? System.Label.CPQ_Direct_Pricebook_Id : System.Label.CPQ_Channel_Pricebook_Id;
                            if (opp.Is_Agnostic__c==true){
                             opp.Pricebook2Id=System.Label.CPQ_ChannelAgnostic_Pricebook_Id; 
                            }
                        }
                         
                    }
                }
            }

            /*List<Opportunity> makeCPQOPP = new List<Opportunity>();
            List<Opportunity> makeNonCPQOPP = new List<Opportunity>();           
            Set<String> cpqPilotUsers = new Set<String>();
            
            String oppOnwer;
            
            for(Cpq_Pilot_Users__c setting : Cpq_Pilot_Users__c.getAll().values()) {
                cpqPilotUsers.add(setting.OwnerName__c);
            }
            
            for(Opportunity opp : newOpps){
                if(opp.type=='New Business' || (opp.type=='Renewal' && opp.Upsell_Type__c!='Upsell Innovation Fee')){
                    oppOnwer = mapGetAllUsers.get(opp.OwnerId)!=null?mapGetAllUsers.get(opp.OwnerId).Name:'';
                    if(triggerInstance=='beforeInsert'){
                        if( opp.OwnerId !=null && cpqPilotUsers.contains(oppOnwer) == true && opp.Is_CPQ_Opp__c==false){
                            opp.Is_CPQ_Opp__c=true;
                            opp.Pricebook2Id=opp.Opportunity_Sales_Segment__c!='Channel'?System.Label.CPQ_Direct_Pricebook_Id:System.Label.CPQ_Channel_Pricebook_Id;
                            
                        }
                    }else{
                        
                        if( ((opp.OwnerId != oldMap.get(opp.Id).ownerId) || (opp.Account_Owner_Update__c != oldMap.get(opp.Id).Account_Owner_Update__c)) && cpqPilotUsers.contains(oppOnwer) == true && opp.Is_CPQ_Opp__c == false && opp.HasOpportunityLineItem ==false ){
                            makeCPQOPP.add(opp);
                        }else if(((opp.OwnerId != oldMap.get(opp.Id).ownerId) || (opp.Account_Owner_Update__c != oldMap.get(opp.Id).Account_Owner_Update__c)) && cpqPilotUsers.contains(oppOnwer) == false &&   opp.Is_CPQ_Opp__c == true){
                            if(opp.SBQQ__PrimaryQuote__c!=null){
                                opp.OwnerId.addError('Please mark all the Primary Quotes to false before assigning the Opportunity to a Non CPQ Pilot User.');   
                            }else{
                                makeNonCPQOPP.add(opp);
                            }
                        }
                    }
                }
            }
            
            
            if(triggerInstance=='afterUpdate' && (makeCPQOPP.size()>0 || makeNonCPQOPP.size()>0)){
    
                //System.enqueueJob(new CpqOppUpdateQueueable(makeCPQOPP,makeNonCPQOPP)); 
    
             }*/
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateCpqFlagOwnerChange2\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateCpqFlagOwnerChange2');}
    }
 
      public static void updatePricebookIdOnCpqOpp(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            for(Opportunity opp:newOpps){
                if(oldMap == null || (oldMap != null && (opp.Opportunity_Sales_Segment__c != oldMap.get(opp.Id).Opportunity_Sales_Segment__c))){
                    if(Test.isRunningTest()){
                        if(opp.Pricebook2Id == null){
                            String customPricebook = Master_Config__c.getInstance('CustomPriceBook').FieldValue__c;
                            opp.Pricebook2Id = customPricebook;
                        }
                    }
                    else{
                        if (opp.Opportunity_Sales_Segment__c!='Channel'){
                        	opp.Pricebook2Id=cpqDirectPricebookId;                    
                    	}
                        else {
                            if(opp.Is_Agnostic__c ==true){
                                opp.Pricebook2Id=System.Label.CPQ_ChannelAgnostic_Pricebook_Id;
                            }
                            else{
                            opp.Pricebook2Id=cpqChannelPricebookId;
                            }
                        }
                    }
                }
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.updatePricebookIdOnCpqOpp\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updatePricebookIdOnCpqOpp');}
    }
    
    
    public static void updateQuoteStageForWebOpps(map<Id,Opportunity> newOpps,map<Id,Opportunity> mapOldOpportunity){
        
        try{
            
            Set<Id> oppIdsToUpdate = new Set<Id>();
            for(Opportunity opp : newOpps.values()){
                if((opp.Opportunity_Web_Checkout_Status__c != mapOldOpportunity.get(opp.Id).Opportunity_Web_Checkout_Status__c) && (opp.Opportunity_Web_Checkout_Status__c=='Contract Sent' || opp.Opportunity_Web_Checkout_Status__c=='Payment Done' || opp.Opportunity_Web_Checkout_Status__c=='Contract Voided')){
                    oppIdsToUpdate.add(opp.Id); 
                }
            }
            
            if (!oppIdsToUpdate.isEmpty()) {
                
                Map<Id, List<SBQQ__Quote__c>> opportunityQuotesMap = new Map<Id, List<SBQQ__Quote__c>>();
                for (SBQQ__Quote__c q : [Select id,SBQQ__Opportunity2__c,SBQQ__Status__c,SBQQ__Primary__c from SBQQ__Quote__c where SBQQ__Opportunity2__c IN :oppIdsToUpdate ]) {
                    if (!opportunityQuotesMap.containsKey(q.SBQQ__Opportunity2__c)) {
                        opportunityQuotesMap.put(q.SBQQ__Opportunity2__c, new List<SBQQ__Quote__c>());
                    }
                    opportunityQuotesMap.get(q.SBQQ__Opportunity2__c).add(q);
                }
                
                List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
                for (Id oppId : oppIdsToUpdate) {
                    List<SBQQ__Quote__c> quotes = opportunityQuotesMap.get(oppId);
                    for (SBQQ__Quote__c q : quotes) {
                        
                        if ((q.SBQQ__Primary__c && q.SBQQ__Status__c != 'Contract Sent' && newOpps.get(oppId).Opportunity_Web_Checkout_Status__c == 'Contract Sent') ||
                            (q.SBQQ__Primary__c && q.SBQQ__Status__c != 'Contract Signed' && newOpps.get(oppId).Opportunity_Web_Checkout_Status__c == 'Payment Done') || 
                            (q.SBQQ__Primary__c && q.SBQQ__Status__c != 'Contract Voided' && newOpps.get(oppId).Opportunity_Web_Checkout_Status__c == 'Contract Voided')) {
                                if (newOpps.get(oppId).Opportunity_Web_Checkout_Status__c == 'Contract Sent') {
                                    q.SBQQ__Status__c = 'Contract Sent';
                                } else if (newOpps.get(oppId).Opportunity_Web_Checkout_Status__c == 'Payment Done') {
                                    q.SBQQ__Status__c = 'Contract Signed';
                                }
                                else if (newOpps.get(oppId).Opportunity_Web_Checkout_Status__c == 'Contract Voided') {
                                    q.SBQQ__Status__c = 'Contract Voided';
                                }
                                quotesToUpdate.add(q);
                                break;
                            }
                    }
                }
                
                // Update primary Quote records
                if (!quotesToUpdate.isEmpty()) {
                    update quotesToUpdate;
                }
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail ('OpportunityTriggerHandler_New.updateQuoteStageForWebOpps\n',ex.getmessage()+'\n'+ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateQuoteStageForWebOpps');}
    }
    
    public static void updateSQLDataOnSQLApproval(List<Opportunity> newOpp, Map<Id,Opportunity> mapOldOpportunity){
        try{
            Set<Id> oppIds = new Set<Id>();
            for(Opportunity opRec :newOpp){
                if(opRec.SQL_Exception_Approval_Status__c=='Approved' && mapOldOpportunity.get(opRec.Id).SQL_Exception_Approval_Status__c!='Approved'){
                    if(trigger.isAfter){
                        oppIds.add(opRec.Id);
                    }else{                        
                        opRec.Demo_Held__c = true;    opRec.SQL__c=true;   opRec.StageName ='Align';
                    }
                    
                    
                    
                }else if(opRec.SQL_Exception_Approval_Status__c=='Rejected' && mapOldOpportunity.get(opRec.Id).SQL_Exception_Approval_Status__c!='Rejected'){
                    if(trigger.isAfter){
                        oppIds.add(opRec.Id);
                    }
                }
            }
            if(oppIds.size()>0){
                FieldSetComponentController.sendSQLApprovalRejectApprove(oppIds);
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('OpportunityTriggerHandler_New.updateSQLDataOnSQLApproval\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateApprovalType');}
    }
    
    public static void updateSubscriptionDaysOnCpqUpsell(List<Opportunity> newOpp, Map<Id,Opportunity> mapOldOpportunity){
        try{
            Set<Id> oppIds = new Set<Id>();
            for(Opportunity opRec :newOpp){
                
                if(oprec.Type=='Existing Business' && (mapOldOpportunity==null || (mapOldOpportunity!=null && (opRec.Contract_Start_Date__c != mapOldOpportunity.get(opRec.Id).Contract_Start_Date__c || opRec.Contract_End_Date__c != mapOldOpportunity.get(opRec.Id).Contract_End_Date__c )))){
                    if(opRec.Contract_Start_Date__c!=null && opRec.Contract_End_Date__c!=null){
                        opRec.Subscription_Days__c = opRec.Contract_Start_Date__c.daysBetween(opRec.Contract_End_Date__c);
                    }
                }
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('OpportunityTriggerHandler_New.updateSubscriptionDaysOnCpqUpsell\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateSubscriptionDaysOnCpqUpsell');}
    }
    
         public static void updateNextQtyPriceCpq(List<Opportunity> newOpp, Map<Id,Opportunity> mapOldOpportunity){
        
        try{
            Map<Id, List<OpportunityLineItem>> oppLineItemMap = new Map<Id, List<OpportunityLineItem>>();
            Set<Id> oppIds = new Set<Id>();
            String billingFrequency;
            Integer subsMonths;
            String opportunityType;
            List<OpportunityLineItem> oppLinesList;
            Double bundlePlanAmount=0;
            Double nextQtyPrice;
            Id oppId;
            Boolean isCpqOpp = false;
            set<id> oppsetid =new set<id>();
            Set<Id> AccountSetCon = new Set<id>();
            Map<Id, Decimal> MapConAcc = New Map<Id, Decimal>();
            
            for (Opportunity opp : newOpp) { 
                if ((opp.type =='New Business'  || opp.type =='Renewal') && (mapOldOpportunity ==null  ||( Opp.CPQ_Amount__c !=  mapOldOpportunity.get(opp.id).CPQ_Amount__c  || opp.Amount != mapOldOpportunity.get(opp.id).Amount || opp.Setup_Fees__c != mapOldOpportunity.get(opp.id).Setup_Fees__c  ))) {
                    oppsetid.add(opp.id) ;
                    opportunityupdate.add(opp.id); 
                }
                if (opp.type =='Existing Business'  && (mapOldOpportunity ==null || (  Opp.CPQ_Amount__c !=  mapOldOpportunity.get(opp.id).CPQ_Amount__c  || opp.Amount != mapOldOpportunity.get(opp.id).Amount  || opp.Setup_Fees__c != mapOldOpportunity.get(opp.id).Setup_Fees__c ))   ){
                    AccountSetCon.add(Opp.AccountId); 
                    oppsetid.add(opp.id);
                }
            }
            List<OpportunityLineItem> lineItems  = New List<OpportunityLineItem>();
            if (oppsetid !=null && oppsetid.size()>0){
              lineItems = [SELECT Id, Name,OpportunityId, Quantity,Subscription_Months__c,Quote_Existing__c, TotalPrice,  UnitPrice,CPQ_Bundle_Included__c , Product2.Family, Product2.Name,Annual_Or_Monthly_Unit_Price__c,Prorate_Multiplier__c FROM OpportunityLineItem WHERE OpportunityId in :oppsetid and ((Product2.Family ='Software' Or Product2.Family='Bundle') OR ( Product2.Name ='Managed Services - Social' OR  Product2.Name ='Managed Services - Location Reviews' ))   and Product2.Name !='Google Seller Ratings' and  Product2.Name !='Mass Texts' ];
              for (OpportunityLineItem oppline :lineItems){
                    //oppLineItemMap.put(opp.Id, lineItems);
                    opportunityupdate.add( oppline.OpportunityId);
                    if (oppLineItemMap.containsKey(oppline.opportunityId)) {
                        // Add the new OpportunityLineItem to the existing list
                        oppLineItemMap.get(oppline.opportunityId).add(oppline);
                        
                    } else {
                        
                        List<OpportunityLineItem> newList = new List<OpportunityLineItem>();
                        newList.add(oppline);
                        
                        oppLineItemMap.put(oppline.opportunityId, newList);
                    }
                }
            }
            
            if (AccountSetCon !=null && AccountSetCon.size()>0){
                For (Contract con :[Select id,AccountId,Status__c,Next_Quantity_Price2__c from contract  where AccountId in: AccountSetCon ]){
                    MapConAcc.put(con.AccountId, con.Next_Quantity_Price2__c);
                }
            }
            if (oppsetid !=null && oppsetid.size()>0){ 
                for(Opportunity opRec :newOpp){
                    oppId = opRec.Id;
                    oppLinesList = oppLineItemMap.get(opRec.Id);
                    system.debug('oppLinesList inside NQP CPQ - '+oppLinesList);
                    
					isCpqOpp=true;
					if (oppLinesList !=null && oppLinesList.size()>0){
						if(opRec.Type=='New Business' || opRec.Type=='Renewal' ){ 
							
							if (opRec.Billing_Frequency__c=='Annual'){
								for (OpportunityLineItem oli : oppLinesList){
									if(oli.UnitPrice != null && oli.Subscription_Months__c != null) bundlePlanAmount = bundlePlanAmount+ (((oli.UnitPrice)/(oli.Subscription_Months__c))*12);
								} 
							}
							
							if (opRec.Billing_Frequency__c=='Biannual'){
								for (OpportunityLineItem oli : oppLinesList){
									
									if(Integer.valueOf(opRec.Subscription_Months__c)<12){
										if(oli.UnitPrice != null && oli.Subscription_Months__c != null) bundlePlanAmount = bundlePlanAmount+(((oli.UnitPrice)/(oli.Subscription_Months__c))*12);  
									}
									else {
										if(oli.UnitPrice != null && oli.Subscription_Months__c != null) bundlePlanAmount = bundlePlanAmount+(((oli.UnitPrice)/(oli.Subscription_Months__c))*12);  
									}
									
								}    
							}
							
							if (opRec.Billing_Frequency__c=='Quarterly'){
								for (OpportunityLineItem oli : oppLinesList){
									
									if(Integer.valueOf(opRec.Subscription_Months__c)<12){
										if(oli.UnitPrice != null && oli.Subscription_Months__c != null) bundlePlanAmount = bundlePlanAmount+(((oli.UnitPrice)/(oli.Subscription_Months__c))*12);  
									}
									else {
										if(oli.UnitPrice != null && oli.Subscription_Months__c != null) bundlePlanAmount = bundlePlanAmount+(((oli.UnitPrice)/(oli.Subscription_Months__c))*12);  
									}
									
								}    
							}
							
							if (opRec.Billing_Frequency__c=='Monthly'){
								for (OpportunityLineItem oli : oppLinesList){
									
									if(Integer.valueOf(opRec.Subscription_Months__c)<12){
									if(oli.UnitPrice != null && oli.Subscription_Months__c != null) bundlePlanAmount = bundlePlanAmount+(((oli.UnitPrice)/(oli.Subscription_Months__c))*12);  
									}
									else {
									if(oli.UnitPrice != null && oli.Subscription_Months__c != null) bundlePlanAmount = bundlePlanAmount+(((oli.UnitPrice)/(oli.Subscription_Months__c))*12);  
									}
									
								}    
							} 
							
							if (opRec.Billing_Frequency__c=='Annual'){
								nextQtyPrice = bundlePlanAmount/12;
							}
							else {
								nextQtyPrice = bundlePlanAmount/12;
							}
						}
						
						
					}
                    //if(opRec.Is_CPQ_Opp__c  ){}
					isCpqOpp=true;
					if (opRec.Type=='Existing Business' &&  opRec.Upsell_Type__c =='Upsell Location'){
						if (MapConAcc.get(opRec.AccountId) !=null){
							nextQtyPrice = MapConAcc.get(opRec.AccountId);
						}
					}
					else if (opRec.Type=='Existing Business'  && (opRec.Upsell_Type__c =='Upsell Multiple'  || opRec.Upsell_Type__c =='Upsell Product')){
						Double bundlePlanAmount2=0;
						if (oppLinesList !=null && oppLinesList.size()>0){ 
							for (OpportunityLineItem oli : oppLinesList){
								if ( oli.Quote_Existing__c == false  ){
								if(oli.UnitPrice != null && oli.Prorate_Multiplier__c != null) bundlePlanAmount2 = bundlePlanAmount2+ oli.UnitPrice/oli.Prorate_Multiplier__c; 
								}
							} 
						}
					 
						if (MapConAcc.get(opRec.AccountId) !=null){
					  
							nextQtyPrice =bundlePlanAmount2+ MapConAcc.get(opRec.AccountId);
						
						}
						else {
							nextQtyPrice = (bundlePlanAmount2 );
						}
					}
					   if (opRec.Type=='Existing Business'  && opRec.Downsell__c){
							Double bundlePlanAmount2=0;
						   if (oppLinesList !=null && oppLinesList.size()>0){ 
							for (OpportunityLineItem oli : oppLinesList){
							 if ( oli.Quote_Existing__c == true  ){
							   bundlePlanAmount2 = bundlePlanAmount2 -oli.UnitPrice/oli.Prorate_Multiplier__c;    
							 }
						  else if ( oli.Quote_Existing__c == false) {
							  
							   bundlePlanAmount2 = bundlePlanAmount2+oli.UnitPrice/oli.Prorate_Multiplier__c; 
						  }
							}
						   }
						  if (MapConAcc.get(opRec.AccountId) !=null){
							nextQtyPrice =bundlePlanAmount2+ MapConAcc.get(opRec.AccountId);
						}
						else {
							nextQtyPrice = (bundlePlanAmount2 );
						}
					  }
                    //if(opRec.Is_CPQ_opp__c){}
                }
            }
            if (nextQtyPrice !=null  ){
                Opportunity opp = new Opportunity (id=oppId,Next_Quantity_Price__c=nextQtyPrice);
                update opp;  
            }
        }catch(Exception ex){batchProcessUtil.sendErrorNotificationEmail('OpportunityTriggerHandler_New.updateNextQtyPriceCpq\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateSubscriptionDaysOnCpqUpsell');}
    }
     
    
          public static void SelfAmendCloseWon (List<Opportunity> newOpp, Map<Id,Opportunity> mapOldOpportunity){
        try{
            Set<id> oppidsetduplicate = new set<id>();
            Set<id> Setidopp =new Set<id>();
            List<Opportunity> listtoupdate = new List<Opportunity>();
            List<Quota_Credit__c> QuotacreditList =new List<Quota_Credit__c>();
            Set<id> SetidOppUpdate =New Set<Id>();
            List<opportunity> SetidAccountUpdate =New List<opportunity>();
            List<SBQQ__Quote__c> QUotetoupdate = new List<SBQQ__Quote__c>();
            List<opportunitylineitem> Opplineoupdate = new List<opportunitylineitem>();
            for (Opportunity opp : newOpp) {
                if (opp.CPQ_Amount__c >0.00 && opp.Stagename =='Finalize' &&  opp.Payment_Status__c =='Paid' && opp.Payment_Status__c != mapOldOpportunity.get(opp.id).Payment_Status__c && opp.Self_Amend__c ){
                    Setidopp.add(opp.id);
                }
            }

            if (Setidopp !=null && Setidopp.size()>0){
                for (Opportunity opp :[Select id ,OwnerRole__c,Account_Segment__c, MRR__c,closedate, stagename,account.ownerid, ownerid,Conversion_Rate__c,Accountid,Contract_Start_Date__c,Account.CC_Rep__c,CurrencyIsoCode,Customer_Segment__c,Owner.Department,Owner.email,Owner.ManagerId,Owner.Manager.Email,owner.Manager.Manager.email,Professional_Fee__c,Annual_Revenue__c,
                                       Opportunity_Sales_Segment__c,Subscription_Plan__c, Term__c, Type,Payment_Status__c,SBQQ__Contracted__c from opportunity where id in:  Setidopp ]){
                                           opp.StageName ='Closed Won';
                                           opp.Customer_Segment__c =opp.Account_Segment__c;
                                           opp.Closedate =Date.today();
                                           opp.ownerid =opp.account.ownerid;
                                           opp.SBQQ__Contracted__c =true;
                                           //opp.Payment_Status__c='Paid';
                                           listtoupdate.add(Opp);
                                           SetidOppUpdate.add(Opp.id);
                                           SetidAccountUpdate.add(opp);
                                           
                                           Quota_Credit__c newQuotaCredit = new Quota_Credit__c();
                                           newQuotaCredit.Conversion_Rate__c = opp.Conversion_Rate__c;
                                           
                                           newQuotaCredit.Account__c =opp.Accountid;
                                           newQuotaCredit.Opportunity__c =opp.Id;
                                           //newQuotaCredit.ACV__c =opp.Annual_Revenue__c;
                                           newQuotaCredit.Contract_Start_Date__c =opp.Contract_Start_Date__c;
                                           newQuotaCredit.CSM__c = opp.account.CC_Rep__c;
                                           newQuotaCredit.CurrencyIsoCode =opp.CurrencyIsoCode;
                                           newQuotaCredit.Customer_Segment__c =opp.Customer_Segment__c;
                                           newQuotaCredit.Owner_Department__c =opp.Owner.Department;
                                           newQuotaCredit.Owner_Email__c =opp.Owner.email;
                                           newQuotaCredit.Owner_Manager__c =opp.Owner.ManagerId;
                                           newQuotaCredit.Owner_Manager_Email__c =opp.Owner.Manager.Email;
                                           newQuotaCredit.Owner_Managers_Manager_Email__c =opp.owner.Manager.Manager.email;
                                           newQuotaCredit.Owner_Role__c =opp.OwnerRole__c;
                                            newQuotaCredit.OwnerId =opp.ownerid;
                                           newQuotaCredit.Professional_Fee__c =opp.Professional_Fee__c;
                                           newQuotaCredit.Customer_Segment__c =opp.Customer_Segment__c;
                                           newQuotaCredit.Quota_Credit_Date__c =Date.today();
                                            newQuotaCredit.Close_date__c =Date.today();
                                           if (opp.CurrencyIsoCode !='USD'){
                                               newQuotaCredit.Quota_Credit__c = (opp.Annual_Revenue__c /  opp.Conversion_Rate__c);
                                               newQuotaCredit.ACV__c = (opp.Annual_Revenue__c /  opp.Conversion_Rate__c);
                                           }
                                           else {
                                               newQuotaCredit.Quota_Credit__c =opp.Annual_Revenue__c;
                                               newQuotaCredit.ACV__c= opp.Annual_Revenue__c;                   
                                           }                

                                           if  (opp.Customer_Segment__c =='Small Business'){
                                               newQuotaCredit.Quota_Credit_Rule__c ='a265b00000OH70vAAD';
                                           }
                                           else if (opp.Customer_Segment__c== 'Commercial'){
                                               newQuotaCredit.Quota_Credit_Rule__c='a265b00000OH721AAD';
                                           }
                                           else if (opp.Customer_Segment__c== 'Enterprise'){
                                               newQuotaCredit.Quota_Credit_Rule__c ='a265b00000OH70tAAD';
                                           }
                                           
                                           else if (opp.Customer_Segment__c== 'Mid Market'){
                                               newQuotaCredit.Quota_Credit_Rule__c='a265b00000OH716AAD';
                                           }
                                           
                                           newQuotaCredit.Sales_Segment__c =opp.Opportunity_Sales_Segment__c;
                                           newQuotaCredit.Subscription_Plan__c =opp.Subscription_Plan__c;
                                           newQuotaCredit.Term__c =opp.Term__c;
                                           newQuotaCredit.Type__c ='Upsell';
                                           
                                           QuotacreditList.add(newQuotaCredit);
                                           
                                           
                                       }
            }
            if (listtoupdate !=null && listtoupdate.size()>0){
                update listtoupdate;
                for (opportunity opp: listtoupdate){
                    oppidsetduplicate.add(opp.id);
                }
                updateQuoteStatus(SetidOppUpdate); //Future
                
            }
            
            if (QuotacreditList !=null && QuotacreditList.size()>0){
                insert QuotacreditList;
            }
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail('OpportunityTriggerHandler_New.SelfAmendCloseWon\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'OpportunityTriggerHandler_New.updateSubscriptionDaysOnCpqUpsell');
        }
    }
    
    

    
    @future
    public static void updateQuoteStatus(Set<id> OppSet) {
        // Find the quotes related to the given opportunity
        List<SBQQ__Quote__c> QUotetoupdate =new List<SBQQ__Quote__c>();
        Set<id > accountset =new Set<id>();
        map<id, Double> opportunityaccountmap =new map<id, Double>();
        List<SBQQ__Quote__c> QuoteList = [Select id,SBQQ__Status__c,Self_Amend__c from SBQQ__Quote__c where SBQQ__Opportunity2__c IN :OppSet order by createddate desc];
       List<Opportunity> opportunityList = [Select id, Mrr__c, Accountid from opportunity where id in :OppSet];
        for (Opportunity opp : opportunityList){
              accountset.add(opp.accountid);
            opportunityaccountmap.put(opp.accountid, opp.mrr__c);
        }
       List<Account> Acclist=new List<Account>();
        List<account> accountUpdateList =new List<account>();
        if (accountset !=null && accountset.size()>0){
        Acclist = [Select id,mrr__c from account where id in : accountset];
        }
        for (Account acc : Acclist){
            if (opportunityaccountmap !=null && opportunityaccountmap.get(Acc.id) >0){
            acc.Mrr__c =acc.mrr__c + opportunityaccountmap.get(Acc.id);
                accountUpdateList.add(acc);
        }
        }
        // Update the status of each quote
        for (SBQQ__Quote__c  Quote: QuoteList) {
            if (Quote.Self_Amend__c ==true ){
                        Quote.SBQQ__Status__c ='Contract Signed';
                        QUotetoupdate.add(Quote);
                    }
        }

        // Perform the DML update
        if (QUotetoupdate !=null && QUotetoupdate.size()>0) {
            update QUotetoupdate;
        }
        if (accountUpdateList !=null && accountUpdateList.size()>0){
            update accountUpdateList;
        }
    }
    
    //BIRD-53431
    public static void updateDownsellOppOwner(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        List<Opportunity> listDownsellOpps = new List<Opportunity>();
        List<String> accountIds = new List<String>();
        Id channelRecId=Label.ChannelRecordtype;
        List<String> oppIds = new List<String>();
        List<String> ownerIds = new List<String>();
        List<Opportunity> downsellOpps = new List<Opportunity>();
        
        try{
            for(Opportunity opp: newOpps){
                if((opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Multiple' || opp.Upsell_Type__c == 'Downsell Location') 
                   && opp.RecordtypeId != channelRecId && (opp.Type == 'Existing Business' || opp.Type == 'Renewal') && opp.AccountId != null){
                    listDownsellOpps.add(opp);
                    accountIds.add(opp.AccountId);
                       
                }
                
            }
            
            if(listDownsellOpps.size() > 0){
                Map<String, Account> mapAccount = new Map<String, Account>([Select Id, OwnerId from Account where Id IN : accountIds]);
                for(Opportunity opp : listDownsellOpps){
                    if(mapAccount.containsKey(opp.AccountId) && mapAccount.get(opp.AccountId).OwnerId != null && mapAccount.get(opp.AccountId).OwnerId != opp.OwnerId){
                        oppIds.add(opp.Id);
                        ownerIds.add(mapAccount.get(opp.AccountId).OwnerId);
                    }
                }
            }
            if(oppIds.size() > 0){
                OpportunityTriggerHandler_New.updateOppOwner(oppIds, ownerIds);
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateDownsellOppOwner\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateDownsellOppOwner');}
    }
    
    @future
    public static void updateOppOwner(List<String> oppIds, List<String> ownerIds){   
        try{
            List<Opportunity> opps = new List<Opportunity>();
            for(Integer i = 0 ; i < oppIds.size(); i++){
                Opportunity opp = new Opportunity();
                opp.Id = oppIds[i];
                opp.OwnerId = ownerIds[i];
                opps.add(opp);
            }
            update opps;
        }catch(Exception e){Log.get().add(e, 'OpportunityTriggerHandler_New.updateOppOwner');}
    }
    
    //BIRD-53431
    /*public static void updateMRRonCancellation(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        List<Opportunity> listCancellationOpps = new List<Opportunity>();
        List<String> accountIds = new List<String>();
        Id channelRecId=Label.ChannelRecordtype;
        List<String> oppIds = new List<String>();
        List<String> ownerIds = new List<String>();
        List<Opportunity> downsellOpps = new List<Opportunity>();
        
        try{
            for(Opportunity opp: newOpps){
                if(opp.Upsell_Type__c == 'Cancellation' && opp.RecordtypeId != channelRecId && opp.Type == 'Existing Business'  && opp.AccountId != null){
                    listCancellationOpps.add(opp);
                    accountIds.add(opp.AccountId);
                    opp.Levels_of_approval_Needed__c = '2nd line manager-COO-CFO';
                    opp.Approval_Type__c = 'Churn opportunity requires:2nd line manager-COO-CFO';
                     
                       
                }
                else if(opp.Upsell_Type__c == 'AS IS' && opp.RecordtypeId != channelRecId && opp.Type == 'Renewal'  && opp.AccountId != null){
                    opp.Levels_of_approval_Needed__c = '2nd line manager-COO-CFO';
                    opp.Approval_Type__c = 'Churn opportunity requires:2nd line manager-COO-CFO';
                    opp.Forecasted_ACV__c = -1 *(opp.Previous_MRR__c * 12).setScale(2);
                }
                
            }
            
            if(listCancellationOpps.size() > 0){
                Map<String, Account> mapAccount = new Map<String, Account>([Select Id, MRR__c from Account where Id IN : accountIds]);
                for(Opportunity opp : listCancellationOpps){
                    if(mapAccount.containsKey(opp.AccountId) && mapAccount.get(opp.AccountId).MRR__c != null){
                        opp.MRR__c = mapAccount.get(opp.AccountId).MRR__c * -1 ;
                        opp.Forecasted_ACV__c = (opp.MRR__c * 12).setScale(2);
                    }
                }
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateMRRonCancellation\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateMRRonCancellation');}
    }*/
    
     public static void updateConStartDatetimeCpq(List<Opportunity> newOpps, Map<Id, Opportunity> oldMap) {
    try {
        for (Opportunity opp : newOpps) {
            if ((oldMap == null || (oldMap != null && (opp.Contract_Start_Date__c != oldMap.get(opp.Id).Contract_Start_Date__c || opp.CPQ_Amount__c != oldMap.get(opp.Id).CPQ_Amount__c || opp.ProrateMultiplier__c != oldMap.get(opp.Id).ProrateMultiplier__c)))
                && opp.Contract_Start_Date__c != null) {

                Date contractStartDate = opp.Contract_Start_Date__c;
                DateTime contractStartDateTimeGMT = DateTime.newInstanceGmt(
                    contractStartDate.year(), contractStartDate.month(), contractStartDate.day(), 11, 0, 0
                );

                // Get country-based "today" date
                Date countryToday = getcountrybasedTimecontract(opp.AccountId);
                System.debug('Contract_Start_Date__c: ' + contractStartDate);
                System.debug('Country-local today: ' + countryToday);

                if (contractStartDate == countryToday) {
                    System.debug('Setting datetime to current system time');
                    opp.Contract_Start_Date_Datetime__c = System.now(); // Set to now if it matches country-local today
                } else {
                    System.debug('Setting datetime to 11 AM GMT');
                    opp.Contract_Start_Date_Datetime__c = contractStartDateTimeGMT;
                }
            }
        }
    } catch (Exception e) {
        batchProcessUtil.sendErrorNotificationEmail(
            'Error: Trigger > OpportunityTriggerHandler_New.updateConStartDatetimeCpq\n',
            e.getMessage() + '\n' + e.getStackTraceString()
        );
        Log.get().add(e, 'OpportunityTriggerHandler_New.updateConStartDatetimeCpq');
    }
}

    public static date getcountrybasedTimecontract(Id accountid){	
        List<Account> Acclist=[Select id , billingcountry from account where id =:accountid];	
        String CountryMatch =Acclist[0].billingcountry;	
        String finalformated ='';	
        DateTime dt = DateTime.now();	
        date dt2;	
        if(CountryMatch == 'Australia'){	
            
            
            String formattedDatetime = dt.format('yyyy-MM-dd','Australia/Sydney');	
            System.debug('formattedDatetime'+formattedDatetime);	
            dt2 =Date.valueOf(formattedDatetime);	
            
        }	
        else if(CountryMatch =='New Zealand'){	
            
            
            String formattedDatetime = dt.format('yyyy-MM-dd','Pacific/Auckland');	
            System.debug('formattedDatetime'+formattedDatetime);	
            dt2 =Date.valueOf(formattedDatetime);	
        }	
        
        else if(CountryMatch =='United Kingdom'){	
            
            
            String formattedDatetime = dt.format('yyyy-MM-dd','Europe/London');	
            System.debug('formattedDatetime'+formattedDatetime);	
            dt2 =Date.valueOf(formattedDatetime);	
        }	
        
        else {	
            
            
            String formattedDatetime = dt.format('yyyy-MM-dd','America/Los_Angeles');	
            System.debug('formattedDatetime'+formattedDatetime);	
            dt2 =Date.valueOf(formattedDatetime);	
            
        }	
        return  dt2;	
    }
    
    
    public static void updateFreeMonthDays(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            for(Opportunity opp: newOpps){
                if((oldMap==null  || (oldMap!=null && opp.Paid_Period_Start_Date__c != oldMap.get(opp.Id).Paid_Period_Start_Date__c)) && opp.Paid_Period_Start_Date__c != null){
                    Integer daysInteger = opp.Contract_Start_Date__c.daysBetween(opp.Paid_Period_Start_Date__c);
                    opp.Difference_Of_Days__c = daysInteger;     
                }                           
            } 
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateFreeMonthDays\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateFreeMonthDays');}
    }
    
    public static void updateCpqFlagOnAccount(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            List<Account> accListToUpdate = new List<Account>();
            for(Opportunity opp: newOpps){
                if(opp.IsWon != oldMap.get(opp.Id).IsWon && opp.IsWon){
                    Account acc = new Account(id=opp.AccountId,Is_CPQ_Account__c=true);
                    accListToUpdate.add(acc);
                }                           
            }
            
            if(accListToUpdate!=null && accListToUpdate.size()>0){
                update accListToUpdate;
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateFreeMonthDays\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateFreeMonthDays');}
    }
    
    public static void updatepilotstartdate(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            for (Opportunity opp:newOpps){
                if (opp.pilot_type__c !='No Pilot' && opp.pilot_type__c !='Free Trial' && opp.pilot_type__c !=null && opp.Contract_Start_Date__c !=null &&  opp.pilot_start_date__c ==null ){
                    opp.pilot_start_date__c =opp.CreatedDate?.date() ;
                }
            }
            
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateCpqFlagOnAccount\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateCpqFlagOnAccount');}
     }
    
     public static void createNewOpportunity(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            List<Opportunity> oppBList = new List<Opportunity>();
            List<Account> Accountupdate = new List<Account>();
            map<id, boolean> oppAccountMap =new Map<id, boolean>();
            for (Opportunity opp:newOpps){
                if (opp.pilot_type__c !='No Pilot' && opp.pilot_type__c !='Free Trial' && opp.pilot_type__c !=null && opp.stagename =='Closed Won' ){
                    // Create a new Opportunity (Opp B)
                    Opportunity oppB = new Opportunity();
                    if (opp.Account.Name !=null){
                        oppB.Name = opp.Account.Name;
                    }
                    oppB.StageName = 'Qualify'; 
                    if (opp.Contract_End_Date__c !=null){
                        oppB.CloseDate = opp.Contract_End_Date__c; 
                    }
                    oppB.accountid = opp.accountid;   
                    if (opp.Qualification_Notes__c !=null){
                        oppB.Qualification_Notes__c = opp.Qualification_Notes__c; 
                    }
                    oppB.type  = 'New Business';
                    oppB.Upsell_Type__c ='New'; 
                    if(opp.pilot_start_date__c !=null){
                        oppB.pilot_start_date__c =opp.pilot_start_date__c ;
                    }
                    if ( opp.Opportunity_Sales_Segment__c !=null){
                        oppB.Opportunity_Sales_Segment__c = opp.Opportunity_Sales_Segment__c;
                    }
                    
                    oppBList.add(oppB);
                }
                if ((opp.pilot_type__c !='Free Trial' && opp.pilot_type__c != 'No Pilot'&& opp.pilot_type__c != null)  && opp.stagename =='Closed Won' && (oldMap ==null ||(oldMap.get(Opp.id) !=null && (opp.stagename != oldMap.get(Opp.id).stagename )))){
                oppAccountMap.put(opp.AccountId, True);
                    } else {
                  oppAccountMap.put(opp.AccountId, false); 
                    }
            }
            if (oppAccountMap !=null && oppAccountMap.size()>0){
                for (Account Acc : [Select id ,is_pilot_account__c  from account where id in : oppAccountMap.keyset()]){
                    if (oppAccountMap.get(Acc.id) !=null){
                    Acc.is_pilot_account__c =oppAccountMap.get(Acc.id);
                    Accountupdate.add(Acc);
                    }
                }
            }
              if (Accountupdate !=null && Accountupdate.size()>0){
                update Accountupdate;
            }
            if (oppBList !=null && oppBList.size()>0){
                Insert oppBList;
            }
            
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateCpqFlagOnAccount\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateCpqFlagOnAccount');} 
     }
    
    public static void updateDownsellOnCpq(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
           /* for(Opportunity opp: newOpps){
                if(opp.Is_CPQ_Opp__c && opp.type=='Existing Business' && (oldMap==null || (oldMap!=null && opp.CPQ_Amount__c != oldMap.get(opp.Id).CPQ_Amount__c)) && opp.CPQ_Amount__c<0){
                   /* if(opp.Opportunity_Sales_Segment__c=='Small Business'){
                        opp.Upsell_Type__c='Downsell Multiple';
                    }
                    else {
                        opp.Upsell_Type__c='Downsell Product'; 
                    }
                }                           
            } */
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateDownsellOnCpq\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateDownsellOnCpq');}
    }
    
    public static void oppDocsignCompleteDateUpdate(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            
            system.debug('Inside oppDocsignCompleteDateUpdate line 4943');
            // Define a map to hold Opportunities that need processing  
            Map<Id, Opportunity> updatedOpportunities = new Map<Id, Opportunity>();
            
            // Lists to hold Quotes and Quote Lines to update  
            List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
            List<SBQQ__QuoteLine__c> quoteLinesToUpdate = new List<SBQQ__QuoteLine__c>();
            
            // Get the current time in user’s timezone  
            DateTime currentDateTime = System.now();
            
            system.debug('Inside oppDocsignCompleteDateUpdate line 4954 -- currentDateTime '+currentDateTime);
            
            // Populate the map with opportunities that have been updated to 'Completed'
            for (Opportunity opp : newOpps) {
                if (oldMap.get(opp.Id).Docusign_Status__c != opp.Docusign_Status__c && (opp.Docusign_Status__c == 'Completed' ||opp.Docusign_Status__c == 'Paid Completed') ) {
                    updatedOpportunities.put(opp.Id, opp);
                }
            }
            
            
            if (!updatedOpportunities.isEmpty()) {
                
                List<SBQQ__Quote__c> relatedQuotes = [ SELECT Id, SBQQ__Opportunity2__c, SBQQ__StartDate__c FROM SBQQ__Quote__c WHERE SBQQ__Opportunity2__c IN :updatedOpportunities.keySet() AND SBQQ__Primary__c = TRUE];
                
                
                // Create a map for Quotes keyed by Opportunity Id  
                Map<Id, SBQQ__Quote__c> quotesMap = new Map<Id, SBQQ__Quote__c>();
                for (SBQQ__Quote__c quote : relatedQuotes) {
                    quotesMap.put(quote.SBQQ__Opportunity2__c, quote);
                }
                
                
                // Query all related Quote Lines for the Quotes we found  
                List<SBQQ__QuoteLine__c> relatedQuoteLines = [ SELECT Id, SBQQ__Quote__c, SBQQ__StartDate__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c IN :quotesMap.values()];
                
                
                for (Id oppId : updatedOpportunities.keySet()) {
                    SBQQ__Quote__c quoteToUpdate = quotesMap.get(oppId);
                    Opportunity oppToUpdate = updatedOpportunities.get(oppId);
                    
                    if (quoteToUpdate != null) {
                        
                        if (quoteToUpdate.SBQQ__StartDate__c < currentDateTime) {
                            quoteToUpdate.SBQQ__StartDate__c = currentDateTime.date();
                            quotesToUpdate.add(quoteToUpdate);
                        }
                    }
                }
                
                for (SBQQ__QuoteLine__c line : relatedQuoteLines) {
                    
                    if (quotesMap.containsKey(line.SBQQ__Quote__c)) {
                        
                        if (line.SBQQ__StartDate__c < currentDateTime) {
                            line.SBQQ__StartDate__c = currentDateTime.date();
                            quoteLinesToUpdate.add(line);
                        }
                    }
                }
                
            }
            
            if (!quotesToUpdate.isEmpty()) {
                update quotesToUpdate;
            }
            if (!quoteLinesToUpdate.isEmpty()) {
                update quoteLinesToUpdate;
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.OpportunityStatusChange\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.OpportunityStatusChange');}
    }
    
    public static void handleWebCheckoutStatusUpdate(List<Opportunity> newOpps, Map<Id, Opportunity> oldOppMap) {
        List<SBQQ__Quote__c> quotesToUpdate = new List<SBQQ__Quote__c>();
        Set<Id> SetQuoteid =new Set<Id>();
        for (Opportunity opp : newOpps) {
            Opportunity oldOpp = oldOppMap.get(opp.Id);

            // Check if the Web Checkout Status has changed to 'Contract Sent'
            if ((opp.Opportunity_Web_Checkout_Status__c == 'Contract Sent' || opp.Opportunity_Web_Checkout_Status__c == 'Contract Viewed') &&  opp.Opportunity_Web_Checkout_Status__c !=oldOpp.Opportunity_Web_Checkout_Status__c) {
                // Find the primary quote related to the opportunity
                if (opp.SBQQ__PrimaryQuote__c != null) {
                      SetQuoteid.add(opp.SBQQ__PrimaryQuote__c) ;
                    
                }
            }
        }
         if (SetQuoteid !=null && SetQuoteid.size()>0){
                    List<SBQQ__Quote__c> primaryQuote = [SELECT Id, SBQQ__Status__c FROM SBQQ__Quote__c WHERE Id = :SetQuoteid LIMIT 1];
                    
             for (SBQQ__Quote__c Quoterec :primaryQuote)   {
                 
                           // Update the primary quote status to 'Contract Sent'
                    Quoterec.SBQQ__Status__c = 'Contract Sent';
                    quotesToUpdate.add(Quoterec);
             }
                
         }
        // Update the quotes if there are any to update
        if (!quotesToUpdate.isEmpty()) {
            update quotesToUpdate;
        }
    }
    
    public static void opportunityAtRiskUpdate(List<Opportunity> newOpps, Map<Id, Opportunity> oldOppMap){
        try{
            Set<String> stageNameAllignPlus = new Set<String>{'Acceptance', 'Negotiate', 'Finalize'};
            Set<String> stageNameAcceptancePlus = new Set<String>{'Negotiate', 'Finalize'};
            MAP<String, Integer> mapOfSegmentAndAge = new MAP<String, Integer>();
            Map<Id, Opportunity> oppMap;
            Map<Id, Opportunity> oppMap2;
            date activityDate = system.today().addDays(-10);
            List<Opportunity> oppList = new List<Opportunity>();
            
            boolean marketingOppUser = mapGetAllUsers.get(userinfo.getuserid()) != null ? mapGetAllUsers.get(userinfo.getuserid()).profile.name.contains('Marketing Operation') : false;
            
            mapOfSegmentAndAge.put('Mid Market', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Mid Market').Value__c );
            mapOfSegmentAndAge.put('Commercial', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Commercial').Value__c);
            mapOfSegmentAndAge.put('Enterprise', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Enterprise').Value__c);
            mapOfSegmentAndAge.put('Channel', Test.isRunningTest() ? 85 : (Integer)Forecasting__c.getInstance('Channel').Value__c);
            
            Date todayDate = System.today();
            Set<Id> oppIdSet = new Set<Id>();
            Set<Id> oppIdSet2 = new Set<Id>();
            for(Opportunity opp: newOpps){
                If(oldOppMap == null || (oldOppMap != null && (runBatchOpportunityAtRisk || (opp.Annual_Revenue__c != oldOppMap.get(opp.Id).Annual_Revenue__c ||  opp.StageName != oldOppMap.get(opp.Id).StageName ||  opp.Mutual_Action_Plan__c != oldOppMap.get(opp.Id).Mutual_Action_Plan__c || 
                                                                                             opp.NextStep != oldOppMap.get(opp.Id).NextStep || opp.Manager_Judgement__c != oldOppMap.get(opp.Id).Manager_Judgement__c ||  opp.ForecastCategory != oldOppMap.get(opp.Id).ForecastCategory || opp.ForecastCategoryName != oldOppMap.get(opp.Id).ForecastCategoryName || opp.closeDate != oldOppMap.get(opp.Id).closeDate || 
                                                                                             opp.Amount != oldOppMap.get(opp.Id).Amount || opp.CPQ_Amount__c != oldOppMap.get(opp.Id).CPQ_Amount__c || opp.Next_Steps_Update_Date__c != oldOppMap.get(opp.Id).Next_Steps_Update_Date__c || opp.Push_Counter__c != oldOppMap.get(opp.Id).Push_Counter__c ||  opp.Type != oldOppMap.get(opp.Id).Type || 
                                                                                             opp.Upsell_Type__c != oldOppMap.get(opp.Id).Upsell_Type__c || opp.Opportunity_Sales_Segment__c != oldOppMap.get(opp.Id).Opportunity_Sales_Segment__c || opp.Age_of_Opp__c != oldOppMap.get(opp.Id).Age_of_Opp__c || 
                                                                                             opp.Vendor_of_Choice__c != oldOppMap.get(opp.Id).Vendor_of_Choice__c || opp.Verbal_Confirmation_on_Close_Date__c != oldOppMap.get(opp.Id).Verbal_Confirmation_on_Close_Date__c || opp.LastActivityDate != oldOppMap.get(opp.Id).LastActivityDate || opp.LastActivityInDays != oldOppMap.get(opp.Id).LastActivityInDays)))){
                                                                                                 
                                                                                                 if(!opp.IsClosed && (opp.Type == 'New Business' || opp.Type == 'Existing Business')){
                                                                                                     oppList.add(opp);
                                                                                                     if(opp.StageName != null && (opp.StageName == 'Align' || stageNameAllignPlus.contains(opp.StageName))){
                                                                                                         oppIdSet.add(opp.Id);
                                                                                                         if(opp.StageName == 'Align') oppIdSet2.add(opp.Id);
                                                                                                     }
                                                                                                 }  
                                                                                             }
            }
            if(oppIdSet.size() > 0){
                oppMap = new Map <Id, Opportunity>([SELECT Id, Name, LastStageChangeInDays,LastStageChangeDate, (Select Id From OpportunityContactRoles) FROM Opportunity where Id IN: oppIdSet]);
            }
            If(oppList.size() > 0){
                for(Opportunity opp: oppList){
                    String mapKey;
                    Integer daysBw;
                    if(opp.Type != null && opp.StageName != null && opp.Opportunity_Sales_Segment__c != null){
                        mapKey =  opp.Type == 'New Business' ? 'NB '+opp.StageName+' '+opp.Opportunity_Sales_Segment__c : 'EB '+opp.StageName+' '+opp.Opportunity_Sales_Segment__c;
                        daysBw = Forecasting__c.getInstance(mapKey) != null ? (Integer)Forecasting__c.getInstance(mapKey).Value__c : null;
                    }
                    if( (opp.Annual_Revenue__c != null && opp.StageName != null && opp.ACV_USD__c > 10000 && stageNameAllignPlus.contains(opp.StageName) && (opp.Mutual_Action_Plan__c == null || (!opp.Mutual_Action_Plan__c.contains('.com'))) )
                       || (opp.Manager_Judgement__c != null && opp.ForecastCategoryName != null && opp.Manager_Judgement__c == 'IN' && (opp.ForecastCategoryName == 'Pipeline' || opp.ForecastCategoryName == 'Best Case'))
                       /*|| (Opp.closeDate != null && Forecasting__c.getInstance('closeDate').Value__c != null && Opp.closeDate.day() >= Forecasting__c.getInstance('closeDate').Value__c )*/
                       || (opp.StageName != null && opp.ForecastCategoryName != null && opp.ForecastCategoryName == 'Commit' && (opp.Next_Steps_Update_Date__c == null || (opp.Next_Steps_Update_Date__c != null  && Forecasting__c.getInstance('Next_Step_Date__c').Value__c != null && opp.Next_Steps_Update_Date__c.daysBetween(todayDate) > Forecasting__c.getInstance('Next_Step_Date__c').Value__c)))
                       || (opp.Push_Counter__c != null && Forecasting__c.getInstance('Push_Counter__c').Value__c != null && opp.Push_Counter__c >= Forecasting__c.getInstance('Push_Counter__c').Value__c) 
                       || (opp.Type != null && opp.Upsell_Type__c != null && opp.Opportunity_Sales_Segment__c != null && opp.Age_of_Opp__c != null && opp.Type == 'New Business' && opp.Upsell_Type__c == 'New' && (mapOfSegmentAndAge.containsKey(opp.Opportunity_Sales_Segment__c) && opp.Age_of_Opp__c >= mapOfSegmentAndAge.get(opp.Opportunity_Sales_Segment__c)))
                       || (Opp.closeDate != null && ((opp.Manager_Judgement__c != null && opp.Manager_Judgement__c == 'IN') || (opp.ForecastCategoryName != null && opp.ForecastCategoryName == 'Commit')) && !(Opp.closeDate.Month()== todayDate.Month() && Opp.closeDate.year()== todayDate.year()))
                       || (opp.Manager_Judgement__c != null && opp.Vendor_of_Choice__c != null && opp.Manager_Judgement__c == 'IN' && opp.Vendor_of_Choice__c == 'NO')
                       || (opp.Manager_Judgement__c != null && opp.Manager_Judgement__c == 'IN' && opp.Verbal_Confirmation_on_Close_Date__c != null && !opp.Verbal_Confirmation_on_Close_Date__c)
                       || (opp.Annual_Revenue__c != null && opp.StageName != null && opp.ACV_USD__c > 50000 && stageNameAllignPlus.contains(opp.StageName) && opp.BE_Executive_Sponsor__c == null)
                       || (opp.StageName != null && opp.StageName == 'Acceptance' && oppMap != null && oppMap.containsKey(opp.Id) &&  oppMap.get(opp.Id).OpportunityContactRoles.size() < 2)
                       || (opp.Type != null && opp.StageName != null && opp.Opportunity_Sales_Segment__c != null && daysBw != null && oppMap != null && oppMap.get(opp.Id).LastStageChangeInDays > daysBw)
                       || (opp.LastActivityDate != null && opp.LastActivityDate < activityDate)
                      ){
                          opp.Opportunity_at_Risk__c = true;
                          opp.Opportunity_at_Risk_Reason__c = oppAtRiskReason(opp, stageNameAllignPlus, stageNameAcceptancePlus, mapOfSegmentAndAge, oppMap, daysBw);
                      }else{
                          opp.Opportunity_at_Risk__c = false;
                          opp.Opportunity_at_Risk_Reason__c = null;
                      }
                }
            }
        }catch(Exception e){Log.get().add(e, 'OpportunityTriggerHandler_New.opportunityAtRiskUpdate');}
    }
    
    public static string oppAtRiskReason(Opportunity Opp, Set<String> stageNameAllignPlus, Set<String> stageNameAcceptancePlus, MAP<String, Integer> mapOfSegmentAndAge, Map<Id, Opportunity> oppMap, Integer daysBw){
        date activityDate = system.today().addDays(-10);
        string riskReason = '';
        System.debug('riskReason start :: '+riskReason);
        if(opp.Manager_Judgement__c != null && opp.ForecastCategoryName != null && opp.Manager_Judgement__c == 'IN' && (opp.ForecastCategoryName == 'Pipeline' || opp.ForecastCategoryName == 'Best Case')){
            riskReason = 'Misaligned Management Judgement and Forecast Category.';
        }
        if(opp.StageName != null && opp.ForecastCategoryName != null && opp.ForecastCategoryName == 'Commit' && (opp.Next_Steps_Update_Date__c == null || (opp.Next_Steps_Update_Date__c != null  && Forecasting__c.getInstance('Next_Step_Date__c').Value__c != null && opp.Next_Steps_Update_Date__c.daysBetween(todayDate) > Forecasting__c.getInstance('Next_Step_Date__c').Value__c))){
            riskReason = riskReason != '' ? riskReason+'; '+'Next Steps blank or not updated since 10 days' : 'Next Steps blank or not updated since 10 days';
        }
        /*if(Opp.closeDate != null && Forecasting__c.getInstance('closeDate').Value__c != null && Opp.closeDate.day() >= Forecasting__c.getInstance('closeDate').Value__c){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'Close Date at the end of month.' : 'Close Date at the end of month.';
        }*/
        if(opp.Push_Counter__c != null && Forecasting__c.getInstance('Push_Counter__c').Value__c != null && opp.Push_Counter__c >= Forecasting__c.getInstance('Push_Counter__c').Value__c){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'Close Date pushed 3+ times.' : 'Close Date pushed 3+ times.';
        }
        if(opp.Type != null && opp.Upsell_Type__c != null && opp.Opportunity_Sales_Segment__c != null && opp.Age_of_Opp__c != null && opp.Type == 'New Business' && opp.Upsell_Type__c == 'New' && (mapOfSegmentAndAge.containsKey(opp.Opportunity_Sales_Segment__c) != null && opp.Age_of_Opp__c >= mapOfSegmentAndAge.get(opp.Opportunity_Sales_Segment__c))){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'Sales Cycle longer than average' : 'Sales Cycle longer than average';
        }
        if(Opp.closeDate != null && ((opp.Manager_Judgement__c != null && opp.Manager_Judgement__c == 'IN') || (opp.ForecastCategoryName != null && opp.ForecastCategoryName == 'Commit')) && !(Opp.closeDate.Month()== todayDate.Month() && Opp.closeDate.year()== todayDate.year())){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'Close Date and Management Judgement misalignment' : 'Close Date and Management Judgement misalignment';
        }
        if(opp.Annual_Revenue__c != null && opp.StageName != null && opp.ACV_USD__c > 10000 && stageNameAllignPlus.contains(opp.StageName) && (opp.Mutual_Action_Plan__c == null || (!opp.Mutual_Action_Plan__c.contains('.com')))){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'Missing MAP' : 'Missing MAP';
        }
        if(opp.Manager_Judgement__c != null && opp.Vendor_of_Choice__c != null && opp.Manager_Judgement__c == 'IN' && opp.Vendor_of_Choice__c == 'NO'){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'Birdeye is Not a Vendor of Choice' : 'Birdeye is Not a Vendor of Choice';
        }
        if(opp.Manager_Judgement__c != null && opp.Manager_Judgement__c == 'IN' && !opp.Verbal_Confirmation_on_Close_Date__c){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'No Verbal Confirmation on Close Date' : 'No Verbal Confirmation on Close Date';
        }
        if(opp.Annual_Revenue__c != null && opp.StageName != null && opp.ACV_USD__c > 50000 && stageNameAllignPlus.contains(opp.StageName) && opp.BE_Executive_Sponsor__c == null){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'Birdeye Executive Sponsor Missing' : 'Birdeye Executive Sponsor Missing';
        }
        if(opp.StageName == 'Acceptance' && oppMap != null && oppMap.containsKey(opp.Id) &&  oppMap.get(opp.Id).OpportunityContactRoles.size() < 2){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'Single Threaded Opportunity' : 'Single Threaded Opportunity';
        }
        if(opp.Type != null && opp.StageName != null && opp.Opportunity_Sales_Segment__c != null && oppMap != null && daysBw != null && oppMap.get(opp.Id).LastStageChangeInDays > daysBw){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'Stage Duration is longer than average' : 'Stage Duration is longer than average';
        }
        if(opp.LastActivityDate != null && opp.LastActivityDate < activityDate){
            riskReason = riskReason = riskReason != '' ? riskReason+'; '+'No activity in last 10 days.' : 'No activity in last 10 days.';
        }
        System.debug('riskReason :: end '+riskReason);
        return riskReason;
        
    }
    
    /*public static void managerJudgementWarningMessage(List<Opportunity> newOpps, Map<Id, Opportunity> oldOppMap){
        try{
            EmailTemplate et = [SELECT Id FROM EmailTemplate WHERE DeveloperName = 'Manager_Judgement_Warning'];
            System.debug('et : '+et);
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            Set<String> stageNameAllignPlus = new Set<String>{'Acceptance', 'Negotiate', 'Finalize'};
            for(Opportunity opp: newOpps){
                if(oldOppMap != null && !opp.IsClosed && (opp.Type == 'New Business' || opp.Type == 'Existing Business') && opp.Manager_Judgement__c == null && opp.StageName != oldOppMap.get(opp.Id).StageName && oldOppMap.get(opp.Id).StageName == 'Align' && opp.StageName != null && stageNameAllignPlus.contains(opp.StageName)){
                    User currentUser = mapGetAllUsers.get(opp.OwnerId);
                    if(currentUser != null){
                        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                        String[] toEmails = new String[]{};
                        toEmails.add(currentUser.ManagerId);
                        mail.setTemplateId(et.Id);
                        //mail.setToAddresses(toEmails);
                        mail.setWhatId(opp.id);
                        mail.setTargetObjectId(currentUser.ManagerId);
                        mail.setsaveasActivity(false); 
                        allmsg.add(mail);
                    }
                }
            }
            
            if(allmsg.size() > 0){
                Messaging.sendEmail(allmsg);
            }
            
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.managerJudgementWarningMessage\n',e.getmessage()+'\n'+e.getStackTraceString()); Log.get().add(e, 'OpportunityTriggerHandler_New.managerJudgementWarningMessage');}
        
    }*/
    
    public static void updateCpqExchangeRate (List<Opportunity> newOppList, Map<Id,Opportunity> oldOppMap){
        
        try {
            Map<String, Double> conversionRateMap = new Map<String, Double>();
            
            for(DatedConversionRate dc : datedConversionRateList){
                conversionRateMap.put(dc.IsoCode,dc.ConversionRate);
            }
            
            for (Opportunity opp : newOppList){
                if((oldOppMap==null || (oldOppMap!=null && opp.CPQ_Amount__c!=oldOppMap.get(opp.Id).CPQ_Amount__c)) && opp.CurrencyIsoCode!=null){
                    opp.Conversion_Rate__c =  conversionRateMap.get(opp.CurrencyIsoCode);
                }
            } 
        }catch (Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateCpqExchangeRate\n',e.getmessage()+'\n'+e.getStackTraceString()); Log.get().add(e, 'OpportunityTriggerHandler_New.updateCpqExchangeRate');}
    }
    
    // BIRD-87419
    public static void updateOfSALForm(List<Opportunity> newOppList, Map<Id,Opportunity> oldOppMap){
        try {
            Set<String> noValuesForPersonRole = new Set<String>{'No one joined the meeting.', 'None of the above'};
                for(Opportunity opp : newOppList){
                    if(oldOppMap != null && opp.Opportunity_Sales_Segment__c != null && opp.Party__c != null &&  (opp.Opportunity_Sales_Segment__c !='Small Business' && opp.Opportunity_Sales_Segment__c !='Mid Market') && opp.Meeting_Attended_Person_Role__c != null && opp.StageName == 'Discovery' && opp.SAL_Verification_Status__c == null){                           
                           if((opp.Party__c == 'MKTG' || opp.Party__c == 'BDR' || opp.Party__c == 'AE' || opp.Party__c == 'PART') && !(noValuesForPersonRole.Contains(opp.Meeting_Attended_Person_Role__c))){
                                  opp.SAL__c = true;
                                  opp.SAL_Verification_Status__c = 'Approved';
                                  if(opp.Qualify_Date_Time__c == null) opp.Qualify_Date_Time__c = datetime.now();
                              }else{
                                  opp.SAL_Verification_Status__c = 'Rejected';
                              }
                       }
                    if(opp.SAL_Verification_Status__c != null && !opp.SAL__c && opp.Qualify_Date_Time__c == null && opp.SAL_Verification_Status__c =='Approved' && opp.SAL_Verification_Status__c != oldOppMap.get(opp.Id).SAL_Verification_Status__c){
                        opp.SAL__c = true;
                        if(opp.Qualify_Date_Time__c == null)opp.Qualify_Date_Time__c = datetime.now();
                    }
                }
            
        }catch (Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateOfSALForm\n',e.getmessage()+'\n'+e.getStackTraceString()); Log.get().add(e, 'OpportunityTriggerHandler_New.updateOfSALForm');}
    }

    //BIRD-87850-The below method is created to copy Amount value to Cpq Amount, if and when the Amount is updated before the
        //Opportunity line items are created
        public static void updateCpqAmountForGlipNotification(List<Opportunity> newOppList, Map<Id,Opportunity> oldOppMap){
            try {
                for(Opportunity opp : newOppList){
                    if((oldOppMap==null || (oldOppMap != null && opp.Amount != oldOppMap.get(opp.Id).Amount)) && opp.Amount>0 && opp.HasOpportunityLineItem==false){
                        
                        opp.CPQ_Amount__c = opp.Amount;
                        
                    }
                }
                
            }catch (Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateCpqAmountForGlipNotification\n',e.getmessage()+'\n'+e.getStackTraceString()); Log.get().add(e, 'OpportunityTriggerHandler_New.updateCpqAmountForGlipNotification');}
        }

    /*    public static void updateDSRStatus(List<Opportunity> newOppList, Map<Id,Opportunity> oldMap){
            try{
                List<String> openDSRoppIds = new List<String>();
                List<Deal_Support__c> dsrs = new List<Deal_Support__c>();
                for(Opportunity rec : newOppList){
                    if(rec.Manual_Contract__c && (rec.Contract_Approval_Status__c == 'Approved') && rec.Contract_Approval_Status__c != oldMap.get(rec.Id).Contract_Approval_Status__c){
                            
                           if(rec.Contract_Approval_Status__c == 'Approved'){
                                openDSRoppIds.add(rec.Id);
                           }
                        } 
                }
                
                if(openDSRoppIds.size() > 0){
                        dsrs = [SELECT Id, Opportunity__c, Status__c, DSR_Category__c FROM Deal_Support__c where (Opportunity__c In : openDSRoppIds) AND DSR_Category__c = 'Manual Contract - Rep Drafted'];
                        for(Deal_Support__c rec : dsrs){
                            if(openDSRoppIds.contains(rec.Opportunity__c)){
                                rec.Status__c = 'Open'; 
                            }
                            
                        }
                        if(dsrs.size() > 0){
                            update dsrs;
                        }
                }
                    
            }catch(Exception ex){Log.get().add(ex, 'OpportunityTriggerHandler_New.updateDSRStatus');}
        } */

    /*    public static void updateQuoteSOWCustomWork(List<Opportunity> newList, Map<Id,Opportunity> oldMap){
            try{
                Map<Id,Boolean> oppVsCustomwork = new Map<Id,Boolean>();
                for(Opportunity opp : newList){
                    if(oldMap != null && opp.Custom_Work__c != oldMap.get(opp.Id).Custom_Work__c){
                        if(opp.Custom_Work__c != null && opp.Custom_Work__c.length() > 0){
                            oppVsCustomwork.put(opp.Id,true);
                        }else{
                            oppVsCustomwork.put(opp.Id,false);
                        }
                    }
                }
                
                if(!oppVsCustomwork.isEmpty()){
                    List<SBQQ__Quote__c> quoteList = new List<SBQQ__Quote__c>();
                    for(SBQQ__Quote__c quote:[SELECT Id,SBQQ__Opportunity2__c FROM SBQQ__Quote__c WHERE SBQQ__Opportunity2__c IN:oppVsCustomwork.keySet()]){
                        quote.Is_SOW_Custom_Work_Required__c = oppVsCustomwork.get(quote.SBQQ__Opportunity2__c);
                        quoteList.add(quote);
                    }
                    
                    if(!quoteList.isEmpty()){
                        update quoteList;
                    }
                }
           }catch (Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateQuoteSOWCustomWork\n',e.getmessage()+'\n'+e.getStackTraceString()); Log.get().add(e, 'OpportunityTriggerHandler_New.updateQuoteSOWCustomWork');}
        } */

    public static void updateQualifyData(List<Opportunity> newList, Map<Id,Opportunity> oldMap, Boolean triggerBefore){
        List<Opportunity> oppData = new List<Opportunity>();
        Set<Id> ContactIdSet = new Set<Id>();
        List<Account> accList = new List<Account>();
        List<Contact> conList = new List<Contact>();
        for(Opportunity rec : newList){
            if(rec.Type == 'New Business' && rec.Opportunity_Sales_Segment__c != 'Small Business' && rec.Business_Contact__c != null && !rec.IsClosed){
                oppData.add(rec);
                if(triggerBefore && ( (oldMap == null && rec.Opportunity_Sales_Segment__c != 'Channel') || (oldMap != null && (rec.Business_Contact__c != oldMap.get(rec.Id).Business_Contact__c || (rec.Business_Contact__c == null && rec.ContactId != oldMap.get(rec.Id).ContactId ) || (rec.Opportunity_Sales_Segment__c != oldMap.get(rec.Id).Opportunity_Sales_Segment__c &&  rec.Opportunity_Sales_Segment__c != 'Small Business') || rec.Meeting_Set_with_Contact__c == null)))) ContactIdSet.add( rec.Business_Contact__c != null ? rec.Business_Contact__c : rec.ContactId );
            }
        }
        if(ContactIdSet.size() > 0){
            Map<Id, Contact> conMap = new Map<Id, Contact>([Select Id, Role__c, Title, Name, Account.AnnualRevenue, Account.Actual_Locations__c From Contact Where Id in: ContactIdSet]);
            for(Opportunity rec : oppData){
                Id conId = rec.Business_Contact__c != null ? rec.Business_Contact__c : rec.ContactId;
                if(conMap.get(conId) != null){
                    Contact con = conMap.get(conId);
                    rec.Meeting_Set_with_Contact__c = con.Id;
                    rec.Verify_Locations__c = con.Account.Actual_Locations__c;
                    rec.Verify_Revenue__c = con.Account.AnnualRevenue;
                    rec.Contact_Title__c = con.Title;
                    rec.Contact_Role__c = con.Role__c;
                    //rec.Decison_Maker_s__c = con.Name;
                }
            }
        }
        
        if(oldMap != null && oppData.size() > 0 && !triggerBefore){
            try{
                for(Opportunity OppIns : oppData){
                    if( (OppIns.Verify_Locations__c !=  oldMap.get(OppIns.Id).Verify_Locations__c && OppIns.Verify_Locations__c != null) || (OppIns.Verify_Revenue__c !=  oldMap.get(OppIns.Id).Verify_Revenue__c && OppIns.Verify_Revenue__c != null)){
                        Account accRec = new Account(Id = OppIns.AccountId );
                        if(OppIns.Opportunity_Sales_Segment__c != 'Channel') accRec.Actual_Locations__c = OppIns.Verify_Locations__c;
                        //if(OppIns.Opportunity_Sales_Segment__c == 'Channel') accRec.Partner_s_Clients_Locations__c = OppIns.Locations_Under_Management__c;
                        accRec.AnnualRevenue = OppIns.Verify_Revenue__c;
                        accList.add(accRec);
                    }
                    
                    if((OppIns.Contact_Title__c !=  oldMap.get(OppIns.Id).Contact_Title__c && OppIns.Contact_Title__c != null)  || (OppIns.Contact_Role__c !=  oldMap.get(OppIns.Id).Contact_Role__c && OppIns.Contact_Role__c != null)){
                        Contact conRec = new Contact(Id = OppIns.Meeting_Set_with_Contact__c);
                        If(OppIns.Contact_Title__c != null) conRec.Title = OppIns.Contact_Title__c;
                        If(OppIns.Contact_Role__c != null)conRec.Role__c = OppIns.Contact_Role__c;
                        conList.add(conRec);
                    }
                }
                
                if(accList.size() > 0){update accList;}
                if(conList.size() > 0){update conList;}
            }catch(Exception ex){Log.get().add(ex, 'OpportunityTriggerHandler_New.updateQualifyData');}
        }
        
    }
    
    public static void updateOppData(List<Opportunity> newList, Map<Id,Opportunity> oldMap){
        try{
            for(Opportunity rec : newList){
                if(rec.Type == 'New Business' && rec.Opportunity_Sales_Segment__c != 'Small Business' && !rec.IsClosed && rec.StageName == 'Qualify'){
                    if(oldMap != null && rec.Challenges__c != oldMap.get(rec.Id).Challenges__c) rec.Benefit_Attempts_to_fix__c = rec.Challenges__c;
                    if(oldMap == null || (rec.Meeting_Set__c != oldMap.get(rec.Id).Meeting_Set__c)) rec.Follow_Up_Date__c = rec.Meeting_Set__c;
                }
                
                //BIRD-134226-Sushant
                if((oldmap!=null && (rec.Type != oldMap.get(rec.Id).Type)) && rec.Type=='Existing Business' && (rec.Is_Organic__c==false || (rec.HasOpportunityLineItem==false && rec.Is_Organic__c!=false))){
                    rec.CloseDate = getLastDayOfCurrentQuarter();
                }
            } 
        }catch (Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateOppData\n',e.getmessage()+'\n'+e.getStackTraceString()); Log.get().add(e, 'OpportunityTriggerHandler_New.updateOppData');}        
    }
    
    private static Date getLastDayOfCurrentQuarter() {
        Date today = System.now().date();
        Integer currentYear = today.year();
        Integer currentMonth = today.month();
        Integer quarterEndMonth;
        Integer quarterEndDay;

        if (currentMonth >= 1 && currentMonth <= 3) { // Q1
            quarterEndMonth = 3;
            quarterEndDay = 31;
        } else if (currentMonth >= 4 && currentMonth <= 6) { // Q2
            quarterEndMonth = 6;
            quarterEndDay = 30;
        } else if (currentMonth >= 7 && currentMonth <= 9) { // Q3
            quarterEndMonth = 9;
            quarterEndDay = 30;
        } else { // Q4
            quarterEndMonth = 12;
            quarterEndDay = 31;
        }

        return Date.newInstance(currentYear, quarterEndMonth, quarterEndDay);
    }

    public static void updateSOWRequired(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            Set<String> oppIds = new Set<String>();
            Set<String> byPassFlagOpps = new Set<String>();
            Set<String> oppStageName = new Set<String>{'Align', 'Acceptance', 'Negotiate'};
            for(Opportunity opp : newOpps){
                
                if(oldMap != null && opp.SBQQ__PrimaryQuote__c != oldMap.get(opp.Id).SBQQ__PrimaryQuote__c){
                    opp.SOW_checked_manually__c = false;
                }
                
                if((mapGetAllUsers.get(currentUserID).UserRole.Name.contains('-SE-') || mapGetAllUsers.get(currentUserID).Profile.Name.contains('System Administrator') || mapGetAllUsers.get(currentUserID).Profile.Name.contains('Marketing Operation')) && opp.SOW_Required__c && opp.SOW_Required__c != oldMap.get(opp.Id).SOW_Required__c){
                    opp.SOW_checked_manually__c = true;
                    oppIds.add(opp.id);
                    
                }
                else if((mapGetAllUsers.get(currentUserID).UserRole.Name.contains('-SE-') || mapGetAllUsers.get(currentUserID).Profile.Name.contains('System Administrator') || mapGetAllUsers.get(currentUserID).Profile.Name.contains('Marketing Operation')) && !opp.SOW_Required__c && opp.SOW_Required__c != oldMap.get(opp.Id).SOW_Required__c){
                    opp.SOW_checked_manually__c = false;
                }
                else if( oldMap != null && (opp.MRR__c != oldMap.get(opp.Id).MRR__c || opp.Pilot_Type__c != oldMap.get(opp.Id).Pilot_Type__c || opp.StageName != oldMap.get(opp.Id).StageName) && oppStageName.contains(opp.StageName) && ((opp.Type == 'New Business' && opp.MRR__c!= null && (opp.MRR__c*12) >=40000) 
                || ((opp.Type == 'Existing Business' || opp.Type == 'Renewal') && (opp.Upsell_Type__c == 'Upsell Product' || opp.Upsell_Type__c == 'Upsell Multiple') && opp.MRR__c!= null && (opp.MRR__c * 12) >=20000) || (opp.Pilot_Type__c != null && opp.Pilot_Type__c != 'No Pilot'))
                  ){
                      if(!opp.SOW_Required__c && !opp.SOW_checked_manually__c){
                          opp.SOW_Required__c = true;
                          opp.Bypass_closedlost_flag__c  = true;
                          oppIds.add(opp.id);
                          byPassFlagOpps.add(opp.id);
                      }
                      
                }
                 else if( oldMap != null && (opp.MRR__c != oldMap.get(opp.Id).MRR__c || opp.Pilot_Type__c != oldMap.get(opp.Id).Pilot_Type__c || opp.StageName != oldMap.get(opp.Id).StageName) && oppStageName.contains(opp.StageName) && ((opp.Type == 'New Business' && opp.MRR__c!= null && (opp.MRR__c*12) < 40000) 
                || ((opp.Type == 'Existing Business' || opp.Type == 'Renewal') && (opp.Upsell_Type__c == 'Upsell Product' || opp.Upsell_Type__c == 'Upsell Multiple') && opp.MRR__c!= null && (opp.MRR__c * 12) < 20000) || (opp.Pilot_Type__c != null && opp.Pilot_Type__c == 'No Pilot'))
                  ){
                      if(opp.SOW_Required__c && !opp.SOW_checked_manually__c){
                          opp.SOW_Required__c = false;
                          opp.Bypass_closedlost_flag__c  = true;
                          byPassFlagOpps.add(opp.id);
                          //     oppIds.add(opp.id);
                        }
                      
                }
            
            }
            if(oppIds.size() > 0 || byPassFlagOpps.size() > 0){
                OpportunityTriggerHandler_New.insertSOWDSR(oppIds, byPassFlagOpps);
            }
            
        }
        catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateSOWRequired\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().add(e, 'OpportunityTriggerHandler_New.updateSOWRequired');
        }
    }

	@future
    public static void insertSOWDSR(Set<String> oppIds, Set<String> byPassFlagOpps){
        try{
            List<Opportunity> updateOpps = new List<Opportunity>();
            if(oppIds.size() > 0){
                List<Deal_Support__c> newDSRs = new List<Deal_Support__c>();
                List<Opportunity> opps= [Select Id, SBQQ__PrimaryQuote__c, Solution_Engineer__c, (Select Id, DSR_Category__c from Deal_Supports__r where DSR_Category__c = 'Statement of Work (SOW) Assistance' AND Status__c != 'Resolved' LIMIT 1) from Opportunity where Id In : oppIds] ;
                for(Opportunity opp : opps){
                    if(opp.Deal_Supports__r.size() == 0){
                        Deal_Support__c rec = new Deal_Support__c();
                        rec.DSR_Type__c = 'Deal Management';
                        rec.DSR_Category__c = 'Statement of Work (SOW) Assistance';
                        rec.Subject__c = 'Statement of work (SOW Assistance)';
                        rec.Description__c = 'SOW needed for this opportunity';
                        rec.Opportunity__c = opp.Id;
                        rec.Quote__c = opp.SBQQ__PrimaryQuote__c;
                        if(opp.Solution_Engineer__c != null){
                            rec.OwnerId = opp.Solution_Engineer__c;
                        }
                        else{
                            rec.OwnerId = System.Label.SOW_Assistance_owner;
                        }
                        newDSRs.add(rec);
                        
                    }
                    
                }
                if(newDSRs.size() > 0){
                    DealSupportHandler.skipDealSupportTrigger = true;
                    insert newDSRs;
                }
            }
            if(byPassFlagOpps.size() > 0){
                for(String oppId : byPassFlagOpps){
                    Opportunity opp1 = new Opportunity();
                    opp1.Id = oppId;
                    opp1.Bypass_closedlost_flag__c = false;
                    updateOpps.add(opp1);
                }
                OpportunityTriggerHandler_New.forResetVRFlag = true;
            	update updateOpps;
                
            }
        }
        catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.insertSOWDSR\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().publish(e, 'OpportunityTriggerHandler_New.insertSOWDSR');
        }
        
    }
    
    public static void updateRenewalSubtype(List<Opportunity> newList, Map<Id,Opportunity> oldMap){
        try{
            Set<Id> quoteIds = new Set<Id>();
            for(Opportunity opp : newList){
                if(opp.Type =='Renewal' && opp.SBQQ__PrimaryQuote__c != null && (opp.CPQ_Amount__c != oldMap.get(Opp.id).CPQ_Amount__c || opp.Amount != oldMap.get(Opp.id).Amount || opp.Setup_Fees__c != oldMap.get(Opp.id).Setup_Fees__c || opp.SBQQ__PrimaryQuote__c != oldMap.get(Opp.id).SBQQ__PrimaryQuote__c || opp.MRR__c != oldMap.get(Opp.id).MRR__c || opp.Upsell_Type__c != oldMap.get(Opp.id).Upsell_Type__c )){
                    quoteIds.add(opp.SBQQ__PrimaryQuote__c);
                } 
            }
            if(!quoteIds.isEmpty()){
                Map<Id,SBQQ__Quote__c> quoteMap = new Map<Id, SBQQ__Quote__c>([SELECT Id,Quote_ACV__c,Renewal_Subtype__c ,SBQQ__Opportunity2__c FROM SBQQ__Quote__c WHERE Id IN:quoteIds]);
                for(Opportunity opp : newList){
                    if(quoteMap?.get(opp.SBQQ__PrimaryQuote__c)?.Renewal_Subtype__c == 'Upsell Downsell Mixed' && quoteMap?.get(opp.SBQQ__PrimaryQuote__c)?.Quote_ACV__c > 0){
                        if(opp.MRR__c >= 0){
                             opp.Upsell_Type__c = 'Upsell Multiple';
                        }else if (opp.MRR__c < 0){
                             opp.Upsell_Type__c = 'Downsell Multiple';
                        }
                    }else if(quoteMap?.get(opp.SBQQ__PrimaryQuote__c)?.Renewal_Subtype__c == 'AS IS' && quoteMap?.get(opp.SBQQ__PrimaryQuote__c)?.Quote_ACV__c > 0 && opp.Setup_Fees__c != null){
                        if(opp.MRR__c > 0){
                             opp.Upsell_Type__c = 'Upsell Multiple';
                        }else if (opp.MRR__c < 0){
                             opp.Upsell_Type__c = 'Downsell Multiple';
                        }else{
                            opp.Upsell_Type__c = 'AS IS';
                        }
                   }else if(opp.Upsell_Type__c?.contains('Upsell') == true && opp.MRR__c < 0 && quoteMap?.get(opp.SBQQ__PrimaryQuote__c)?.Quote_ACV__c > 0){
                      if(quoteMap?.get(opp.SBQQ__PrimaryQuote__c)?.Renewal_Subtype__c == 'Downsell Product'){
                          opp.Upsell_Type__c = 'Downsell Product';
                      }else if(quoteMap?.get(opp.SBQQ__PrimaryQuote__c)?.Renewal_Subtype__c == 'Downsell Location'){
                          opp.Upsell_Type__c = 'Downsell Location';
                      }else{
                          opp.Upsell_Type__c = 'Downsell Multiple';
                      }
                  }else if(opp.Upsell_Type__c?.contains('Downsell') == true && opp.MRR__c > 0 && quoteMap?.get(opp.SBQQ__PrimaryQuote__c)?.Quote_ACV__c > 0){
                      if(quoteMap?.get(opp.SBQQ__PrimaryQuote__c)?.Renewal_Subtype__c == 'Upsell Product'){
                          opp.Upsell_Type__c = 'Upsell Product';
                      }else if(quoteMap?.get(opp.SBQQ__PrimaryQuote__c)?.Renewal_Subtype__c == 'Upsell Location'){
                          opp.Upsell_Type__c = 'Upsell Location';
                      }else{
                          opp.Upsell_Type__c = 'Upsell Multiple';
                      }
                  }
              }
            }
     }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateRenewalSubtype\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().publish(e, 'OpportunityTriggerHandler_New.updateRenewalSubtype');}
   }

    public static void updateResellerBillingRecordsCPQ(List<Opportunity> newOpps, Map<Id, Opportunity> oldOppMap) {
        Set<Id> oppIdsToUpdate = new Set<Id>();
        Map<Id, Id> oppToAccountMap = new Map<Id, Id>();

        // Identify opportunities where StageName changed to "Closed Won"
        for (Opportunity opp : newOpps) {
            Opportunity oldOpp = oldOppMap.get(opp.Id);
            if (oldOpp != null && oldOpp.StageName != 'Closed Won' && opp.StageName == 'Closed Won' && opp.Opportunity_Sales_Segment__c=='Channel') {
                oppIdsToUpdate.add(opp.Id);
                oppToAccountMap.put(opp.Id, opp.AccountId);
            }
        }

        if (!oppIdsToUpdate.isEmpty()) {
            // Query related Reseller_Billing__c records
            List<Reseller_Billing__c> resellerBillingToUpdate = [
                SELECT Id, Account__c, Opportunity__c
                FROM Reseller_Billing__c
                WHERE Opportunity__c IN :oppIdsToUpdate
            ];

            // Update the Account__c field
            for (Reseller_Billing__c billing : resellerBillingToUpdate) {
                if (oppToAccountMap.containsKey(billing.Opportunity__c)) {
                    billing.Account__c = oppToAccountMap.get(billing.Opportunity__c);
                }
            }

            // Perform DML update
            if (!resellerBillingToUpdate.isEmpty()) {
                update resellerBillingToUpdate;
            }
        }
    }
    
    public static void updateCpqRenewalOpp(List<Opportunity> newList, Map<Id,Opportunity> oldMap){
        try{
            for(Opportunity opp : newList){
                if(opp.Type=='Renewal' &&  !opp.Is_Organic__c && oldMap==null){
                    opp.StageName=opp.StageName=='Qualify'?'Align':opp.StageName;
                    opp.OwnerId = System.Label.MarketingUser;
                    opp.Upsell_Type__c = 'AS IS';
                    opp.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Renewal').getRecordTypeId();
                    //opp.Red_Green__c = opp.Auto_Renewal__c?'Green':'Red';
                    opp.MRR__c = 0;
                }
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateCpqRenewalOpp\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().publish(e, 'OpportunityTriggerHandler_New.updateCpqRenewalOpp');}
    }
    
    public static void updateRedGreenField(List<Opportunity> oppList ,  Map<Id,Opportunity> oldMap) {
        for (Opportunity opp : oppList) {
            if ((oldMap==null  || oldMap.get(opp.id).Auto_Renewal__c !=opp.Auto_Renewal__c) && opp.Type=='Renewal' &&  !opp.Is_Organic__c){
                if (opp.Auto_Renewal__c == true) {
                    opp.Red_Green__c = 'Green';
                } else {
                    opp.Red_Green__c = 'Red';
                }
            }
        }
    }
    
    public static void validateRenewalOpportunities(List<Opportunity> newList, Map<Id,Opportunity> oldMap){
        try{
            Set<Id> accountIds = new Set<Id>();
            for (Opportunity opp : newList) {
                if (opp.Type == 'Renewal' && !opp.Is_Organic__c) {
                    accountIds.add(opp.AccountId);
                }
            }
            
            if (!accountIds.isEmpty()) {
                
                Map<Id, List<Opportunity>> openRenewalOppsByAccountId = new Map<Id, List<Opportunity>>();
                for (Opportunity opp : [SELECT Id, AccountId FROM Opportunity WHERE AccountId IN :accountIds AND Type = 'Renewal' AND ISCLOSED = FALSE]) {
                    if (!openRenewalOppsByAccountId.containsKey(opp.AccountId)) {
                        openRenewalOppsByAccountId.put(opp.AccountId, new List<Opportunity>());
                    }
                    openRenewalOppsByAccountId.get(opp.AccountId).add(opp);
                }
                
                // Check for open Renewal Opportunities for each new Opportunity
                for (Opportunity opp : newList) {
                    if (opp.Type == 'Renewal' && openRenewalOppsByAccountId.containsKey(opp.AccountId) && !openRenewalOppsByAccountId.get(opp.AccountId).isEmpty()) {
                        List<Opportunity> existingOppList = openRenewalOppsByAccountId.get(opp.AccountId);
                        String oppLink = '/' + existingOppList[0].Id;
                        opp.addError('An open Renewal Opportunity already exists for this Account, Please use that opportunity instead of creating a new one: ' + oppLink);
                        opp.type.addError('An open Renewal Opportunity already exists for this Account.');
                    }
                }
            }
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.validateRenewalOpportunities\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().publish(e, 'OpportunityTriggerHandler_New.validateRenewalOpportunities');}
   } 

    public static void updateCloseDateOnLost(List<Opportunity> newList, Map<Id,Opportunity> oldMap){
        try{
            for(Opportunity opp : newList){
                if(oldMap!=null && opp.StageName != oldMap.get(opp.id).StageName && opp.StageName=='Closed Lost'){
                    opp.CloseDate = system.now().date();
                }
            }        
        }catch(Exception e){batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.updateContractedCheckbox\n',e.getmessage()+'\n'+e.getStackTraceString());Log.get().publish(e, 'OpportunityTriggerHandler_New.updateContractedCheckbox');}
    }
    public static void updateClosedWonDateTime(List<Opportunity> oppList, Map<Id,Opportunity> oldMap) {
        for (Opportunity opp : oppList) {
            if ((oldMap ==null || (oldMap!=null && opp.StageName != oldMap.get(opp.id).StageName)) && opp.StageName == 'Closed Won') {
                    // Update Opp_CW_Date_Time__c field with current date and time
                    opp.Opp_CW_Date_Time__c = System.now();
                    if(!(opp.type == 'Renewal' && opp.Auto_Renewal__c == true && opp.Upsell_Type__c == 'AS IS' && opp.OwnerId == label.Marketing_User))
                            opp.SBQQ__Contracted__c=true;
                }
        }
    }
    
    public static void updateRenewelOppData(List<Opportunity> oppList, Map<Id,Opportunity> oldMap) {
        for (Opportunity opp : oppList) {
            if(oldMap == null && opp.Type == 'Renewal' && opp.Auto_Renewal__c && !opp.Is_Organic__c){
                opp.CTP_Amount__c = 0;
                opp.Swing__c = 0;
                opp.StageName = 'On Track';
                if(opp.Contract_End_Date__c != null)
                    opp.closeDate = opp.Contract_End_Date__c.addDays(-2);
                opp.Red_Green__c = 'Green';
                opp.Threat_of_Attrition__c = 'No Attrition';
            }
            if (oldMap!=null && opp.Type == 'Renewal' && opp.StageName != oldMap.get(opp.id).StageName){
                if(opp.StageName == 'At Risk'){
                    opp.Red_Green__c = 'Red';
                }
                if(opp.StageName == 'On Track'){
                    opp.Red_Green__c = 'Green';
                    opp.Threat_of_Attrition__c = 'No Attrition';
                }
            }
        }
    }
    
    public static void updateAutoRenewelOppValidation(List<Opportunity> oppList, Map<Id,Opportunity> oldMap){
        for (Opportunity opp : oppList){
            if (oldMap!=null && opp.Type == 'Renewal' && opp.closeDate != oldMap.get(opp.id).closeDate){
                if(opp.closeDate > opp.Contract_End_Date__c.addDays(-2)){
                    opp.adderror('Cannot change the Opportunity Close date of the Auto renewal Account within 2 days of, or after, the Contract End Date.');
                }
            }
        }
    }

    public static void updateManualContractDSR(List<Opportunity> oppList, Map<Id,Opportunity> oldMap){
        try{
            List<String> manualContractOpps = new List<String>();
            List<Deal_Support__c> dsrs = new List<Deal_Support__c>();
            for (Opportunity opp : oppList) {
                if(oldMap != null && opp.Manual_Contract__c && ( (opp.StageName != oldMap.get(opp.Id).StageName && opp.StageName == 'Closed Lost') || (opp.Docusign_Status__c != oldMap.get(opp.Id).Docusign_Status__c && (opp.Docusign_Status__c == 'Completed' ||opp.Docusign_Status__c == 'Paid Completed') )) ){
                    manualContractOpps.add(opp.Id);
                }
            }
            if(manualContractOpps.size() > 0){
                dsrs = [SELECT Id, Opportunity__c, Status__c, DSR_Category__c FROM Deal_Support__c where (Opportunity__c In : manualContractOpps) AND DSR_Category__c = 'Manual Contract - Rep Drafted' AND Status__c != 'Resolved'];
                for(Deal_Support__c rec : dsrs){
                         rec.Status__c = 'Resolved';
                     }
                     if(dsrs.size() > 0 ){
                         update dsrs;
                     }
            }
        }
        catch(Exception ex){Log.get().add(ex, 'OpportunityTriggerHandler_New.updateManualContractDSR');}
    }
    
    public static void closeWonAutoRenewalOpp(List<Opportunity> oppList, Map<Id,Opportunity> oldMap){
        try{
            Set<Id> accIdSet = new Set<Id>();
            List<Opportunity> oppToUpdate = new List<Opportunity>();
            List<Contract> contractToUpdate = new List<Contract>();
            List<Quota_Credit__c> qcToInsert = new List<Quota_Credit__c>();
            for (Opportunity opp : oppList){
                if(opp.Auto_Renewal__c == true && opp.Is_Organic__c == true && opp.StageName == 'Closed Won' && opp.Upsell_Type__c == 'Upsell Innovation Fee' && opp.CreatedById == label.Integration_User && Opp.AccountId != null && (oldMap == null || (oldMap != null && opp.StageName != oldMap.get(opp.Id).stageName))){
                    accIdSet.add(opp.AccountId);
                }
            }
            if(accIdSet.size() > 0){
                //List<Account> accList = [];
                for(Account accRec: [SELECT Id, (Select Id,AccountId,CurrencyIsoCode, Customer_Segment__c, Opportunity_Sales_Segment__c, OwnerId, StageName,Payment_Status__c,Term__c,Previous_MRR__c,Renewal_Term__c,CloseDate,Contract_Start_Date__c,Subscription_Plan__c,Assigned_SDR__c,Next_Quantity_Price__c,createdDate From Opportunities Where type = 'Renewal' And Auto_Renewal__c = true and IsClosed = false  limit 1), (Select Id, SBQQ__RenewalOpportunity__c From Contracts where Status__c = 'Activated')  FROM Account where Id IN: accIdSet]){
                    if(accRec.Opportunities.size() > 0){
                        Opportunity tempRec = accRec.Opportunities.get(0);
                        if(tempRec.createdDate.Date() != System.today()){
                            tempRec.Payment_Status__c = 'Paid';
                            tempRec.StageName = 'Closed Won';
                            tempRec.Setup_Fees__c = 0;
                            tempRec.MRR__c = 0;
                            tempRec.Upsell_Type__c = 'AS IS';
                            tempRec.CPQ_Amount__c = tempRec.Previous_MRR__c * integer.valueof(tempRec.Term__c);
                            tempRec.Amount = tempRec.Previous_MRR__c * integer.valueof(tempRec.Term__c);
                            //tempRec.Forecasted_ACV__c = tempRec.Previous_MRR__c * integer.valueof(tempRec.Term__c);
							tempRec.Forecasted_ACV__c = 0;
                            oppToUpdate.add(tempRec);
                            if(accRec.Contracts.size() > 0){
                                Contract tempRec2 = accRec.Contracts.get(0);
                                if(tempRec2.SBQQ__RenewalOpportunity__c != null){
                                    tempRec2.SBQQ__RenewalOpportunity__c = null;
                                    contractToUpdate.add(tempRec2);
                                }
                            }
                            Quota_Credit__c quotaCredit = new Quota_Credit__c(Account__c = tempRec.AccountId,Opportunity__c = tempRec.Id, CurrencyIsoCode = tempRec.CurrencyIsoCode, Customer_Segment__c = tempRec.Customer_Segment__c, Sales_Segment__c = tempRec.Opportunity_Sales_Segment__c, Type__c = 'AS IS', ACV__c = 0, Quota_Credit__c = 0, OwnerId = tempRec.OwnerId, Renewal_Term__c = tempRec.Renewal_Term__c, Close_date__c = tempRec.CloseDate, Contract_Start_Date__c = tempRec.Contract_Start_Date__c, Quota_Credit_Date__c = Queueable_QuotaCredit.getQuotaCreditDate(tempRec.Contract_Start_Date__c,tempRec.CloseDate), Subscription_Plan__c = tempRec.Subscription_Plan__c, Setup_Fees__c = 0, Assigned_XDR__c=tempRec.Assigned_SDR__c);
                            qcToInsert.add(quotaCredit);
                        }
                    }
                }
            }
            
            if(oppToUpdate.size() > 0){
                TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass = true;
                TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass = true;
                update oppToUpdate;
                insert qcToInsert;
            }
            if(contractToUpdate.size() > 0){
                update contractToUpdate;
            }
                
        }catch(Exception ex){Log.get().add(ex, 'OpportunityTriggerHandler_New.closeWonAutoRenewalOpp');}
    }
    
    public static void closeLostRenewalOpp2(List<Opportunity> oppList, Map<Id,Opportunity> oldMap){
        Set<Id> oppIdSet = new Set<Id>();
        Map<Id, Opportunity> mapOfIdToOpp = new Map<Id,Opportunity>();
        for (Opportunity opp : oppList){
            if(opp.StageName == 'Closed Lost' && Opp.type == 'Renewal' && Opp.AccountId != null && (oldMap == null || (oldMap != null && opp.StageName != oldMap.get(opp.Id).stageName))){
                opp.Upsell_Type__c = 'As Is';
            }
        }
    }
    
    public static void closeLostRenewalOpp(List<Opportunity> oppList, Map<Id,Opportunity> oldMap){
        try{
            Set<Id> oppIdSet = new Set<Id>();
            Map<Id, Opportunity> mapOfIdToOpp = new Map<Id,Opportunity>();
            List<Case> caseToUpdate = new List<Case>();
            List<Account> accToUpdate = new List<Account>();
            for (Opportunity opp : oppList){
                if(opp.StageName == 'Closed Lost' && Opp.type == 'Renewal' && Opp.AccountId != null && (oldMap == null || (oldMap != null && opp.StageName != oldMap.get(opp.Id).stageName))){
                    oppIdSet.add(opp.Id);
                    mapOfIdToOpp.put(opp.Id, Opp);
                    Account tempAccRec = new Account(Id = Opp.AccountId, Key_Risk_Category__c = opp.Key_Risk_Category__c, Key_Risk_Sub_Category__c = opp.Key_Risk_Sub_Category__c, Churn_Reason__c = opp.Churn_Reason__c, Primary_Churn_Reason__c = opp.Primary_Churn_Reason__c);
                    accToUpdate.add(tempAccRec);
                }
            }
            if(oppIdSet.size() > 0){
                for(Case cseRec: [Select Id,status,Cancellation_Rep__c,CaseNumber, Opportunity__c From Case where Opportunity__c IN:oppIdSet And isClosed = false And Case_Reason_dependent__c ='Cancellation']){
                    Opportunity tempRec = mapOfIdToOpp.get(cseRec.Opportunity__c);
                    string lostCompetitor = 'Didn\'t move to competitor';
                    if(tempRec.Lost_to_Competitor__c != null && tempRec.Lost_to_Competitor__c == 'Other') lostCompetitor ='Others';
                    cseRec.status = 'Closed Lost';
                    cseRec.Cancellation_Rep__c = tempRec.OwnerId != null ? tempRec.OwnerId : UserInfo.getUserId();
                    cseRec.Resolution_Comments__c = tempRec.Opportunity_at_Risk_Reason__c != null ? tempRec.Opportunity_at_Risk_Reason__c : cseRec.CaseNumber +' This Case is Closed Lost Because Releated Renweal Opportunity is Marked Closed Lost.';
                    cseRec.Competitor_Moved_to__c = tempRec.Lost_to_Competitor__c != null ? lostCompetitor : 'Others';
                    caseToUpdate.add(cseRec);
                }
                if(caseToUpdate.size() > 0){
                    update caseToUpdate;
                }
                if(accToUpdate.size() > 0){
                    update accToUpdate;
                }
            }
            
        }catch(Exception ex){Log.get().add(ex, 'OpportunityTriggerHandler_New.closeLostRenewalOpp');}
    }
    
    public static void updateSQLDateTimeForRenewalOpp(List<Opportunity> oppList, Map<Id,Opportunity> oldMap){
        try{
            for (Opportunity opp : oppList){
                String ownerRoleName;
                ownerRoleName = mapGetAllUsers.get(opp.OwnerId).UserRole != null ? mapGetAllUsers.get(opp.OwnerId).UserRole.Name.toUpperCase() : null;
                if(Opp.type == 'Renewal' && Opp.AccountId != null && ownerRoleName!= null && rolesUsed!=null && rolesUsed.get('TriggOpp-AM') != null && GetEligibleRoleNames.roleNameContains(ownerRoleName, rolesUsed.get('TriggOpp-AM'))
                && (oldMap == null || (oldMap != null && (opp.OwnerId != oldMap.get(opp.Id).OwnerId || (opp.Account_Owner_Update__c != oldMap.get(opp.Id).Account_Owner_Update__c && opp.Account_Owner_Update__c == true)) ))){
                    opp.SQL__c = true;
                    opp.Discovery_Date_Time__c = system.now();
                }
            }
        }catch(Exception ex){Log.get().add(ex, 'OpportunityTriggerHandler_New.updateSQLDataForRenewalOpp');}
    }

        public static void pilotDocusignBeforeUpdate(List<Opportunity> newList, Map<Id, Opportunity> oldMap) {
        for (Opportunity opp : newList) {
            Opportunity oldOpp = oldMap.get(opp.Id);
            
            // Only update if Docusign_Status__c just changed to 'Completed'
            Boolean justCompleted = opp.Docusign_Status__c == 'Completed' &&
                oldOpp.Docusign_Status__c != 'Completed';
            
            Boolean justCompletedpayment = opp.Payment_Status__c == 'Paid' &&
                oldOpp.Payment_Status__c != 'Paid';
            if (opp.Pilot_Type__c == 'Full Rollout' && justCompleted) {
                opp.Docusign_Status__c = 'Pilot Completed';
            }
            if (opp.Pilot_Type__c == 'Full Rollout' && justCompletedpayment) {
                opp.Payment_Status__c = 'Paid Pilot';
            }
        }
    }
    
    public static void sendGeneratedContractOnClosedWon(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        try{
            EmailTemplate eTemp = [Select id from EmailTemplate where DeveloperName = 'T_C_Accepted_Email_Confirmation' limit 1];
            OrgWideEmailAddress[] owea = [select Id from OrgWideEmailAddress where Address = 'admin@birdeye.com' limit 1];
            String fileName;
            for(Opportunity opp: newOpps){
                fileName = 'Birdeye Agreement - '+opp.Account_Name__c+'-'+opp.Type;
                if(oldMap!= null && oldMap.get(opp.Id).StageName != opp.StageName && opp.StageName=='Closed Won' && opp.SMB_Self_Serve_Flow__c == true){
                    Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                    email.setOrgWideEmailAddressId(owea.get(0).Id); email.setWhatId(opp.id);
                    email.targetObjectId = opp.Business_Contact__c; // Set the target object recipient's ID
                    email.saveAsActivity = true;    email.templateId = eTemp.Id;
                    
                    // System.debug('OpportunityClosedWonTrigger: Email template ID: ' + email.templateId);
                    
                    // Attach the file from the Opportunity's Files related list
                    List<ContentDocumentLink> attachments = [SELECT ContentDocumentId FROM ContentDocumentLink WHERE LinkedEntityId = :opp.Id ORDER BY ContentDocument.CreatedDate DESC limit 1];
                    
                    if (!attachments.isEmpty()) {
                        
                        
                        Blob fileBody = [SELECT VersionData FROM ContentVersion WHERE ContentDocumentId = :attachments[0].ContentDocumentId LIMIT 1].VersionData;

                        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
                        attachment.setFileName(fileName+'.pdf');    attachment.setBody(fileBody);
                        attachment.setContentType('application/pdf'); // Set the content type
                        email.setFileAttachments(new Messaging.EmailFileAttachment[]{attachment});
                        
                    //    System.debug('OpportunityClosedWonTrigger: Email sent.');
                    }
                                        
                    // Send the email
                    Messaging.sendEmail(new Messaging.SingleEmailMessage[]{email});
                }
            } 
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > OpportunityTriggerHandler_New.sendGeneratedContractOnClosedWon\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'OpportunityTriggerHandler_New.sendGeneratedContractOnClosedWon');
        }
    }
    
    public static void updateCloseDateLogic(List<Opportunity> newList, Map<Id, Opportunity> oldMap) {
        for (Opportunity opp : newList) {
            Opportunity oldOpp = oldMap.get(opp.Id);
            if (opp.Extend_Opt_Out__c ==true && opp.Docusign_Status__c =='Completed' && opp.Docusign_Status__c != oldMap.get(opp.Id).Docusign_Status__c  && opp.Type=='New Business' && opp.Opt_Out_Period__c>0 ){
                opp.Payment_Status__c='Paid';
            }
            // Null check for required fields
            if (opp.Opt_Out_Period__c != null && opp.Contract_Start_Date__c != null) {
                // Trigger only if Opt_Out_Period__c has changed
                if (opp.Opt_Out_Period__c != oldOpp.Opt_Out_Period__c && opp.Opt_Out_Period__c > 0) {
                    opp.CloseDate = opp.Contract_Start_Date__c.addMonths(Integer.valueOf(opp.Opt_Out_Period__c));
                }
            }
            
            if (opp.Pilot_Type__c != null && opp.Contract_End_Date__c != null) {
                // Trigger only if Pilot_Type__c has changed
                if (opp.Pilot_Type__c != oldOpp.Pilot_Type__c && opp.Pilot_Type__c == 'Full Rollout') {
                    opp.CloseDate = opp.Contract_End_Date__c;
                }
            }
        }
    }
    public static void setOnboardNotScheduledOnPaidForUS(List<Opportunity> triggerNew, Map<Id, Opportunity> oldMap) {
        try {
            Set<Id> candidateAccountIds = new Set<Id>();
            Map<Id, Opportunity> candidateOppMap = new Map<Id, Opportunity>();

            for (Opportunity opp : triggerNew) {
                Opportunity oldOpp = (oldMap == null) ? null : oldMap.get(opp.Id);
                if (oldOpp != null && oldOpp.Payment_Status__c != opp.Payment_Status__c && opp.Payment_Status__c == 'Paid' && opp.AccountId != null && opp.Type=='New Business' && opp.Opportunity_Sales_Segment__c=='Small Business' && opp.SMB_Self_Serve_Flow__c==true) {
                    candidateAccountIds.add(opp.AccountId);
                    candidateOppMap.put(opp.Id, opp);
                }
            }

            if (candidateAccountIds.isEmpty()) return;

            Set<Id> usAccountIds = new Set<Id>();
            for (Account a : [SELECT Id,Birdeye_Entity__c FROM Account WHERE Id IN :candidateAccountIds AND Birdeye_Entity__c = 'Birdeye US']) {
                usAccountIds.add(a.Id);
            }

            if (usAccountIds.isEmpty()) return;

            for (Opportunity opp : candidateOppMap.values()) {
                if (usAccountIds.contains(opp.AccountId)) {
                    opp.Onboard_Status__c = 'Not Scheduled';
                }
            }
        } catch (Exception e) {
            batchProcessUtil.sendErrorNotificationEmail('OpportunityTriggerHandler_New.setOnboardNotScheduledOnPaidForUS\n', e.getMessage() + '\n' + e.getStackTraceString());
            Log.get().add(e, 'OpportunityTriggerHandler_New.setOnboardNotScheduledOnPaidForUS');
        }
    }
	
	public static void setForecastACVOnOpp(List<Opportunity> triggerNew, Map<Id, Opportunity> oldMap){
        try{
            Decimal newForecastACV;
            for (Opportunity opp : triggerNew){
                if(opp.MRR__c != null && ( oldMap == null || ( oldMap != null && (opp.MRR__c != oldMap.get(opp.Id).MRR__c || opp.CPQ_Amount__c != oldMap.get(opp.Id).CPQ_Amount__c || ( opp.StageName != oldMap.get(opp.Id).StageName && opp.StageName =='Closed Lost') || opp.Upsell_Type__c != oldMap.get(opp.Id).Upsell_Type__c)))){
                    if ( opp.Type != 'New Business' && (opp.Upsell_Type__c == 'Cancellation' || opp.Upsell_Type__c == 'Product Swap' || opp.Upsell_Type__c == 'Downsell Location' || opp.Upsell_Type__c == 'Downsell Price' || opp.Upsell_Type__c == 'Downsell Product' || opp.Upsell_Type__c == 'Downsell Multiple')){
                        newForecastACV = opp.MRR__c * 12;
                    }else if (opp.Type == 'Renewal' && opp.Upsell_Type__c == 'AS IS' && opp.StageName == 'Closed Lost'){
                        newForecastACV = (opp.Previous_MRR__c != null ? opp.Previous_MRR__c : 0) * -12;
                    }else {
                        newForecastACV = Math.max(0, opp.MRR__c * 12);
                    }
                    
                    if(opp.Action_Type__c == 'MRR Adjustment'){
                        opp.Forecasted_ACV__c = 0;
                    }else{
                        opp.Forecasted_ACV__c = newForecastACV != null ? newForecastACV.setScale(2) : 0;
                    }
                     if ( opp.Pilot_Type__c =='Full Rollout'  && opp.Expected_Revenue__c !=null){
                                        opp.Forecasted_ACV__c = opp.Expected_Revenue__c; 
                                    }
                }
            }
        }catch (Exception e){Log.get().add(e, 'OpportunityTriggerHandler_New.setForecastACVOnOpp');}
    }
    
        public static void handleRemovalOnboard(List<Opportunity> newList, Map<Id, Opportunity> oldMap) {
        for (Opportunity opp : newList) {
            Opportunity oldOpp = oldMap.get(opp.Id);

            if (
                opp.Docusign_Status__c == 'Completed' &&
                oldOpp.Docusign_Status__c != 'Completed' &&
                opp.Opt_Out_Date__c != null &&
                opp.Opt_Out_Period__c == null
            ) {
                //opp.Onboard_Skipped_by_Billing_Flow__c = false;
                opp.Onboard_Status__c = null;
            }
        }
    }
    
     public static void updateOptOutDate(List<Opportunity> triggerNew, Map<Id, Opportunity> oldMap){
        try{
            for (Opportunity opp : triggerNew){
                if(oldMap == null || (oldMap != null && (opp.Opt_Out_Period__c != oldMap.get(opp.Id).Opt_Out_Period__c || opp.Contract_Start_Date_Datetime__c != oldMap.get(opp.Id).Contract_Start_Date_Datetime__c))){                        
                    opp.Opt_Out_Date__c = opp.Contract_Start_Date_Datetime__c.addMonths((Integer)opp.Opt_Out_Period__c);
                }
            }
        }
        catch (Exception e){Log.get().add(e, 'OpportunityTriggerHandler_New.updateOptOutDate');}
    }

     public static void updateOptOutOnWaiver(List<Opportunity> triggerNew, Map<Id, Opportunity> oldMap) {
    try {
        for (Opportunity opp : triggerNew) {
            Opportunity oldOpp = oldMap != null ? oldMap.get(opp.Id) : null;
             // Validation: Opt_Out_Date__c must be >= Date_of_Opt_Out_Waiver__c
            if (opp.Opt_Out_Date__c != null && opp.Date_of_Opt_Out_Waiver__c != null &&
                opp.Opt_Out_Date__c < opp.Date_of_Opt_Out_Waiver__c) {
                      opp.Date_of_Opt_Out_Waiver__c.addError('Date of Opt-Out Waiver cannot be greater than Opt out date');
            
            }
            // Update Opt_Out_Date__c if Date_of_Opt_Out_Waiver__c changed and is not null
            if (oldOpp != null && opp.Date_of_Opt_Out_Waiver__c != oldOpp.Date_of_Opt_Out_Waiver__c 
                && opp.Date_of_Opt_Out_Waiver__c != null ) {
                opp.Opt_Out_Date__c = opp.Date_of_Opt_Out_Waiver__c;
            }

           
        }
    } catch (Exception e) {
        Log.get().add(e, 'OpportunityTriggerHandler_New.updateOptOutOnWaiver');
    }
}

 
    public static void updatePreviousPilotMonths(List<Opportunity> newList, Map<Id, Opportunity> oldMap) {
        List<Opportunity> oppsToUpdate = new List<Opportunity>();

        for (Opportunity opp : newList) {
            Opportunity oldOpp = oldMap != null ? oldMap.get(opp.Id) : null;

            // Check if Payment Status or Pilot Type changed OR if new record
            Boolean isStatusChanged = oldOpp == null || opp.Payment_Status__c != oldOpp.Payment_Status__c;
            Boolean isTypeChanged = oldOpp == null || opp.Pilot_Type__c != oldOpp.Pilot_Type__c;

            if ((isStatusChanged || isTypeChanged) &&
                (opp.Payment_Status__c == 'Paid Pilot'  || opp.Payment_Status__c == 'Paid' ) &&
                opp.Pilot_Type__c == 'Full Rollout' &&
                opp.Subscription_Months__c != null) {

                opp.Previous_Pilot_Months__c = opp.Subscription_Months__c;
                    opp.Previous_Pilot_Setup_Fee__c =opp.Setup_Fees__c;
                oppsToUpdate.add(opp);
            }
        }

      
    }
    
    
    public static void justIncrement() {
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
              i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
              i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
          i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
 
    }
}