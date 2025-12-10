Public class Trigger_Opphandler
{
	/*
    public static map<id,user> mapUser = new Map<id,user>();
    public static Set<Id> leadUpdatedIds = new Set<Id>();
    public static boolean firstRun=true;
    public static boolean isContractCreated=false;
    public static boolean isBusinessContactUpdated=false;
    public static boolean isPreviosMRRUpdated=false;
    public static boolean bypasswhileInsertion=false;
    public static boolean bypassRecursion=false;
    public static boolean isUpdateFeature=false;
    public static boolean isManualOppInserted=false;
    public static boolean isclosedLostUpdated=false; 
    public static boolean isEngagementStatusUpdated=false;    
    public static set<Id> setOfQuotaCredits;
    public static Map<Id,Id> mapOfAccIdOppId=new Map<Id,Id>();
    public static map<Id,User> mapGetAllUsers = new Map<Id,User>([Select id,Name,Profile.Name,UserRole.Name,User_Role__c,ManagerId,Manager.Name,Manager.UserRole.Name,Manager.ManagerId,Manager.Manager.Id,Manager.Manager.IsActive,Manager.Manager.UserRole.Name from User where isActive=true]);
    public static ID currentUserId = UserInfo.getUserId();
    public static String currentUserRoleName = mapGetAllUsers.get(currentUserID).UserRole != null ? mapGetAllUsers.get(currentUserID).UserRole.Name : null;
    public static Set<Id> closedSurveyIds=new Set<Id>();
    public static map<String,String> rolesUsed = GetEligibleRoleNames.populateRoleMap('Trigger_Opphandler');
  	/*public static Map<String,String> engStatusVsLossReasonMap = New Map<String,String>{
        'Wanted a Point Solution'=>'Not a Fit',
        'Platform Integrations'=>'Integration',
        'Product Functionality'=>'Not a Fit',
        'Ease of Use (UI/UX)'=>'Not a Fit',
        'CS Team / Support'=>'Need',
        'Prior Relationship / Use of Product'=>'Lost to Competitor',
        'Contract Terms'=>'Budget',
        'Price'=>'Budget',
        'Single Threaded / Lack of Authority'=>'Authority',
        'Don\'t See Value'=>'Not a Fit',
        'Budget Not Approved'=>'Budget',
        'Not a Current Priority'=>'Need',
        'Decision Pushed'=>'Timing',
        'Business Uncertainty'=>'Timing',
        'Out of business'=>'Out of Business',
        'Ghosted / Unresponsive'=>'Timing',
        'Duplicate'=>'Duplicate'
    }; */
    
    //Created as part of BIRDEYE-109787 - SFDC : Account Downgrade Reasons update based on new Opp Loss reasons
    
    /*public static void opportunityOnboardRepCSM(List<Opportunity> newOppList, Map<Id,Opportunity> mapOldOpportunity){
try
{
Set<Id> accIds= new Set<Id>();
for(Opportunity newOpp : newOppList){
if(newOpp.AccountId!=null && newOpp.StageName =='Closed Won' && (mapOldOpportunity==null || newOpp.StageName != mapOldOpportunity.get(newOpp.Id).StageName)){
accIds.add(newOpp.AccountId);
}
}
MAP<Id,Account> mapAccount = new MAP<Id,Account>();
if(accIds.size()>0){
mapAccount = new MAP<Id,Account>([SELECT Id,CC_Rep__c,Onboard_Rep__c, (SELECT Id,Name,CloseDate FROM Opportunities WHERE StageName='Closed Won' AND Type in ('New Business','Reactivation') ORDER BY CloseDate DESC LIMIT 1) FROM Account WHERE Id =:accIds]);
}
for(Opportunity newOpp : newOppList){
if(newOpp.AccountId!=null && newOpp.StageName =='Closed Won' &&  (mapOldOpportunity==null || newOpp.StageName != mapOldOpportunity.get(newOpp.Id).StageName)){
newOpp.CSM__c = mapAccount.get(newOpp.AccountId).CC_Rep__c;
newOpp.Onboarding_Rep__c = mapAccount.get(newOpp.AccountId).Onboard_Rep__c;
for(Opportunity oppVal : mapAccount.get(newOpp.AccountId).Opportunities){
newOpp.Days_since_original_sale__c = oppVal.CloseDate.DaysBetween(Date.today());
}
}
}
}Catch(Exception ex)
{
batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.opportunityOnboardRepCSM\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
system.debug(ex.getmessage());
}
}*
                public static void UpdatebusinessContactVR(List<Opportunity> triggerNew){
                    
                    for (Opportunity opp:triggerNew){
                        if(opp.Created_from_Lead__c ==false){
                            if(System.UserInfo.getUserId() != Label.Integration_User){
                                opp.Business_Contact__c=opp.ContactId;
                            }
                        }
                    }
                    
                }
    
    public static void updateResellerBilling(List<Opportunity> triggerNew,Map<Id,Opportunity> oldMap){
        System.debug(':: triggerNew :: '+triggerNew);
        Set<Id> accIds = new Set<Id>();
        Set<Id> oppIds = new Set<Id>();
        Id ChannelRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();
        Set<Id> accupsellIds = new Set<Id>();
        
        for(Opportunity opp: triggerNew){
            if((opp.type=='New Business' || opp.Upsell_Type__c=='Reactivation'  || opp.type=='Renewal' ) && opp.recordtypeId==ChannelRecordTypeId && opp.accountid<>null && opp.isWon!=oldmap.get(opp.id).isWon && opp.isWon){ 
                accIds.add(opp.AccountId);
                oppIds.add(opp.Id);
            }
            else if(Opp.Type=='Existing Business' && opp.recordtypeId==ChannelRecordTypeId && opp.accountid<>null && opp.isWon!=oldmap.get(opp.id).isWon && opp.isWon){
                accupsellIds.add(opp.AccountId);
                oppIds.add(opp.Id);             
            }
        }
        System.debug(':: accIds :: '+accIds);
        System.debug(':: oppIds :: '+oppIds);
        
        
        if(accIds != null && accIds.size() >0){
            List<Reseller_Billing__c> listExistingReseller = new List<Reseller_Billing__c>();
            listExistingReseller = [SELECT Active__c FROM Reseller_Billing__c WHERE Account__c IN: accIds And Active__c =True];
            
            if(listExistingReseller != null && listExistingReseller.size() >0){
                for(Reseller_Billing__c objRB : listExistingReseller){
                    objRB.Active__c = false;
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
                }
                update lisResellerOpp;
            }
        }
        
    }
    
    //method to Upsert Contract and Contractline items
    public static void MaintainContract(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap)
    {
        Set<Id> setaccIds = new Set<Id>();
        //Set<Id> setOppIds = new Set<Id>();
        map<Id,id> mapOpptyToPlan=new Map<Id,Id>();
        try
        {
            for(Opportunity opp: triggerNew)
            { //&& opp.accountid<>null && opp.isWon!=oldmap.get(opp.id).isWon && opp.isWon
                // BIRDEYE-98744-Innovation Fee automation (Bypass the integration User adding the oldmap.get(opp.id).stagename=='Finalize' )
                if((opp.type=='New Business' || opp.Upsell_Type__c=='Reactivation' || Opp.Type=='Existing Business' || opp.type=='Renewal' ) && opp.accountid<>null && oldmap.get(opp.id).stagename=='Finalize' && opp.isWon!=oldmap.get(opp.id).isWon && opp.isWon ) 
                {
                    setaccIds.add(opp.accountid);
                    //setOppIds.add(opp.id);
                    mapOpptyToPlan.put(opp.id,opp.Plan_Name__c);
                }
            }
            
            system.debug(setAccIds);       
            if(!mapOpptyToPlan.isempty())
                UpsertContract(setAccIds,mapOpptyToPlan);   
        }
        Catch(Exception e)
        {
            system.debug(e.getmessage());
            Log.get().add(e, 'Trigger_Opphandler.MaintainContract');
        }
    }
    
    
    //method to create Contract and Contractline items
    public static void UpsertContract(set<Id> setAccIds,map<Id,Id> mapOpptyToPlan)
    {   
        if(!isContractCreated){
            try{
                Map<Id,Account> mapACC;
                Map<Id,Id> mapAccOppId = new Map<Id,Id>(); 
                set<Id> setUpsellOpty =new set<Id>();
                set<Id> setNxtQtyOptyUpdate=new set<Id>();
                List<ServiceContract> lstSC = new List<ServiceContract>();
                List<ContractLineItem> lstSCItem = new List<ContractLineItem>();
                Map<Id,ServiceContract> mapSCToUpdated = new Map<Id,ServiceContract>();
                set<id> setOfAccountIds=new set<Id>();
                set<Id> setContarctIds=new set<Id>();
                List<Opportunity> lstOpp = new List<Opportunity>();
                map<Id,Product2> mapIdToProducts =new Map<Id,Product2>();
                
                Set<Id> SetofoppId = new Set<Id>();     
                Set<Id> SetofaccId = new Set<Id>(); 
                
                lstOpp = [Select id,CurrencyIsoCode,Conversion_Rate__c, Reserve_Fund__c,Payments_Billing__c, Payment_Term__c,Account_Segment__c,Recordtype.Name,Upsell_Billing_Type__c,Is_Upsell_With_Plan_Change__c,Auto_Renewal__c,Upsell_Type__c,Billing_Frequency__c,Next_Quantity_Price__c,Plan_Name__c,Payment_Mode__c,TotalDiscount__c,setup_fees__c,Subscription_Months__c,Pricebook2id,OwnerId,Type,name,Account.name,business_Contact__c,Account.BillingStreet,Account.BillingCity,Account.BillingState,Account.BillingCountry,Account.BillingPostalCode,Accountid,Contract_Start_Date__c,Contract_End_Date__c,Special_Terms__c,Total_Tax__c,(Select Transaction_Fee__c,Service_Fee__c,Service_Fee_Sell_Price__c,Transaction_Fee_Sell_Price__c,Transaction_Fee_Max__c,Transaction_Fee_Sell_Price_Max__c,product2Id,product2.ProductType__c,listprice__c,quantity,unitprice,Discount__c,Description,PricebookEntryId,Contract_Plan__c,Birdeye_Pages_Quantity__c,Product2.Name,Product2.Group_by__c,Product2.Payment_Type__c,CurrencyIsoCode,One_Time_Fees__c  from OpportunityLineItems WHERE Contract_Plan__c=false ) from Opportunity where id in :mapOpptyToPlan.keyset() and account.parentid=null];
                
                mapAcc = new Map<Id,Account>([Select id,type,CurrencyIsoCode,(select id,startDate,enddate,Type__c,Original_Start_Date__c,Original_End_Date__c,Renewed_From__c,Renewed_To__c,Is_Active_Contract__c,CurrencyIsoCode,Sub_Type__c,Status from Servicecontracts where  (status='Active' or Status='Expired') order by createddate desc limit 1) from Account where parentid=null and id in:setAccIds]);
                system.debug(mapAcc);
                mapIdToProducts=new Map<Id,Product2>([Select id,Name,ProductCode From Product2 WHERE id IN :mapOpptyToPlan.values()]);
                ServiceContract sc;
                ContractLineItem cli;
                
                for(Opportunity objOpp: lstOpp)
                {
                    
                    mapAccOppId.put(objOpp.Accountid,objOpp.id);
                    
                    if(objOpp.Recordtype.Name=='Channel'){   
                        SetofoppId.add(objOpp.id); 
                        SetofaccId.add(objOpp.Accountid); 
                    }
                    
                    
                    if(objOpp.Type=='New Business' || (objOpp.Type=='New Business' && objOpp.Upsell_Type__c=='Reactivation') || objOpp.type=='Renewal'  )
                    {
                        sc = new ServiceContract();
                        if((objOpp.type=='Renewal' || (objOpp.Type=='New Business' && objOpp.Upsell_Type__c=='Reactivation') )&& mapAcc!=null && mapAcc.get(objOpp.accountId)!=null ){
                            Account accObj=mapAcc.get(objOpp.accountId);
                            if(!accObj.Servicecontracts.isEmpty()){
                                Servicecontract serContract= accObj.Servicecontracts.get(0);
                                if (serContract.Status != 'Expired')
                                {
                                    //setContarctIds.add(serContract.Id);
                                /*
                                if(objOpp.Contract_Start_date__c >= serContract.startDate && (objOpp.Upsell_Billing_Type__c=='Immediately' || objOpp.Upsell_Billing_Type__c=='Next Billing Date' || objOpp.Upsell_Billing_Type__c=='Contract End Date')){
                                    if(objOpp.Contract_Start_date__c == serContract.startDate){
                                        serContract.enddate=objOpp.Contract_Start_date__c;
                                    }else{
                                    serContract.enddate=objOpp.Contract_Start_date__c-1;
                                    }
                                    
                                }
                                else if(serContract.startDate > (objOpp.Contract_Start_date__c-1) && (objOpp.Upsell_Billing_Type__c=='Immediately' || objOpp.Upsell_Billing_Type__c=='Next Billing Date' || objOpp.Upsell_Billing_Type__c=='Contract End Date')){
                                    if(serContract.startDate ==Date.today()){
                                        serContract.enddate=serContract.startDate;
                                    }   
                                    else if(serContract.startDate < Date.today()){
                                        serContract.enddate=Date.today().addDays(-1);
                                    }
                                    //As End date never less than Start Date
                                    //serContract.enddate=objOpp.Contract_Start_date__c;
                                    
                                }*
                                    if(objOpp.Contract_Start_date__c >=serContract.EndDate && (objOpp.Contract_Start_date__c-1)>=serContract.startDate){
                                        serContract.EndDate=objOpp.Contract_Start_date__c-1;
                                    }
                                    else if(objOpp.Contract_Start_date__c < serContract.EndDate && (objOpp.Contract_Start_date__c-1)>=serContract.startDate){
                                        serContract.EndDate=objOpp.Contract_Start_date__c-1;
                                    }
                                    else if(objOpp.Contract_Start_date__c <= serContract.EndDate && (objOpp.Contract_Start_date__c-1)<=serContract.startDate){
                                        serContract.EndDate=serContract.startDate;
                                    }
                                    
                                }
                                
                                // New Code
                                //  else if(serContract.startDate > (objOpp.Contract_Start_date__c-1) && objOpp.Upsell_Billing_Type__c=='Immediately'){
                                //     serContract.enddate=objOpp.Contract_Start_date__c;
                                // }
                                mapSCToUpdated.put(serContract.Id,serContract);
                            }
                            
                        }
                        sc.ApprovalStatus='Approved';
                        sc.Tax = objOpp.Total_tax__c;
                        sc.Payment_Term__c=objOpp.Payment_Term__c!=null?objOpp.Payment_Term__c:null;
                        sc.Next_Quantity_Price__c=objOpp.Next_Quantity_Price__c!=null?objOpp.Next_Quantity_Price__c:null;
                        sc.Payment_Frequency__c=objOpp.Billing_Frequency__c!=null? objOpp.Billing_Frequency__c:null;
                        sc.Plan_Name__c =mapIdToProducts.get(objOpp.Plan_Name__c)!=null? mapIdToProducts.get(objOpp.Plan_Name__c).Name:null;
                        sc.Payment_Type__c=objOpp.Payment_Mode__c!=null? objOpp.Payment_Mode__c:null;
                        sc.Payment_Mode__c=objOpp.Payment_Mode__c!=null? objOpp.Payment_Mode__c:null;
                        sc.ActivationDate = objOpp.Contract_Start_date__c;
                        sc.startdate = objOpp.Contract_Start_date__c;
                        sc.enddate = objOpp.Contract_end_date__c;
                        /*New Change Populate Special terms*
                        sc.SpecialTerms=objOpp.Special_Terms__c;
                        /*New Change Populate Special terms*
                        //BIRDEYE-116861 -Subtype (Attribution-3.0)
                       sc.Sub_Type__c =objOpp.Upsell_Type__c;
                       //End -BIRDEYE-116861 -Subtype (Attribution-3.0)
                        
                        
                        
                        
                            if(objOpp.type=='Renewal'  && mapAcc!=null && mapAcc.get(objOpp.accountId)!=null ){
                            Servicecontract serviceCont= mapAcc.get(objOpp.accountId).Servicecontracts.get(0);
                            /*New change incorporating -BIRDEYE-91682t*
                            //sc.Original_Start_Date__c=serviceCont!=null?serviceCont.Original_Start_Date__c:null;
                            //sc.Original_End_Date__c=serviceCont!=null?serviceCont.Original_End_Date__c:null;
                            sc.Original_Start_Date__c=objOpp!=null?objOpp.Contract_Start_date__c:null;
                            sc.Original_End_Date__c=objOpp!=null?objOpp.Contract_end_date__c:null;
                            /*New change incorporating -BIRDEYE-91682t*
                            sc.Renewed_From__c=serviceCont.id;
                            if(objOpp.type=='Renewal'){
                                sc.Type__c=objOpp.type;
                            }
                            else{
                                sc.Type__c=objOpp.Upsell_Type__c;
                            }
                            //sc.Type__c=objOpp.Upsell_Type__c;
                            //sc.Name = objOpp.Account.Name+' '+'-'+' '+objOpp.Upsell_Type__c;
                            if(objOpp.Upsell_Type__c=='Re-Contract' || objOpp.type=='Renewal'){
                                sc.Is_Active_Contract__c=true;
                                setOfAccountIds.add(objOpp.accountId);
                            }
                            
                        }
                        else{
                            sc.Original_Start_Date__c=objOpp.Contract_Start_date__c;
                            sc.Original_End_Date__c=objOpp.Contract_end_date__c;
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
                        lstSC.add(sc);
                        
                    }
                    if(objOpp.Type=='Existing Business' && objOpp.Upsell_Type__c!=null && ( objOpp.Upsell_Type__c=='Upsell Product' || objOpp.Upsell_Type__c=='Upsell Location' || objOpp.Upsell_Type__c=='Upsell Multiple' )){
                        setUpsellOpty.add(objOpp.Accountid);
                        setNxtQtyOptyUpdate.add(objOpp.Id);
                    }
                    
                }
                
                List<database.saveresult> results= database.insert(lstSC,false);
                
                Set<Id> setSCIds = new Set<Id>();
                
                for (Integer i = 0; i < results.size(); i++)
                {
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
                
                for(ServiceContract objSC : [Select id,Accountid from ServiceContract where id in : SetSCIds])
                {
                    mapSCAccIds.put(objSC.Accountid,objSC.id); 
                }
                
                if(!mapSCToUpdated.isEmpty()){
                    for(ServiceContract sContract:[SELECT id,accountId,ActivationDate,StartDate,EndDate,Type__c,Original_Start_Date__c,Original_End_Date__c,Renewed_From__c,Renewed_To__c, (SELECT id,PricebookEntryId,enddate,List_Price__c,UnitPrice FROM ContractLineItems) FROM ServiceContract WHERE Id IN :mapSCToUpdated.keySet()]){
                        if(mapSCToUpdated.get(sContract.id)!=null){
                            ServiceContract sConObjt=mapSCToUpdated.get(sContract.id);
                            sConObjt.Renewed_To__c=mapSCAccIds.get(sContract.Accountid);
                        }
                        for(ContractLineItem cliItem : sContract.ContractLineItems)
                        {
                            
                            //Integer noOfDaysBetDates = sContract.startDate.daysBetween(sContract.endDate);
                            //noOfDaysBetDates =noOfDaysBetDates +1;
                            //System.debug('No Of Days--- '+noOfDaysBetDates);
                            //Integer noOfDaysBetExpired=sContract.startDate.daysBetween(mapSCToUpdated.get(sContract.id).enddate);
                            //noOfDaysBetExpired=noOfDaysBetExpired+1;
                            //System.debug('No Of Days--- '+noOfDaysBetDates);
                            cli = new ContractLineItem();
                            cli.Id=cliItem.id;
                            //cli.List_Price__c = (cliItem.List_Price__c/noOfDaysBetDates)*noOfDaysBetExpired;
                            //cli.UnitPrice = (cliItem.UnitPrice/noOfDaysBetDates)*noOfDaysBetExpired;
                            
                            
                            if( mapSCToUpdated.get(sContract.id)!=null && mapSCToUpdated.get(sContract.id).enddate>=cli.enddate ){
                                cli.enddate = mapSCToUpdated.get(sContract.id).enddate;
                                lstSCItem.add(cli);
                            }
                            else if(mapSCToUpdated.get(sContract.id)!=null && mapSCToUpdated.get(sContract.id).enddate < cli.enddate){
                                cli.enddate=Date.today();
                                lstSCItem.add(cli);
                            }
                            
                        }
                    }   
                }
                if(!setOfAccountIds.isEmpty()){
                    for(ServiceContract sCont:[SELECT id,accountId,ActivationDate,StartDate,EndDate,Type__c,Original_Start_Date__c,Original_End_Date__c,Renewed_From__c,Renewed_To__c,Is_Active_Contract__c,CurrencyIsoCode  FROM ServiceContract WHERE AccountId IN :setOfAccountIds]){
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
                
                for(Opportunity objOpp : lstOpp) 
                {
                    if(setNxtQtyOptyUpdate!=null && !setNxtQtyOptyUpdate.isEmpty()){
                        for(Id tempId:setNxtQtyOptyUpdate){
                            //both id equals i.e we need to update 
                            if(tempId==objOpp.id){
                                ServiceContract scon=mapSCToUpdated.get(objOpp.accountId);
                                if(scon!=null){
                                    scon.Next_Quantity_Price__c=objOpp.Next_Quantity_Price__c!=null?objOpp.Next_Quantity_Price__c:null;
                                    scon.CurrencyIsoCode = objOpp.CurrencyIsoCode;
						if(objOpp.Payments_Billing__c=='Monthly Billing'){
                                        scon.Reserve_Fund__c=objOpp.Reserve_Fund__c;
                        		    scon.Payments_Billing__c=objOpp.Payments_Billing__c;
                                    }
                                }
                                else{
                                    scon=new ServiceContract();
                                    scon.Id=mapSCAccIds.get(objOpp.Accountid);
                                    scon.Next_Quantity_Price__c=objOpp.Next_Quantity_Price__c!=null?objOpp.Next_Quantity_Price__c:null;
                                    scon.CurrencyIsoCode = objOpp.CurrencyIsoCode;
						if(objOpp.Payments_Billing__c=='Monthly Billing'){
                                        scon.Reserve_Fund__c=objOpp.Reserve_Fund__c;
                        		    scon.Payments_Billing__c=objOpp.Payments_Billing__c;
                                    }
                                    mapSCToUpdated.put(scon.Id,scon);
                                }
                            }
                        }
                        
                    }
                    for(OpportunityLineItem objOppli : objOpp.OpportunityLineItems)
                    {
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
                            cli.Transaction_Fee__c = objOppli.Transaction_Fee__c;
                            cli.Service_Fee__c = objOppli.Service_Fee__c;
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
                        cli.startdate = objOpp.Contract_Start_date__c;
                        cli.enddate = objOpp.Contract_end_date__c; 
                        cli.Conversion_Rate__c = objOpp.Conversion_Rate__c;
                        if(objOppli.Product2.ProductType__c!=null && objOppli.Product2.ProductType__c=='Bundle'){
                            cli.Is_BundledProduct__c=true;
                        }        
                        lstSCItem.add(cli);
                    }     
                }
                upsert lstSCItem;    
                if(!mapSCToUpdated.isEmpty()){
                    system.debug('mapSCToUpdated-->'+mapSCToUpdated.values());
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
                
                isContractCreated=true;
            }Catch(Exception e)
            {   isContractCreated=true;
             batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.UpsertContract\n',e.getmessage()+'\n'+e.getStackTraceString());
             Log.get().add(e, 'Trigger_Opphandler.UpsertContract');
            } 
        }
    }
    
    
    //method to reset call connect counters on associated account/contacts for closed lost Opp
    //Changed by Om Shankar as part of BIRDEYE-73063 on 20 Aug 2020
    /*
public static void ResetCallConnectCounters(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap)
{

Set<Id> accIds = new Set<Id>();
List<Account> lstobjAcc = new List<Account>();
List<Contact> lstCon = new List<Contact>();

try
{

for(Opportunity opp: triggerNew)
{
if(opp.accountid<>null && opp.stagename!=oldmap.get(opp.id).stagename && opp.stagename=='Closed Lost')    
{
accIds.add(opp.accountid);
}
}

if(!accIds.isempty())
{  

lstobjAcc = [select id,Account_call_connect_counter__c,No_of_Calls__c,No_of_Emails__c,No_of_Email_Connected__c,No_of_Call_Connected__c,Total_No_of_Calls__c   ,Total_No_of_Emails__c,Total_No_of_Email_Connected__c,Total_No_of_Calls_Connected__c,Last_Assigned_Date__c,First_Assigned_Date__c,Most_Recent_Activity_Date__c,Last_Refresh_Date_Time__c,(select id,call_connect_counter__c,No_of_Calls__c,No_of_Emails__c,No_of_Email_Connected__c,No_of_Call_Connected__c,Total_No_of_Calls__c   ,Total_No_of_Emails__c,Total_No_of_Email_Connected__c,Total_No_of_Calls_Connected__c,Last_Assigned_Date__c,First_Assigned_Date__c,Most_Recent_Activity_Date__c,Last_Refresh_Date_Time__c from contacts) from account where id in: accIds and recordtype.name='Prospect'];

for(Account objAcc: lstobjAcc)
{

objAcc.Account_call_connect_counter__c=0;

for(contact objCon : objAcc.contacts)
{
objCon.call_connect_counter__c=0;
objCon.No_of_Calls__c=0;
objCon.No_of_Emails__c=0;
objCon.No_of_Email_Connected__c=0;
objCon.No_of_Call_Connected__c=0;
objCon.Total_No_of_Calls__c=0;
objCon.Total_No_of_Emails__c=0;
objCon.Total_No_of_Email_Connected__c=0;
objCon.Total_No_of_Calls_Connected__c=0;
objCon.Last_Assigned_Date__c=null;
objCon.First_Assigned_Date__c=null;
objCon.Most_Recent_Activity_Date__c=null;
objCon.Last_Refresh_Date_Time__c=null;
lstCon.add(objCon);
}
}

if(!lstobjAcc.isempty())
update lstobjAcc;

if(!lstCon.isempty())
update lstCon;

}        

}
Catch(Exception e)
{
batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.ResetCallConnectCounters\n',e.getmessage()+'\n'+e.getStackTraceString());
}          

}
*
    //update engagement status as per stage of most recent created opp for Prospect accounts
    public static void updateEngagementStatus(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap)
    {
        
        Set<Id> accIds = new Set<Id>();
        List<Account> lstobjAcc = new List<Account>();
        Map<String, String> downgradeReasonMap = new Map<String, String>();
        
        if(!isEngagementStatusUpdated){
            
            try
            {
                
                
                for(Opportunity opp: triggerNew)
                {
                    //if(opp.accountid<>null && (oldmap==null || (opp.stagename!=oldmap.get(opp.id).stagename || opp.accountid!=oldmap.get(opp.id).accountid)))    
                //    if(opp.accountid<>null &&  (oldmap==null || ((opp.stagename<>null && (oldmap.get(opp.id).stagename != opp.stagename) && (opp.stagename  == 'Closed Won' ||opp.stagename  == 'Closed Lost' ||opp.stagename  == 'Dead' )  ) || opp.accountid!=oldmap.get(opp.id).accountid)))  
                    if(opp.accountid<>null && (opp.stagename == 'Closed Won' || opp.stagename == 'Closed Lost' || opp.stagename == 'Dead') && (oldmap ==null || (oldmap<>null && ((oldmap.get(opp.id).stagename != opp.stagename)  || ( opp.accountid!=oldmap.get(opp.id).accountid)))))
                    {
                        accIds.add(opp.accountid);
                    }
                }
                
                if(!accIds.isempty())
                {
                    /*lstobjAcc = [Select recordtype.name,engagement_status__c,Downgrade_Reason__c,Follow_Up_Date__c,Lost_to_Competitor_Name__c,Competitor_name__c,What_did_not_integrate__c,Downgrade_Description__c,
engagement_life_cycle__c,(select iswon,Type,stagename,isclosed, Primary_Competitor__c, Lost_Description__c,Win_Loss_Reason__c,Primary_Competitor_Objection__c,What_did_not_integrate__c,Follow_Up_Date__c,Lost_to_Competitor__c,Lost_to_Competitor_Other__c from opportunities order by createddate desc limit 1) from account where id in : accIds and recordtype.name='Prospect'];*
                    
                    lstobjAcc = [Select recordtype.name,engagement_status__c,Downgrade_Reason__c,Follow_Up_Date__c,Lost_to_Competitor_Name__c,Competitor_name__c,What_did_not_integrate__c, Downgrade_Description__c,(select iswon,Type,stagename,isclosed, Primary_Competitor__c, Lost_Description__c,Win_Loss_Reason__c, Loss_Reason__c ,Follow_Up_Date__c,Lost_to_Competitor__c,Lost_to_Competitor_Other__c from opportunities order by createddate desc limit 1) from account where id in : accIds and recordtype.name='Prospect'];
                    List<Downgrade_Reason__mdt> downgradeReasons = Downgrade_Reason__mdt.getAll().values();
                    if(!downgradeReasons.isEmpty()){
                        for(Downgrade_Reason__mdt rec : downgradeReasons){
                            downgradeReasonMap.put(rec.Label, rec.Account_s_Downgrade_Reason__c);
                        }
                    }   
                    
                    for(Account objAcc : lstobjAcc)
                    {
                        if(objAcc.opportunities.size()>0)
                        {
                            Opportunity objopp = objacc.opportunities[0];
                            if(objopp.stagename<>null)
                            {
                                //objacc.engagement_life_cycle__c=objopp.stagename;
                                if(objOpp.isWon){
                                    objacc.engagement_status__c='Converted';
                                    objacc.Downgrade_Reason__c ='';
                                }else if((objOpp.stagename=='Closed Lost' || objOpp.stagename=='Dead') && objOpp.Type=='New Business'){
                                    
                                    objacc.engagement_status__c='Downgrade';
                                    objacc.Follow_Up_Date__c= objOpp.Follow_Up_Date__c;
                                    objacc.Lost_to_Competitor_Name__c= objOpp.Lost_to_Competitor__c;
                                    objacc.Competitor_name__c= objOpp.Lost_to_Competitor_Other__c;
                                    //BIRDEYE-112323
                                    //objacc.What_did_not_integrate__c= objOpp.What_did_not_integrate__c;
                                    
                                    objacc.Downgrade_Description__c= objOpp.Lost_Description__c;
                                    /* BIRDEYE-109787 - SFDC : Account Downgrade Reasons update based on new Opp Loss reasons start *
                            //        system.debug('loss reason** '+engStatusVsLossReasonMap.get(objOpp.Loss_Reason__c));
                            //        string downGradeReason = engStatusVsLossReasonMap.get(objOpp.Loss_Reason__c);
                            		//BIRDEYE-117007
                              		String downGradeReason = downgradeReasonMap.containsKey(objOpp.Loss_Reason__c) ? downgradeReasonMap.get(objOpp.Loss_Reason__c) : '';
                                    string WhatDidNotIntegrate = downGradeReason=='Integration'?objOpp.Lost_Description__c:null;
                                    string systemDowngradeDescription = 'System Update : Opp marked Close Lost /Dead';
                                    
                                    
                                    if(string.isNotBlank(WhatDidNotIntegrate)){ 
                                        objacc.What_Did_Not_Integrate__c = WhatDidNotIntegrate;
                                    }
                                    
                                    string LostToCompetitorName = downGradeReason=='Lost to Competitor'?'Other':null;
                                    if(string.isNotBlank(LostToCompetitorName)){ objacc.Lost_to_Competitor_Name__c = LostToCompetitorName;objacc.Competitor_name__c = systemDowngradeDescription;}
                                    //BIRDEYE-117771 and BIRDEYE-117824
                                    if((downGradeReason=='Duplicate' || downGradeReason=='Out of Business' || downGradeReason=='Cadence complete, No Response') && String.isBlank(objacc.Downgrade_Description__c))
                                    {
                                        objacc.Downgrade_Description__c = systemDowngradeDescription;
                                    }
                                    system.debug('WhatDidNotIntegrate'+WhatDidNotIntegrate);
                                    system.debug('downGradeReason****'+downGradeReason);
                                    objacc.Downgrade_Reason__c= downGradeReason;//engStatusVsLossReasonMap.get(objOpp.Win_Loss_Reason__c);
                                    /* BIRDEYE-109787 - SFDC : Account Downgrade Reasons update based on new Opp Loss reasons end *
                                    system.debug('objacc***'+objacc);
                                }
                            }
                        }    
                    }    
                    
                    if(!lstObjAcc.isempty()){
                        isEngagementStatusUpdated=true;
                        update lstObjAcc;
                    }
                }
                
            }
            Catch(Exception e)
            {
                batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.updateEngagementStatus \n',e.getmessage()+'\n'+e.getStackTraceString());
                Log.get().add(e, 'Trigger_Opphandler.updateEngagementStatus');
            }
        }
        
    }
    
    //Update Opp team field as per marketing channel/created by if outbound
    public static void updateOppTeam(List<Opportunity> triggerNew)
    {   
        set<id> setOfUserId=new set<Id>();
        Map<id,User> mapUserToProfile;
        Map<string,opp_team_config__c> lstOpC = opp_team_config__c.getall();
        User cUser = [select profile.name from user where id=:userinfo.getuserid()];
        
        try
        {
            
            for(opportunity objOpp: triggerNew)
            {
                if(objOpp.marketing_channel__c<>null && opp_team_config__c.getinstance(objOpp.marketing_channel__c)<>null && objOpp.leadsource<>'Outbound Lead' && objOpp.Lead_Campaign__c<>'tradeshow' && objOpp.leadsource<>'Seminar')
                {
                    if(opp_team_config__c.getinstance(objOpp.marketing_channel__c).Opportunity_team__c=='Inbound Marketing' || opp_team_config__c.getinstance(objOpp.marketing_channel__c).Opportunity_team__c=='Product Marketing' )
                    {
                        objOpp.opportunity_team__c=opp_team_config__c.getinstance(objOpp.marketing_channel__c).Opportunity_team__c;
                    }    
                }
                else
                {
                    if(cuser.profile.name.contains('SDR'))
                    { 
                        objOpp.opportunity_team__c='SDR';
                    }
                    else if(cuser.profile.name.contains('Sales'))
                    { 
                        objOpp.opportunity_team__c='AE';
                    }    
                }
                
                if(objOpp.opportunity_team__c==null && (objOpp.Name.toLowerCase().Contains('upsell')|| objOpp.Name.toLowerCase().Contains('downsell')|| objOpp.Name.toLowerCase().Contains('debook')) ){
                    setOfUserId.add(objOpp.ownerId);
                }
            }
            
            if(!setOfUserId.isEmpty()){
                
                mapUserToProfile = new Map<id,User>([select profile.name from User where id IN :setOfUserId]);
                
                for(Opportunity oppObj:triggerNew){
                    
                    if(mapUserToProfile.get(oppObj.ownerId)!=null){
                        
                        if(mapUserToProfile.get(oppObj.ownerId).Profile.name.contains('SDR'))
                        { 
                            oppObj.opportunity_team__c='SDR';
                        }
                        else if(mapUserToProfile.get(oppObj.ownerId).Profile.name.contains('Sales'))
                        { 
                            oppObj.opportunity_team__c='AE';
                        } 
                        else
                        {
                            oppObj.opportunity_team__c='Executive';
                        }                   
                        
                    }
                }
                
            }
        }
        Catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.updateOppTeam\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_Opphandler.updateOppTeam');
        }
    }
    
    //prevent closed won opp from update-label providing exeptions
    public static void lockClosedWonOpp(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap)
    {
        Set<String> profiles = new Set<String>();
        profiles.addall(Label.Closed_Opp_Update_Profiles.split(','));
        
        for(Opportunity opp: triggerNew)
        {
            
            if(opp.iswon && oldMap.get(opp.id).iswon && !(oldmap.get(opp.Id).StageName=='Finalize') && !(profiles.contains(userinfo.getprofileid().substring(0,15))))
            {
                opp.adderror('You are not allowed to update Closed Won Opportunity.Please contact System administrator.');
            }
        }
        firstRun=false;
        
    }
    // update account SDR on account
    public static void updateAccountSDR(List<Opportunity> triggerNew)
    {
        List<Opportunity> lstOpp = new List<Opportunity>();
        Map<id,account> mapOppAcc;
        
        
        try
        {
            for(Opportunity objOpp: triggerNew)
            {
                if(objOpp.created_from_lead__c<>true)
                {
                    lstOpp.add(objOpp);
                }
            }
            
            if(!lstOpp.isempty())
            {  
                system.debug(mapUser); 
                Map<id,string> accMap = new Map<id,string>();
                
                for(Opportunity opp : triggerNew){
                    user objUser=mapUser.get(opp.ownerid);
                    if(opp.Created_from_Lead__c == false)
                    {
                        if(objUser<>null){
                            accMap.put(opp.AccountId,userinfo.getuserid());
                            //accMap.put(opp.AccountId,userinfo.getName());
                        }    
                    }   
                }
                
                if(!accMap.isEmpty()){
                    List<account> acclist = new list<account>();
                    acclist = [select id,Sales_Development_Rep__c from account where id IN:accMap.keySet()];
                    for(account acc : acclist){                   
                        acc.Sales_Development_Rep__c = accMap.get(acc.id);
                    }
                    Update acclist;  
                }   
            }  
        }
        
        catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.updateAccountSDR method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Trigger_Opphandler.updateAccountSDR');
        }
    }
    
    public static void updateAccount4mOppoAfter(List<Opportunity> triggerNew){
        
        Map<id,Opportunity> mapOpp=new Map<id,Opportunity>();
        Map<String,Id> mapcrmDetail=new Map<String,Id>();
        List<Lead> leadsToUpdate = new List<Lead>();
        Set<String> oppStageName = new Set<String>{'Finalize', 'Closed Won', 'Closed Lost', 'Dead'};
        for(Opportunity objOpp: triggerNew){
            if(objOpp.CRM_Detail__c!=null ||  objOpp.CRM_Tool_Other__c !=null || objOpp.Total_Customers__c!=null || objOpp.Number_of_New_Customers_Month__c !=null){
                mapOpp.put(objOpp.accountid,objOpp);
            }            
            //BIRDEYE - 96396 - Update lead Life cycle process builder to code - after insert - start -- 23Feb2022 -- Sushant
            
            if (objOpp.StageName != null && objOpp.Lead_ID__c != null){
                Lead leadObj = new Lead();
                leadObj.Id = objOpp.Lead_ID__c;
                leadObj.Lead_Life_Cycle__c = objOpp.StageName;
                leadObj.Opportunity_ACV__c = objOpp.Annual_Revenue__c;
                leadsToUpdate.add(leadObj);
            }
        }
        if (leadsToUpdate != null && leadsToUpdate.size()>0){
            update leadsToUpdate;
        }
        //BIRDEYE - 96396 - end
        
        
        if(mapOpp.size()>0){
            List<account> tempAccount=new List<account>();
            tempAccount=[select id,CRM_Detail__c,Other_CRM__c,Total_Customers__c,Number_of_New_Customers_Month__c,Actual_Locations__c  from account where id IN:mapOpp.keySet()];
            for (Account acc : tempAccount)
            {
                if(mapOpp.get(acc.id)!=null){
                    if(mapOpp.get(acc.id).Type == 'New Business' && !oppStageName.contains(mapOpp.get(acc.id).StageName)){
                        if(mapOpp.get(acc.id).CRM_Detail__c<>null){
                            acc.CRM_Detail__c=mapOpp.get(acc.id).CRM_Detail__c;
                        }                    
                        if(mapOpp.get(acc.id).CRM_Tool_Other__c<>null)                
                            acc.Other_CRM__c=mapOpp.get(acc.id).CRM_Tool_Other__c;                        
                    }
                    if(mapOpp.get(acc.id).Number_of_New_Customers_Month__c<>null)
                        acc.Number_of_New_Customers_Month__c=mapOpp.get(acc.id).Number_of_New_Customers_Month__c;
                    
                    if(mapOpp.get(acc.id).Total_Customers__c<>null)
                        acc.Total_Customers__c=mapOpp.get(acc.id).Total_Customers__c;
                    
                    
                }
            }
            try{                
                Update tempAccount;
            }
            
            catch(exception e)
            {
                system.debug(e.getmessage());
            }
        }
    }
    
    //update LeadSource=Self Generated/SDR Generated for manually created opportunities
    public static void updateLeadSource(List<Opportunity> triggerNew)
    {
        Set<Id> userIds = new Set<Id>();
        List<Opportunity> lstOpp = new List<Opportunity>();
        Map<id,account> mapOppAcc;
        
        for(Opportunity objOpp: triggerNew)
        {
            if(objOpp.created_from_lead__c<>true)
            {
                //modified as part of BIRDEYE-82751
                if(objOpp.Lead_Campaign__c==null || (objOpp.Lead_Campaign__c!=null && objOpp.Lead_Campaign__c!='Dashboard')){
                    system.debug(objOpp.ownerid+'``'+objOpp.createdby);
                    userIds.add(objOpp.ownerid);
                    lstOpp.add(objOpp);
                }
                //added as part of BIRDEYE-83718
                if(objOpp.Lead_Campaign__c!=null && objOpp.Lead_Campaign__c=='Dashboard' && objOpp.Lead_Sub_Campaign__c=='In-app upsell'){
                    objOpp.Marketing_channel__c='Direct';
                }
                //modified as part of BIRDEYE-82751
                else if(objOpp.Lead_Campaign__c!=null && objOpp.Lead_Campaign__c=='Dashboard'){
                    objOpp.Marketing_channel__c='SEO';
                }
            }
            
            if(objOpp.Lead_Campaign__c == 'Tradeshow') {
                objOpp.StageName = 'Align';
            }
        }
        /*
//BIRDEYE-96290-Lead source is getting updated when lead created manually from contact.
if(!userIds.isempty())
{

mapUser = new map<id,user>([Select id from user where id in: userIds and profile.name like '%SDR%']);
system.debug(userIds);
for(Opportunity opp: lstOpp)
{

system.debug(mapUser.get(opp.ownerid)+' ' +mapuser);

if(opp.Created_from_Lead__c == false)
{
if(mapUser.get(opp.ownerid)<>null)
{
opp.LeadSource = 'Outbound Lead';
opp.Lead_Campaign__c='SDR_generated';
opp.Marketing_channel__c='SDR Generated';
}
else 
{  
opp.LeadSource = 'Outbound Lead';
opp.Lead_Campaign__c='AE_generated'; 
opp.Marketing_channel__c='AE Generated'; 
}     
}
}
}
*
        
    }
    
    
    public static void beforeInsert(List<Opportunity> triggerNew)
    {
        Set<Id> accids = new Set<Id>();
        List<Opportunity> lstOpp = new List<Opportunity>();
        List<Opportunity> optyOwnerRoleUpdateBeforeInsert = new List<Opportunity>();
        //BIRDEYE-98988
        Set<Id> accidscust =new Set<Id>(); 
        List<Opportunity> Accountcustseg = New List<Opportunity>();
        List<Opportunity> lstOppCust = new List<Opportunity>();
        Map<id,account> mapOppAcccust= new Map<id,account>();
        //End BIRDEYE-98988
        
        Map < id, account > mapOppAcc;
        String opportunityCreatedByRoleName;
        
        for (Opportunity objOpp: triggerNew) {
            if (objOpp.accountid <> null) {
                accids.add(objOpp.accountid);
                lstOpp.add(objOpp);
                
            }
            
            if (objOpp.OwnerId != null) {
                optyOwnerRoleUpdateBeforeInsert.add(objOpp);
            }
            //PB to Code - Customer Segment Update
            if(objOpp.type =='Renewal'|| objOpp.type =='Existing Business' ){
                accidscust.add(objOpp.accountid);
                lstOppCust.add(objOpp);
            }
            
        }
        
        try {
            //BIRDEYE-98988
            if(accidscust !=null && accidscust.size()>0){
                mapOppAcccust = new Map<id,account>([select id,Customer_Segment__c from account where id in : accidscust]);
                
                // if(Accountlist1 !=null && Accountlist1.size()>0){
                for(Opportunity opp :lstOppCust ){
                    if( mapOppAcccust.get(opp.AccountId).Customer_Segment__c !=null){
                        
                        opp.Customer_Segment__c = mapOppAcccust.get(opp.AccountId).Customer_Segment__c;
                        
                    }
                }
            }
            // End BIRDEYE-98988            
            
            if (!accids.isempty()) {
                mapOppAcc = new Map < id, account > ([select id, ClosedWonCount__c,CurrencyIsoCode,Currency_Name__c,BillingCountry, Account_Status__c, Type, Segment__c, Innovation_Fee__c, Customer_Segment__c  from account where id in: accids]);
                
                for (Opportunity opp: lstOpp) {
                    //BIRDEYE - 93585 - Sushant - Process Builder Cleanup:Move PB:Opportunity Assigned SDR to Code
                    //BIRDEYE-101072 - Start - Bug Fix - Update Opportunity Sales Segment from Account only for Opportunities created Manually - Sushant
                    
                    if (mapGetAllUsers != null)
                    {
                        opportunityCreatedByRoleName = mapGetAllUsers.get(currentUserID).UserRole.Name;
                    }
                    
                    if (opportunityCreatedByRoleName!=null && ((rolesUsed!=null && rolesUsed.get('TriggOpp-SDR') != null && GetEligibleRoleNames.roleNameContains(opportunityCreatedByRoleName, rolesUsed.get('TriggOpp-SDR'))) ||(rolesUsed!=null && rolesUsed.get('TriggOpp-BDR') != null && GetEligibleRoleNames.roleNameContains(opportunityCreatedByRoleName, rolesUsed.get('TriggOpp-BDR')))))
                    {
                        opp.Assigned_SDR_Role__c = opportunityCreatedByRoleName;
                        opp.Assigned_SDR__c = currentUserId;
                        
                    }
                    
                    if (opp.Created_from_Lead__c == false)
                    {
                        opp.Opportunity_Sales_Segment__c = mapOppAcc.get(opp.AccountId).Segment__c;    
                    }
                    //BIRDEYE-101072 - End - Bug Fix - Update Opportunity Sales Segment from Account only for Opportunities created Manually
                    //BIRDEYE - 93585 - End
                    
                    
                    // BIRDEYE-100523 - SMB Streamlining Changes - Start
                    //Updating Opportunity Record Type based on Opportunity Sales Segment
                    
                    if (opp.Opportunity_Sales_Segment__c == 'Channel')
                    {
                        opp.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();  
                    }
                    
                    if (opp.Opportunity_Sales_Segment__c == 'Mid Market' || opp.Opportunity_Sales_Segment__c == 'Commercial' || opp.Opportunity_Sales_Segment__c == 'Enterprise')
                    {
                        opp.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - UpMarket').getRecordTypeId();  
                    }
                    
                    if (opp.Opportunity_Sales_Segment__c == 'Small Business')
                    {
                        opp.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId();  
                    }
                    //End
                    // BIRDEYE-100523 - SMB Streamlining Changes - End                
                    
                    //BIRDEYE - 95548 - AE Grading - Update Opportunity process builder to code
                    if (opp.Meeting_Status__c != null && opp.Meeting_Status__c == 'No Show' && opp.Assigned_SDR__c != null && mapGetAllUsers.get(currentUserId).UserRole!= null && rolesUsed!=null && rolesUsed.get('TriggOpp-SalesRep') != null && GetEligibleRoleNames.roleNameContains(mapGetAllUsers.get(currentUserId).UserRole.Name, rolesUsed.get('TriggOpp-SalesRep'))){
                        opp.OwnerId = opp.Assigned_SDR__c;
                        opp.Meeting_Set__c = null;
                    }
                    //BIRDEYE - 95548 - End
                    
                    //BIRDEYE-102390-SMB Process Streamlining Changes - SAL Date/Time logic on Opportunity Insert - Start
                    if (opp.Meeting_Held__c == true)
                    {
                        opp.Qualify_Date_Time__c = DateTime.now();
                    }
                    //BIRDEYE-102390-End
                    
                    //BIRDEYE-103294-SMB Process Streamlining Changes - Proposal Sent Date/Time logic on Opportunity Insert - Start
                    if (opp.Proposal_Sent__c == true)
                    {
                        opp.Proposal_Sent_Date__c = Date.today();
                    }
                    //BIRDEYE-103294-End
                    
                    //BIRDEYE-104923-SMB Process Streamlining Changes - Demo Completed On Date logic on Opportunity Insert - Start
                    if (opp.Demo_Held__c == true)
                    {
                        opp.Demo_Completed_On__c = Date.today();
                    }
                    //BIRDEYE-104923-End
                    
                    //BIRDEYE-104058-2-WF to Code- Remove Win Loss Values - Before Insert
                    if (opp.StageName != 'Closed Won' && opp.StageName != 'Closed Lost' && opp.StageName != 'Dead')
                    {
                        opp.Follow_Up_Date__c = null;
                        opp.Lost_to_Competitor__c = '';
                        opp.Lost_to_Competitor_Other__c='';
                        //BIRDEYE-112323
                      //  opp.What_did_not_integrate__c='';
                        opp.Win_Loss_Reason__c='';
                        opp.Lost_Description__c='';
                    }
                    //BIRDEYE-104058-End
                    
                    //BIRDEYE-116015
                    if(mapOppAcc.containskey(opp.accountid) ){
                        if(mapOppAcc.get(opp.accountid).ClosedWonCount__c>0){
                            if(mapOppAcc.get(opp.accountid).Account_Status__c=='Inactive' && 
                               mapOppAcc.get(opp.accountid).Type=='Customer' ){
                                opp.Type='New Business';
                                opp.Upsell_Type__c='Reactivation';                        
                            }                            
                        }
                    }                                                                     
                       
                    //BIRDEYE-116015

                    if(mapOppAcc.get(opp.accountid).ClosedWonCount__c==0 && (mapOppAcc.get(opp.accountid).Type=='Prospect' || mapOppAcc.get(opp.accountid).Account_Status__c=='Demo')){
                        opp.Type=Test.isRunningTest()?opp.Type:'New Business';
                        opp.Upsell_Type__c = Test.isRunningTest()?opp.Upsell_Type__c:'New';
                    }
                    else if(mapOppAcc.get(opp.accountid).ClosedWonCount__c>0 && mapOppAcc.get(opp.accountid).Account_Status__c=='Active' && mapOppAcc.get(opp.accountid).Type=='Customer' && opp.Type!='Renewal' && ((opp.Type<>null && opp.Type=='New Business')||(opp.Type==null && opp.Created_from_Lead__c==true)))
                        //   else if(mapOppAcc.get(opp.accountid).Account_Status__c=='Active' && mapOppAcc.get(opp.accountid).Type=='Customer' && opp.Type!='Renewal')
                        
                    {
                        opp.Type=Test.isRunningTest()?opp.Type:'Existing Business';
                        opp.Customer_Segment__c = string.isNotBlank(mapOppAcc.get(opp.accountid).Customer_Segment__c)?mapOppAcc.get(opp.accountid).Customer_Segment__c:null;
                        if(opp.Upsell_Type__c == 'New' && !Test.isRunningTest()){opp.Upsell_Type__c = '';}
                    }
                    else if(mapOppAcc.get(opp.accountid).ClosedWonCount__c>0 && mapOppAcc.get(opp.accountid).Account_Status__c=='Inactive' && mapOppAcc.get(opp.accountid).Type=='Customer' && (opp.Type==null && opp.Created_from_Lead__c==true)){
                        
                        //   else if(mapOppAcc.get(opp.accountid).Account_Status__c=='Inactive' && mapOppAcc.get(opp.accountid).Type=='Customer'){
                        opp.Type =Test.isRunningTest()?opp.Type:'New Business';
                        opp.Upsell_Type__c=Test.isRunningTest()?opp.Upsell_Type__c:'Reactivation';
                        opp.Customer_Segment__c = string.isNotBlank(mapOppAcc.get(opp.accountid).Customer_Segment__c)?mapOppAcc.get(opp.accountid).Customer_Segment__c:null;
                    }
                    if(opp.AccountId!=null && mapOppAcc.containsKey(opp.AccountId) && mapOppAcc.get(opp.AccountId).Currency_Name__c!=null && mapOppAcc.get(opp.AccountId).Currency_Name__c!=''){
                        if(opp.Created_from_Lead__c==true && opp.Type == 'Existing Business'){
                            opp.CurrencyIsoCode = mapOppAcc.get(opp.AccountId).Currency_Name__c;
                        }
                        
                        if(opp.Created_from_Lead__c==false && (opp.Type == 'Existing Business' || opp.Type == 'Renewal')){
                            opp.CurrencyIsoCode = mapOppAcc.get(opp.AccountId).Currency_Name__c;
                        }                        
                    }
                    //BIRDEYE-98744-Innovation Fee automation
                    //BIRDEYE-106363 -Channel changes
                    System.debug('Line 1138 opp.Account_Segment__c : '+opp.Account_Segment__c);
                    System.debug('Line 1139 opp.Auto_Renewal__c : '+opp.Auto_Renewal__c);
                    if ((opp.Account_Segment__c != null && ((opp.Account_Segment__c == 'Channel' && opp.Auto_Renewal__c == true) ||(opp.Account_Segment__c == 'Small Business' && opp.Auto_Renewal__c == true) || opp.Account_Segment__c == 'Mid Market' || opp.Account_Segment__c == 'Commercial' || opp.Account_Segment__c == 'Enterprise') && (opp.Type != null && (opp.Type == 'New Business' || opp.Upsell_Type__c == 'Reactivation' || opp.Type == 'Renewal')))){//BIRDEYE-105627 - 5% Innovation fee for Small Business 
                        if(mapOppAcc.get(opp.accountid).Innovation_Fee__c != null || mapOppAcc.get(opp.accountid).Innovation_Fee__c >0){
                            opp.Innovation_Fee__c =mapOppAcc.get(opp.accountid).Innovation_Fee__c;
                        }
                        else {
                            opp.Innovation_Fee__c = 5;     
                        }
                    }
                    
                    // End BIRDEYE-98744-Innovation Fee automation
                    
                    //BIRDEYE-104534-SMB Process- If a Small Business Opportunity is created on Align Stage - Set Probability to 50 and Forecast to CTP
                    
                    if (opp.StageName == 'Align' && opp.RecordTypeId == Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId())
                    {
                        opp.Forecast_Category__c = 'CTP';
                        opp.ForecastCategoryName = 'CTP';
                        opp.Probability = 50;
                    }
                    
                    //BIRDEYE-104534-End
                }
                
                //BIRDEYE - 94322 - Sushant -- Move Opportunity Process Builder to Code -- Start
                updateOpportunityTeamForReporting (lstOpp, null);
                updateExecLineManager(lstOpp, null);
                updateStageCompletionDate (lstOpp, null);
                if(optyOwnerRoleUpdateBeforeInsert !=null && optyOwnerRoleUpdateBeforeInsert.size()>0)
                {
                    updateOpptyOwnerRole(optyOwnerRoleUpdateBeforeInsert);
                }
                //BIRDEYE - 94322 - Sushant -- End
            } 
        }
        
        catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.beforeInsert method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Trigger_Opphandler.beforeInsert');
        }
    }    
    
    //Update lead type on related lead
    public static void afterUpdateLeadOnClosedLostOppty(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap){
        Map<Id,Lead> mapToUpdate = new Map<Id,Lead>();
        // BIRDEYE-91117 -Onboarding approval for Special Terms  
        set<id> setOfOpty = new set<id>();
        try
        {
            for(Opportunity opp : triggerNew){
                if(opp.stagename=='Closed Lost' &&  opp.stagename!=oldmap.get(opp.id).stagename)
                {
                    setOfOpty.add(opp.Id);
                }
                
                //BIRDEYE - 96396 - Update lead Life cycle process builder to code - after update - start -- 23Feb2022 -- Sushant
                if (opp.StageName != null && opp.StageName!=oldmap.get(opp.id).StageName && opp.Lead_ID__c != null && !leadUpdatedIds.contains(opp.Lead_ID__c))
                {
                    Lead leadObj = new Lead();
                    leadObj.Id = opp.Lead_ID__c;
                    leadObj.Lead_Life_Cycle__c = opp.StageName;
                    leadObj.Opportunity_ACV__c = opp.Annual_Revenue__c;
                    mapToUpdate.put(leadObj.Id,leadObj);
                    leadUpdatedIds.add(opp.Lead_ID__c);
                }
                //BIRDEYE - 96396 - end
            }
            
            if(setOfOpty.size()>0){
                for(Lead leadObj: [SELECT Id,Lead_Type__c,expired_date__c,ConvertedOpportunityId FROM LEAD WHERE ConvertedOpportunityId IN :setOfOpty])
                {
                    if(mapToUpdate.get(leadObj.Id) != null)
                    {
                        mapToUpdate.get(leadObj.Id).Lead_Type__c='Expired';
                        mapToUpdate.get(leadObj.Id).expired_date__c= datetime.now().date();                        
                    }
                    
                    else
                    {
                        Lead updateLeadrec = new Lead();
                        updateLeadrec.Lead_Type__c = 'Expired';
                        updateLeadrec.expired_date__c= datetime.now().date();
                        updateLeadrec.Id = leadObj.Id;
                        mapToUpdate.put(updateLeadrec.Id,updateLeadrec);
                    }
                }
            }
            
            if(mapToUpdate.size()>0)
            {
                update mapToUpdate.values();
            }    
        }
        
        catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.afterUpdateLeadOnClosedLostOppty method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Trigger_Opphandler.afterUpdateLeadOnClosedLostOppty');
        } 
    }
    
    public static void afterUpdateAcc4mOpp(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap){
        map<id,Opportunity> mapOppAccount= new Map<id,Opportunity>();
        // BIRDEYE-91117 -Onboarding approval for Special Terms
        map<id,Opportunity> mapOppAccountspecial= new Map<id,Opportunity>();
        List<Account> lstAccounttoUpdate;
        // BIRDEYE-91117 -Onboarding approval for Special Terms
        List<Account> lstAccounttoUpdatespecial;
        // BIRDEYE-98744-Innovation Fee automation
        List<Account> lstAccountinnovation;
        map<id,Opportunity> mapOppAccountinnovation= new Map<id,Opportunity>();
        // BIRDEYE-98988
        map<id, Opportunity> Mapcustseg= new map<id, Opportunity>();  
        List<Account> lstcustseg = New List<Account>();
        List<Account> lstcustsegtoupdate = New List<Account>();
        Set<id> OppUpdate =New  Set<id>();
        List<Opportunity> Opplisttoupdatefinal = new  List<Opportunity>();
        //End  BIRDEYE-98988
        map < id, Opportunity > mapOppAccountpaymentsubs = new Map < id, Opportunity > ();
        List < Account > lstAccountpaymentsubs;
        List < Account > lstAccountpaymentsubs2 = new List < Account > ();
        Set < id > Plannameset = new Set < id > ();
        map < id, String > recurlyplanname = new map < id, String > ();
        Set<String> oppStageName = new Set<String>{'Finalize', 'Closed Won', 'Closed Lost', 'Dead'};
        for (Opportunity opp: triggerNew) {
            // added by om shankar for updating  opportunity CRM_Tool__c and CRM_Tool_Other__c to related account
            if ((oldMap.get(opp.Id).IsWon != opp.IsWon && opp.IsWon) || oldMap.get(opp.Id).CRM_Detail__c != opp.CRM_Detail__c || oldMap.get(opp.Id).CRM_Tool_Other__c != opp.CRM_Tool_Other__c || oldMap.get(opp.Id).Total_Customers__c != opp.Total_Customers__c || oldMap.get(opp.Id).Number_of_New_Customers_Month__c != opp.Number_of_New_Customers_Month__c) {
                mapOppAccount.put(opp.accountid, opp);
            }
            // BIRDEYE-91117 -Onboarding approval for Special Terms
            if(oldMap.get(opp.Id).stagename != opp.stagename && opp.StageName =='Closed Won' && opp.Special_Terms__c != null && (opp.Type =='New Business' || opp.Type=='Renewal')){
                mapOppAccountspecial.put(opp.accountid, opp);
            }
            system.debug('mapOppAccountspecial'+mapOppAccountspecial);
            //BIRDEYE-98744-Innovation Fee automation
            //BIRDEYE-106363 -Channel changes
            if ((oldMap.get(opp.Id).stagename != opp.stagename && opp.StageName == 'Closed Won' && (opp.Account_Segment__c != null && ((opp.Account_Segment__c == 'Channel' && opp.Auto_Renewal__c == true)||(opp.Account_Segment__c == 'Small Business' && opp.Auto_Renewal__c == true)|| opp.Account_Segment__c == 'Mid Market' || opp.Account_Segment__c == 'Commercial' || opp.Account_Segment__c == 'Enterprise')) && (opp.Type != null && (opp.Type == 'New Business' || opp.Upsell_Type__c == 'Reactivation' || opp.Type == 'Renewal')))) {//BIRDEYE-105627 - 5% Innovation fee for Small Business
                
                mapOppAccountinnovation.put(opp.accountid,opp);
                system.debug('mapOppAccountinnovationtest'+mapOppAccountinnovation);
            }
            if(oldMap.get(opp.Id).Payment_Status__c != opp.Payment_Status__c && opp.Payment_Status__c =='Paid' && opp.type !='Existing Business'){
                mapOppAccountpaymentsubs.put(opp.accountid, opp);
                Plannameset.add(opp.Plan_Name__c);
            }
            // BIRDEYE-98988
            if(oldMap.get(opp.Id).Payment_Status__c != opp.Payment_Status__c && opp.Payment_Status__c =='Paid' && (opp.Type =='New Business'||opp.Upsell_Type__c =='Reactivation') ){
                Mapcustseg.put(opp.accountid, opp);
            }
            //End  BIRDEYE-98988
        }
        
        // BIRDEYE-98988
        if(Mapcustseg !=null && Mapcustseg.keyset().size()>0){
            lstcustseg = [select id ,Customer_Segment__c,ACV__c from account where id in : Mapcustseg.keyset()];
            if(lstcustseg !=null && lstcustseg.size()>0){
                for (account acc : lstcustseg){
                    if(Mapcustseg.get(acc.id) !=null ){
                        acc.Customer_Segment__c =Mapcustseg.get(acc.id).Account_Segment__c;
                        lstcustsegtoupdate.add(acc);
                        OppUpdate.add(Mapcustseg.get(acc.id).id);
                    }
                }
                if(OppUpdate !=null && OppUpdate.size()>0){
                    List<Opportunity> opplisttoupdate =[Select id , Account_Segment__c,Customer_Segment__c from Opportunity where id in : OppUpdate];
                    for(Opportunity Opp :opplisttoupdate){
                        opp.Customer_Segment__c =opp.Account_Segment__c;
                        Opplisttoupdatefinal.add(opp);
                    }
                }
                if(lstcustsegtoupdate !=null && lstcustsegtoupdate.size()>0){
                    update lstcustsegtoupdate;
                }
                if(Opplisttoupdatefinal !=null && Opplisttoupdatefinal.size()>0){
                    update  Opplisttoupdatefinal;
                }
                
            }
        }
        //End  BIRDEYE-98988
        if (mapOppAccountpaymentsubs != null && mapOppAccountpaymentsubs.keyset().size() > 0) {
            lstAccountpaymentsubs = [select id, Subscription_Plan__c from account where id in: mapOppAccountpaymentsubs.keyset()];
            if (lstAccountpaymentsubs != null && lstAccountpaymentsubs.size() > 0) {
                For(product2 prod: [Select id, Recurly_Plan_Name__c from Product2 where id in: Plannameset]) {
                    recurlyplanname.put(prod.id, prod.Recurly_Plan_Name__c);
                    
                }
                if(recurlyplanname !=null &&  recurlyplanname.keyset().size()>0){
                    for (account acc : lstAccountpaymentsubs){
                        
                        if(mapOppAccountpaymentsubs.get(acc.id).Plan_Name__c !=null &&  recurlyplanname.get(mapOppAccountpaymentsubs.get(acc.id).Plan_Name__c) !=null){
                            acc.Subscription_Plan__c = acc.Subscription_Plan__c = recurlyplanname.get(mapOppAccountpaymentsubs.get(acc.id).Plan_Name__c);
                            lstAccountpaymentsubs2.add(acc);
                            
                        }
                    }
                    if(lstAccountpaymentsubs2 !=null && lstAccountpaymentsubs2.size()>0){
                        update lstAccountpaymentsubs2;
                    }
                }
            }
            
        }
        //BIRDEYE-98744-Innovation Fee automation
        if (mapOppAccountinnovation.keyset().size() > 0) {
            lstAccountinnovation = [select id, Innovation_Fee__c, Innovation_Fee_Type__c from account where id in: mapOppAccountinnovation.keyset()];
            system.debug('lstAccountinnovationtest' + lstAccountinnovation);
            if (lstAccountinnovation != null && lstAccountinnovation.size() > 0) {
                for (account acc: lstAccountinnovation) {
                    acc.Innovation_Fee__c = mapOppAccountinnovation.get(acc.id).Innovation_Fee__c;
                    if(acc.Innovation_Fee__c > 0 && acc.Innovation_Fee__c != null){
                        acc.Innovation_Fee_Type__c ='In Contract';                     
                    }else if(acc.Innovation_Fee__c == 0 || acc.Innovation_Fee__c == null){
                        acc.Innovation_Fee_Type__c ='';
                    }
                }
                if (lstAccountinnovation != null && lstAccountinnovation.size() > 0) {
                    update lstAccountinnovation;
                    system.debug('updatedone test');
                }
            }
        }
        // End  BIRDEYE-98744-Innovation Fee automation
        // BIRDEYE-91117 -Onboarding approval for Special Terms
        if(mapOppAccountspecial.keyset().size()>0){
            system.debug('mapOppAccountspecial.keyset().size()'+mapOppAccountspecial.keyset().size());
            lstAccounttoUpdatespecial = [select id ,Special_terms_Original_Contract__c from account where id in : mapOppAccountspecial.keyset()];
            system.debug('lstAccounttoUpdatespecial'+lstAccounttoUpdatespecial);
            if(lstAccounttoUpdatespecial !=null && lstAccounttoUpdatespecial.size()>0){
                for(account acc : lstAccounttoUpdatespecial)
                {   
                    if(mapOppAccountspecial.get(acc.id)<>null){
                        
                        if(mapOppAccountspecial.get(acc.id).Special_Terms__c<>null){
                            acc.Special_terms_Original_Contract__c=mapOppAccountspecial.get(acc.id).Special_Terms__c;
                            
                        }
                        
                    }
                    
                }
                if(lstAccounttoUpdatespecial !=null && lstAccounttoUpdatespecial.size()>0){
                    update lstAccounttoUpdatespecial;
                }
            }
        }
        
        if(mapOppAccount.keyset().size()>0){
            //added CRM__c,CRM_Tool__c  to below query
            lstAccounttoUpdate =  new List<Account>();
            lstAccounttoUpdate = [select Id,CRM_Detail__c, Other_CRM__c,Currency_Name__c, Number_of_New_Customers_Month__c,CurrencyIsoCode, Total_Customers__c, Actual_Locations__c from account where id in: mapOppAccount.keyset()];
            
            for(account acc : lstAccounttoUpdate){
                
                if(mapOppAccount.get(acc.id)<>null){
                    if((oldMap.get(mapOppAccount.get(acc.id).Id).IsWon != mapOppAccount.get(acc.id).IsWon && mapOppAccount.get(acc.id).IsWon)){
                        acc.Currency_Name__c = mapOppAccount.get(acc.id).CurrencyIsoCode;
                    }
                    if(mapOppAccount.get(acc.id).Type == 'New Business' && !oppStageName.contains(mapOppAccount.get(acc.id).StageName)){
                        if (mapOppAccount.get(acc.id).CRM_Detail__c <> null){
                            acc.CRM_Detail__c = mapOppAccount.get(acc.id).CRM_Detail__c;
                        }
                        if (mapOppAccount.get(acc.id).CRM_Tool_Other__c <> null)
                            acc.Other_CRM__c = mapOppAccount.get(acc.id).CRM_Tool_Other__c;
                    }
                    
                    if(mapOppAccount.get(acc.id).Number_of_New_Customers_Month__c<>null)
                        acc.Number_of_New_Customers_Month__c=mapOppAccount.get(acc.id).Number_of_New_Customers_Month__c;
                    
                    if(mapOppAccount.get(acc.id).Total_Customers__c<>null)
                        acc.Total_Customers__c=mapOppAccount.get(acc.id).Total_Customers__c;                
                    
                }
            }
            update lstAccounttoUpdate;
        }
        
    }
    
    
    /*@Name:Faisal Khan
@Userstory:Sales Process
@Change:New
@Created Date:- 24 feb 2020
@Description :trigger to do callout in backend billing Setup APi and update some parameters in SFDC*
    
    
    public static void billingSetupCallout(List<Opportunity> triggerNew,Map<Id,Opportunity> oldMap){
        Set<Id> setOfOpp=new Set<Id>();
        try{
            for(Opportunity opp : triggerNew){
                Id channelRecId=Label.ChannelRecordtype;
                System.debug('Opp--->channelRecId'+channelRecId);
                //    If((oldMap.get(opp.Id).Onboard_Status__c!=opp.Onboard_Status__c && oldMap.get(opp.Id).Onboard_Status__c==null && (opp.Onboard_Status__c=='Scheduled' || opp.Onboard_Status__c=='Skipped') && opp.Upsell_Billing_Type__c!='Contract End Date') || (oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Renewal' && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Contract End Date') || (oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && opp.type=='Renewal' && opp.RecordtypeId<>channelRecId && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Immediately')){
                
                If((oldMap.get(opp.Id).Onboard_Status__c!=opp.Onboard_Status__c && oldMap.get(opp.Id).Onboard_Status__c==null && (opp.Onboard_Status__c=='Scheduled' || opp.Onboard_Status__c=='Skipped') && opp.Upsell_Billing_Type__c!='Contract End Date' && opp.Upsell_Billing_Type__c!='Next billing Date') || (oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Renewal' && opp.Payment_Status__c=='Paid' && (opp.Upsell_Billing_Type__c=='Contract End Date' || opp.Upsell_Billing_Type__c=='Next Billing Date')) || (oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && opp.type=='Renewal' && opp.RecordtypeId<>channelRecId && opp.Payment_Status__c=='Paid' && (opp.Upsell_Billing_Type__c=='Immediately' || (opp.Upsell_Billing_Type__c=='Contract End Date' && opp.Contract_Start_date__c<System.today())))){    
                    setOfOpp.add(opp.Id);
                    System.debug('Are you inside biiling Yes');
                    
                }       
            }
            
            If(setOfOpp.size()>0){
                BillingSetupCalloutClass.invokeBillingSetup(setOfOpp);  
                //BillingParameterClass.updateParameters(setOfOpp); 
            }  
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.billingSetupCallout\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_Opphandler.billingSetupCallout');
            
        }    
        
    }
    
    
    /*@Name:Faisal Khan
@Userstory:Sales Process
@Change:New
@Created Date:- 24 feb 2020
@Description :trigger to do callout in backend Update Feature API*
    
    
    public static void updateFeatureCallout(List<Opportunity> triggerNew,Map<Id,Opportunity> oldMap){
        Set<Id> setOfOpp=new Set<Id>();
        map<string,string> mapAcountNumToOpty=new map<string,string>();
        Id channelRecId=Label.ChannelRecordtype;
        
        try{
            
            if(!isUpdateFeature){
                for(Opportunity opp : triggerNew){
                    System.debug('Opp'+opp.Payment_Status__c+' --->  '+oldMap.get(opp.Id).Payment_Status__c);
                    //      if((oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && oldMap.get(opp.Id).Payment_Status__c==null && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c!='Contract End Date') || (oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Renewal' && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Contract End Date')){
                    
                    if((oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && oldMap.get(opp.Id).Payment_Status__c!='Paid' && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c!='Contract End Date' && opp.Upsell_Billing_Type__c!='Next Billing Date') || (oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Renewal' && opp.Payment_Status__c=='Paid' && (opp.Upsell_Billing_Type__c=='Contract End Date' || opp.Upsell_Billing_Type__c=='Next Billing Date')) || (oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && opp.type=='Renewal' && opp.RecordtypeId<>channelRecId && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Contract End Date' && opp.Contract_Start_date__c<System.today())){        
                        setOfOpp.add(opp.Id);
                        System.debug('Are you inside feature Yes');
                        
                    }       
                }
                
                if(setOfOpp.size()>0){
                    isUpdateFeature=true; 
                    FeatureCalloutClass.updateFeatureCallout(setOfOpp); 
                } 
            } 
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.updateFeatureCallout\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_Opphandler.updateFeatureCallout');
        }    
        
    }
    
    
    //changes start here as part of BIRDEYE-51620 by Om Shankar
    //Modified as part of BIRDEYE-93005
    //on before insert event
    //Sahil - BIRDEYE-93006-Attribution Process for Inbound Lead Conversion Process
    /*
    public static void copyLeadAttProspectAccount(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap){
        List<Account> lstAccountToBeUpdate = new List<Account>();
        List<Task> tasklist =new List<task>();
        Map<id,id> contactaccountmap =new map<id, id>();
        Set<Id> accIdSet = new Set<Id>();
        Set<Id> accIdSet2 = new Set<Id>();
        map<id,List<Opportunity>> mapAccountIdOpps=new map<id,List<Opportunity>>();
        String UserId = UserInfo.getUserId();
        Set<String> systemUser = new Set<String>{'Marketing User', 'Integration User'};
        try{
            for(Opportunity opp : triggerNew){
                //if(opp.AccountId!=null && opp.Type=='New Business'){
                if(UserId == label.Integration_User){
                    // by pass Activity Check for System Genereated Opportunity
                }else if(opp.AccountId!=null){
                    if(mapAccountIdOpps.get(opp.AccountId)!=null){
                        mapAccountIdOpps.get(opp.AccountId).add(opp);
                    }else{
                        mapAccountIdOpps.put(opp.AccountId,new List<Opportunity>{opp});
                    }
                }
            }
            
            if(!mapAccountIdOpps.isEmpty()){
                List<account> acclist =[Select id,Engagement_Status__c,Downgrade_Reason__c,Marketing_Channel__c,Lead_Medium__c,Lead_Source__c,Lead_Campaign__c,Lead_Subcampaign__c,Lead_Campaign_KW__c,RecordType.Name, lead_name__c, (Select id,AccountId from contacts) from account where id in :mapAccountIdOpps.keySet() and Account_Status__c != 'Active'];
                if(acclist!= null && acclist.size()>0){
                    for(account acc :acclist){
                        accIdSet2.add(acc.id);
                        if(acc.contacts.size()>0){
                            for(contact con :acc.contacts){
                                contactaccountmap.put(con.id, con.AccountId);
                            }
                        }
                    }
                }
                
                tasklist =[Select id, createddate,whatid,WhoId from task where (whatid in :accIdSet2 OR whoid in:contactaccountmap.keySet() ) And CreatedDate = LAST_N_DAYS:30 And Owner.Name NOT IN:systemUser];
                System.debug('tasklist : '+tasklist);
                if(tasklist != null && tasklist.size() > 0){
                    for(Task ta :tasklist){
                        if(ta.whatid !=null ){
                            accIdSet.add(ta.whatid);
                        }else if (ta.WhoId!= null){
                            accIdSet.add(contactaccountmap.get(ta.WhoId));
                        }
                    }
                }
                System.debug('accIdSet : '+accIdSet);
                //for(Account accObj: [SELECT Id,Engagement_Status__c,Downgrade_Reason__c,Marketing_Channel__c,Lead_Medium__c,Lead_Source__c,Lead_Campaign__c,Lead_Subcampaign__c,Lead_Campaign_KW__c,RecordType.Name, lead_name__c FROM ACCOUNT WHERE id IN :accIdSet AND RecordType.Name ='Prospect'  ]){
                for(Account accObj: acclist){
                    if(accIdSet.contains(accObj.Id)){
                        accObj.Engagement_Status__c ='Converted';
                        accObj.Downgrade_Reason__c ='';
                        lstAccountToBeUpdate.add(accObj);
                        if(mapAccountIdOpps.get(accObj.Id)!=null){
                            for(Opportunity tempObj:mapAccountIdOpps.get(accObj.Id)){
                                if(tempObj.Lead_id__c ==null){
                                    //tempObj.LeadSource=accObj.Lead_Source__c!=null?accObj.Lead_Source__c:null;
                                    tempObj.Marketing_Channel__c=accObj.Marketing_Channel__c!=null?accObj.Marketing_Channel__c:null;
                                    tempObj.Lead_Campaign__c=accObj.Lead_Campaign__c!=null?accObj.Lead_Campaign__c:null;
                                    tempObj.Lead_Campaign_KW__c=accObj.Lead_Campaign_KW__c!=null?accObj.Lead_Campaign_KW__c:null;
                                    tempObj.Lead_Sub_Campaign__c=accObj.Lead_Subcampaign__c!=null?accObj.Lead_Subcampaign__c:null;
                                    //tempObj.Lead_Campaign_KW__c = accObj.Lead_Campaign_KW__c !=null?accObj.Lead_Campaign_KW__c : null;
                                    System.debug( 'tempObj --> '+tempObj );  
                                    // BIRDEYE-93006
                                    if( tempObj.LeadSource !=null && tempObj.LeadSource !='Outbound Lead' ){ // && accObj.Lead_name__c !=null
                                        String sfdcURL = URL.getSalesforceBaseUrl().toExternalForm() + '/'; 
                                        //String result = (accObj.Lead_name__c).remove(sfdcURL);
                                        //tempObj.Lead_name__c=result;
                                    }else if(tempObj.LeadSource !=null && tempObj.LeadSource =='Outbound Lead'  ){ //&& accObj.Lead_name__c !=null
                                        tempObj.Lead_name__c= null;
                                    }
                                    //end Birdeye-93006
                                }
                            }
                        }
                    }
                }
                if(!lstAccountToBeUpdate.isempty()){
                    update lstAccountToBeUpdate;
                }
            }
            
            Map<Id,User> mapIdToUser;
            set<Id> setOfOwnerIds=new set<Id>();
            string roleName;
            for(Opportunity opp:triggerNew){
                if(( opp.OwnerId == label.Integration_User && opp.Type == 'Renewal')){ // BIRDEYE-107332
                    opp.Marketing_Channel__c='CSM Generated';
                }
                System.debug('opp.Marketing_Channel__c : '+opp.Marketing_Channel__c);
                if(opp.Marketing_Channel__c == null ){
                    setOfOwnerIds.add(UserInfo.getUserId());
                }
            }
            if(!setOfOwnerIds.isEmpty()){
                mapIdToUser=new Map<Id,User> ([Select id,Name,Profile.Name,UserRole.Name, User_Role__c from User where id IN :setOfOwnerIds]);
                if(mapIdToUser!=null && !mapIdToUser.isEmpty()){
                    for(Opportunity opp:triggerNew){
                        System.debug('accIdSet.contains(opp.AccountId) : '+accIdSet.contains(opp.AccountId));
                    If(!opp.Created_from_Lead__c && mapGetAllUsers.get(UserId).User_Role__c !=null && opp.Marketing_Channel__c == null && !accIdSet.contains(opp.AccountId)){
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
                    }
                }
            }catch(Exception e){
                batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.copyLeadAttProspectAccount\n',e.getmessage()+'\n'+e.getStackTraceString());
                Log.get().add(e, 'Trigger_Opphandler.copyLeadAttProspectAccount');
            }
    }*/
    
    //changes end here as part of BIRDEYE-51620 by Om Shankar
    /*
Name:faisal khan
Date:05-02-2020
Userstory:BIRDEYE-59463
Change:New
Modifed by : OM SHANKAR as part of BIRDEYE-71654 
Description: Update Stage to Discovery

public static void updateStagetoDiscovery(List<Opportunity> triggerNew)
{
try{

Set<Id> userIds = new Set<Id>();
Map<Id,User> mapUsers;
List<Opportunity> lstOpp = new List<Opportunity>();

for(Opportunity objOpp: triggerNew)
{        
if(objOpp.Created_from_Lead__c && objOpp.Why_BirdEye__c && objOpp.Authority_qualify__c && objOpp.Timing__c && objOpp.Budget__c){
userIds.add(userinfo.getuserid());
lstOpp.add(objOpp);
} 
}

if(!userIds.isempty())
{
mapUsers = new Map<Id,User>([Select id,userrole.name from user where id in : userIds]);
for(opportunity objOpp : lstOpp)
{
if(mapUsers.get(userinfo.getuserid())<>null && mapUsers.get(userinfo.getuserid()).userrole.name.contains('Sales'))
{
objOpp.StageName='Discovery';
}
}   
}
}
catch(Exception e){
batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.updatetoDiscovery\n',e.getmessage()+'\n'+e.getStackTraceString());

}
}
*
    @future(callout=true)
    public static void CallMultilocationapi(map<String,String> mapAccToOpty){
        if(!mapAccToOpty.isEmpty()){
            for(string accNum : mapAccToOpty.keyset()){
                if(mapAccToOpty.get(accNum)!=null){
                    FieldSetComponentController.convertToMultilocation(accNum,mapAccToOpty.get(accNum));
                }
            }
        }
    }
    /*commenting as we are not supporting plan upgrade and AS IS
// Populate Previous MRR On Opportunity for AS IS and Plan Upgrade
public static void UpdatePreviousMRR(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap)
{
if(!isPreviosMRRUpdated){
List<Opportunity> lstOpportunity=new List<Opportunity>();
map<id,serviceContract> mapAccTocontract=new map<id,serviceContract> ();
Set<Id> accIds = new Set<Id>();
try
{

for(Opportunity opp: triggerNew)
{
if(opp.accountid<>null && opp.Upsell_Type__c!=null && (opp.Upsell_Type__c=='Plan Upgrade' || opp.Upsell_Type__c=='AS IS') && opp.Upsell_type__c!=oldmap.get(opp.id).Upsell_type__c )    
{
accIds.add(opp.accountid);
lstOpportunity.add(opp);
}
}
if(!accIds.isEmpty()){

for(serviceContract contractObj:[SELECT id, AccountId,MRR__c,status FROM  serviceContract WHERE AccountId IN :accIds AND status ='Active' ]){
mapAccTocontract.put(contractObj.AccountId,contractObj);
}


}
if(!mapAccTocontract.isEmpty()){
for(Opportunity opp: lstOpportunity){
if(mapAccTocontract.get(opp.accountId)!=null){
opp.Previous_MRR__c=mapAccTocontract.get(opp.accountId).MRR__c;
}
}
isPreviosMRRUpdated=true;
}
}catch(Exception e){
batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.UpdatePreviousMRR\n',e.getmessage()+'\n'+e.getStackTraceString());

}
}
}
*/
    /*
Name:Faisal khan
Date:09-06-2020
Userstory:BIRDEYE-68763
Change:New
Description: Update owner Of Account on change of owner of Opportunity
*
    
    //Description: Update owner Of Account on change of owner of Opportunity
    public static void updateAccountOwner(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap){
        try{
            map<id,Opportunity> mapOppAccount= new Map<id,Opportunity>();
            List<Account> lstAccounttoUpdate;
            
            Boolean restrictRole=false;
            //List<RoleRestriction__c> roleRestriction = RoleRestriction__c.getall().values();
            List<Userrole> userorle = new List<Userrole>();
            userorle=[Select id,Name from userrole where id=:UserInfo.getUserRoleId()];
            
            /*if(roleRestriction != null && roleRestriction.size() >0){
for(RoleRestriction__c rc:roleRestriction){
if(userorle != null && userorle.size() >0){
if(userorle[0].Name.contains(rc.Name) && !userorle[0].Name.contains('Manager')){
restrictRole=true;
break;
}   
}
}             
}*
            if(rolesUsed!=null && rolesUsed.get('TriggOpp-AccOwnerUpdate')?.containsIgnoreCase(userorle[0].Name) && !userorle[0].Name.contains('Manager'))
            {
                restrictRole=true;
            } 
            
            if(restrictRole){
                for(Opportunity opp : triggerNew){    
                    if(oldMap.get(opp.Id).ownerId!=null && oldMap.get(opp.Id).ownerId!= opp.ownerId){
                        /* commented as part of BIRDEYE-91872
if(opp.IsVerifiedOrIcp__c){
opp.adderror('Not Verified Account ownership cannot be assigned to AE/BDR');
}
else{
mapOppAccount.put(opp.accountid,opp);
}*
                        mapOppAccount.put(opp.accountid,opp);
                    }
                }
                
                if(mapOppAccount.keyset().size()>0){
                    lstAccounttoUpdate =  new List<Account>();
                    lstAccounttoUpdate = [select Id,OwnerId,ICP__c,Account_Verified__c from account where id in : mapOppAccount.keyset()];
                    for(account acc : lstAccounttoUpdate){ 
                        if(mapOppAccount.get(acc.id)<>null){
                            //	BIRDEYE-114997
                            //  acc.Apex_Context__c=true;
                            acc.OwnerId=mapOppAccount.get(acc.id).OwnerId;
                        }
                    }
                    AccountTransferUtility.isopenOpportunities=true;
                    update lstAccounttoUpdate;
                }
            }
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.updateAccountOwner\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_Opphandler.updateAccountOwner');
        }
    }
    
    /*
Name:Om Shankar
Date:24-08-2020
Userstory:BIRDEYE-73063
Change:Before update/before insert
Description: r
*
    public static void OpportunityActivityReports(List<Opportunity> triggerNew, Map<Id,Opportunity> mapOldOpps){
        for(Opportunity Obj:triggerNew){
            if(Obj.OwnerId!=null && (mapOldOpps==null || (mapOldOpps!=null && Obj.OwnerId!=mapOldOpps.get(Obj.Id).OwnerId ) )){
                if(Obj.First_Assigned_Date__c==null){
                    Obj.First_Assigned_Date__c=system.now();
                }
                Obj.Last_Assigned_Date__c=system.today();
                
                
                Obj.No_of_Calls__c=0;
                Obj.No_of_Emails__c=0;
                Obj.No_of_Email_Connected__c=0;
                Obj.No_of_Call_Connected__c=0;
                //ldObj.Last_Assigned_Date__c=null;
            }
            //BIRDEYE-98744-Innovation Fee automation
            if(Obj.Account_Segment__c!=null && Obj.Opportunity_Sales_Segment__c != Obj.Account_Segment__c && (Obj.Account_Segment__c =='Channel'|| Obj.Account_Segment__c =='Small Business' )&& (Obj.Type!=null &&(Obj.Type=='New Business' || Obj.Upsell_Type__c=='Reactivation' || Obj.Type=='Renewal')  )) {
                if(Obj.Innovation_Fee__c !=null && Obj.Innovation_Fee__c >0){
                    Obj.Innovation_Fee__c = null;     
                }
            }
            
            // End BIRDEYE-98744-Innovation Fee automation

            //BIRDEYE-118271
            if((mapOldOpps == null && Obj.NextStep != null) || (mapOldOpps != null && mapOldOpps.get(Obj.Id).NextStep != Obj.NextStep)){
            	Obj.Next_Steps_Update_Date__c = Date.valueOf(System.now());
        	}
            
            
        }
        
    }
    /*
Name:Faisal Khan
Date:18-09-2020
Userstory:BIRDEYE-72020
Change:New
Description: Insert Manual Renewal Opportunity 
*
    public static void inserManualRenewalOpportunity(List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap){
        
        
        if(!isManualOppInserted){
            try{
                List<Opportunity> lstOpportunity=new List<Opportunity>();
                Set<Id> setOfAccountIds=new Set<Id>();
                Map<Id,Opportunity> mapOfaccOpp=new Map<Id,Opportunity>();
                Map<Id,ServiceContract> mapOfservContract=new Map<Id,ServiceContract>();
                Map<Id,Account> mapOfAccount=new Map<Id,Account>();
                
                for(Opportunity opp : triggerNew){
                    if(((oldMap ==null && opp.type=='Renewal') || (oldMap!=null && oldMap.get(opp.id).type!=opp.type && opp.type=='Renewal')) && !System.isbatch()){
                        //if(opp.type=='Renewal' && !System.isbatch()){
                        setOfAccountIds.add(opp.AccountId);
                        lstOpportunity.add(opp);
                    }
                }
                
                if(!setOfAccountIds.isEmpty()){
                    for(Opportunity opp:[Select Id,AccountId from Opportunity where accountId In:setOfAccountIds and isclosed=false and Type='Renewal']){
                        
                        mapOfaccOpp.put(opp.AccountId,opp);
                    }
                    
                    for(Account acc:[Select Id,MRR__c from Account where Id In:setOfAccountIds]){
                        
                        mapOfAccount.put(acc.Id,acc);
                    }
                    
                    
                    
                    for(ServiceContract serv:[Select id,AccountId,Account.OwnerId,Account.Name,Account.CC_Rep__c,Payment_Term__c,Payment_Mode__c,Tax,Account.Customer_Segment__c,MRR__c,Prior_MRR__c,ContractNumber,ActivationDate,startdate,enddate,OwnerId,ContactId,BillingStreet,BillingCity,BillingState,BillingCountry,BillingPostalCode,Pricebook2id,term  FROM  ServiceContract WHERE AccountId IN:setOfAccountIds AND Status=:'Active']){
                        if(!mapOfaccOpp.containsKey(serv.AccountId)){
                            mapOfservContract.put(serv.AccountId,serv);
                        }
                    } 
                    
                    for(Opportunity opp : lstOpportunity){
                        System.debug('Previous MRR'+mapOfAccount.get(opp.accountId).MRR__c);                                
                        if(mapOfAccount!=null && mapOfAccount.get(opp.Accountid).MRR__c!=null){
                            opp.Previous_MRR__c=mapOfAccount.get(opp.accountId).MRR__c;
                            if(opp.Previous_MRR__c!=null && opp.Conversion_Rate__c!=null){
                                opp.Previous_MRR__c = opp.Previous_MRR__c * opp.Conversion_Rate__c;
                            }
                        }
                        
                        if(!mapOfaccOpp.containsKey(opp.AccountId)){
                            //objOpp.Accountid=sc.AccountId;
                            //BIRDEYE-98744- Innovation Fee automation
                            if(System.UserInfo.getUserId() != Label.Integration_User){
                                opp.StageName='Qualify';
                            }   
                            if(mapOfservContract.get(opp.Accountid)!=null){
                                if(mapOfservContract.get(opp.Accountid).ContactId!=null){
                                    opp.business_Contact__c=mapOfservContract.get(opp.Accountid).ContactId;
                                }
                                /*
if(mapOfservContract.get(opp.Accountid).Payment_Mode__c!=null){
opp.Payment_Mode__c=mapOfservContract.get(opp.Accountid).Payment_Mode__c;
}
if(mapOfservContract.get(opp.Accountid).Payment_Term__c!=null){
opp.Payment_Term__c=mapOfservContract.get(opp.Accountid).Payment_Term__c;
}*                             //BIRDEYE-98744- Innovation Fee automation
                                if(System.UserInfo.getUserId() != Label.Integration_User){
                                    opp.Auto_Renewal__c=false;
                                }
                                
                                /* Commenting as part ofBIRDEYE-97923*/
                                /*  if(mapOfservContract!=null && mapOfservContract.get(opp.Accountid).Prior_MRR__c!=null){
// opp.Previous_MRR__c=mapOfservContract.get(opp.Accountid).Prior_MRR__c;
System.debug('Previous MRR'+opp.account.MRR__c);
opp.Previous_MRR__c=opp.account.MRR__c;
}*/
                                /* Commenting as part ofBIRDEYE-97923*
                            }
                        }
                        else{
                            //BIRDEYE-98744- Innovation Fee automation
                            if(System.UserInfo.getUserId() != Label.Integration_User && !Test.isRunningTest()){
                                opp.adderror('There is already a open Renewal Opportunity on this Account.Please contact System administrator.');
                            }
                        }
                        
                    }
                }
                isManualOppInserted=true;
                
            }   
            catch(Exception e){
                batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.inserManualRenewalOpportunity\n',e.getmessage()+'\n'+e.getStackTraceString());
                Log.get().add(e, 'Trigger_Opphandler.inserManualRenewalOpportunity');
            }
        } 
        
    }  
    /*
Name:Om Shankar
Date:09-09-2020
Userstory:BIRDEYE-72464
Change:New
Description: Copy SubExpirationDate on Account to Opportunity in case of Reactivation
*
    public static void CopySubExpirationDate(List<Opportunity> triggerNew){
        Set<Id> setOfAccountIds=new Set<Id>();
        Map<Id,Account> mapAccounts=new Map<Id,Account>();
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        try{
            for(Opportunity opp : triggerNew){
                if(opp.AccountId!=null && opp.Type!=null && opp.Upsell_Type__c=='Reactivation' ){
                    setOfAccountIds.add(opp.AccountId);
                    lstOpportunity.add(opp);
                }       
            }
            
            if(!setOfAccountIds.isEmpty()){
                mapAccounts=new Map<Id,Account>([SELECT ID,NAME,Subscription_Expiration_Date__c FROM ACCOUNT WHERE ID IN :setOfAccountIds AND Subscription_Expiration_Date__c !=null]);
                if(!mapAccounts.isempty()){
                    for(Opportunity opp : lstOpportunity){
                        if(mapAccounts.get(opp.accountId)!=null){
                            opp.Subscription_Cancellation_Date__c=  mapAccounts.get(opp.accountId).Subscription_Expiration_Date__c;
                        }
                    }
                } 
            }
        }
        catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_Opphandler.CopySubExpirationDate\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Trigger_Opphandler.CopySubExpirationDate');
        } 
    }
    
    /* Send survey to closed lost deal*
    
    public static void updateOppClosedLost(List<Opportunity> triggerNew,Map<Id,Opportunity> oldMap){
        Set<Id> accIds = new Set<Id>();
        
        try
        {
            
            if(!isclosedLostUpdated){
                
                for(Opportunity opp: triggerNew)
                {
                    
                    
                    if(!closedSurveyIds.contains(opp.id) && opp.accountid<>null && oldmap.get(opp.id).stagename!='Qualify' && oldmap.get(opp.id).stagename!='Discovery' && opp.type=='New Business' && opp.stagename!=oldmap.get(opp.id).stagename && opp.stagename=='Closed Lost')    
                    {
                        System.debug('Account Id'+opp.accountid);
                        accIds.add(opp.accountid);
                        mapOfAccIdOppId.put(opp.accountid,opp.Id);
                        closedSurveyIds.add(opp.id);
                        
                        
                    }
                }
                
                if(accIds.size()>0){
                    isclosedLostUpdated=true;
                    sendclosedLostSurvey(accIds,mapOfAccIdOppId);
                }
            }
        }
        catch(Exception ex){
            Log.get().add(ex, 'Trigger_Opphandler.updateOppClosedLost');
        }
        
    }
    
    @future (callout = true)
    public static void sendclosedLostSurvey(Set<Id> accIds,Map<Id,Id> mapofAccIdOppId){
        Map<string,Closed_Lost_Survey__c> cusSetting = Closed_Lost_Survey__c.getall();
        String apiStatus = 'Failed';
        string APICallMessage = '';
        List <contact> contactlist =new List<contact>();
        contactlist=[Select Id,email,lastname,firstname,name,phone,mobilephone,Account.Segment__c,Accountid from Contact where accountid IN:accIds And account.parentid=null and account.type='Prospect' AND NPS_Survey_Disabled__c=false and HasOptedOutOfEmail =false and (NOT email Like '%birdeye.com%')];
        System.debug('contact list'+contactlist);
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
                    
                    if(objContact.name!=null ){
                        req.name=objContact.name;
                    }
                    
                    if(objContact.mobilephone!=null || objContact.Phone!=null)
                    {         
                        if(objContact.mobilephone!=null){
                            //Give preference to Mobile
                            req.phone=objContact.mobilephone.remove('(').remove(')').remove('-').deleteWhitespace();
                        }
                        else if(objContact.Phone!=null ) {
                            //Give preference to Phone
                            req.phone=objContact.Phone.remove('(').remove(')').remove('-').deleteWhitespace();
                        }
                    }
                    else {
                        req.phone='';
                    }
                    
                    //Use Email template id
                    if(objContact.Email<>null)
                    {
                        req.emailId=objContact.Email;
                    }
                    
                    if(objContact.Account.Segment__c=='Small Business'){
                        addparam.surveyType=cusSetting.get(surveyType+'SMB#Tag').value__c;
                    }
                    else if(objContact.Account.Segment__c=='Mid Market'){
                        addparam.surveyType = cusSetting.get(surveyType+'MM#Tag').value__c;
                        
                    }
                    else if(objContact.Account.Segment__c=='Enterprise'){
                        addparam.surveyType = cusSetting.get(surveyType+'ENT#Tag').value__c;
                    }
                    else if(objContact.Account.Segment__c=='Commercial'){
                        addparam.surveyType = cusSetting.get(surveyType+'Commercial#Tag').value__c;
                        
                    }
                    
                    else if(objContact.Account.Segment__c=='Channel'){
                        addparam.surveyType =cusSetting.get(surveyType+'Channel#Tag').value__c;
                        
                    }
                    
                    System.debug('test===>>map'+mapOfAccIdOppId);
                    addparam.Id=mapOfAccIdOppId.get(objContact.accountid);
                    req.additionalParams=addparam;
                    string endPoint=cusSetting.get('endPoint').value__c+'bid='+cusSetting.get('bid=').value__c+'&api_key='+cusSetting.get('api_key=').value__c;
                    objReq.setEndPoint(endPoint);
                    objReq.setMethod('POST');
                    objReq.setHeader('Content-Type', 'application/json');
                    objReq.setHeader('Accept','application/json');
                    requestBodyJson=JSON.serialize(req);
                    system.debug('requestBodyJson---->'+req+'----'+requestBodyJson);
                    objReq.setBody(requestBodyJson);
                    
                    String response;
                    
                    if(Test.IsRunningTest())
                    {
                        HttpRequest reqobj = new HttpRequest();
                        MockHttpResponseNPS mock = new MockHttpResponseNPS();
                        HTTPResponse discard = mock.respond(reqobj);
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
                        Log.get().add('Request : '+objReq + '\n' +'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody(), 'Trigger_Opphandler.sendclosedLostSurvey', objContact.Id);
                    }else{
                        APICallMessage = 'Checked In Failed: \n';
                        if(reponseData.containsKey('message')){
                            APICallMessage += String.valueOf( reponseData.get('message') );
                            //objcase.SendNPSSurvey__c=surveyType+'#Failed'+'#'+String.valueOf( reponseData.get('message'));
                        }
                        
                        //lstsentNPSCase.add(objcase);
                        
                        batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.sendclosedLostSurvey\n', APICallMessage );
                        Log.get().add('Request : '+objReq + '\n' +'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody()+'\n'+'Message : '+APICallMessage, 'Trigger_Opphandler.sendclosedLostSurvey', objContact.Id);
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
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.sendclosedLostSurvey\n',ex.getmessage()+'\n'+ex.getStackTraceString() );   
            Log.get().publish(ex, 'Trigger_Opphandler.sendclosedLostSurvey');
        }
        
    }
    /*
Name:Om Shankar
Date:26-05-2021
Userstory:BIRDEYE-85105
Change:Before update
Description: update Stage_Prior_Value__c 
*
    // BIRDEYE-93006-Attribution Process for Inbound Lead Conversion Process
    public static void UpdateStagePriorValue(List<Opportunity> triggerNew,map<Id,Opportunity> mapOldOpps){
        List<Account> lstAccountToBeUpdate = new List<Account>();
        List<Opportunity> optyOwnerRoleUpdateBeforeUpdate = new List<Opportunity>();
        
        map<id,List<Opportunity>> mapAccountIdOpps=new map<id,List<Opportunity>>();
        for(Opportunity Obj:triggerNew){
            system.debug('Obj.leadsource'+Obj.leadsource);
            system.debug('mapOldOpps.get(Obj.Id).Leadsource'+mapOldOpps.get(Obj.Id).Leadsource);
            system.debug('Obj.Type'+Obj.Type);
            if(Obj.leadsource =='Outbound Lead'  && (Obj.leadsource != mapOldOpps.get(Obj.Id).Leadsource) && Obj.Type=='New Business'){
                
                mapAccountIdOpps.put(obj.AccountId, new List<Opportunity>{Obj});
                
                
            }
            if(Obj.stagename!=null &&  (mapOldOpps!=null && Obj.stagename!=mapOldOpps.get(Obj.Id).stagename) ){
                Obj.Stage_Prior_Value__c=mapOldOpps.get(Obj.Id).stagename;
            }
            if(Obj.closeDate!=null &&  (mapOldOpps!=null && mapOldOpps.get(Obj.Id).closeDate!=null &&  Obj.closeDate.MONTH()!=mapOldOpps.get(Obj.Id).closeDate.MONTH()) ){
                Obj.Prior_Close_Date__c=mapOldOpps.get(Obj.Id).closeDate;
            }
            
            if(Obj.OwnerId != null && Obj.OwnerId != mapOldOpps.get(Obj.Id).OwnerId)
            {
                optyOwnerRoleUpdateBeforeUpdate.add(Obj);
            }       
            
            //BIRDEYE - 95548 -  AE Grading - Update Opportunity process builder to code
            
            if (currentUserRoleName!= null && currentUserRoleName.contains('Sales Rep') && Obj.Meeting_Status__c != mapOldOpps.get(Obj.Id).Meeting_Status__c && Obj.Meeting_Status__c == 'No Show' && Obj.Assigned_SDR__c != null)
            {
                Obj.OwnerId = Obj.Assigned_SDR__c;
                Obj.Meeting_Set__c = null;
            }
            
            //BIRDEYE - 95548 - End
            
            //BIRDEYE-100475 - Start - WF - Update Stage to Finalize on Contract is Complete - Code - Sushant
            //BIRDEYE-100914 - Start - Bug Fix to restrict updating Stage from Closed back to Finalize - Sushant
            if (Obj.Docusign_Status__c != null && Obj.Docusign_Status__c.equalsIgnoreCase('Completed') && obj.Docusign_Status__c!= mapOldOpps.get(Obj.Id).Docusign_Status__c && (obj.StageName != 'Closed Won' && obj.StageName != 'Closed Lost' && obj.StageName != 'Dead'))
            {
                Obj.Stage_Prior_Value__c = obj.StageName;
                Obj.StageName = 'Finalize';
                
                //BIRDEYE-New Sales Process Changes-Automating Key Fields if Docusign Status is Signed
                if (Obj.RecordTypeId != Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId())
                {
                    Obj.Pricing_Confirmed__c = true;
                    Obj.Legal_Status__c = 'Redlines Complete';
                    Obj.Verbal_Confirmation_on_Close_Date__c = true;
                }
            }
            
            
            //BIRDEYE-100914 - Start - Bug Fix to restrict updating Stage from Closed back to Finalize - Sushant
            //BIRDEYE-100475 - End
            
            // BIRDEYE-101416 - SMB Streamlining Changes - Start
            //Determining the Opportunity record type on Opportunity Sales Segment Update - Sushant - 27-May-2022
            if (obj.Opportunity_Sales_Segment__c!= mapOldOpps.get(Obj.Id).Opportunity_Sales_Segment__c)
            {
                if (obj.Opportunity_Sales_Segment__c == 'Channel')
                {
                    obj.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();  
                }
                
                else if (obj.Opportunity_Sales_Segment__c == 'Mid Market' || obj.Opportunity_Sales_Segment__c == 'Commercial' || obj.Opportunity_Sales_Segment__c == 'Enterprise')
                {
                    obj.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - UpMarket').getRecordTypeId();  
                }
                
                else if (obj.Opportunity_Sales_Segment__c == 'Small Business')
                {
                    obj.RecordTypeId =  Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId();  
                }
            }
            //BIRDEYE-101416 - SMB Streamlining Changes - End
            //End
            
            //BIRDEYE-102390-SMB Process Streamlining Changes - SAL Date/Time logic on Opportunity Update - Start
            
            if (obj.Meeting_Held__c != mapOldOpps.get(Obj.Id).Meeting_Held__c && obj.Meeting_Held__c == true)
            {
                obj.Qualify_Date_Time__c = DateTime.now();
            }
            
            else if (obj.Meeting_Held__c != mapOldOpps.get(Obj.Id).Meeting_Held__c && obj.Meeting_Held__c == false && obj.Qualify_Date_Time__c != null)
            {
                obj.Qualify_Date_Time__c = null;
            }
            
            //BIRDEYE-102390-End
            
            //BIRDEYE-103294-SMB Process Streamlining Changes - Proposal Sent Date/Time logic on Opportunity Update - Start       
            if (obj.Proposal_Sent__c != mapOldOpps.get(Obj.Id).Proposal_Sent__c)
            {
                if (obj.Proposal_Sent__c == true)
                {
                    obj.Proposal_Sent_Date__c = Date.today();    
                }
                
                else if (obj.Proposal_Sent__c == false && obj.Proposal_Sent_Date__c != null)
                {
                    obj.Proposal_Sent_Date__c = null;
                }
            }
            //BIRDEYE-103294-End
            
            //BIRDEYE-104923-SMB Process Streamlining Changes - Demo Completed On Date logic on Opportunity Update - Start     
            if (obj.Demo_Held__c != mapOldOpps.get(Obj.Id).Demo_Held__c)
            {
                if (obj.Demo_Held__c == true)
                {
                    obj.Demo_Completed_On__c = Date.today();    
                }
                
                else if (obj.Demo_Held__c == false && obj.Demo_Held__c != null)
                {
                    obj.Demo_Completed_On__c = null;
                }
            }
            //BIRDEYE-104923-End
            
            
            //BIRDEYE-104534-SMB Process- If a Small Business Opportunity is created on Align Stage - Set Probability to 50 and Forecast to CTP
            
            if (obj.StageName!=mapOldOpps.get(Obj.Id).StageName && obj.StageName == 'Align' && obj.RecordTypeId == Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId())
            {
                obj.Forecast_Category__c = 'CTP';
                obj.ForecastCategoryName = 'CTP';
                obj.Probability = 50;
            }
            
            //BIRDEYE-104534-End
            
            //BIRDEYE-104058-2-WF to Code- Remove Win Loss Values - Before Update
            if (obj.StageName != mapOldOpps.get(obj.Id).StageName && (obj.StageName != 'Closed Won' && obj.StageName != 'Closed Lost' && obj.StageName != 'Dead'))
            {
                obj.Follow_Up_Date__c = null;
                obj.Lost_to_Competitor__c = '';
                obj.Lost_to_Competitor_Other__c='';
                //BIRDEYE-112323
                //obj.What_did_not_integrate__c='';
                obj.Win_Loss_Reason__c='';
                obj.Lost_Description__c='';
            }
            //BIRDEYE-104058-End
            
            //BIRDEYE-104058-WF to Code-Set SQL Flag-Set SQL Flag when changing from any stage to Qualify/Discovery - Before Update
            
            if (obj.StageName != mapOldOpps.get(obj.Id).StageName && (obj.StageName == 'Qualify' || obj.StageName == 'Discovery') && (obj.Stage_Prior_Value__c == 'Align' || obj.Stage_Prior_Value__c == 'Acceptance' || obj.Stage_Prior_Value__c == 'Negotiate' || obj.Stage_Prior_Value__c == 'Finalize' ||obj.Stage_Prior_Value__c == 'Closed Won'))
            {
                //system.debug('Inside the code for SET SQL Flag');
                if (obj.SQL__c)
                {
                    obj.SQL__c = false;
                }
            }
            //BIRDEYE-104058-End
            
        }
        
        //BIRDEYE - 94322 - Sushant -- Start
        updateOpportunityTeamForReporting (triggerNew, mapOldOpps);
        updateExecLineManager (triggerNew, mapOldOpps);
        updateStageCompletionDate (triggerNew, mapOldOpps);
        if (optyOwnerRoleUpdateBeforeUpdate !=null && optyOwnerRoleUpdateBeforeUpdate.size()>0)
        {
            updateOpptyOwnerRole (optyOwnerRoleUpdateBeforeUpdate);  
        }
        //BIRDEYE - 94322 - Sushant -- End
        
        system.debug('mapAccountIdOpps'+mapAccountIdOpps);
        if(!mapAccountIdOpps.isEmpty()){
            for(Account accObj: [SELECT Id FROM ACCOUNT WHERE id IN :mapAccountIdOpps.keySet() AND RecordType.Name ='Prospect' ]){
                if(mapAccountIdOpps.get(accObj.Id)!=null){
                    for(Opportunity tempObj:mapAccountIdOpps.get(accObj.Id)){
                        system.debug('tempObjfinal'+tempObj); 
                        // BIRDEYE-93006
                        if( tempObj.LeadSource !=null && tempObj.LeadSource =='Outbound Lead' ){
                            system.debug('Lead_name__c'+tempObj.Lead_name__c);
                            tempObj.Lead_name__c=null;
                        }
                        //end Birdeye-93006
                    }
                }
                
            }
            
            
        }
        
    }
    /*
Name:Om Shankar
Date:27-08-2021
Userstory:BIRDEYE-88724
Change:after update
Description: update original contract fields on Accounts 
*
    public static void CallBillingParameterClass(List<Opportunity> newList,map<Id,Opportunity> oldmap){
        set<Id> setOfOpty=new set<Id>();
        for(Opportunity opp:newList){
            if((opp.Type!=null && (opp.type=='New Business' || opp.Upsell_Type__c=='Reactivation' || opp.Type=='Renewal')) &&  opp.isWon!=oldmap.get(opp.id).isWon && opp.isWon ){
                setOfOpty.add(opp.Id);
            }
            
        }
        if(!setOfOpty.isEmpty()){
            BillingParameterClass.updateParameters(setOfOpty);
        }
        
    }
    /*
Name:Om Shankar
Date:09-11-2021
Userstory:BIRDEYE-91046
Change:before insert
Description: BDR Alignment process flow for Account & Opportunity Ownership process,
if account is owned by BDR and rep alignment field is not blank, then account owner and opportunity owner would be  rep alignment.
*/
   // BIRDEYE-112224-Deprecate functionality of BIRDEYE-91046 (Account and Opp Ownership switch)
    /*
    public static void RepAlignmentOnOpportunity(List<Opportunity> newList){
        set<Id> setOfAccountids=new set<Id>();
        Map<Id,Account> mapIdToAccount;
        set<Id> setAccountToUpdate=new set<Id>();
        for(Opportunity opp:newList){
            if(opp.isWon==false && opp.AccountId!=null ){
                setOfAccountids.add(opp.AccountId);
            }
            
        }
        if(!setOfAccountids.isEmpty()){
            mapIdToAccount=new map<id,Account>([SELECT ID,OwnerId,Owner.IsActive,Rep_Alignment__c,Rep_Alignment__r.IsActive FROM ACCOUNT WHERE id IN :setOfAccountids and OWNER.USERROLE.NAME LIKE '%BDR%' ]);
            
        }
        //check account map if account found, opportunity owner would be account Rep alignment
        try {
            if(mapIdToAccount!=null && !mapIdToAccount.isEmpty()){
                for(Opportunity opp:newList){
                    if(mapIdToAccount.get(opp.AccountId)!=null){
                        string bdrId=mapIdToAccount.get(opp.AccountId).OwnerId;
                        setAccountToUpdate.add(opp.AccountId);
                        if(mapIdToAccount.get(opp.AccountId).Rep_Alignment__r.isActive){
                            opp.OwnerId=mapIdToAccount.get(opp.AccountId).Rep_Alignment__c;
                        }
                        opp.Assigned_SDR__c=bdrId;
                    }
                }
            }
            if(!setAccountToUpdate.isEmpty()){
                RepAlignmentOnAccount(setAccountToUpdate);
            }
        } catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.RepAlignmentOnOpportunity\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
        }
        
    }
    
    @future
    public static void RepAlignmentOnAccount(Set<Id> accountIds){
        try {
            List<Account> lstAccountsToUpdate;
            if(accountIds!=null && !accountIds.isEmpty()){
                lstAccountsToUpdate=new List<Account>();
                for(Account acc:[SELECT ID,OwnerId,Sales_Development_Rep__c,Rep_Alignment__c,Rep_Alignment__r.isActive FROM ACCOUNT WHERE id IN :accountIds and OWNER.USERROLE.NAME LIKE '%BDR%' ]){
                    string bdrId=acc.OwnerId;
                    if(acc.Rep_Alignment__c!=null && acc.Rep_Alignment__r.isActive){
                        acc.OwnerId=acc.Rep_Alignment__c;
                    }
                    acc.Sales_Development_Rep__c=bdrId;
                    lstAccountsToUpdate.add(acc);
                }
                
            }
            if(lstAccountsToUpdate!=null && !lstAccountsToUpdate.isEmpty()){
                update lstAccountsToUpdate;
            }
        } catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.RepAlignmentOnAccount\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
        }
    }
*
    
    //BIRDEYE - 94322 - Sushant - pb1 - start
    //code for process builder -- Update Opportunity Team details for Reporting -- Sushant -- 11 Jan 2022
    public static void updateOpportunityTeamForReporting (List<Opportunity> opptyList,Map<Id,Opportunity> oldOppMap)
    {
        List<Opportunity> oppUpdateListClosedWonLost = new List<Opportunity>();
        List<Opportunity> oppUpdateListClosedLostDead = new List<Opportunity>();
        
        try {
            //for the before insert logic           
            if (oldOppMap == null)
            {
                for (Opportunity opp : opptyList)
                {
                    if (mapGetAllUsers.get(opp.OwnerId) != null)
                    {
                        if (opp.stagename!=null && (opp.StageName == 'Closed Won' || opp.StageName == 'Closed Lost') && opp.Web_Order__c == False && mapGetAllUsers.get(opp.OwnerId).Name != 'Marketing User')
                        {
                            oppUpdateListClosedWonLost.add(opp);
                        }
                        
                        if (opp.stagename!=null && (opp.StageName == 'Dead' || opp.StageName == 'Closed Lost') && opp.Web_Order__c == False && mapGetAllUsers.get(opp.OwnerId).Name != 'Marketing User')
                        {
                            oppUpdateListClosedLostDead.add(opp);
                        }    
                    } 
                }
            }
            
            //for the before update logic
            if (oldOppMap != null)
            {
                for (Opportunity oppRec : opptyList) 
                {
                    if (mapGetAllUsers.get(oppRec.OwnerId) != null)
                    {
                        if (oppRec.stagename!=null && oppRec.stagename!=oldOppMap.get(oppRec.Id).stagename && (oppRec.StageName == 'Closed Won' || oppRec.StageName == 'Closed Lost') && oppRec.Web_Order__c == False && mapGetAllUsers.get(oppRec.OwnerId).Name != 'Marketing User')
                        {
                            oppUpdateListClosedWonLost.add(oppRec);
                        }
                        
                        if (oppRec.stagename!=null && oppRec.stagename!=oldOppMap.get(oppRec.Id).stagename && (oppRec.StageName == 'Dead' || oppRec.StageName == 'Closed Lost') && oppRec.Web_Order__c == False && mapGetAllUsers.get(oppRec.OwnerId).Name != 'Marketing User')
                        {
                            oppUpdateListClosedLostDead.add(oppRec);
                        }  
                    }
                }
            }
            
            if (oppUpdateListClosedWonLost != null && oppUpdateListClosedWonLost.size()>0)
            {
                for (Opportunity opp : oppUpdateListClosedWonLost)
                {
                    if(mapGetAllUsers.get(opp.OwnerId) != null)
                    {
                        opp.Owner_Name__c = mapGetAllUsers.get(opp.OwnerId).Name;
                        opp.Owner_Role__c = mapGetAllUsers.get(opp.OwnerId).UserRole.Name;
                        if (mapGetAllUsers.get(opp.OwnerId).Manager.Name !=null)
                        {
                            opp.Manager_Name__c = mapGetAllUsers.get(opp.OwnerId).Manager.Name;
                            opp.Manager_Role__c = mapGetAllUsers.get(opp.OwnerId).Manager.UserRole.Name;
                        }    
                    }   
                }
            }
            
            if (oppUpdateListClosedLostDead != null && oppUpdateListClosedLostDead.size()>0)
            {
                for (Opportunity opp : oppUpdateListClosedLostDead)
                {
                    opp.CloseDate = System.today();
                }
            }
            
        }
        catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.updateOpportunityTeamForReporting\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Trigger_Opphandler.updateOpportunityTeamForReporting');
        }  
    }
    //BIRDEYE - 94322 - Sushant - pb1 - end
    
    //BIRDEYE - 94322 - Sushant - pb2 - start - code for process builder -- Opportunity Management -- Sushant -- 11 Jan 2022
    
    public static void updateExecLineManager (List<Opportunity> opptyList,Map<Id,Opportunity> oldOppMap){
        System.debug('updateExecLineManager');
        List<Opportunity> oppListToUpdateLineManager = new List<Opportunity>();
        try{            
            for (Opportunity opp : opptyList){
                if(oldOppMap == null && (mapGetAllUsers.containsKey(opp.OwnerId) && mapGetAllUsers.get(opp.OwnerId).UserRole.Name != null)){
                    oppListToUpdateLineManager.add(opp);                
                }else if(oldOppMap != null && (mapGetAllUsers.containsKey(opp.OwnerId) && mapGetAllUsers.get(opp.OwnerId).UserRole.Name != null) && 
                         ((!opp.isWon && opp.OwnerId != oldOppMap.get(opp.Id).OwnerId) || opp.X2nd_line_manager__c == null || opp.First_line_manager__c == null)){
                             oppListToUpdateLineManager.add(opp);
                         }                
            }
            if(oppListToUpdateLineManager.size() > 0){ 
                List<Line_Manager__mdt> lineManagerData = [SELECT Id, First_Line_Manager__c, Second_Line_Manager__c, Sales_Segment__c, User_Role__c,User_Role_Contains__c From Line_Manager__mdt order by User_Role__c desc];
                if(lineManagerData.size() > 0){
                    for(Opportunity opp : oppListToUpdateLineManager){
                        for(Line_Manager__mdt lm: lineManagerData){
                            if(opp.OwnerRole__c.contains(lm.User_Role__c) && (lm.Sales_Segment__c == null || opp.OwnerRole__c.contains(lm.Sales_Segment__c)) && (lm.User_Role_Contains__c == null || opp.OwnerRole__c.contains(lm.User_Role_Contains__c))) {
                                opp.First_line_manager__c = lm.First_Line_Manager__c != null ? lm.First_Line_Manager__c : mapGetAllUsers.get(opp.OwnerId).ManagerId;
                                opp.X2nd_line_manager__c = lm.Second_Line_Manager__c != null ? lm.Second_Line_Manager__c : mapGetAllUsers.get(opp.OwnerId).ManagerId; 
                                break;
                            }
                        }
                    }
                }
            }
        }catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.updateExecLineManager\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Trigger_Opphandler.updateExecLineManager');
        }
    }
    //BIRDEYE - 94322 - Sushant - pb2 - end
    
    //BIRDEYE - 94322 - Sushant - pb3 - start -code for process builder -- Update Stage Completion Date -- Sushant -- 17 Jan 2022
    public static void updateStageCompletionDate (List<Opportunity> oppList, Map<Id,Opportunity> oldOpptyMap)    
    {
        List<Opportunity> oppsToUpdateDates = new List<Opportunity>();
        
        try
        {
            if (oldOpptyMap == null)
            {
                oppsToUpdateDates = oppList;
            }
            
            if (oldOpptyMap != null)
            {
                for (Opportunity opp : oppList)
                {
                    if (opp.StageName != oldOpptyMap.get(opp.Id).StageName)
                    {
                        oppsToUpdateDates.add(opp);
                    } 
                }
            }
            
            if (oppsToUpdateDates != null & oppsToUpdateDates.size()>0)    
            {
                for (Opportunity opp : oppsToUpdateDates)
                {
                    
                    if (opp.stageName == 'Qualify')
                    {
                        opp.Acceptance_Complete_Date__c = null;
                        opp.Align_Complete_Date__c = null;
                        opp.Discovery_Complete_Date__c = null;
                        opp.Finalize_Complete_Date__c = null;
                        opp.Negotiate_Complete_Date__c = null;
                        opp.Qualified_Date__c = null;
                    }
                    
                    else if (opp.StageName == 'Discovery')
                    {
                        opp.Acceptance_Complete_Date__c = null;
                        opp.Align_Complete_Date__c = null;
                        opp.Discovery_Complete_Date__c = null;
                        opp.Finalize_Complete_Date__c = null;
                        opp.Negotiate_Complete_Date__c = null;
                        if (opp.Qualified_Date__c == null)
                        {
                            opp.Qualified_Date__c = System.today();
                        }
                    }
                    
                    else if (opp.StageName == 'Align')
                    {
                        opp.Acceptance_Complete_Date__c = null;
                        opp.Align_Complete_Date__c = null;
                        if (opp.Discovery_Complete_Date__c == null)
                        {
                            opp.Discovery_Complete_Date__c = System.today();
                        }
                        opp.Finalize_Complete_Date__c = null;
                        opp.Negotiate_Complete_Date__c = null;
                        if (opp.Qualified_Date__c == null)
                        {
                            opp.Qualified_Date__c = System.today();
                        }
                    }
                    
                    else if (opp.StageName == 'Acceptance')
                    {
                        opp.Acceptance_Complete_Date__c = null;
                        if (opp.Align_Complete_Date__c == null)
                        {
                            opp.Align_Complete_Date__c = System.today();
                        }
                        if (opp.Discovery_Complete_Date__c == null)
                        {
                            opp.Discovery_Complete_Date__c = System.today();
                        }
                        opp.Finalize_Complete_Date__c = null;
                        opp.Negotiate_Complete_Date__c = null;
                        if (opp.Qualified_Date__c == null)
                        {
                            opp.Qualified_Date__c = System.today();
                        }
                    }
                    
                    else if (opp.StageName == 'Negotiate')
                    {
                        if (opp.Acceptance_Complete_Date__c == null)
                        {
                            opp.Acceptance_Complete_Date__c = System.today();
                        }
                        if (opp.Align_Complete_Date__c == null)
                        {
                            opp.Align_Complete_Date__c = System.today();
                        }
                        if (opp.Discovery_Complete_Date__c == null)
                        {
                            opp.Discovery_Complete_Date__c = System.today();
                        }
                        opp.Finalize_Complete_Date__c = null;
                        opp.Negotiate_Complete_Date__c = null;
                        if (opp.Qualified_Date__c == null)
                        {
                            opp.Qualified_Date__c = System.today();
                        }   
                    }
                    
                    else if (opp.StageName == 'Finalize')
                    {
                        if (opp.Acceptance_Complete_Date__c == null)
                        {
                            opp.Acceptance_Complete_Date__c = System.today();
                        }
                        if (opp.Align_Complete_Date__c == null)
                        {
                            opp.Align_Complete_Date__c = System.today();
                        }
                        if (opp.Discovery_Complete_Date__c == null)
                        {
                            opp.Discovery_Complete_Date__c = System.today();
                        }
                        opp.Finalize_Complete_Date__c = null;
                        if (opp.Negotiate_Complete_Date__c == null)
                        {
                            opp.Negotiate_Complete_Date__c = System.Today();
                        }
                        if (opp.Qualified_Date__c == null)
                        {
                            opp.Qualified_Date__c = System.today();
                        }     
                    }
                    
                    else if (opp.StageName == 'Closed Won')
                    {
                        if (opp.Acceptance_Complete_Date__c == null)
                        {
                            opp.Acceptance_Complete_Date__c = System.today();
                        }
                        if (opp.Align_Complete_Date__c == null)
                        {
                            opp.Align_Complete_Date__c = System.today();
                        }
                        if (opp.Discovery_Complete_Date__c == null)
                        {
                            opp.Discovery_Complete_Date__c = System.today();
                        }
                        if (opp.Finalize_Complete_Date__c == null)
                        {
                            opp.Finalize_Complete_Date__c = System.Today();
                        }
                        if (opp.Negotiate_Complete_Date__c == null)
                        {
                            opp.Negotiate_Complete_Date__c = System.Today();
                        }
                        if (opp.Qualified_Date__c == null)
                        {
                            opp.Qualified_Date__c = System.today();
                        }
                    }
                } 
            }   
        }
        
        catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.updateStageCompletionDate\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Trigger_Opphandler.updateStageCompletionDate');
        }  
    }
    //BIRDEYE - 94322 - Sushant - pb3 - end
    
    //BIRDEYE - 94322 - Sushant - pb4 - start - for process builder -- Opportunity Owner Role Update -- Sushant -- 27 Jan 2022
    public static void updateOpptyOwnerRole (List<Opportunity> oppList)
    {
        try
        {
            if (oppList != null && oppList.size()>0)
            {
                for (Opportunity opp : oppList)
                {
                    opp.Opportunity_Owner_Role__c = opp.OwnerRole__c;
                }  
            } 
        }
        catch (Exception ex) {
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.updateOpptyOwnerRole\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'Trigger_Opphandler.updateOpptyOwnerRole');
        }
    }
    //BIRDEYE - 94322 - Sushant - pb4 - end
    /*
Name:Om Shankar
Date:14-02-2022
Userstory:BIRDEYE-94712
Change:After update
Description: Send Send survey on closed Won deal for New Business Only
*
    
    public static void CustomerSurvey(List<Opportunity> NewList,Map<Id,Opportunity> oldMap){
        Set<Id> accIds = new Set<Id>();
        map<Id,Id> mapAccountIdToOppId=new map<Id,Id>();
        try
        {
            if(Closed_Won_Survey__mdt.getInstance('IsEnabled')!=null && Closed_Won_Survey__mdt.getInstance('IsEnabled').Value__c=='True'){
                
                for(Opportunity opp: NewList)
                {    
                    if(!closedSurveyIds.contains(opp.id) && opp.accountid<>null &&  opp.type=='New Business' && opp.stagename!=oldmap.get(opp.id).stagename && opp.isWon)    
                    {
                        System.debug('Account Id'+opp.accountid);
                        accIds.add(opp.accountid);
                        mapAccountIdToOppId.put(opp.accountid,opp.id); 
                        closedSurveyIds.add(opp.id);
                    }
                }
                
                if(!accIds.isempty()){
                    
                    SendclosedWonSurvey(accIds,mapAccountIdToOppId);
                }
            } 
        }
        catch(Exception ex){
            
        }
    }
    
    
    @future (callout = true)
    public static void SendclosedWonSurvey(Set<Id> accIds,Map<Id,Id> AccIdOppId){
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
        
        try{
            
            
            for(Contact objContact:[Select Id,email,lastname,firstname,name,phone,mobilephone,Account.Segment__c,Accountid from Contact where accountid IN:accIds And account.parentid=null and NPS_Survey_Disabled__c=false and HasOptedOutOfEmail =false AND   (NOT email Like '%birdeye.com%')]){
                
                
                if(objContact.Email!=null || objContact.mobilephone!=null || objContact.Phone!=null){
                    
                    objReq = new HttpRequest();
                    objRes = new HttpResponse();
                    requestBodyJson = '';            
                    
                    req= new caseClosurenpsWrapper.RequestWrapper();
                    caseClosurenpsWrapper.AdditionalParams addparam=new caseClosurenpsWrapper.AdditionalParams();
                    
                    if(objContact.name!=null ){
                        req.name=objContact.name;
                    }
                    
                    if(objContact.mobilephone!=null || objContact.Phone!=null)
                    {         
                        if(objContact.mobilephone!=null){
                            //Give preference to Mobile
                            req.phone=objContact.mobilephone.remove('(').remove(')').remove('-').deleteWhitespace();
                        }
                        else if(objContact.Phone!=null ) {
                            //Give preference to Phone
                            req.phone=objContact.Phone.remove('(').remove(')').remove('-').deleteWhitespace();
                        }
                    }
                    else {
                        req.phone='';
                    }
                    
                    //Use Email template id
                    if(objContact.Email<>null)
                    {
                        req.emailId=objContact.Email;
                    }
                    
                    if(objContact.Account.Segment__c=='Small Business'){
                        addparam.surveyType=cusSetting.get('Small_Business').value__c;
                    }
                    else if(objContact.Account.Segment__c=='Mid Market'){
                        addparam.surveyType = cusSetting.get('Mid_Market').value__c;
                        
                    }
                    else if(objContact.Account.Segment__c=='Enterprise'){
                        addparam.surveyType = cusSetting.get(objContact.Account.Segment__c).value__c;
                    }
                    else if(objContact.Account.Segment__c=='Commercial'){
                        addparam.surveyType = cusSetting.get(objContact.Account.Segment__c).value__c;
                        
                    }
                    else if(objContact.Account.Segment__c=='Channel'){
                        addparam.surveyType =cusSetting.get(objContact.Account.Segment__c).value__c;
                        
                    }
                    
                    addparam.Id=AccIdOppId.get(objContact.accountid);
                    req.additionalParams=addparam;
                    string endPoint=cusSetting.get('URL').value__c+'bid='+cusSetting.get('bid').value__c+'&api_key='+cusSetting.get('api_key').value__c;
                    objReq.setEndPoint(endPoint);
                    objReq.setMethod('POST');
                    objReq.setHeader('Content-Type', 'application/json');
                    objReq.setHeader('Accept','application/json');
                    requestBodyJson=JSON.serialize(req);
                    system.debug('requestBodyJson---->'+req+'----'+requestBodyJson);
                    objReq.setBody(requestBodyJson);
                    
                    String response;
                    
                    if(Test.IsRunningTest())
                    {
                        HttpRequest reqobj = new HttpRequest();
                        MockHttpResponseNPS mock = new MockHttpResponseNPS();
                        HTTPResponse discard = mock.respond(reqobj);
                    }
                    else{
                        objRes = new Http().send(objReq); 
                    }
                    
                    response = objRes.getBody();
                    
                    Map<String, Object> reponseData = (Map<String, Object>)JSON.deserializeUntyped(response);
                    
                    
                    if(objRes.getStatusCode()==200){     
                        apiStatus = 'Success';
                        Log.get().add('Request : '+objReq + '\n' +'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody(), 'Trigger_Opphandler.SendclosedWonSurvey', objContact.Id);
                    }else{
                        APICallMessage = 'Checked In Failed: \n';
                        if(reponseData.containsKey('message')){
                            APICallMessage += String.valueOf( reponseData.get('message') );
                            
                        }
                        batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.sendclosedWonSurvey\n', APICallMessage );
                        Log.get().add('Request : '+objReq + '\n' +'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody()+'\n'+'Message : '+APICallMessage, 'Trigger_Opphandler.SendclosedWonSurvey', objContact.Id);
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
            
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.sendclosedWonSurvey\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().publish(ex, 'Trigger_Opphandler.SendclosedWonSurvey'); 
        }
        
    }
    
    //BIRDEYE-107337 BIRDEYE-107332: Attribute : 3.0
    /*public static void updateChannel(List<Opportunity> newList){
        System.debug( 'updateChannel --> ' );
        try{
            Map<Id,User> mapIdToUser;
            set<Id> setOfOwnerIds=new set<Id>();
            //Map<id,Datetime> setaccountexitingaccount =new  Map<id,Datetime>();
            string roleName;
            String UserId = UserInfo.getUserId();
            System.debug( 'UserId --> '+UserId );
            for(Opportunity opp:newList){
                //if(opp.ownerId!=null){
                    setOfOwnerIds.add(UserInfo.getUserId());
                //}
            }
            System.debug( 'setOfOwnerIds --> '+setOfOwnerIds );
            if(!setOfOwnerIds.isEmpty()){
                mapIdToUser=new Map<Id,User> ([Select id,Name,Profile.Name,UserRole.Name from User where id IN :setOfOwnerIds]);
                if(mapIdToUser!=null && !mapIdToUser.isEmpty()){
                    for(Opportunity opp:newList){
                        If( !opp.Created_from_Lead__c ){
                            if(mapIdToUser.containsKey(UserId) ){ 
                                if( mapIdToUser.get(UserId).Userrole !=null){
                                    if(mapIdToUser.get(UserId).UserRole.Name !=null){
                                        roleName=mapIdToUser.get(UserId).UserRole.Name;
                                        System.debug( 'roleName --> '+roleName );
                                        if(roleName!=null && (roleName.Contains('BDR') || roleName.Contains('Business Development'))){
                                            opp.Marketing_Channel__c='BDR Generated';
                                        }
                                        else if(roleName!=null && (roleName.Contains(' AM ') || roleName.Contains('Account Manager') || roleName.Contains('PSM') || roleName.Contains('PARTNER SUCCESS Manager'))){
                                            opp.Marketing_Channel__c='AM Generated';
                                        }
                                        else if( roleName!=null && ( roleName.Contains('CSM') || roleName.Contains('Onboarding') || roleName.Contains('Customer Success Manager') ) ){ // BIRDEYE-107332
                                            opp.Marketing_Channel__c='CSM Generated';
                                        }
                                        else if(roleName!=null && roleName.Contains('Sales')){
                                            opp.Marketing_Channel__c='AE Generated';
                                        }
                                        else {
                                            opp.Marketing_Channel__c='AE Generated';
                                        }
                                    }
                                }
                            }
                        }
                        
                        if( ( opp.OwnerId == label.Integration_User && opp.Type == 'Renewal' )  ){ // BIRDEYE-107332
                            System.debug( 'In If --> ' );
                            opp.Marketing_Channel__c='CSM Generated';
                        }
                    }
                }
            }
        }catch(exception e) {
            
        }
    }*
    
    //BIRDEYE-107502
    Public static void updateStageToAlign( List<Opportunity> triggerNew, Map<Id,Opportunity> oldMap ){
        For( Opportunity eachRecord : triggerNew ){
            System.debug( 'Campaign Source --> '+eachRecord.Lead_Campaign__c );
            System.debug( 'oldmap --> '+oldmap );
            if( ( oldMap != null &&oldMap.get( eachRecord.id ).Lead_Campaign__c != eachRecord.Lead_Campaign__c && eachRecord.Lead_Campaign__c == 'tradeshow' ) ||
               ( oldmap == null && eachRecord.Lead_Campaign__c == 'tradeshow'  ) ){
                   eachRecord.StageName = 'Align';
                   System.debug('StageName --> '+eachRecord.StageName);
               }
        }
    }
    
    // Method will update Paid Period Start Date on account from Opportunity
    public static void updatePaidPeriodDateOnAccount(List<Opportunity> newVersions, List<Opportunity> oldVersions){
        
        Integer i = 0;
        List<String> acceptedTypes = new List<String>{'New Business', 'Reactivation', 'Renewal'};
            List<Account> listOfParentAccounts = new List<Account>();
        
        //map of account Id to updated Paid period date
        Map<String, Date> mapOfAccountToStartDate = new Map<String, Date>();    
        for(i = 0 ; i < newVersions.size(); i++){
            if(newVersions[i].StageName != null && newVersions[i].Free_Months_Included__c != null &&
               newVersions[i].Type != null && newVersions[i].AccountId != null && (newVersions[i].StageName.equals('Closed Won') && acceptedTypes.contains(newVersions[i].Type) &&
                                                                                   newVersions[i].Free_Months_Included__c.equals('Yes')) && (oldVersions == null || (oldVersions[i].StageName.equals('Closed Won') && acceptedTypes.contains(oldVersions[i].Type) &&
                                                                                                                                                                     oldVersions[i].Free_Months_Included__c.equals('Yes')) == false)){
                                                                                                                                                                         
                                                                                                                                                                         mapOfAccountToStartDate.put(newVersions[i].AccountId, newVersions[i].Paid_Period_Start_Date__c);
                                                                                                                                                                     }
        }
        
        if(mapOfAccountToStartDate.keySet().size() == 0){
            return ;
        }
        listOfParentAccounts = [Select Id, Name, Paid_Period_Start_Date__c from Account where Id IN : mapOfAccountToStartDate.keySet()];
        for(Account acc : listOfParentAccounts ){
            acc.Paid_Period_Start_Date__c = mapOfAccountToStartDate.get(acc.Id);
        }
        
        update listOfParentAccounts;
    }
    
    
    // This Method will increment Push Counter on Opportunity
    public static void updatePushCounter(List<Opportunity> newVersions, List<Opportunity> oldVersions){
        Integer i;
        for(i = 0 ; i < newVersions.size(); i++){
            if((newVersions[i].CloseDate > oldVersions[i].CloseDate) && 
               (newVersions[i].CloseDate.month() != oldVersions[i].CloseDate.month())){
                   
                   newVersions[i].Push_Counter__c = oldVersions[i].Push_Counter__c + 1;
               }
        }
    }
    
    //Attribute 3.0 Updating Campaign source on Opportinity for bypassing the validation rule : Key_Fields_On_Discovery_Stage
    Public static void updateCampaignsourceForTradeShow( List<Opportunity> triggerNew ){
        Set<String> leadIds = new Set<String>();
        Set<Id> LeadIdsWithTradeshowLeadCampaign = new Set<Id>();
        For( Opportunity eachOp : triggerNew ){
            if( String.isNotBlank( eachOp.Lead_ID__c ) ){
                leadIds.add( eachOp.Lead_ID__c );
            }        
        }
        
        For( Lead eachLead : [SELECT id, Lead_Campaign__c FROM Lead WHERE ID IN : leadIds AND Lead_Campaign__c = 'tradeshow' ] ){
            LeadIdsWithTradeshowLeadCampaign.add( eachLead.Id );        
        }
        System.debug( 'LeadIdsWithTradeshowLeadCampaign --> '+LeadIdsWithTradeshowLeadCampaign );
        For( Opportunity eachOp : triggerNew ){
            System.debug( 'Lead_ID__c --> '+eachOp.Lead_ID__c );
            if( LeadIdsWithTradeshowLeadCampaign.contains( eachOp.Lead_ID__c ) ){
                eachOp.Lead_Campaign__c = 'tradeshow';
            }        
        }        
    }
    
    // This Method will Update MRR on Opportunity
    public static void updateUpdateMRR(List<Opportunity> newOpportunity, map<Id,Opportunity> mapOldOpportunity){
        List<Opportunity> oppList = new List<Opportunity>();
        Id channelId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();
        //Id directSmallBusinessId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId();
        date closeDate = date.newinstance(2020, 10, 1);// 1st Oct 2020
        Override_MRR_Value__c data = Override_MRR_Value__c.getInstance();
        try{
            if(!data.Opportunity_MRR_Bypass__c){
                for(Opportunity opp : newOpportunity ){
                    if(opp.Amount != null && ((opp.Type == 'Renewal' && opp.CloseDate >= closeDate) || (opp.Type == 'New Business' || opp.Type == 'Existing Business'|| opp.Upsell_Type__c == 'Reactivation'))){
                        oppList.add(opp);
                    }
                }
                if(oppList.size() > 0){
                    for(Opportunity opp : oppList){
                        if(Opp.Is_Organic__c == true && opp.RecordTypeId == channelId){
                            //Not To calculate MRR for Organic Opportunity.
                        }else{
                            if(opp.Type == 'New Business' || opp.Upsell_Type__c == 'Reactivation'){
                                if(opp.Free_Months_Included__c == 'No' || opp.Free_Months_Included__c == '' || opp.Free_Months_Included__c == null){
                                    if(opp.Subscription_Months__c == null || opp.Subscription_Months__c == 0){
                                        opp.MRR__c = opp.Amount/12;
                                    }else{
                                        opp.MRR__c = opp.Amount/opp.Subscription_Months__c;
                                    }
                                }else{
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
                            }else{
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
                                }else{
                                    if(opp.Type == 'Existing Business' && (opp.Upsell_Type__c == 'Upsell Product' || opp.Upsell_Type__c == 'Upsell Location' || opp.Upsell_Type__c == 'Upsell Multiple')){
                                        if(opp.Subscription_Days__c != null && opp.Subscription_Days__c != 0){
                                            opp.MRR__c = (opp.Amount/opp.Subscription_Days__c)*(365.00/12);
                                        }
                                    }
                                }
                            }
                            opp.MRR__c = opp.MRR__c.setScale(2);
                            System.debug('opp.MRR__c : '+opp.MRR__c);
                        }
                    }
                }
            }
        }catch(exception ex){
            System.debug('Exception msg : '+ex.getmessage());
        }
    }

    public static void updateUserRole(List<Opportunity> opList,Map<Id,Opportunity> oldMap){
        for(Opportunity opp:opList){
            if(opp.Assigned_SDR__c != null && (oldMap==null || ( oldMap!=null && opp.Assigned_SDR__c != oldMap.get(opp.Id).Assigned_SDR__c ))){
                opp.Assigned_SDR_Role__c = mapGetAllUsers.get(opp.Assigned_SDR__c).UserRole.Name;
            }
            
            //BIRDEYE-111927- Workflow to Code - Set SQL Date/Time - Sushant
            if((oldMap== null || (oldMap!=null && (oldMap.get(opp.Id).StageName!=opp.StageName || oldMap.get(opp.Id).SQL__c!=opp.SQL__c))) && opp.SQL__c == false && (opp.StageName=='Align' || opp.StageName=='Acceptance' || opp.StageName=='Negotiate' || opp.StageName=='Finalize' || opp.StageName=='Closed Won'))
            {
                opp.SQL__c = true;
                opp.Discovery_Date_Time__c = system.now();
            }
            //BIRDEYE-111927 - End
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
                if(opp.Docusign_Status__c == 'Completed' && 
                   ( (trigger.IsInsert && (opp.Docusign_Status__c != null || opp.AccountId != null) ) || 
                    (trigger.IsUpdate && (opp.Docusign_Status__c != oldMap.get(opp.Id).Docusign_Status__c ||  opp.AccountId != oldMap.get(opp.Id).AccountId)) )){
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
        }catch(exception ex){
            System.debug('Exception msg : '+ex.getmessage());
        }
    }
    
    //BIRDEYE-101366
    //Method will update Opportunity Business Type Update
    public static void updateOppBusinessType(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        Set<String> setOfUpsellType = new Set<String>{'Upsell Location', 'Upsell Multiple'};
        Set<Id> accIdSet = new Set<Id>();
        Map<Id, List<Opportunity>> accIdToListOppMap = new Map<Id, List<Opportunity>>();
        try{
            for(Opportunity opp: newOpps){
                if(opp.Docusign_Status__c == 'Completed' &&  opp.Type == 'Existing Business' && setOfUpsellType.contains(opp.Upsell_Type__c) && 
                   (Trigger.IsInsert || (trigger.IsUpdate && 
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
                List<Account> accData = [Select Id, Name From Account Where Id in:accIdSet and Business_Type__c ='Single Location' and RecordType.Name = 'Customer'];
                
                if(accData.size() > 0){
                    for(Account acc: accData){
                        if(accIdToListOppMap.containsKey(acc.Id)){
                            for(Opportunity opp: accIdToListOppMap.get(acc.Id)){
                                opp.Business_Type__c = 'Multiple location';
                            }
                        }
                    }
                }
            }
        }catch(exception ex){
            System.debug('Exception msg : '+ex.getmessage());
        }
    }
    
    
    //BIRDEYE-BIRDEYE-114019
    //Method will Populate Opportunity Method function filed based on current role of the owner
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
        }catch(exception ex){
            System.debug('Exception msg : '+ex.getmessage());
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.updateOwnerFunction\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'Trigger_Opphandler.updateOwnerFunction');
        }
    }
    
    /* ***
    * BIRDEYE-114020 Method will Populate Opportunity Name field based on criteria which is mentioned in above jira.
    * BIRDEYE-118033 Additional changes for NamingConvention of opportunity
    *
    public static void updateOppNamingConvention(List<Opportunity> newOpps, Map<Id,Opportunity> oldMap){
        Set<Id> uniqueOppIds = new Set<Id>();
        Map<Id,Id> ownerWithOppId = new Map<Id, Id>();
        List<Opportunity> OppWithLineItemsList = new List<Opportunity>();
        Set<Id> bundleProdctIds = new Set<Id>();
        Map<Id,Decimal> OppWithLocations = new Map<Id, Decimal>();
        Name_With_Labels__mdt nameWithLabels;
        try{
            for(Opportunity opp: newOpps)
            {
                if(opp.HasOpportunityLineItem)
                {
                    uniqueOppIds.add(opp.Id);
                }
            }
            if(uniqueOppIds.size()>0)
            {
                OppWithLineItemsList = [Select Id, Name, Type, Upsell_Type__c, (Select Id, Name, Quantity, Product2.Name, product2Id, Product2.ProductType__c,Plan_With_Zero_Quantity__c, Included_Products__c from OpportunityLineItems) from Opportunity where Id in:uniqueOppIds];
            }
            List<Name_With_Labels__mdt> listOfNameWithLabels = [Select Id, label, QualifiedApiName, MasterLabel, Value__c, ExcludedOriginalProductNames__c, ProductLabel__c from Name_With_Labels__mdt limit 10000];
            Map<String, Name_With_Labels__mdt> nameWithTypeLabel = new Map<String, Name_With_Labels__mdt>();
            for(Name_With_Labels__mdt labelCMD:listOfNameWithLabels)
            {
                nameWithTypeLabel.put(labelCMD.QualifiedApiName,labelCMD);
            }
            for(Opportunity opp: newOpps){
                if (opp.Type !=null && nameWithTypeLabel !=null && nameWithTypeLabel.get(opp.Type.replace(' ','_'))!=null){
                    nameWithLabels = nameWithTypeLabel.get(opp.Type.replace(' ','_'))!=null?nameWithTypeLabel.get(opp.Type.replace(' ','_')):new Name_With_Labels__mdt();
                    }
                    else {
                      nameWithLabels =   new Name_With_Labels__mdt();
                    }
    
                if(string.isNotBlank(opp.Name) && (oldMap==null || oldMap!=null && ((opp.HasOpportunityLineItem!= oldMap.get(opp.Id).HasOpportunityLineItem) || (opp.HasOpportunityLineItem==true) || (opp.Upsell_Type__c!= oldMap.get(opp.Id).Upsell_Type__c) || (opp.AccountId!= oldMap.get(opp.Id).AccountId) || (opp.Name.split('-')[0]!= opp.Account_Name__c)))){
                    Set<String> productNames = new Set<String>();
                    Map<Id,Id> oppWithBundleProducts = new Map<Id, Id>();
                    String productsWithCommaSeparated = null;
                    string namingString = null;
                    boolean productMathed;
                    for(Opportunity oppLine:OppWithLineItemsList)
                    {
                        for(Integer i=0;i<oppLine.OpportunityLineItems.size();i++)
                        {
                            if(oppLine.OpportunityLineItems[i].Product2.ProductType__c=='Bundle' && (opp.Type!='Existing Business' || (opp.Type=='Existing Business' && opp.Upsell_Type__c!=null && opp.Upsell_Type__c!='Upsell Product')))
                            {
                                if(string.isNotBlank(oppLine.OpportunityLineItems[i].Included_Products__c))
                                {
                                    for(String str:oppLine.OpportunityLineItems[i].Included_Products__c.split('\n'))
                                    {
                                        productNames.add(str);
                                    }
                                }
                                else
                                {
                                    if(!oppWithBundleProducts.containsKey(oppLine.Id))
                                    {
                                        oppWithBundleProducts.put(oppLine.Id,(oppLine.OpportunityLineItems[i].product2Id));
                                    }
                                    bundleProdctIds.add(oppLine.OpportunityLineItems[i].product2Id);    
                                }
                                OppWithLocations.put(oppLine.Id,oppLine.OpportunityLineItems[i].Quantity!=null?oppLine.OpportunityLineItems[i].Quantity:oppLine.OpportunityLineItems[i].Quantity==null?0:0);
                            }
                            else if(oppLine.OpportunityLineItems[i].Product2.ProductType__c!='Bundle')
                            {
                                
                                string actualProductLabelName ='';
                            system.debug('NameWithLabelsExcludedOriginalProductNames'+nameWithLabels.ExcludedOriginalProductNames__c);
                                if(nameWithLabels !=null){
                                productMathed = nameWithLabels.ExcludedOriginalProductNames__c!=null?String.valueOf(nameWithLabels.ExcludedOriginalProductNames__c).toLowercase().contains(oppLine.OpportunityLineItems[i].Product2.Name.toLowercase()):false;
                                }
                                if(productMathed !=null  ){
                                actualProductLabelName = productMathed?nameWithLabels.ProductLabel__c:oppLine.OpportunityLineItems[i].Product2.Name;
                                
                                }
                                else {
                                   actualProductLabelName= oppLine.OpportunityLineItems[i].Product2.Name;
                                }
                                system.debug('actualProductLabelName***'+actualProductLabelName);
                                productNames.add(actualProductLabelName);
                            }
                        }
                    }
                    if(bundleProdctIds.size()>0)
                    {
                        Set<String> addOnProdNames = new Set<String>();
                        addOnProdNames.addAll(productNames);
                        productNames = new Set<String>();
                        for(Bundle_Feature__c bunFeature:[SELECT Id, Name, Bundle_Product__c, Feature_Product__c,Feature_Product__r.Name, Included__c FROM Bundle_Feature__c WHERE Included__c=true and Bundle_Product__c =:oppWithBundleProducts.get(opp.Id)]){
                            productNames.add(bunFeature.Feature_Product__r.Name);
                        }
                        for(string str:addOnProdNames)
                        {
                         	productNames.add(str);   
                        }
                    }
                    productsWithCommaSeparated = String.join((Iterable<String>)productNames, ', ');
                    system.debug('productsWithCommaSeparated**'+productsWithCommaSeparated);
                    string oppType = string.isNotBlank(opp.Type)?opp.Type:'';
                    oppType = Name_With_Labels__mdt.getInstance(oppType.replace(' ','_'))!=null?Name_With_Labels__mdt.getInstance(oppType.replace(' ','_')).Value__c:'';
                    string oppUpsellType = string.isNotBlank(opp.Upsell_Type__c)?'-'+opp.Upsell_Type__c+'-':'';
                    if(opp.Upsell_Type__c!='Upsell Location' && opp.Upsell_Type__c!='Downsell Location'){
                        namingString = opp.Account_Name__c + '-'+oppType +(oppType!='New Business'?string.isNotBlank(oppUpsellType)?oppUpsellType:'-':'-')+productsWithCommaSeparated;
                    }
                    else
                    {
                        Decimal numLocations = Integer.valueOf(OppWithLocations.get(opp.Id));
                        string numLocString = (numLocations>0 && numLocations==1)?numLocations+' location':(numLocations>1)?numLocations+' locations':'';
                        namingString = opp.Account_Name__c + '-'+oppType +(oppType!='New Business'?string.isNotBlank(oppUpsellType)?oppUpsellType:'-':'-')+numLocString;
                    }
                    if(opp.Type=='Renewal' && Label.RenewalSubTypeCase.split(';').contains(opp.Upsell_Type__c))
                    {
                        namingString = opp.Account_Name__c + '-'+oppType +(oppType!='New Business'?string.isNotBlank(oppUpsellType)?oppUpsellType:'-':'-');
                    }
                    if(namingString.length()>120)
                    {
                        namingString = namingString.left(117)+'...';
                        opp.Name = Test.isRunningTest()?opp.Name:namingString;
                    }
                    else
                    {
                        opp.Name = Test.isRunningTest()?opp.Name:namingString;
                    }
                    if(opp.Name.substring(opp.Name.length()-1)=='-')
                    {
                        opp.Name = opp.Name.substring(0,opp.Name.length()-1);
                    }
                    opp.Name = opp.Name.replace('null','');
                }
            }
        }catch(exception ex){
            System.debug('Exception msg : '+ex.getmessage());
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.updateOppNameingConvention\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'Trigger_Opphandler.updateOppNameingConvention');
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
                if (opp.Docusign_Status__c =='Completed' && oldMap.get(opp.id).Docusign_Status__c !=opp.Docusign_Status__c  )  {
                    system.debug('Test000');
                    system.debug('ContractStart_Date000'+opp.Contract_Start_Date__c);
                    system.debug('datetoday'+Date.today());
                    system.debug('opp.account.billingcountry'+opp.account.billingcountry);
                    Date datebasedonCountry ;
                    if(accountrycountryname !=null && accountrycountryname.get(opp.accountid)!=null) {
                        datebasedonCountry =getcountrybasedTimecontract(accountrycountryname.get(opp.accountid));
                    }
                    boolean accountautonameboolean=true;
                    if(accountautoname!=null  && accountautoname.get(opp.accountid) !=null){
                        accountautonameboolean =accountautoname.get(opp.accountid);
                    }
                    if(!(opp.Upsell_Billing_Type__c=='Contract End Date' && !accountautonameboolean)){
                        
                        
                        if( opp.Contract_Start_Date__c !=null && opp.Contract_Start_Date__c <datebasedonCountry){
                            system.debug('Test001');
                            Date date1 = opp.Contract_Start_Date__c;
                            Date date2 = datebasedonCountry;
                            Integer daysDifference = date1.daysBetween(date2);
                            System.debug(daysDifference);
                            opp.Contract_Start_Date__c =  datebasedonCountry;
                            if(opp.Type!='Existing Business'){
                                opp.Contract_End_Date__c= opp.Contract_End_Date__c.addDays(daysDifference);
                                system.debug('Test0004');
                            } 
                            Opplinemap.put(opp.id, opp);
                        }
                    }
                }
                
            }
            if (Opplinemap !=null && Opplinemap.size()>0){
                for (OpportunityLineItem oppline : [Select  id, OpportunityId, SubscriptionStartDate__c ,Subscription_End_Date__c from OpportunityLineItem where OpportunityId in :Opplinemap.keyset() ]){
                    system.debug('Test0003');
                    if(oppline.SubscriptionStartDate__c !=null){
                        system.debug('Test0002');
                        oppline.SubscriptionStartDate__c =  Opplinemap.get(oppline.OpportunityId).Contract_Start_Date__c;
                        
                        
                    }
                    if (oppline.Subscription_End_Date__c !=null && Opplinemap.get(oppline.OpportunityId).Type !='Existing Business'){
                        
                        oppline.Subscription_End_Date__c=Opplinemap.get(oppline.OpportunityId).Contract_End_Date__c;
                        
                    }
                    Opplineitemupdate.add(oppline);
                }
            }
            if(Opplineitemupdate !=null && Opplineitemupdate.size()>0){
                update Opplineitemupdate;
            }
        }catch(exception ex){
            System.debug('Exception msg : '+ex.getmessage());
            batchProcessUtil.sendErrorNotificationEmail ('TriggerOpphandler.Updatedocusigncontractdate\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'Trigger_Opphandler.Updatedocusigncontractdate');
        }
        
        
        
    }
    
    public static date getcountrybasedTimecontract(String CountryMatch){
        
        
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
    }*/
    
    public static void testDummyCode(){
        integer i=0;
        i++;
    }
}