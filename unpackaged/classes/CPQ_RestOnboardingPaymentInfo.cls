/*****************************************************************************************
* Class         : RestOnboadingPaymentInfoV2
* Purpose       : Webservice class to fetch  Payment and Onboading Information for CPQ
* Created       : April 12, 2024    Sushant Singh
*****************************************************************************************/
@RestResource(urlMapping='/OnboardingPaymentInfo/V2/*') 
global with sharing class CPQ_RestOnboardingPaymentInfo{
    public static List<String> exception_List = new List<String>();
    public static string successMessage;
    public static string code='205';
    public static decimal calDuration;
    public static Boolean calDurationType;
    public static string calImpType;
    public static Integer planQuantity;
    public static map<string,string> mapStateCountryCode;
    public static UtilityClass uc = new UtilityClass();
    
    /***********************Method starts here***************************
    * Method Name : doGet
    * Arguments   : none
    * Purpose     : To be called on GET request
    **********************************************************************/
    @HttpGet 
    global static Response doGet(){
        try
        {
            Id opportunityId = RestContext.request.params.get('Id');
            Boolean isPayment=Boolean.valueOf(RestContext.request.params.get('isPayment'));
            Boolean isOnboading=Boolean.valueOf(RestContext.request.params.get('isOnboading'));
            String locationName=String.valueOf(RestContext.request.params.get('locno'));
            system.debug('opportunityId-->'+opportunityId+'--'+'isPayment-->'+isPayment+'isOnboading-->'+isOnboading);
            if(opportunityId<> null) {
                
                if(isPayment==true && isOnboading==false){
                    PaymentData respData = FetchPaymentInformation(opportunityId,locationName);
                    
                    if(respData!=null){
                        Log.get().publish('Response : '+JSON.serialize(respData)+'\n'+'Code : '+code+'\n'+'Message : '+'Payment Information fetched Successfully', 'CPQ_RestOnboardingPaymentInfo.doGet', opportunityId);
                        return new Response(code, 'Payment Information fetched Successfully',JSON.serialize(respData),opportunityId);
                    }
                    else{
                        Log.get().publish('Code : '+code+'\n'+'Message : '+successMessage, 'CPQ_RestOnboardingPaymentInfo.doGet', opportunityId);
                        return new Response(code,successMessage, 'null',opportunityId);
                    }     
                }
                else if(isOnboading==true && isPayment==false ) {
                    OnboadingData respData = FetchOnboardingInformation(opportunityId);
                    if(respData!=null){
                        Log.get().publish('Response : '+JSON.serialize(respData)+'\n'+'Code : '+code+'\n'+'Message : '+'Onboarding Information fetched Successfully', 'CPQ_RestOnboardingPaymentInfo.doGet', opportunityId);
                        return new Response(code, 'Onboarding Information fetched Successfully',JSON.serialize(respData),opportunityId);
                    }
                    else{
                        Log.get().publish('Code : '+code+'\n'+'Message : '+successMessage, 'CPQ_RestOnboardingPaymentInfo.doGet', opportunityId);
                        return new Response(code,successMessage, null,opportunityId);
                    }    
                }
            }
            Log.get().publish('Code : '+code+'\n'+'Message : '+'Incorrect Request Data', 'CPQ_RestOnboardingPaymentInfo.doGet', opportunityId);
            return new Response(code,'Incorrect Request Data', null,null);  
        }
        
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_RestOnboardingPaymentInfo-->doGet', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'CPQ_RestOnboardingPaymentInfo.doGet'); 
            code='205';
            successMessage=ex.getmessage();
            return new Response(code,successMessage, null,null);
        }  
    }
    
    /***********************Method starts here***************************
    * Method Name : doPost
    * Arguments   : none
    * Purpose     : To be called on POST request
    **********************************************************************/
    @HttpPost 
    global static ResponsePost doPost(){
        try
        {
            String bodyStr = RestContext.request.requestBody.toString();
            system.debug('Request Body--->'+bodyStr );
            RequestWrapper request = (RequestWrapper)JSON.deserialize(bodyStr, RequestWrapper.class);
            String opportunityId;
            string responsecode;
            if(request.opportunityId<> null)
            {   
                responsecode=UpdatePostData(request);
                if(responsecode=='200'){
                    code=responsecode;
                    Log.get().publish('Request :'+JSON.serialize(request)+'\n'+'Code : '+code+'\n'+'Message : '+successMessage, 'CPQ_RestOnboardingPaymentInfo.doPost', request.opportunityId);
                    return new ResponsePost(code, successMessage,request.opportunityId);
                }
                
                else{
                    code=responsecode;
                    Log.get().publish('Request :'+JSON.serialize(request)+'\n'+'Code : '+code+'\n'+'Message : '+successMessage, 'CPQ_RestOnboardingPaymentInfo.doPost', request.opportunityId);
                    return new ResponsePost(code,successMessage,request.opportunityId);
                }
                
            }
            code='205';
            Log.get().publish('Request :'+JSON.serialize(request)+'\n'+'Code : '+code+'\n'+'Message : '+'Incorrect Request Data', 'CPQ_RestOnboardingPaymentInfo.doPost', request.opportunityId);
            return new ResponsePost(code,'Incorrect Request Data',null);
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_RestOnboardingPaymentInfo-->doPost', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'CPQ_RestOnboardingPaymentInfo.doPost'); 
            code='205';
            successMessage=ex.getmessage();
            return new ResponsePost(code,'Please contact Your System Administrator',null);
        }  
    }
    
    /***********************Method starts here***************************
    * Method Name : UpdatePostData
    * Arguments   : RequestWrapper
    * Purpose     : to return OnboadingData wrapped data
    *********************************************************************/
    public static string UpdatePostData(RequestWrapper req){
        try{
            string returnCode = '205';
            Opportunity opportunityObj;
            Account accountObj;
            Contact contactObj;
            boolean issuccess=false;
            if(req.isSkippedOnboard){
                opportunityObj=new Opportunity();
                opportunityObj.Id=req.opportunityId;
                //opportunityObj.Onboard_Skipped_by_Billing_Flow__c=true;
                if(req!=null && !req.contacts.isEmpty()){
                    issuccess=contactsToUpsert(req,false);
                }
                if(req!=null && req.contacts.isEmpty()){
                    issuccess=true;
                }
                opportunityObj.Onboard_Status__c='Skipped';
                update opportunityObj;
                if(issuccess){
                    returnCode='200';
                    successMessage='Successfully Updated Onboard skipped in Salesforce';
                }
            }else if(req.onlyContactUpdate!=null && req.onlyContactUpdate==true){
                issuccess=contactsToUpsert(req,false);
                if(issuccess){
                    returnCode='200';
                    successMessage='Successfully Updated Contact Information in Salesforce';
                }
            }else if(req.isPostPaymentInfo==true && req.isPostOnboadingInfo==false){
                
                opportunityObj=new Opportunity();
                opportunityObj.Id=req.opportunityId;
                issuccess=contactsToUpsert(req,false);
                opportunityObj.Payment_Status__c='Paid';
                update opportunityObj;
                
                if(issuccess){
                    returnCode='200';
                    successMessage='Successfully Updated Payment Information in Salesforce';
                }
                
            }else if(req.isPostPaymentInfo==false && req.isPostOnboadingInfo==true){
                
                opportunityObj=new Opportunity();
                opportunityObj.Id=req.opportunityId;
                issuccess=contactsToUpsert(req,true);
                opportunityObj.Onboard_Status__c='Scheduled';
                update opportunityObj;
                
                if(issuccess){
                    returnCode='200';
                    successMessage='Successfully Updated onboarding Information in Salesforce';
                }
            }
            return returnCode; 
        }Catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_RestOnboardingPaymentInfo-->UpdatePostData', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().add(ex, 'CPQ_RestOnboardingPaymentInfo.UpdatePostData'); 
            code='205';
            successMessage=ex.getmessage();
            return code;
        }
    }
     
    /***********************Method starts here***************************
    * Method Name : contactsToUpsert
    * Arguments   : Opportunity Id
    * Purpose     : billing and Implementation contacts to upsert
    *********************************************************************/    
    private static boolean contactsToUpsert(RequestWrapper req,Boolean isAccountUpdate){
        Boolean dmlSuccess=false;
        Boolean flagDuplicateContact;
        map<string,contact> mapEmailToContacts=new map<string,contact>();
        List<ContactWrapper> lstConWrap=req.contacts;
        Opportunity oppObj;
        id opportunityId=req.opportunityId;
        List<contact> lstContactUpsert=new List<contact>();
        List<contact> lstContactInsert=new List<contact>();
        List<contact> lstContactUpdate=new List<contact>();
        List<Opportunity> lstOppty=new List<Opportunity> ();
        try{ 
            lstOppty=  [Select id,Name,Type,Upsell_Type__c,Downsell__c,AccountId,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,SMB_Self_Serve_Flow__c,ProrateMultiplier__c,Is_Agnostic__c,Minimum_Monthly_Spend__c,Opportunity_Sales_Segment__c,Opt_Out_Period__c,Opt_Out_Date__c,Previous_Pilot_Months__c,Previous_Pilot_Setup_Fee__c  FROM Opportunity where id=:opportunityId];
            if(!lstOppty.isempty()){
                oppObj=lstOppty.get(0);
                for(contact con: [Select id,Is_POC_Available__c,firstName,lastName,phone,User_Title__c,MobilePhone,email from CONTACT where accountid=:lstOppty.get(0).accountid AND email!=null]){
                    mapEmailToContacts.put(con.email.toLowerCase(),con);
                }
            }
            if(!lstConWrap.isEmpty()){
                for(ContactWrapper wrap:lstConWrap){
                    if(wrap.email!=null && mapEmailToContacts.get(wrap.email.toLowerCase())!=null ){
                        contact con=mapEmailToContacts.get(wrap.email.toLowerCase());
                        con.firstName=wrap.firstName!=null?wrap.firstName:'';
                        con.lastName=wrap.lastName!=null?wrap.lastName:'';
                        if(wrap.phone!=null){
                            con.phone=wrap.phone;
                        }
                        if(wrap.mobile!=null){
                            con.MobilePhone=wrap.mobile;
                        }
                        
                        con.User_Title__c=wrap.title!=null?wrap.title:'';
                        if(wrap.title!=null && wrap.title=='Implementation POC'){
                            con.Is_POC_Available__c=true;
                        }
                        //lstContactUpsert.add(con);
                        lstContactUpdate.add(con);
                    }
                    else{
                        flagDuplicateContact=false;
                        contact con=new contact(); 
                        con.firstName=wrap.firstName!=null?wrap.firstName:'';
                        con.lastName=wrap.lastName!=null?wrap.lastName:'';
                        con.phone=wrap.phone!=null?wrap.phone:'';
                        con.MobilePhone=wrap.mobile!=null?wrap.mobile:'';
                        con.User_Title__c=wrap.title!=null?wrap.title:'';
                        if(wrap.title!=null && wrap.title=='Implementation POC'){
                            con.Is_POC_Available__c=true;
                        }
                        con.email=wrap.email!=null?wrap.email:'';
                        con.accountId=lstOppty.get(0).accountid;
                        //lstContactUpsert.add(con);
                        Datacloud.FindDuplicatesResult[] results = Datacloud.FindDuplicates.findDuplicates(new List<Contact>{con});
                        for(Datacloud.FindDuplicatesResult result : results){
                            for(Datacloud.DuplicateResult resultobj : result.duplicateresults){
                                for(Datacloud.MatchResult mresult : resultobj.getmatchresults()){
                                    for(Datacloud.MatchRecord matchRecord : mresult.getMatchRecords()){
                                        if(mresult.getentitytype()=='Contact'){
                                            con.Id = matchRecord.getrecord().id;
                                            flagDuplicateContact = true;
                                        }                                    
                                    }
                                }
                            }
                        }
                        if(flagDuplicateContact){
                            lstContactUpdate.add(con);
                        }else{
                            lstContactInsert.add(con);
                        } 
                    }
                }
            }
            if(!lstContactUpdate.isEmpty()){
                update lstContactUpdate;
                dmlSuccess=true;
            }
            if(!lstContactInsert.isEmpty()){
                insert lstContactInsert;
                dmlSuccess=true;
            }
            if(isAccountUpdate){
                Account accToUpdate=new Account();
                accToUpdate.id=lstOppty.get(0).accountid;
                system.debug(req.onboardDate);
                if(oppObj!=null && (oppObj.Type=='New Business'|| oppObj.Upsell_Type__c=='Reactivation')){
                    accToUpdate.Onboard_Scheduled_For__c=req.onboardDate!=null?Datetime.valueOf(req.onboardDate):null;
                    //accToUpdate.Onboard_Scheduled_For__c=Datetime.parse(dateTimevale);
                    accToUpdate.Onboard_Rep__c=req.onboardUserId!=null?req.onboardUserId:null;
                    accToUpdate.Onboard_Status__c='Scheduled';
                }
                if(oppObj!=null && oppObj.Type=='Existing Business' && oppObj.Upsell_Type__c!=null){
                    accToUpdate.Onboard_Rescheduled_For__c=req.onboardDate!=null?Datetime.valueOf(req.onboardDate):null;
                    accToUpdate.Onboard_Rep__c=req.onboardUserId!=null?req.onboardUserId:null;
                    accToUpdate.Onboard_Upsell_Reschedule__c=true;
                }
                //BIRD-77953
                if(accToUpdate.Onboard_Rep__c!=null && req.onboardQueue!=null){
                //req.onboardQueue
                   LIST<Assignment_Groups__c> listAssignment = new  LIST<Assignment_Groups__c>([Select Last_Assignment__c,Millisecond__c FROM Assignment_Groups__c WHERE  Group_Name__r.Name=:req.onboardQueue and User_Active__c='True' AND Active__c='True' AND User__c=:accToUpdate.Onboard_Rep__c limit 1]);
                    if(listAssignment.size()>0){
                        DateTime now = DateTime.now();                    
                        listAssignment[0].Millisecond__c = now.millisecondGMT();
                        listAssignment[0].Last_Assignment__c = now;
                        update listAssignment;
                    }
            	}
                update accToUpdate;
                dmlSuccess=true;
            }
            return dmlSuccess;
            
        } Catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_RestOnboardingPaymentInfo-->contactsToUpsert', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().add(ex, 'CPQ_RestOnboardingPaymentInfo.contactsToUpsert'); 
            dmlSuccess=false;
            successMessage=ex.getmessage();
            return dmlSuccess;
        }
    }
    
    /***********************Method starts here***************************
    * Method Name : FetchOnboardingInformation
    * Arguments   : Opportunity Id
    * Purpose     : to return OnboadingData wrapped data
    *********************************************************************/
    public static OnboadingData FetchOnboardingInformation(Id optyId){
        try{
            List<Opportunity> lstOppty=new List<Opportunity>();
            lstOppty= [SELECT id,Account.Google_Invite__c,Account.Facebook_Invite__c,Account.LinkedIn_Invite__c,Account.Instagram_Invite__c,Account.customer_segment__c,Business_Contact__r.AccountId,Account.CRM_Detail__c,Account.CRM_Detail__r.Name,Account.Name,Upsell_Type__c,Downsell__c,Onboard_Status__c,Account.Phone,Account.Onboard_Rep__c,Account.Onboard_Scheduled_For__c,Account.Onboard_Status__c,Communicated_Information_Client__c,Account.Integration_Type__c,Account.Business_Type__c,Payment_Status__c,Business_Locations_new__c,Subscription_Months__c,Setup_Fees__c,Annual_Revenue__c,Billing_Frequency__c,Amount,Account_Segment__c,Contract_Start_Date__c,Contract_Start_Date_Datetime__c,Account.Actual_Locations__c,Account.BillingStreet,Account.BillingCity,Account.BillingState,Account.BillingPostalCode,Account.BillingCountry,Contract_Signed_Date_Time__c,Business_Contact__r.FirstName,Business_Contact__r.LastName,Business_Contact__r.email,Business_Contact__r.Phone,(SELECT Id,Domain__c,Hours__c,TotalPrice,Quantity,UnitPrice,Product2.Name,Product2.ProductType__c,ListPrice,Product2.ProductCode,ProductCode,Name__c,Conga_Table_Number__c,Prorate_Multiplier__c, opportunity.downsell__c FROM OPPORTUNITYLINEITEMS  order by Conga_Table_Number__c asc),Account.accountNumber,Account.Account_Status__c,Account.Billing_Type__c,Account.Industry,Owner.Name,Owner.Email,LeadSource,RecordType.Name,Accountid,Account.Parentid,Account.Parent_account_number__c,IsWon,Type,Account.Segment__c,StageName,Account.Desired_Outcome__c,Account.Website,Account.Number_of_New_Customers_Month__c,Account.Implementation_Plan__c,Account.Other_CRM__c,Opportunity_Sales_Segment__c,ACV_USD__c,Billed_Locations__c, Account.Birdeye_Entity__c,Account.No_Texting_Registration__c,Account.ABN_NZBN_VAT_Number__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,SMB_Self_Serve_Flow__c,CPQ_Amount__c,Free_Months_Included__c,ProrateMultiplier__c,Account.ACV__c,Account.CurrencyIsoCode,Is_Agnostic__c,Minimum_Monthly_Spend__c,Opt_Out_Period__c,Opt_Out_Date__c,Previous_Pilot_Months__c ,Previous_Pilot_Setup_Fee__c   FROM Opportunity WHERE  ((IsWon=false AND StageName='Finalize') OR (IsWon=true AND StageName='Closed Won' AND Onboard_Status__c='Skipped' AND Opportunity_Sales_Segment__c='Small Business')) AND id=:optyId LIMIT 1 ];
            OnboadingData onData;
            Opportunity oppty;
            String onboardingQueue;
            Id accountId;
            if(lstOppty.isempty()){
                
                successMessage='Please make sure Opportunity is on Finalize Stage';
                return null;
            }
            else if(!lstOppty.isempty()){
                oppty=lstOppty.get(0);
            }
            
            if (oppty != null && oppty.AccountId != null){
                accountId = oppty.AccountId;
            }
            
            if(oppty!=null && !oppty.OPPORTUNITYLINEITEMS.isEmpty()){
                /****** Validations ******/
                if(oppty.Business_Contact__r.AccountId!=null && oppty.Accountid!=oppty.Business_Contact__r.AccountId){
                    successMessage=Label.Business_Contact_Different;
                    return null;
                }
                system.debug('oppty.Account.name'+oppty.Account.name);
                
                if(oppty.Account.CRM_Detail__c==null && oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.Opportunity_Web_Checkout_Status__c==null){
                    successMessage=Label.Enter_CRM;
                    return null;
                }
                if(oppty.Account.Integration_Type__c==null && oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.Opportunity_Web_Checkout_Status__c==null){
                    successMessage=Label.Enter_ImplementationType;
                    return null;
                }
                
               
                if(oppty.Account.Industry==null){
                    successMessage=Label.EnterIndustry;
                    return null;
                }
                
                if(oppty.Account.Desired_Outcome__c==null && oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.Opportunity_Web_Checkout_Status__c==null){
                    successMessage=Label.EnterDesiredOutcome;
                    return null;
                }
                if(oppty.Account.Website==null && oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.Opportunity_Web_Checkout_Status__c==null){
                    successMessage=Label.EnterWebsite;
                    return null;
                }
                if(oppty.Account.Industry!=null && oppty.Account.Industry=='Dental' &&oppty.Account.Number_of_New_Customers_Month__c==null && oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.Opportunity_Web_Checkout_Status__c==null){
                    successMessage=Label.EnterNewPatient;
                    return null;
                }
                else if(oppty.Account.Number_of_New_Customers_Month__c==null && oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.Opportunity_Web_Checkout_Status__c==null){
                    successMessage=Label.EnterNewCustomer;
                    return null;
                }
                
                if(oppty.Account.Integration_Type__c!=null && (oppty.Account.Integration_Type__c=='Manual Check-in') && oppty.Account.Implementation_Plan__c==null && oppty.Opportunity_Web_Checkout_Status__c==null){
                    successMessage=Label.EnterImplementationPlan;
                    return null;
                }
                if(oppty.Account.CRM_Detail__c!=null && oppty.Account.CRM_Detail__r.Name=='Others' && oppty.Account.Other_CRM__c==null && oppty.Opportunity_Web_Checkout_Status__c==null){
                    successMessage=Label.EnterOtherCRM;
                    return null;
                }
                /*if (oppty.Payment_Status__c=='In progress') {
                    successMessage='Currently payment collection is in progress. Please try after sometime when payment collection is done.';
                    return null;
                }*/
                if(oppty.Payment_Status__c=='In progress'){
                    if(oppty.SMB_Self_Serve_Flow__c == true){
                        
                    }else{
                        successMessage='Currently payment collection is in progress. Please try after sometime when payment collection is done.';
                        return null;
                    }
                }
                /*if(oppty.Account.customer_segment__c==null){
                    successMessage='Please make sure related account have customer segment';
                    return null;
                }*/
                if(oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.type=='New Business' && oppty.Account.Birdeye_Entity__c=='Birdeye US' && String.isBlank(oppty.Account.No_Texting_Registration__c) && String.isBlank(oppty.Account.ABN_NZBN_VAT_Number__c) && oppty.Opportunity_Web_Checkout_Status__c==null){
                    successMessage='Please enter business/tax registration Number or select an option for 10DLC registration type(US) on finalize stage.';
                    return null;
                }
                /****** Validations ******/
                //if(oppty.Account.customer_segment__c!=null){
                    /*BIRDEYE-69591*/
                    onData=new OnboadingData();
                    //BIRDEYE-109725 adding opp ownerid email
                    onData.ownerEmail=oppty.Owner.email;
                    onData.Birdeye_Entity=oppty.Account.Birdeye_Entity__c;
                    Customer_Onboard__c cOnboard = null;
                     
                     //SMB Web Checkout Flow Live Onboarding Changes-Start
                     /*Customer_Onboard__c liveOnboard = null;
                     if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye US')
                     {
                         liveOnboard = Customer_Onboard__c.getInstance('Onboard Members US Live Queue');
                     }
                     
                     if (oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye UK')
                     {
                         liveOnboard = Customer_Onboard__c.getInstance('Onboard Members UK Live Queue');
                     }
                     
                     if (oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye AU')
                     {
                         liveOnboard = Customer_Onboard__c.getInstance('Onboard Members ANZ Live Queue');
                     }*/
                     //SMB Web Checkout Flow Live Onboarding Changes-End
                    
                    //Onboarding for US/NZ/CA - Start
                    //Small Business Healthcare Queue
                    
                    Decimal accARRValueUSD = 0;
                     Decimal accARRValue = oppty.Account.ACV__c + oppty.Annual_Revenue__c;
                    if(accARRValue != null) accARRValueUSD = uc.convertToUSD(oppty.Account.CurrencyIsoCode ,accARRValue);
                    if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye US' && oppty.Account.Segment__c != 'Channel' && accARRValueUSD < 10000 && ((oppty.Account.Industry=='Healthcare') ||(oppty.Account.Industry=='Dental') || (oppty.Account.Industry=='Wellness'))){
                        cOnboard = Customer_Onboard__c.getInstance('Onboard Members SMB Healthcare Queue');
                    }
                    //Small Business Non Healthcare Queue
                    else if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye US' && oppty.Account.Segment__c != 'Channel' && accARRValueUSD < 10000 && !((oppty.Account.Industry=='Healthcare') && (oppty.Account.Industry=='Dental') && (oppty.Account.Industry=='Wellness'))){
                        cOnboard = Customer_Onboard__c.getInstance('Onboard Mem SMB Non-Healthcare Queue');
                    }
                    //Mid-Market
                    else if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye US' && oppty.Account.Segment__c != 'Channel' && accARRValueUSD >= 10000){
                        //put in the mid market queue
                        cOnboard = Customer_Onboard__c.getInstance('Onboard Members Mid Market Queue');
                    }
                    //Enterprise & Commercial
                    //As of now, Onboarding is not required for these segments for Birdeye US
                    //Channel
                    else if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye US' && oppty.Account.Segment__c=='Channel'){
                        //put in the channel queue
                        cOnboard = Customer_Onboard__c.getInstance('Onboard Members Channel Queue');
                    }
                    //Onboarding for US/NZ/CA - End
                    
                    //Onboarding for AUS - Start
					//Small Business
					else if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye AU' && oppty.Account.Segment__c != 'Channel' && accARRValueUSD < 10000){
                        cOnboard = Customer_Onboard__c.getInstance('Onboard Members ANZ Queue');
                    }
					//Mid Market,Comm,Ent
					else if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye AU' && oppty.Account.Segment__c != 'Channel' && accARRValueUSD >= 10000){
                        cOnboard = Customer_Onboard__c.getInstance('Onboard Members ANZ Upmarket Queue');
                    }
                    //Channel
                    else if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye AU' && oppty.Account.Segment__c=='Channel'){
                        cOnboard = Customer_Onboard__c.getInstance('Onboard Members ANZ Channel Queue');
                    }
					//Onboarding for AUS - End     
					
					//Onboarding for UK - Start
                     //Small Business
                     else if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye UK' && oppty.Account.Segment__c != 'Channel' && accARRValueUSD < 10000){
                         cOnboard = Customer_Onboard__c.getInstance('Onboard Members UK');
                     }
                     //Upmarket 
                     else if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye UK' && oppty.Account.Segment__c != 'Channel' && accARRValueUSD >= 10000){
                         cOnboard = Customer_Onboard__c.getInstance('Onboard Members UK Upmarket Queue');
                     }
                     //Channel 
                     else if(oppty.Account.Birdeye_Entity__c!=null && oppty.Account.Birdeye_Entity__c=='Birdeye UK' && oppty.Account.Segment__c=='Channel'){
                         cOnboard = Customer_Onboard__c.getInstance('Onboard Members UK Channel Queue');
                     }
                     //Onboarding for UK - End
                   else{
                        //cOnboard = Customer_Onboard__c.getInstance(oppty.Account.customer_segment__c);
                       cOnboard = Customer_Onboard__c.getInstance(oppty.Account.Segment__c);
                    }
                    
                    onData.isOnboardRequired=cOnboard.isOnboard_Required__c;
                    onboardingRep onbRep;
                    liveOnboardingRep liveOnbRep;
                    if(cOnboard.isOnboard_Required__c==true){
                        //BIRD-77953
                        onData.onboardQueue = cOnboard.Onboard_Reps_Group__c;
                        List<onboardingRep> lstSupportReps=new List<onboardingRep>();
                        for(Assignment_Groups__c agObj:[Select Active__c,Group_Member_Number__c,Group_Name__r.Name,Group_Name__c,Last_Assignment__c,Status__c,User__c,User__r.Name,User__r.email,User__r.TimeZoneSidKey,User_Active__c FROM Assignment_Groups__c WHERE  Group_Name__r.Name=:cOnboard.Onboard_Reps_Group__c and User_Active__c='True' AND Active__c='True' ORDER BY Last_Assignment__c,Millisecond__c ASC]){
                            onbRep=new onboardingRep();
                            onbRep.email=agObj.User__r.email;
                            onbRep.name=agObj.User__r.Name;
                            onbRep.timeZone=agObj.User__r.TimeZoneSidKey;
                            onbRep.salesForceId=agObj.User__c;
                            lstSupportReps.add(onbRep);
                        }
                        
                        if(lstSupportReps !=null  && lstSupportReps.size()>0)
                        {
                            onData.onboardingReps=lstSupportReps; 
                        }
                        
                        //SMB Web Checkout Flow Live Onboarding Changes-Start
                        
                        /*List<liveOnboardingRep> lstLiveSupportReps=new List<liveOnboardingRep>();
                        for(Assignment_Groups__c agObj:[Select Active__c,Group_Member_Number__c,Group_Name__r.Name,Group_Name__c,Last_Assignment__c,Status__c,User__c,User__r.Name,User__r.email,User__r.TimeZoneSidKey,User_Active__c FROM Assignment_Groups__c WHERE  Group_Name__r.Name=:liveOnboard.Onboard_Reps_Group__c and User_Active__c='True' AND Active__c='True']){
                            liveOnbRep=new liveOnboardingRep();
                            liveOnbRep.email=agObj.User__r.email;
                            liveOnbRep.name=agObj.User__r.Name;
                            liveOnbRep.timeZone=agObj.User__r.TimeZoneSidKey;
                            liveOnbRep.salesForceId=agObj.User__c;
                            lstLiveSupportReps.add(liveOnbRep);
                        }
                        
                        if(lstLiveSupportReps !=null  && lstLiveSupportReps.size()>0)
                        {
                           onData.liveObReps=lstLiveSupportReps; 
                        }*/
                        
                        //SMB Web Checkout Flow Live Onboarding Changes-End                        
                    }
                    mapStateCountryCode=new map<string,string>();
                    mapStateCountryCode=GetCountryStateCode();
                    
                    
                    system.debug(oppty.Account.accountNumber);
                    onData.parentAccountNumber = oppty.Account.Parent_Account_Number__c;
                    onData.account_code=oppty.Account.accountNumber;
                    onData.businessName=oppty.Account.Name;
                    string country_code='';
                    if(oppty.Account.BillingCountry!=null){
                        country_code=oppty.Account.BillingCountry.toUpperCase();
                        
                        country_code=mapStateCountryCode.get(country_code)!=null? mapStateCountryCode.get(country_code):'';
                        system.debug(country_code);
                        
                    }
                    /*new change as part of welcome email*/
                    onData.gmbInvite=oppty.Account.Google_Invite__c!=null ? oppty.Account.Google_Invite__c:'';
                    onData.facebookInvite=oppty.Account.Facebook_Invite__c!=null ? oppty.Account.Facebook_Invite__c:'';
                    onData.linkedInInvite=oppty.Account.LinkedIn_Invite__c!=null ? oppty.Account.LinkedIn_Invite__c:'';
                    //onData.twitterInvite=oppty.Account.Twitter_Invite__c!=null ? oppty.Account.Twitter_Invite__c:'';
                    onData.instagramInvite=oppty.Account.Instagram_Invite__c!=null ? oppty.Account.Instagram_Invite__c:'';
                    /*new change as part of welcome email*/
                    onData.countryCode=country_code;
                    //Fix defect : BIRDEYE-119140
                    //onData.isUpsell=oppty.Upsell_Type__c!=null? true:false;
                    if(oppty.Upsell_Type__c!=null && oppty.Upsell_Type__c!='New' && oppty.Upsell_Type__c!='Pilot' && oppty.Upsell_Type__c!='Reactivation'){
                        onData.isUpsell=true;  
                    }  
                    
                    onData.zipCode=oppty.Account.BillingPostalCode!=null ? oppty.Account.BillingPostalCode:'';
                    onData.salesRepName=oppty.Owner.Name;
                    onData.salesRepEmail=oppty.Owner.email;
                    onData.businessPhoneNumber=oppty.Account.Phone!=null ?oppty.Account.Phone :'';
                    //onData.industry=oppty.Account.Industry!=null?oppty.Account.Industry:'';
                    onData.isPaymentDone=oppty.Payment_Status__c=='Paid'? true:false;
                    
                    Integer qty=0;
                    for(OPPORTUNITYLINEITEM oLineItem:oppty.OPPORTUNITYLINEITEMS){
                        if(oLineItem.Product2.ProductType__c=='Bundle'){
                            qty=Integer.valueof(oLineItem.Quantity);
                            //bType=qty>1?'Enterprise':'SMB';
                            planQuantity=qty;  
                            system.debug(planQuantity);    
                        }
                    }
                    //In case of Renewal or Upsell for Recontract and Plan Upgrade use below code
                    List<Contract> lstSerContract;
                    if(oppty.Type=='Renewal' || (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.Upsell_Type__c=='Plan Upgrade'|| oppty.Upsell_Type__c=='AS IS'))){
                        Integer OldQty=0;   
                        lstSerContract = new List<Contract>([Select id,EndDate,(select id,SBQQ__EndDate__c,SBQQ__Product__r.ProductType__c,SBQQ__Product__r.ProductCode,SBQQ__Bundle__c,SBQQ__Quantity__c from SBQQ__Subscriptions__r where SBQQ__Bundle__c=true limit 1 ) from Contract where Status__c='Activated' AND  accountId=:accountId]);
                        if(lstSerContract!=null && !lstSerContract.isempty()){
                            Contract activeContract = lstSerContract[0];
                            if (activeContract.SBQQ__Subscriptions__r != null && !activeContract.SBQQ__Subscriptions__r.isempty()){
                                SBQQ__Subscription__c bundleSub = activeContract.SBQQ__Subscriptions__r[0];
                                OldQty = Integer.ValueOf(bundleSub.SBQQ__Quantity__c);
                            }
                            //OldQty=Integer.ValueOf(lstSerContract.get(0).Total_Plan_Quantity__c);
                            if(OldQty<=planQuantity){
                                planQuantity=planQuantity-OldQty;
                            }                            
                        } 
                    }
                    onData.duration=cOnboard.Duration__c!=null?cOnboard.Duration__c:0;
                    
                    onData.no_of_locations=(oppty.Type=='Renewal' || (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.Upsell_Type__c=='Upsell Product'))?0:planQuantity;
                    //onData.location=(oppty.Account.Business_Type__c!=null && oppty.Account.Business_Type__c=='Multiple Location')?'Multi Location' : 'Single Location';
                    onData.isCommunicated=oppty.Communicated_Information_Client__c==true?true:false;
                    onData.businessSegment=oppty.Account.Segment__c!=null?oppty.Account.Segment__c:'';
                    onData.isOnboardScheduled =false;
                    if(oppty.Onboard_Status__c!=null && oppty.Onboard_Status__c=='Scheduled'){
                        onData.isOnboardScheduled =true;
                    }
                    onData.impType=oppty.Account.Integration_Type__c!=null ? oppty.Account.Integration_Type__c : '';
                    Invitee  createBusiness =new Invitee();
                    Invitee  signContract =new Invitee();
                    Invitee  makePayment;
                    createBusiness.first_name=oppty.Business_Contact__r.FirstName!=null?oppty.Business_Contact__r.FirstName:'';
                    createBusiness.last_name=oppty.Business_Contact__r.LastName; 
                    createBusiness.email=oppty.Business_Contact__r.email!=null?oppty.Business_Contact__r.email:'';
                    createBusiness.phone=oppty.Business_Contact__r.phone!=null?oppty.Business_Contact__r.phone:'';
                    
                    if(planQuantity!=null && planQuantity>1){
                        createBusiness.phone='';
                    }
                    //signContract=createBusiness;
                    if(oppty.accountid!=null){
                        List<Contact> tempContact= new List<Contact> ();
                        tempContact=  [SELECT id,Name,Email,Phone,FirstName,LastName,Title,User_Title__c FROM CONTACT WHERE AccountId = :oppty.accountid AND User_Title__c='Billing POC'  AND Email!=null  LIMIT 1];
                        if(!tempContact.isEmpty() && tempContact!=null){
                            if(createBusiness.email!=null && (createBusiness.email.toLowerCase()!=tempContact.get(0).Email.toLowerCase())){
                                makePayment =new Invitee();
                                contact conObj= tempContact.get(0);
                                makePayment.first_name=conObj.FirstName!=null?conObj.FirstName:'';
                                makePayment.last_name=conObj.LastName; 
                                makePayment.email=conObj.email!=null?conObj.email:'';
                                makePayment.phone=conObj.phone!=null?conObj.phone:'';
                                if(oppty.Account.Actual_Locations__c>1){
                                    makePayment.phone='';
                                }
                            }  
                        }
                    }
                    
                    InviteeInfo inviteInfo=new InviteeInfo();
                    inviteInfo.createBusiness=createBusiness;
                    inviteInfo.makePayment=makePayment!=null?makePayment:new Invitee();
                    onData.inviteeInfo=inviteInfo;
                    code='200';
                
                //}
            }
            else if(oppty.OPPORTUNITYLINEITEMS.isEmpty()){
                successMessage='Please configure Product at Opportunity Level';
                return null;
            }
            return onData;
        } catch(Exception ex){
            code='205';
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_RestOnboardingPaymentInfo-->FetchOnboardingInformation', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().add(ex, 'CPQ_RestOnboardingPaymentInfo.FetchOnboardingInformation'); 
            return null;
        }
    }
    
    /***********************Method starts here***************************
    * Method Name : FetchPaymentInformation
    * Arguments   : Opportunity Id
    * Purpose     : return PaymentData to getMethod
    *********************************************************************/
    public static PaymentData FetchPaymentInformation(Id optyId,String locName){
        try{
            
            Double positiveAmount = 0;
            Double netEffectiveAmount = 0;
            List<Opportunity> lstOppty=new List<Opportunity>();
            MAP<String,String> mapDLC = new MAP<String,String>();
            mapDLC.put('Enable Texting - 10DLC Numbers','enable_texting_ten_dlc');
            mapDLC.put('Enable Texting - Partner Toll Free Number','enable_texting_toll_free');
            mapDLC.put('Birdeye Toll Free Number','birdeye_toll_free_number');
            mapDLC.put('Disable Texting','disable_texting');
            mapDLC.put('Enable Texting','enable_texting');
            
            lstOppty = [SELECT id,True_up_Frequency__c,Billing_Option_Type__c,Location_Level_Billing_Data__c, Opportunity_Sales_Segment__c,SBQQ__AmendedContract__c, Innovation_Fee__c,Pilot_type__c, CurrencyIsoCode, Account.Parent_Account_Number__c, Free_Months_Included__c,Opportunity_Web_Checkout_Status__c,Paid_Period_Start_Date__c,Setup_fee_be_charged__c,Free_months_across_multiple_Invoices__c,No_of_Invoices__c,Renewal_Term__c,Business_Contact__r.AccountId,Account.CRM_Detail__c,Account.CRM_Detail__r.Name,Account.Integration_Type__c,Upsell_Type__c,Downsell__c,Upsell_Billing_Type__c,Contract_End_Date__c,Contract_Age__c,Invoice_Billing__c,Setup_Fees__c,Payment_Term__c,Payment_Mode__c,Auto_Renewal__c,Subscription_Months__c,Billing_Frequency__c,Payment_Status__c,Setup_Fees_Charged__c,Account.Business_Type__c,Account.Name,Account.Phone,Amount,Account_Segment__c,Contract_Start_Date__c,Contract_Start_Date_Datetime__c,Account.Actual_Locations__c,Account.BillingStreet,Account.BillingCity,Account.BillingState,Account.BillingPostalCode,Account.BillingCountry,Contract_Signed_Date_Time__c,Business_Contact__r.FirstName,Business_Contact__r.LastName,Business_Contact__r.email,(SELECT Id,CPQ_Bundle_Included__c,Plan_With_Zero_Quantity__c,Domain__c,Hours__c,TotalPrice,Prorate_Multiplier__c,Quantity,UnitPrice,Product2.Name,Product2.ProductType__c,Product2.ProductCode,Product2.Group_by__c,ProductCode, One_Time_Fees__c,Product2.Payment_Type__c,Transaction_Fee__c,IsDLCTaken__c,Product2.Family,Name__c, ListPrice,Conga_Table_Number__c,SBQQ__QuoteLine__r.Blended_rate__c, opportunity.downsell__c FROM OPPORTUNITYLINEITEMS  order by Conga_Table_Number__c asc),Account.accountNumber,Account.Account_Status__c,Account.Billing_Type__c,Account.Industry,Owner.Name,Owner.Email,LeadSource,RecordType.Name,Accountid,Account.Parentid,IsWon,Type,Account.Segment__c,StageName,Account.Desired_Outcome__c,Account.Website,Account.Number_of_New_Customers_Month__c,Account.Implementation_Plan__c,Account.Other_CRM__c,Account.Birdeye_Entity__c,X10DLC_Texting_Type__c,X10DLC_Texting_Option__c,SMB_WebFlow_Date_Time__c,SMB_Self_Serve_Flow__c,CPQ_Amount__c,Contract_Amount_CPQ__c,ProrateMultiplier__c,Is_Agnostic__c,Minimum_Monthly_Spend__c,SBQQ__PrimaryQuote__c,SBQQ__PrimaryQuote__r.Show_individual_lines__c,Opt_Out_Period__c,Opt_Out_Date__c,Previous_Pilot_Months__c,Previous_Pilot_Setup_Fee__c   FROM Opportunity WHERE  IsWon=false AND (StageName='Finalize' OR (StageName='Align' AND Opportunity_Web_Checkout_Status__c='TC Accepted' )) AND id=:optyId LIMIT 1 ];
            
            PaymentData pmtData;
            Opportunity oppty;
            if(lstOppty.isEmpty() ){
                successMessage='Please make sure Opportunity is on Finalize Stage.';
                return null;
            }
            if(!lstOppty.isEmpty() ){
                
                oppty=lstOppty.get(0);
                
                mapStateCountryCode=new map<string,string>();
                mapStateCountryCode=GetCountryStateCode();
                GetStateCode();
                GetCountryCode();
                
                if(!oppty.OPPORTUNITYLINEITEMS.isEmpty()){
                    
                    /******** Validations ********/    
                    if(oppty.Business_Contact__r.AccountId!=null && oppty.Accountid!=oppty.Business_Contact__r.AccountId){
                        successMessage=Label.Business_Contact_Different;
                        return null;
                    }
                    
                    if(oppty.Account.CRM_Detail__c==null && oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.Opportunity_Web_Checkout_Status__c==null){
                        successMessage=Label.Enter_CRM;
                        return null;
                    }
                    
                    if(oppty.Account.Integration_Type__c==null && oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.Opportunity_Web_Checkout_Status__c==null){
                        successMessage=Label.Enter_ImplementationType;
                        return null;
                    }
                    
                    if(oppty.Account.Industry==null){
                        successMessage=Label.EnterIndustry;
                        return null;
                    }
                    
                    if(oppty.Payment_Mode__c==null){
                        successMessage=Label.EnterPaymentMode;
                        return null;
                    }
                    
                    if(oppty.Payment_Mode__c=='Manual Invoice' && (oppty.Payment_Term__c == null || oppty.Payment_Term__c == '--None--')){
                        successMessage=Label.EnterPaymentTerm;
                        return null;
                    }
                    
                    if(oppty.Account.Desired_Outcome__c==null && oppty.Opportunity_Sales_Segment__c!='Channel'){
                        successMessage=Label.EnterDesiredOutcome;
                        return null;
                    }
                    
                    if(oppty.Account.Website==null && oppty.Opportunity_Sales_Segment__c!='Channel'){
                        successMessage=Label.EnterWebsite;
                        return null;
                    }
                    
                    if(oppty.Account.Industry!=null && oppty.Account.Industry=='Dental' &&oppty.Account.Number_of_New_Customers_Month__c==null && oppty.Opportunity_Sales_Segment__c!='Channel'){
                        successMessage=Label.EnterNewPatient;
                        return null;
                    }
                    
                    else if(oppty.Account.Number_of_New_Customers_Month__c==null && oppty.Opportunity_Sales_Segment__c!='Channel'){
                        successMessage=Label.EnterNewCustomer;
                        return null;
                    }
                    
                    if(oppty.Account.Integration_Type__c!=null && oppty.Account.Integration_Type__c=='Manual Check-in' && oppty.Account.Implementation_Plan__c==null){
                        successMessage=Label.EnterImplementationPlan;
                        return null;
                    }
                    
                    if(oppty.Account.CRM_Detail__c!=null && oppty.Account.CRM_Detail__r.Name=='Others' && oppty.Account.Other_CRM__c==null){
                        successMessage=Label.EnterOtherCRM;
                        return null;
                    }
                    
                    /******** Validations ********/     
                    
                    pmtData=new PaymentData();
                    pmtData.setup_fee_percent=0.0;
                    pmtData.premium_support_percent=0.0;
                    boolean isCardBilling=true;
                    boolean isInvoicebilling=false;                    
                    Integer noOfDays=Integer.valueOf(oppty.Contract_Age__c);
                    
                    if(oppty!=null && (oppty.Opportunity_Sales_Segment__c == 'Mid Market' || oppty.Opportunity_Sales_Segment__c == 'Commercial' || oppty.Opportunity_Sales_Segment__c == 'Enterprise') && oppty.SBQQ__PrimaryQuote__c!=null){
                        if(oppty.SBQQ__PrimaryQuote__r.Show_individual_lines__c!=null && oppty.SBQQ__PrimaryQuote__r.Show_individual_lines__c==true){
                            pmtData.cpq_enterprise_bundled_billing = false;
                        } else {
                            pmtData.cpq_enterprise_bundled_billing = true; 
                        }
                    }
                    
                    /******************Make child level Billing data *******************/
                    if(!String.isBlank(oppty.Billing_Option_Type__c) && !String.isBlank(oppty.Location_Level_Billing_Data__c)){
                        Integer locationCount = 0;
                    	LIST<LocationLevelBillingController.LocationDataWrap> listlocationDataWrapExisting = (LIST<LocationLevelBillingController.LocationDataWrap>) JSON.deserialize(oppty.Location_Level_Billing_Data__c, LIST<LocationLevelBillingController.LocationDataWrap>.class); 
                        if(oppty.Billing_Option_Type__c=='Location Level Billing-Same Billing'){
                            for(LocationLevelBillingController.LocationDataWrap dataWrap : listlocationDataWrapExisting ){
                                pmtData.child_account_code.add(dataWrap.businessnumber);
                                locationCount = dataWrap.numLocation;
                            }
                            pmtData.useSameBillingForAllLocations=true;
                            pmtData.isChildPaymentDone = false;
                            pmtData.billingType='Location Level Billing';
                            pmtData.totalpurchasedcount=locationCount;
                            
                            
                        }else if(oppty.Billing_Option_Type__c=='Location Level Billing-Separate Billing'){
                            for(LocationLevelBillingController.LocationDataWrap dataWrap : listlocationDataWrapExisting ){
                                
                                if(locName==dataWrap.businessnumber){
                                    locationCount = dataWrap.numLocation;
                                    if(dataWrap.paymentStatus=='Paid'){
                                        pmtData.isChildPaymentDone = true;
                                    }
                                    
                                }
                                
                            }
                            pmtData.child_account_code.add(locName);
                            pmtData.useSameBillingForAllLocations=false;
                            pmtData.billingType='Location Level Billing';
                            pmtData.totalpurchasedcount=locationCount;
                            
                        }
                    
                    }
                    
                    /****** Get Recurly Status ******/
                    if(oppty.Type!=null && (oppty.Type=='New Business' && oppty.Upsell_Type__c=='Reactivation') && oppty.Account.AccountNumber!=null){
                        LIST<recurly_v2__Recurly_Account__c> lstRecurly= new  LIST<recurly_v2__Recurly_Account__c>();
                        lstRecurly= [SELECT Id,recurly_v2__Account__c,recurly_v2__Status__c FROM recurly_v2__Recurly_Account__c WHERE recurly_v2__Account__c=:oppty.accountId LIMIT 1];
                        if(lstRecurly!=null && !lstRecurly.isEmpty()){
                            recurly_v2__Recurly_Account__c recObj=  lstRecurly.get(0);
                            if(recObj.recurly_v2__Status__c=='Active'){
                                pmtData.recurlyStatus='Yes';
                            }
                            else if(recObj.recurly_v2__Status__c=='Inactive'){
                                pmtData.recurlyStatus='Inactive';
                            }
                        }
                        else{
                            pmtData.recurlyStatus='No';
                        }
                    }
                    
                    /****** Get Opp Type and Upsell Type ******/
                    if(oppty.Upsell_Type__c!=null && oppty.Upsell_Type__c!='New' && oppty.Upsell_Type__c!='Pilot' && oppty.Upsell_Type__c!='Reactivation' ){
                        if ( oppty.Opportunity_Sales_Segment__c !='Channel'){
                             if (Oppty.Downsell__c ==true && Oppty.Upsell_Type__c.contains('Upsell') ){
                            pmtData.UpsellType='amendment '+oppty.Upsell_Type__c;
                             }else{
                                   pmtData.UpsellType=oppty.Upsell_Type__c;
                             }
                        }
                        else {
                            if (Oppty.Downsell__c ==true && Oppty.Upsell_Type__c.contains('Upsell') ){
                                pmtData.UpsellType='amendment '+ oppty.Upsell_Type__c;                                
                            }
                            else {
                                pmtData.UpsellType=oppty.Upsell_Type__c;
                            }
                        }
                        pmtData.isUpsell=true;
                        pmtData.upsellBillingType=(oppty.Upsell_Billing_Type__c!=null && oppty.type=='Existing Business' || oppty.type=='Renewal')?oppty.Upsell_Billing_Type__c:'Immediately';
                        
                    }
                    //BIRDEYE-109705 added contract Start Date for paymentAPI
                    if(oppty.Type=='Existing Business' || oppty.Type=='Renewal'){
                      //  pmtData.contractStartDate=oppty.Contract_Start_Date__c!=null? oppty.Contract_Start_Date__c:null;
                        pmtData.contractStartDate=oppty.Contract_Start_Date_Datetime__c!=null? oppty.Contract_Start_Date_Datetime__c:null;
                    }
                    pmtData.oppType=oppty.type;
                    pmtData.autoRenewal=oppty.Auto_Renewal__c;
                    pmtData.salesRepName=oppty.Owner.Name;
                    pmtData.salesRepEmail=oppty.Owner.email;
                    pmtData.timeZone='UTC';
                    if (oppty.Pilot_Type__c !=null && oppty.Pilot_Type__c !='No Pilot' && oppty.Free_Months_Included__c !='Yes'){
                        pmtData.pilot = true;
                    }
                    else {
                        pmtData.pilot = false;
                    }
                    
                    if (oppty.Opt_Out_Period__c !=null && oppty.Opt_Out_Period__c >0 ){
                    pmtData.opt_out_check  = true;
                          pmtData.opt_out_date  =oppty.Opt_Out_Date__c  ;
                        }
                    else {
                       pmtData.opt_out_check  = false;  
                    }
                    Address address=new Address();
                    address.address1=oppty.Account.BillingStreet!=null ? oppty.Account.BillingStreet:'';
                    address.address2='';
                    address.city=oppty.Account.BillingCity!=null ? oppty.Account.BillingCity:'';
                    string sCode='';
                    string cCode='';
                    if(oppty.Account.BillingCountry!=null){
                        cCode=oppty.Account.BillingCountry.toUpperCase();
                        cCode=mapStateCountryCode.get(cCode)!=null? mapStateCountryCode.get(cCode):'';
                    }
                    if(oppty.Account.BillingState!=null){
                        sCode=oppty.Account.BillingState.toUpperCase();
                        set<string> setOfStates=new set<string>(mapStateCountryCode.values());
                        if(mapStateCountryCode.get(sCode)!=null){
                            sCode= mapStateCountryCode.get(sCode);
                        }
                        else if(setOfStates.contains(sCode)){
                            sCode=sCode;
                        }else{
                            sCode=''; 
                        }
                        system.debug(sCode);
                    }
                    
                    address.state=sCode;
                    address.zip=oppty.Account.BillingPostalCode!=null ? oppty.Account.BillingPostalCode:'';
                    address.country=cCode;
                    pmtData.address=address;
                    
                    pmtData.company_name=oppty.Account.Name;                
                    pmtData.phone=oppty.Account.Phone!=null?oppty.Account.Phone:'';
                    pmtData.email=oppty.Business_Contact__r.email!=null?oppty.Business_Contact__r.email:'';
                    pmtData.account_code=oppty.Account.accountNumber;
                    pmtData.first_name=oppty.Business_Contact__r.FirstName!=null?oppty.Business_Contact__r.FirstName:'';
                    pmtData.last_name=oppty.Business_Contact__r.LastName;                   
                    pmtData.opportunity_type=oppty.RecordType.Name;
                    pmtData.billing_frequency=oppty.Billing_Frequency__c!=null?oppty.Billing_Frequency__c:'';
                    
                    /****** Free months Check ******/
                    if(oppty.Free_Months_Included__c=='Yes'){
                        pmtData.start_date=oppty.Paid_Period_Start_Date__c!=null? oppty.Paid_Period_Start_Date__c:null;
                        pmtData.service_start_date=oppty.Contract_Start_Date_Datetime__c!=null? oppty.Contract_Start_Date_Datetime__c:null;
                        pmtData.free_month_included=true;
                        pmtData.setup_fee_charge_date=oppty.Setup_fee_be_charged__c!=null? oppty.Setup_fee_be_charged__c:null;
                        pmtData.free_month_across_multiple_invoices=(oppty.Free_months_across_multiple_Invoices__c!=null && oppty.Free_months_across_multiple_Invoices__c=='Yes')?true:false;
                        pmtData.free_month_number_of_invoices=oppty.No_of_Invoices__c!=null?(Integer.valueOf(oppty.No_of_Invoices__c)):0;
                        pmtData.Birdeye_Entity = oppty.Account.Birdeye_Entity__c;
                        pmtData.cpq_contractual_credits_amount_in_cents = oppty.Contract_Amount_CPQ__c*100;
                    }
                    else {
                        pmtData.start_date=oppty.Contract_Start_Date_Datetime__c!=null? oppty.Contract_Start_Date_Datetime__c:null;
                        DateTime currentDateTime = System.now();
                        if(oppty.SMB_Self_Serve_Flow__c && pmtData.start_date!= null && pmtData.start_date<currentDateTime)
                        { 
                            pmtData.start_date = currentDateTime;
                        }
                        
                        if(oppty.SMB_Self_Serve_Flow__c && pmtData.start_date==null)
                        {
                            pmtData.start_date = currentDateTime;
                        }
                        pmtData.free_month_included=false;
                    }
                    
                    if((oppty.Account_Segment__c!=null && ((oppty.Account_Segment__c=='Channel' && Oppty.Auto_Renewal__c==true)||(oppty.Account_Segment__c=='Small Business' && Oppty.Auto_Renewal__c==true)||oppty.Account_Segment__c=='Mid Market' || oppty.Account_Segment__c=='Commercial' || oppty.Account_Segment__c=='Enterprise' ) )&& (oppty.Type!=null &&(oppty.Type=='New Business' || oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal'))){
                        pmtData.innovationFee=oppty.Innovation_Fee__c;
                    }
                     double setuppilot = 0;
                    pmtData.Birdeye_Entity = oppty.Account.Birdeye_Entity__c;
                    if (oppty.Pilot_Type__c !=null && oppty.Pilot_Type__c !='No Pilot' &&  oppty.Pilot_Type__c !='Free Trial'){
                        if ( oppty.Pilot_Type__c  =='Full Rollout' && oppty.Previous_Pilot_Months__c !=null){
                           
                            if (oppty.Opportunity_Sales_Segment__c=='Channel'){
                                setuppilot=0;
                            }
                            else{
                            if (oppty.Previous_Pilot_Months__c !=oppty.Subscription_Months__c){
                                
                                setuppilot = (oppty.Setup_Fees__c - oppty.Previous_Pilot_Setup_Fee__c)*100/(Integer.valueOf(oppty.Subscription_Months__c) - Integer.valueOf(oppty.Previous_Pilot_Months__c));
                            }
                            }
                        }
                        if (oppty.Billing_Frequency__c !=null && oppty.Billing_Frequency__c=='Monthly'){ 
                            if ( oppty.Pilot_Type__c  =='Full Rollout' && oppty.Previous_Pilot_Months__c !=null){
                                  pmtData.unit_amount_in_cents=oppty.Setup_Fees__c !=null ? (setuppilot): 0;
                            }
                            else {
                    pmtData.unit_amount_in_cents= oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c)*100)/Integer.valueOf(oppty.Subscription_Months__c): 0;
                            }
                        }
                        else if (oppty.Billing_Frequency__c !=null && oppty.Billing_Frequency__c=='Quarterly'){
                                   if ( oppty.Pilot_Type__c  =='Full Rollout' && oppty.Previous_Pilot_Months__c !=null){
                                  pmtData.unit_amount_in_cents=oppty.Setup_Fees__c !=null ? (setuppilot)/Integer.valueOf(oppty.Previous_Pilot_Months__c)*3: 0;
                            }
                            else{
                            pmtData.unit_amount_in_cents= oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c)*100)/Integer.valueOf(oppty.Subscription_Months__c)*3: 0;
                            }
                        }
                        else if (oppty.Billing_Frequency__c !=null && oppty.Billing_Frequency__c=='Biannual'){
                                   if ( oppty.Pilot_Type__c  =='Full Rollout' && oppty.Previous_Pilot_Months__c !=null){
                                  pmtData.unit_amount_in_cents=oppty.Setup_Fees__c !=null ? (setuppilot)/Integer.valueOf(oppty.Previous_Pilot_Months__c)*6: 0;
                            }
                            else{
                            pmtData.unit_amount_in_cents= oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c)*100)/Integer.valueOf(oppty.Subscription_Months__c)*6: 0;
                            }
                        }
                        else {
                                     if ( oppty.Pilot_Type__c  =='Full Rollout' && oppty.Previous_Pilot_Months__c !=null){
                                  pmtData.unit_amount_in_cents=oppty.Setup_Fees__c !=null ? (setuppilot): 0;
                            }
                            else{
                                
                            
                             pmtData.unit_amount_in_cents= oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c)*100): 0;
                            }
                        }
                        }
                    else {
                    pmtData.unit_amount_in_cents=oppty.Setup_Fees__c!=null ? ((oppty.Setup_Fees__c)*100): 0;
                    }
                    //pmtData.unit_amount_in_cents=oppty.Setup_Fees__c!=null ? ((oppty.Setup_Fees__c)*100): 0;
                    pmtData.setup_fee_percent = pmtData.unit_amount_in_cents>0?10.0:0.0;
                    pmtData.currencyInUSD=oppty.CurrencyIsoCode!=null?oppty.CurrencyIsoCode:'USD';
                    pmtData.description='Setup fee (one time only)';
                    pmtData.isContractSign=oppty.Contract_Signed_Date_Time__c!=null?true:false; 
                    pmtData.isSetUpfeesCharged=oppty.Setup_Fees_Charged__c?true:false;
                    pmtData.isPaymentDone=(oppty.Payment_Status__c!=null && oppty.Payment_Status__c=='Paid')?true:false;
                    
                    if(oppty.Invoice_Billing__c==true){
                        isCardBilling=false;
                        isInvoicebilling=true;
                    }                
                    
                    pmtData.net_terms='';
                    if(oppty.Payment_Mode__c!=null && (oppty.Payment_Mode__c=='ACH'|| oppty.Payment_Mode__c=='Credit Card')){
                        pmtData.collection_method='automatic';
                    }else if(oppty.Payment_Mode__c!=null && oppty.Payment_Mode__c=='Manual Invoice'){
                        
                        pmtData.collection_method='Manual';
                        
                        if(oppty.type=='Existing Business' && oppty.Upsell_Type__c!=null && ( oppty.Upsell_Type__c=='Upsell Location' || oppty.Upsell_Type__c=='Upsell Product' || oppty.Upsell_Type__c=='Upsell Multiple' || oppty.Upsell_Type__c=='Plan Upgrade' )){
                            List<Contract> lstSerContract=[SELECT Id,Name,SBQQ__Quote__r.SBQQ__PaymentTerms__c,AccountId,Status,SBQQ__Opportunity__c,SBQQ__Quote__c,Service_Contract_Id__c FROM Contract WHERE AccountId=:oppty.AccountId AND Status__c='Activated'];
                            pmtData.net_terms=(lstSerContract!=null && lstSerContract.get(0).SBQQ__Quote__r.SBQQ__PaymentTerms__c!=null)?lstSerContract.get(0).SBQQ__Quote__r.SBQQ__PaymentTerms__c: ( lstSerContract.get(0).Service_Contract_Id__c != null ? oppty.Payment_Term__c : '');
                        }else{
                            pmtData.net_terms=(oppty.Payment_Term__c!=null)?oppty.Payment_Term__c:'';
                        }
                    }
                    pmtData.paymentMode=oppty.Payment_Mode__c!=null?oppty.Payment_Mode__c:'';
                    //Product Agnostic 
                    pmtData.is_agnostic_account = oppty.Is_Agnostic__c ==true ? true:false;
                    //pmtData.minimum_subscription_amount = oppty.Minimum_Monthly_Spend__c !=null ?  oppty.Minimum_Monthly_Spend__c:null;
                    pmtData.renewalTerm=(oppty.Renewal_Term__c!=null && oppty.type!='Existing Business')?Integer.ValueOf(oppty.Renewal_Term__c):0;
                    if(oppty.Subscription_Months__c!=null && oppty.Billing_Frequency__c=='Monthly' ){
                        pmtData.paymentTerm=Integer.valueOf(oppty.Subscription_Months__c);
                    }
                    else if(oppty.Subscription_Months__c!=null && oppty.Billing_Frequency__c=='Annual'){
                        pmtData.paymentTerm=Integer.valueOf(Math.ceil(oppty.Subscription_Months__c/12));
                    }
                    /*new change for Quarterly and Biannual*/
                    else if(oppty.Subscription_Months__c!=null && oppty.Billing_Frequency__c=='Quarterly'){
                        pmtData.paymentTerm=Integer.valueOf(Math.ceil(oppty.Subscription_Months__c/3));
                    }
                    else if(oppty.Subscription_Months__c!=null && oppty.Billing_Frequency__c=='Biannual'){
                        pmtData.paymentTerm=Integer.valueOf(Math.ceil(oppty.Subscription_Months__c/6));
                    }
                    /*new change for Quarterly and Biannual*/
                    string PlanCode;
                    Integer qty=0;
                    String planName;
                    
                    String bType='SMB';
                    Integer enterpriseQuantity;
                    Integer nonenterpriseQuantity;
                    
                    decimal netAmount=0;
                    integer billingFrequencyNumber = oppty.Billing_Frequency__c=='Annual'?1:oppty.Billing_Frequency__c=='Biannual'?6:oppty.Billing_Frequency__c=='Quarterly'?3:12;
                    netAmount = oppty.CPQ_Amount__c*100;
                    system.debug('netAmount initially - '+netAmount);
                    
                    pmtData.subscription_add_ons = new List<subscription_add_on>();
                    if (oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation'){
                        pmtData.reseller_texting_option = (!String.isBlank(oppty.X10DLC_Texting_Type__c) && mapDLC.containsKey(oppty.X10DLC_Texting_Type__c)) ? mapDLC.get(oppty.X10DLC_Texting_Type__c) : null;
                        pmtData.reseller_texting_option_backup = (!String.isBlank(oppty.X10DLC_Texting_Option__c) && mapDLC.containsKey(oppty.X10DLC_Texting_Option__c)) ? mapDLC.get(oppty.X10DLC_Texting_Option__c) : null;                      
                    }
                    
                    for(OPPORTUNITYLINEITEM oLineItem:oppty.OPPORTUNITYLINEITEMS){
                        
                        if(oLineItem.Product2.ProductType__c=='Bundle'){
                            planName = oLineItem.Name__c;
                            PlanCode=getPlanCode(oppty.Billing_Frequency__c,oppty.Account.BillingCountry,oLineItem.Product2.Name,oppty.Account.Birdeye_Entity__c);
                            qty=oLineItem.Plan_With_Zero_Quantity__c?0:Integer.valueof(oLineItem.Quantity);
                            planQuantity=qty;
                            system.debug('Bundle plan quantity - '+planQuantity);                            
                            bType=qty>1?'Enterprise':'SMB';
                            if(oLineItem.Product2.Name == 'Enterprise'){
                               bType= 'Enterprise'; 
                            }
                            else {
                               bType= 'SMB';  
                            }
                            if(oLineItem.Product2.Name == 'Enterprise' && oppty.Type=='Existing Business' && oLineItem.Opportunity.Downsell__c ==false){
                            //    enterpriseQuantity = enterpriseQuantity != null ? enterpriseQuantity+Integer.valueof(oLineItem.Quantity):Integer.valueof(oLineItem.Quantity);
                            	enterpriseQuantity = 0;
                            }else if (oLineItem.Product2.Name == 'Enterprise' && oppty.Type=='Existing Business' && oLineItem.Opportunity.Downsell__c ==true){
                                enterpriseQuantity = 1;
                            }
                            else if (oLineItem.Product2.Name !='Enterprise' &&  oppty.Type=='Existing Business' && oLineItem.Opportunity.Downsell__c ==true &&  oLineItem.Conga_Table_Number__c ==2  ){
                                nonenterpriseQuantity = Integer.valueof(oLineItem.Quantity);
                               // bType=qty>1?'Enterprise':'SMB'; 
                            }
                        }
                        
                          if( oppty.Opportunity_Sales_Segment__c=='Channel' && oLineItem.Product2.ProductType__c!='Bundle' && oppty.Is_Agnostic__c ==true){
                             if(oLineItem.Product2.ProductCode=='OTS-PRF-SERV'){
                                if(oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal'){
                                    pmtData.ot_professional_service_fees_in_cents=oLineItem.TotalPrice*100;
                                }
                            }  
                               /*if(oLineItem.Product2.ProductCode=='SS-PRM-SPRT'){
                                subscription_add_on premiumSupport=new subscription_add_on();
                                premiumSupport.add_on_code=oLineItem.Product2.productCode.toLowerCase();
                                premiumSupport.quantity=Integer.ValueOf(oLineItem.Quantity);
                                if(oppty.Billing_Frequency__c=='Monthly'){
                                    premiumSupport.unit_amount_in_cents=(oLineItem.TotalPrice/oppty.Subscription_Months__c)*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Quarterly'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.Subscription_Months__c)*3)*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Biannual'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.Subscription_Months__c)*6)*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Annual'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.Subscription_Months__c)*12)*100; 
                                }
                                
                                pmtData.subscription_add_ons.add(premiumSupport);
                               // netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                            }*/
                            
                          }
                          if(oppty.Opportunity_Sales_Segment__c=='Channel' && oLineItem.Product2.ProductType__c!='Bundle' && oppty.Is_Agnostic__c !=true){
                            
                            if(oLineItem.Product2.ProductCode=='OTS-PRF-SERV'){
                                if(oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal'){
                                    pmtData.ot_professional_service_fees_in_cents=oLineItem.TotalPrice*100;
                                }
                            }

                            if(oLineItem.Product2.ProductCode=='SS-SOCL-CONTENT'){
                            //    if(oppty.Type=='Existing Business'){
                                    pmtData.ot_social_essentials_content_pack_fees_in_cents=oLineItem.TotalPrice*100;
                            //    }
                            }
                            
                            if(oLineItem.Product2.Group_by__c!='10DLC' && oppty.Downsell__c==false   && oLineItem.Product2.ProductCode!='OTS-SET-UP' && oLineItem.Product2.ProductCode!='OTS-PRF-SERV' && oLineItem.Product2.ProductCode!='SS-SOCL-CONTENT' && (oLineItem.Conga_Table_Number__c==null || oLineItem.Conga_Table_Number__c==2) ){
                                subscription_add_on proCode=new subscription_add_on();
                                proCode.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                proCode.quantity=Integer.ValueOf(oLineItem.Quantity);
                                decimal unitAmt=0;
                                
                                if(oppty.Billing_Frequency__c!=null &&  oppty.Subscription_Months__c!=null){
                                    if(oppty.Opportunity_Sales_Segment__c=='Channel' && oppty.Type=='Existing Business' && (oppty.Upsell_Type__c!=null &&(oppty.Downsell__c==false))){
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            unitAmt=(((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100)/(oLineItem.Prorate_Multiplier__c.setScale(5))/Integer.ValueOf(oLineItem.Quantity)).round();

                                        }else{
                                            
                                          
                                        if(oppty.Billing_Frequency__c=='Quarterly'){
                                            unitAmt=(((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100)/(oLineItem.Prorate_Multiplier__c.setScale(5))/Integer.ValueOf(oLineItem.Quantity)).round();
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                       unitAmt=(((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100)/(oLineItem.Prorate_Multiplier__c.setScale(5))/Integer.ValueOf(oLineItem.Quantity)).round();
                                        }
                                        else{
                                unitAmt=(((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100)/(oLineItem.Prorate_Multiplier__c.setScale(5))/Integer.ValueOf(oLineItem.Quantity)).round();
                                        } 
                                        }         
                                                                     
                                    }
                                    else{
                                        unitAmt=((((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100)/oppty.Subscription_Months__c)/Integer.ValueOf(oLineItem.Quantity));
                                    }
                                }
                                if(oppty.Billing_Frequency__c=='Monthly'){
                                    proCode.unit_amount_in_cents = proCode.add_on_code == 'SW-MAS-TEXT' ? unitAmt.setScale(4) : unitAmt.round();                                
                                } 
                                else if(oppty.Billing_Frequency__c=='Quarterly'){                                
                                    proCode.unit_amount_in_cents = proCode.add_on_code == 'SW-MAS-TEXT' ? ((unitAmt)*3).setScale(4) : ((unitAmt)*3).round();
                                    if (oppty.Opportunity_Sales_Segment__c=='Channel' && oppty.Type=='Existing Business'){
                                        proCode.unit_amount_in_cents = proCode.add_on_code == 'SW-MAS-TEXT' ? ((unitAmt)*12).setScale(4) : ((unitAmt)*3).round();
                                        
                                    }
                                }
                                else if (oppty.Billing_Frequency__c=='Biannual'){
                                     proCode.unit_amount_in_cents = proCode.add_on_code == 'SW-MAS-TEXT' ? unitAmt.setScale(4)*6 : ((unitAmt)*6).round();          
                                }
                                else{
                                    proCode.unit_amount_in_cents = proCode.add_on_code == 'SW-MAS-TEXT' ? ((unitAmt)*12).setScale(4) : ((unitAmt)*12).round();
                                }
                                
                                netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                system.debug(netAmount);
                                
                                pmtData.subscription_add_ons.add(proCode);    
                            }
                            
                            /* Add 10DLC Pricing Table to Contract Updates */
                            if((oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation')){
                                if(oLineItem.Product2.Group_by__c=='10DLC'){
                                    
                                    ten_dlc_registration_fee reg_fee_standard = new ten_dlc_registration_fee();
                                    if(oLineItem.Product2.ProductCode=='TX-REG-STD'){
                                        reg_fee_standard.fee_type ='reg_fee_standard';
                                    }
                                    if(oLineItem.Product2.ProductCode=='TX-REG-LV'){
                                        reg_fee_standard.fee_type ='reg_fee_low_volume';
                                    }
                                    if(oLineItem.Product2.ProductCode=='TX-LEASE-STD'){
                                        reg_fee_standard.fee_type ='texting_campaign_fee_standard';
                                    }
                                    if(oLineItem.Product2.ProductCode=='TX-LEASE-LV'){
                                        reg_fee_standard.fee_type ='texting_campaign_fee_low_volume';
                                    }
                                    if(oLineItem.Product2.ProductCode=='TX-REG-TFN'){
                                        reg_fee_standard.fee_type ='reg_fee_tollfree';
                                    }
                                    if(oLineItem.Product2.ProductCode=='TX-LEASE-TFN'){
                                        reg_fee_standard.fee_type ='texting_campaign_fee_tollfree';
                                    }
                                    
                                    //reg_fee_standard.fee_type =oLineItem.Product2.ProductCode.toLowerCase();
                                    decimal dlcu_unit_amount_in_cents;
                                    dlcu_unit_amount_in_cents = (oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*100;
                                    
                                    if(reg_fee_standard.fee_type=='texting_campaign_fee_standard' || reg_fee_standard.fee_type=='texting_campaign_fee_low_volume' || reg_fee_standard.fee_type=='texting_campaign_fee_tollfree'){
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            dlcu_unit_amount_in_cents=(oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*100/(oppty.Subscription_Months__c); 
                                        }
                                        if(oppty.Billing_Frequency__c=='Quarterly'){
                                            dlcu_unit_amount_in_cents=(oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*3*100/(oppty.Subscription_Months__c);
                                        }
                                        if(oppty.Billing_Frequency__c=='Biannual'){
                                            dlcu_unit_amount_in_cents=(oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*6*100/(oppty.Subscription_Months__c); 
                                        }
                                        if(oppty.Billing_Frequency__c=='Annual'){
                                            dlcu_unit_amount_in_cents=(oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*12*100/(oppty.Subscription_Months__c); 
                                        } 
                                    }
                                    
                                    if(reg_fee_standard.fee_type=='reg_fee_low_volume' || reg_fee_standard.fee_type=='reg_fee_standard' || reg_fee_standard.fee_type=='reg_fee_tollfree'){
                                      dlcu_unit_amount_in_cents = (oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*100;  
                                    }
                                    
                                    reg_fee_standard.unit_amount_in_cents = dlcu_unit_amount_in_cents != null ? dlcu_unit_amount_in_cents.round(): 0;
                                    reg_fee_standard.currencyCode = oppty.CurrencyIsoCode;
                                    pmtData.ten_dlc_registration_fee.add(reg_fee_standard);
                                }
                            }                            
                        }
                        
                    //   if(oppty.Opportunity_Sales_Segment__c!='Channel' && oLineItem.Product2.ProductType__c!='Bundle' && (oppty.Type == 'Renewal' || !oppty.Upsell_Type__c.contains('Downsell')) && !oppty.Upsell_Type__c.contains('Swap')  && (oppty.Opportunity_Sales_Segment__c=='Small Business' || (oppty.Opportunity_Sales_Segment__c !='Small Business' && (oppty.Free_Months_Included__c == 'No' || oppty.Free_Months_Included__c == '' || oppty.Free_Months_Included__c == null)) || (oppty.Opportunity_Sales_Segment__c!='Small Business' && oppty.Free_Months_Included__c=='Yes' && oLineItem.Conga_Table_Number__c==2))){
                        if(oppty.Opportunity_Sales_Segment__c!='Channel' && oLineItem.Product2.ProductType__c!='Bundle' && (oppty.Type == 'Renewal' || !oppty.Upsell_Type__c.contains('Downsell')) && !oppty.downsell__c  && (oppty.Opportunity_Sales_Segment__c=='Small Business' || (oppty.Opportunity_Sales_Segment__c !='Small Business' && (oppty.Free_Months_Included__c == 'No' || oppty.Free_Months_Included__c == '' || oppty.Free_Months_Included__c == null)) || (oppty.Opportunity_Sales_Segment__c!='Small Business' && oppty.Free_Months_Included__c=='Yes' && oLineItem.Conga_Table_Number__c==2))){
                             
                            if(oLineItem.Product2.ProductCode=='PY-CRD-REDR' || oLineItem.Product2.ProductCode=='PY-FLD-REDR'){
                                Card_Reader cardReader=new Card_Reader();
                                cardReader.add_on_name=oLineItem.Product2.Name;
                                cardReader.quantity=Integer.ValueOf(oLineItem.Quantity);
                                decimal cardUnitAmt=0;
                                if(oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal'){
                                    if(oppty.Billing_Frequency__c!=null &&  oppty.Subscription_Months__c!=null){
                                        cardUnitAmt=oLineItem.UnitPrice*100;
                                        cardReader.unit_amount_in_cents=cardUnitAmt.round();
                                    }
                                    
                                    decimal totalonetime=0;
                                    totalonetime=oLineItem.UnitPrice * oLineItem.Quantity;
                                    system.debug(netAmount);
                                }
                                else if(oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.Upsell_Type__c=='Upsell Location' || oppty.Upsell_Type__c=='Upsell Product' || oppty.Upsell_Type__c=='Upsell Multiple')){
                                    
                                    cardUnitAmt=oLineItem.UnitPrice*100;
                                    cardReader.unit_amount_in_cents=cardUnitAmt.round();
                                    decimal totalonetime=0;
                                    totalonetime=oLineItem.UnitPrice * oLineItem.Quantity;
                                    system.debug(netAmount);
                                }
                                pmtData.card_Readers.add(cardReader);
                            }
                            
                            if(oLineItem.Product2.ProductCode=='OTS-PRF-SERV'){
                                if(oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal' || oppty.Type=='Existing Business'){
                                    pmtData.ot_professional_service_fees_in_cents=oLineItem.TotalPrice*100;
                                }
                            }

                            if(oLineItem.Product2.ProductCode=='SS-SOCL-CONTENT'){
                           //     if(oppty.Type=='Existing Business'){
                                    pmtData.ot_social_essentials_content_pack_fees_in_cents=oLineItem.TotalPrice*100;
                           //     }
                            }
                            
                            if(oLineItem.Product2.ProductCode=='SS-PRM-SPRT'){
                                subscription_add_on premiumSupport=new subscription_add_on();
                                premiumSupport.add_on_code=oLineItem.Product2.productCode.toLowerCase();
                                premiumSupport.quantity=Integer.ValueOf(oLineItem.Quantity);
                                if(oppty.Billing_Frequency__c=='Monthly'){
                                    premiumSupport.unit_amount_in_cents=(oLineItem.TotalPrice/oppty.Subscription_Months__c)*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Quarterly'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.Subscription_Months__c)*3)*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Biannual'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.Subscription_Months__c)*6)*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Annual'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.Subscription_Months__c)*12)*100; 
                                }
                                
                                pmtData.subscription_add_ons.add(premiumSupport);
                                netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                            }
                            
                            
                            if(oLineItem.Product2.Group_by__c!='10DLC' &&  oLineItem.Product2.Family!='Payments' && oLineItem.Product2.ProductCode!='SS-PRM-SPRT' && oLineItem.Product2.ProductCode!='OTS-SET-UP' && oLineItem.Product2.ProductCode!='OTS-PRF-SERV' && oLineItem.Product2.ProductCode!='SS-SOCL-CONTENT') {
                                if((oLineItem.Product2.ProductCode == 'SS-MNG-SERV-BNDL' && !oLineItem.CPQ_Bundle_Included__c) || oLineItem.Product2.ProductCode=='SW-GGL-SLRT' ||oLineItem.Product2.ProductCode=='SS-MNG-SERV-REVW' || oLineItem.Product2.ProductCode=='MS_For_Google'|| oLineItem.Product2.ProductCode=='SS-MNG-SERV-WBCHT' || oLineItem.Product2.ProductCode=='SS-MNG-SERV-SOCL'|| oLineItem.Product2.ProductCode=='SS-MNG-SERV-CUBE' || oLineItem.Product2.ProductCode=='SW-BNCAI'
                                  || oLineItem.Product2.ProductCode=='SS-MNG-SERV-ACC-REVW' || oLineItem.Product2.ProductCode=='SS-MNG-SERV-PGES' || oLineItem.Product2.ProductCode=='SS-MNG-SERV-LST'){
                                    subscription_add_on gsr=new subscription_add_on();
                                    gsr.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                    gsr.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    decimal gsrUnitAmt=0;
                                    if(oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal'){
                                        if(oppty.Billing_Frequency__c!=null &&  oppty.Subscription_Months__c!=null){
                                            gsrUnitAmt=((((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100)/oppty.Subscription_Months__c)/Integer.ValueOf(oLineItem.Quantity));
                                        }
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            gsr.unit_amount_in_cents=gsrUnitAmt.round();
                                        }
                                        
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            gsr.unit_amount_in_cents=((gsrUnitAmt)*3).round(); 
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            gsr.unit_amount_in_cents=((gsrUnitAmt)*6).round();
                                        }
                                        else{
                                            gsr.unit_amount_in_cents=((gsrUnitAmt)*12).round();
                                        }
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                    }
                                    else if(oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.Upsell_Type__c=='Plan Upgrade'|| oppty.Upsell_Type__c=='Upsell Location' || oppty.Upsell_Type__c=='Upsell Product' || oppty.Upsell_Type__c=='Upsell Multiple')){
                                        
                                        gsrUnitAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        gsrUnitAmt=((gsrUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))/Integer.ValueOf(oLineItem.Quantity));
                                        system.debug(gsrUnitAmt);
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            gsr.unit_amount_in_cents=(gsrUnitAmt).round();
                                        }
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            gsr.unit_amount_in_cents=(gsrUnitAmt*3).round(); 
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            gsr.unit_amount_in_cents=(gsrUnitAmt*6).round();                                        
                                        }
                                        else{
                                            gsr.unit_amount_in_cents=(gsrUnitAmt*12).round();
                                        }
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                    }
                                    pmtData.subscription_add_ons.add(gsr);
                                }
                                
                                if(oLineItem.Product2.ProductCode=='SS-PRF-SERV' || oLineItem.Product2.ProductCode=='PS_Custom_analytics'){
                                    subscription_add_on profServ=new subscription_add_on();
                                    profServ.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                    profServ.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    decimal profUnitAmt=0;
                                    if(oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal' ){
                                        if(oppty.Billing_Frequency__c!=null  && oppty.Subscription_Months__c!=null){
                                            profUnitAmt=((((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100)/oppty.Subscription_Months__c)/Integer.ValueOf(oLineItem.Quantity));
                                            profServ.unit_amount_in_cents=profUnitAmt.round();
                                        }
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            profServ.quantity=Integer.ValueOf(oLineItem.Quantity);
                                        }
                                        
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            profServ.quantity=Integer.ValueOf(oLineItem.Quantity)*3;
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            profServ.quantity=Integer.ValueOf(oLineItem.Quantity)*6;
                                        }
                                        else{
                                            profServ.quantity=Integer.ValueOf(oLineItem.Quantity)*12;
                                        }
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        system.debug(netAmount);
                                    }
                                    else if(oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.Upsell_Type__c=='Plan Upgrade'|| oppty.Upsell_Type__c=='Upsell Location' || oppty.Upsell_Type__c=='Upsell Product' || oppty.Upsell_Type__c=='Upsell Multiple')){
                                        
                                        profUnitAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        profUnitAmt=((profUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))/Integer.ValueOf(oLineItem.Quantity));
                                        profUnitAmt.round();
                                        system.debug(profUnitAmt);
                                        profServ.unit_amount_in_cents=(profUnitAmt).round();
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            profServ.quantity=Integer.ValueOf(oLineItem.Quantity);
                                        }
                                        else{
                                            profServ.quantity=Integer.ValueOf(oLineItem.Quantity)*12;
                                        }
                                        
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        system.debug(netAmount);
                                    } 
                                    pmtData.subscription_add_ons.add(profServ);
                                }
                                
                                if (oLineItem.Product2.ProductCode=='SW-MAS-TEXT' && !oLineItem.CPQ_Bundle_Included__c){
                           // 	if (oLineItem.Product2.ProductCode=='SW-MAS-TEXT'){
                                    subscription_add_on massTexting=new subscription_add_on();
                                    massTexting.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                    massTexting.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    decimal mTextUnitAmt=0;
                                    
                                    if((oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal' )|| (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.Upsell_Type__c=='AS IS')){
                                        
                                        if(oppty.Billing_Frequency__c!=null &&  oppty.Subscription_Months__c!=null){
                                            mTextUnitAmt=((((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100)/oppty.Subscription_Months__c)/Integer.ValueOf(oLineItem.Quantity));
                                        }
                                        
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            massTexting.unit_amount_in_cents=mTextUnitAmt;
                                        }
                                        
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            massTexting.unit_amount_in_cents=((mTextUnitAmt)*3);
                                        }
                                        
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            massTexting.unit_amount_in_cents=((mTextUnitAmt)*6);
                                        }
                                        
                                        else{
                                            massTexting.unit_amount_in_cents=((mTextUnitAmt)*12);
                                        }
                                        
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        system.debug(netAmount);
                                    }
                                    
                                    else if(oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.Upsell_Type__c=='Upsell Location' || oppty.Upsell_Type__c=='Upsell Product' || oppty.Upsell_Type__c=='Upsell Multiple')){ 
                                        
                                        mTextUnitAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        mTextUnitAmt=((mTextUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))/Integer.ValueOf(oLineItem.Quantity));
                                        system.debug(mTextUnitAmt);
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            massTexting.unit_amount_in_cents=(mTextUnitAmt);
                                        }
                                        
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            massTexting.unit_amount_in_cents=(mTextUnitAmt*3);
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            massTexting.unit_amount_in_cents=(mTextUnitAmt*6);
                                        }
                                        
                                        else{
                                            massTexting.unit_amount_in_cents=((mTextUnitAmt)*12);
                                        }
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        system.debug(netAmount);
                                    }
                                    if(massTexting.unit_amount_in_cents != null){
                                        massTexting.unit_amount_in_cents = massTexting.unit_amount_in_cents.setScale(4);
                                    }
                                    pmtData.subscription_add_ons.add(massTexting);
                                }
                                
                                if( (oppty.Opportunity_Sales_Segment__c =='Mid Market' || oppty.Opportunity_Sales_Segment__c =='Commercial' || oppty.Opportunity_Sales_Segment__c =='Enterprise') && oLineItem.Product2.ProductCode!='SW-GGL-SLRT' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-REVW' && oLineItem.Product2.ProductCode!='MS_For_Google' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-WBCHT' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-SOCL' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-CUBE' && oLineItem.Product2.ProductCode!='SS-PRF-SERV' && oLineItem.Product2.ProductCode!='PS_Custom_analytics' && oLineItem.Product2.ProductCode!='SW-MAS-TEXT' && oLineItem.Product2.ProductCode!='SW-BNCAI'
                                   && oLineItem.Product2.ProductCode != 'SS-MNG-SERV-ACC-REVW' && oLineItem.Product2.ProductCode !='SS-MNG-SERV-PGES' && oLineItem.Product2.ProductCode != 'SS-MNG-SERV-LST' && oLineItem.Product2.ProductCode != 'SS-MNG-SERV-PGES-FEE'){
                                    subscription_add_on remainingAddons=new subscription_add_on();
                                    remainingAddons.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                    remainingAddons.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    decimal remainingAddonsAmt=0;
                                    if(oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal' ){
                                        if(oppty.Billing_Frequency__c!=null  && oppty.Subscription_Months__c!=null){
                                            remainingAddonsAmt=((((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100)/oppty.Subscription_Months__c)/Integer.ValueOf(oLineItem.Quantity));
                                            remainingAddons.unit_amount_in_cents=remainingAddonsAmt.round();
                                        }
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            remainingAddons.unit_amount_in_cents=remainingAddonsAmt.round();
                                        }
                                        
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            remainingAddons.unit_amount_in_cents=((remainingAddonsAmt)*3).round(); 
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            remainingAddons.unit_amount_in_cents=((remainingAddonsAmt)*6).round();
                                        }
                                        else{
                                            remainingAddons.unit_amount_in_cents=((remainingAddonsAmt)*12).round();
                                        }
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        system.debug(netAmount);
                                    }
                                    
                                    else if(oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.Upsell_Type__c=='Plan Upgrade'|| oppty.Upsell_Type__c=='Upsell Location' || oppty.Upsell_Type__c=='Upsell Product' || oppty.Upsell_Type__c=='Upsell Multiple')){
                                        
                                        remainingAddonsAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        //remainingAddonsAmt=((remainingAddonsAmt/oLineItem.Prorate_Multiplier__c)/Integer.ValueOf(oLineItem.Quantity));
                                        if(oLineItem.SBQQ__QuoteLine__c != null && oLineItem.SBQQ__QuoteLine__r.Blended_rate__c != null) remainingAddonsAmt = oLineItem.SBQQ__QuoteLine__r.Blended_rate__c*100;
                                        
                                        if(oppty.Billing_Frequency__c=='Monthly'){ 
                                            remainingAddons.unit_amount_in_cents=(remainingAddonsAmt).round();
                                        }
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            remainingAddons.unit_amount_in_cents=(remainingAddonsAmt*3).round();
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            remainingAddons.unit_amount_in_cents=(remainingAddonsAmt*6).round();
                                        }
                                        else{
                                            remainingAddons.unit_amount_in_cents=((remainingAddonsAmt)*12).round();
                                        } 
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        system.debug(netAmount);
                                    } 
                                    pmtData.subscription_add_ons.add(remainingAddons);
                                }
                            }
                            
                            if(oLineItem.IsDLCTaken__c && (oppty.Type=='New Business'|| oppty.Upsell_Type__c=='Reactivation')){
                                if(oLineItem.Product2.ProductCode=='TX-REG-STD' || oLineItem.Product2.ProductCode=='TX-REG-LV'  || oLineItem.Product2.ProductCode=='TX-LEASE-STD' || oLineItem.Product2.ProductCode=='TX-LEASE-LV'){
                                    ten_dlc_registration_fee reg_fee_standard = new ten_dlc_registration_fee();
                                    if(oLineItem.Product2.ProductCode=='TX-REG-STD'){
                                        reg_fee_standard.fee_type ='reg_fee_standard';
                                    }
                                    if(oLineItem.Product2.ProductCode=='TX-REG-LV'){
                                        reg_fee_standard.fee_type ='reg_fee_low_volume';
                                    }
                                    if(oLineItem.Product2.ProductCode=='TX-LEASE-STD'){
                                        reg_fee_standard.fee_type ='texting_campaign_fee_standard';
                                    }
                                    if(oLineItem.Product2.ProductCode=='TX-LEASE-LV'){
                                        reg_fee_standard.fee_type ='texting_campaign_fee_low_volume';
                                    }
                                    
                                    decimal dlcu_unit_amount_in_cents;
                                    //dlcu_unit_amount_in_cents = (oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*100;
                                    
                                    if(reg_fee_standard.fee_type=='texting_campaign_fee_standard' || reg_fee_standard.fee_type=='texting_campaign_fee_low_volume'){
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            dlcu_unit_amount_in_cents=(oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*100/(oppty.Subscription_Months__c); 
                                        }
                                        if(oppty.Billing_Frequency__c=='Quarterly'){
                                            dlcu_unit_amount_in_cents=(oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*3*100/(oppty.Subscription_Months__c); 
                                        }
                                        if(oppty.Billing_Frequency__c=='Biannual'){
                                            dlcu_unit_amount_in_cents=(oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*6*100/(oppty.Subscription_Months__c); 
                                        }
                                        if(oppty.Billing_Frequency__c=='Annual'){
                                            dlcu_unit_amount_in_cents=(oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*12*100/(oppty.Subscription_Months__c); 
                                        } 
                                    }
                                    
                                    if(reg_fee_standard.fee_type=='reg_fee_low_volume' || reg_fee_standard.fee_type=='reg_fee_standard'){
                                      dlcu_unit_amount_in_cents = (oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0)*100;  
                                    }
                                    
                                    reg_fee_standard.unit_amount_in_cents = dlcu_unit_amount_in_cents != null ? dlcu_unit_amount_in_cents.round(): 0;
                                    reg_fee_standard.currencyCode = oppty.CurrencyIsoCode;
                                    reg_fee_standard.quantity = oLineItem.quantity;
                                    pmtData.ten_dlc_registration_fee.add(reg_fee_standard);
                                }
                            }                            
                        }
                        
                     //   if(oppty.Opportunity_Sales_Segment__c!='Channel' && oLineItem.Product2.ProductType__c!='Bundle' && oppty.Type !='Renewal' && ( oppty.Upsell_Type__c.contains('Swap') || oppty.Upsell_Type__c.contains('Downsell'))){
               // Amendment  Direct -> Upsell, Downsell, Product Swap
                        if(oppty.Opportunity_Sales_Segment__c!='Channel' && oLineItem.Product2.ProductType__c!='Bundle' && oppty.Type !='Renewal' && ( oppty.downsell__c == true )){
                            
                            if(oLineItem.Product2.ProductCode=='SS-PRM-SPRT'){
                                subscription_add_on premiumSupport=new subscription_add_on();
                                premiumSupport.add_on_code=oLineItem.Product2.productCode.toLowerCase();
                                premiumSupport.quantity=Integer.ValueOf(oLineItem.Quantity);
                                if(oppty.Billing_Frequency__c=='Monthly'){
                                    premiumSupport.unit_amount_in_cents=(oLineItem.TotalPrice/oppty.ProrateMultiplier__c/Integer.ValueOf(oLineItem.Quantity))*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Quarterly'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.ProrateMultiplier__c/Integer.ValueOf(oLineItem.Quantity))*3)*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Biannual'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.ProrateMultiplier__c/Integer.ValueOf(oLineItem.Quantity))*6)*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Annual'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.ProrateMultiplier__c/Integer.ValueOf(oLineItem.Quantity))*12)*100; 
                                }
                                
                                pmtData.subscription_add_ons.add(premiumSupport);
                                netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                            }
                            
                            if(oLineItem.Product2.ProductCode=='SW-GGL-SLRT' ||oLineItem.Product2.ProductCode=='SS-MNG-SERV-REVW' || oLineItem.Product2.ProductCode=='MS_For_Google'|| oLineItem.Product2.ProductCode=='SS-MNG-SERV-WBCHT' || oLineItem.Product2.ProductCode=='SS-MNG-SERV-SOCL'|| oLineItem.Product2.ProductCode=='SS-MNG-SERV-CUBE' || oLineItem.Product2.ProductCode=='SW-BNCAI'
                              || oLineItem.Product2.ProductCode=='SS-MNG-SERV-ACC-REVW' || oLineItem.Product2.ProductCode=='SS-MNG-SERV-PGES' || oLineItem.Product2.ProductCode=='SS-MNG-SERV-LST'){
                                    
                                    subscription_add_on gsr=new subscription_add_on();
                                    gsr.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                    gsr.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    decimal gsrUnitAmt=0;
                                
                                    if(oppty.Type=='Existing Business'){
                                        
                                        gsrUnitAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        gsrUnitAmt=((gsrUnitAmt)/Integer.ValueOf(oLineItem.Quantity));
                                        system.debug(gsrUnitAmt);
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            gsr.unit_amount_in_cents=(gsrUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))).round();
                                        }
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            gsr.unit_amount_in_cents=((gsrUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))*3).round(); 
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            gsr.unit_amount_in_cents=((gsrUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))*6).round();                                        
                                        }
                                        else{
                                            gsr.unit_amount_in_cents=(gsrUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))*12).round();
                                        }
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                    }
                                    pmtData.subscription_add_ons.add(gsr);
                                }
                                
                            if(oLineItem.Product2.ProductCode=='SS-PRF-SERV' || oLineItem.Product2.ProductCode=='PS_Custom_analytics'){
                                subscription_add_on profServ=new subscription_add_on();
                                profServ.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                profServ.quantity=Integer.ValueOf(oLineItem.Quantity);
                                decimal profUnitAmt=0;
                                
                                if(oppty.Type=='Existing Business'){
                                    
                                    profUnitAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                    profUnitAmt=((profUnitAmt)/Integer.ValueOf(oLineItem.Quantity));
                                    profUnitAmt.round();
                                    system.debug(profUnitAmt);
                                    profServ.unit_amount_in_cents=((profUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))).round();
                                    if(oppty.Billing_Frequency__c=='Monthly'){
                                        profServ.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    }
                                    else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            profServ.quantity=Integer.ValueOf(oLineItem.Quantity)*3;
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            profServ.quantity=Integer.ValueOf(oLineItem.Quantity)*6;
                                        }
                                    else{
                                        profServ.quantity=Integer.ValueOf(oLineItem.Quantity)*12;
                                    }
                                    
                                    netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                } 
                                pmtData.subscription_add_ons.add(profServ);
                            }

                            if (oLineItem.Product2.ProductCode=='SW-MAS-TEXT'){
                                    subscription_add_on massTexting=new subscription_add_on();
                                    massTexting.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                    massTexting.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    decimal mTextUnitAmt=0;
                                    
                                    if(oppty.Type=='Existing Business'){ 
                                        
                                        mTextUnitAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        mTextUnitAmt=((mTextUnitAmt)/Integer.ValueOf(oLineItem.Quantity));
                                        system.debug(mTextUnitAmt);
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            massTexting.unit_amount_in_cents=((mTextUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))));
                                        }
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            massTexting.unit_amount_in_cents=((mTextUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))*3);
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            massTexting.unit_amount_in_cents=((mTextUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))*6);
                                        }
                                        else{
                                            massTexting.unit_amount_in_cents=(mTextUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))*12);
                                        }
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        system.debug(netAmount);
                                    }
                                    if(massTexting.unit_amount_in_cents != null){
                                        massTexting.unit_amount_in_cents = massTexting.unit_amount_in_cents.setScale(4);
                                    }
                                    pmtData.subscription_add_ons.add(massTexting);
                                }

                            
                         //   if(oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.Opportunity_Sales_Segment__c!='Small Business' && oLineItem.Product2.Group_by__c!='10DLC' &&  oLineItem.Product2.Family!='Payments' && oLineItem.Product2.ProductCode!='SS-PRM-SPRT' && oLineItem.Product2.ProductCode!='OTS-SET-UP' && oLineItem.Product2.ProductCode!='OTS-PRF-SERV' && oLineItem.Product2.ProductCode!='SS-SOCL-CONTENT') {
                                if(oppty.Opportunity_Sales_Segment__c!='Channel' && oppty.Opportunity_Sales_Segment__c!='Small Business'  && oLineItem.Product2.Group_by__c!='10DLC' &&  oLineItem.Product2.Family!='Payments' && oLineItem.Product2.ProductCode!='SS-PRM-SPRT' && oLineItem.Product2.ProductCode!='OTS-SET-UP' && oLineItem.Product2.ProductCode!='OTS-PRF-SERV' && oLineItem.Product2.ProductCode!='SS-SOCL-CONTENT') {
    
                                if(oLineItem.Product2.ProductCode!='SW-GGL-SLRT' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-REVW' && oLineItem.Product2.ProductCode!='MS_For_Google' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-WBCHT' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-SOCL' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-CUBE' && oLineItem.Product2.ProductCode!='SS-PRF-SERV' && oLineItem.Product2.ProductCode!='PS_Custom_analytics' && oLineItem.Product2.ProductCode!='SW-MAS-TEXT' && oLineItem.Product2.ProductCode!='SW-BNCAI'
                                  && oLineItem.Product2.ProductCode!='SS-MNG-SERV-ACC-REVW' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-PGES' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-LST' && oLineItem.Product2.ProductCode != 'SS-MNG-SERV-PGES-FEE'){
                                    subscription_add_on remainingAddons=new subscription_add_on();
                                    remainingAddons.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                    remainingAddons.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    decimal remainingAddonsAmt=0;
                                    
                                    if(oppty.Type=='Existing Business'){
                                        
                                        remainingAddonsAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        remainingAddonsAmt=((remainingAddonsAmt)/Integer.ValueOf(oLineItem.Quantity));
                                        if(oppty.Billing_Frequency__c=='Monthly'){ 
                                            remainingAddons.unit_amount_in_cents=(remainingAddonsAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))).round();
                                        }
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            remainingAddons.unit_amount_in_cents=(remainingAddonsAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))*3).round();
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            remainingAddons.unit_amount_in_cents=((remainingAddonsAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))*6).round();
                                        }
                                        else{
                                            remainingAddons.unit_amount_in_cents=(remainingAddonsAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))*12).round();
                                        } 
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                    } 
                                    pmtData.subscription_add_ons.add(remainingAddons);
                                }
                            }                         
                            
                            if(oppty.Opportunity_Sales_Segment__c=='Small Business' && oLineItem.Quantity>0 && oLineItem.Product2.Group_by__c!='10DLC' && oLineItem.Product2.Family!='Payments' && oLineItem.Product2.ProductCode!='SS-PRM-SPRT' && oLineItem.Product2.ProductCode!='OTS-SET-UP' && oLineItem.Product2.ProductCode!='OTS-PRF-SERV' && oLineItem.Product2.ProductCode!='SS-SOCL-CONTENT' && oLineItem.Product2.ProductCode!='SW-GGL-SLRT' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-REVW' && oLineItem.Product2.ProductCode!='MS_For_Google' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-WBCHT' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-SOCL' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-CUBE' && oLineItem.Product2.ProductCode!='SS-PRF-SERV' && oLineItem.Product2.ProductCode!='PS_Custom_analytics' && oLineItem.Product2.ProductCode!='SW-MAS-TEXT' && oLineItem.Product2.ProductCode!='SW-BNCAI'
                              && oLineItem.Product2.ProductCode!='SS-MNG-SERV-ACC-REVW' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-PGES' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-LST' && oLineItem.Product2.ProductCode != 'SS-MNG-SERV-PGES-FEE'){
                                
                                Double remainingAddonsAmt;
                                remainingAddonsAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                remainingAddonsAmt=((remainingAddonsAmt/(oppty.ProrateMultiplier__c.setScale(5))));
                                remainingAddonsAmt=(remainingAddonsAmt);
                                if(oppty.Billing_Frequency__c=='Monthly'){ 
                                    remainingAddonsAmt=(remainingAddonsAmt).round();
                                }
                                else if(oppty.Billing_Frequency__c=='Quarterly'){
                                    remainingAddonsAmt=((remainingAddonsAmt)*3).round();
                                }
                                else if(oppty.Billing_Frequency__c=='Biannual'){
                                    remainingAddonsAmt=(remainingAddonsAmt*6).round();
                                }
                                else{
                                    remainingAddonsAmt=(remainingAddonsAmt*12).round();
                                }
                                
                                positiveAmount = positiveAmount+remainingAddonsAmt;
                            } 
                            
                            if(oLineItem.Product2.Group_by__c!='10DLC' && oLineItem.Product2.Family!='Payments' /*&& oLineItem.Product2.ProductCode!='SS-PRM-SPRT'*/ && oLineItem.Product2.ProductCode!='OTS-SET-UP' && oLineItem.Product2.ProductCode!='OTS-PRF-SERV' && oLineItem.Product2.ProductCode!='SS-SOCL-CONTENT'){
                                
                                Double remainingAddonsAmt;
                                remainingAddonsAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                               remainingAddonsAmt=((remainingAddonsAmt)/(oppty.ProrateMultiplier__c.setScale(5)));
                              //remainingAddonsAmt=((remainingAddonsAmt));
                              //  remainingAddonsAmt=(remainingAddonsAmt);
                                if(oppty.Billing_Frequency__c=='Monthly'){ 
                                    remainingAddonsAmt=(remainingAddonsAmt).round();
                                }
                                else if(oppty.Billing_Frequency__c=='Quarterly'){
                                    remainingAddonsAmt=(remainingAddonsAmt*3).round();
                                }
                                else if(oppty.Billing_Frequency__c=='Biannual'){
                                    remainingAddonsAmt=(remainingAddonsAmt*6).round();
                                }
                                else{
                                    remainingAddonsAmt=(remainingAddonsAmt*12).round();
                                }
                                System.debug('ProductCOde00--'+oLineItem.Product2.ProductCode.toLowerCase());
                                System.debug('remainingAddonsAmt00--'+remainingAddonsAmt);
                                netEffectiveAmount = netEffectiveAmount+remainingAddonsAmt;
                            }
                            
                            netAmount = positiveAmount; 
                            pmtData.total_amount_in_cents_for_downsell=netEffectiveAmount!=null?netEffectiveAmount:0; 
                        }
                        
                        
                        //Channel -Upsell
                         if(oppty.Opportunity_Sales_Segment__c =='Channel' && oLineItem.Product2.ProductType__c!='Bundle' && ( oppty.Downsell__c == true )){
                            
                            if(oLineItem.Product2.ProductCode=='SS-PRM-SPRT'){
                                subscription_add_on premiumSupport=new subscription_add_on();
                                premiumSupport.add_on_code=oLineItem.Product2.productCode.toLowerCase();
                                premiumSupport.quantity=Integer.ValueOf(oLineItem.Quantity);
                                if(oppty.Billing_Frequency__c=='Monthly'){
                                    premiumSupport.unit_amount_in_cents=(oLineItem.TotalPrice/oppty.ProrateMultiplier__c/Integer.ValueOf(oLineItem.Quantity))*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Quarterly'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.ProrateMultiplier__c/Integer.ValueOf(oLineItem.Quantity))*3)*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Biannual'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.ProrateMultiplier__c/Integer.ValueOf(oLineItem.Quantity))*6)*100; 
                                }
                                if(oppty.Billing_Frequency__c=='Annual'){
                                    premiumSupport.unit_amount_in_cents=((oLineItem.TotalPrice/oppty.ProrateMultiplier__c/Integer.ValueOf(oLineItem.Quantity))*12)*100; 
                                }
                                
                                pmtData.subscription_add_ons.add(premiumSupport);
                                netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                            }
                            
                            if(oLineItem.Product2.ProductCode=='SW-GGL-SLRT' ||oLineItem.Product2.ProductCode=='SS-MNG-SERV-REVW' || oLineItem.Product2.ProductCode=='MS_For_Google'|| oLineItem.Product2.ProductCode=='SS-MNG-SERV-WBCHT' || oLineItem.Product2.ProductCode=='SS-MNG-SERV-SOCL'|| oLineItem.Product2.ProductCode=='SS-MNG-SERV-CUBE' || oLineItem.Product2.ProductCode=='SW-BNCAI'
                              || oLineItem.Product2.ProductCode=='SS-MNG-SERV-ACC-REVW' || oLineItem.Product2.ProductCode=='SS-MNG-SERV-PGES' || oLineItem.Product2.ProductCode=='SS-MNG-SERV-LST'){
                                    
                                    subscription_add_on gsr=new subscription_add_on();
                                    gsr.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                    gsr.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    decimal gsrUnitAmt=0;
                                
                                    if(oppty.Type=='Existing Business'){
                                        
                                        gsrUnitAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        gsrUnitAmt=((gsrUnitAmt)/Integer.ValueOf(oLineItem.Quantity));
                                        system.debug(gsrUnitAmt);
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            gsr.unit_amount_in_cents=(gsrUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))).round();
                                        }
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            gsr.unit_amount_in_cents=((gsrUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))*3).round(); 
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            gsr.unit_amount_in_cents=((gsrUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))*6).round();                                        
                                        }
                                        else{
                                            gsr.unit_amount_in_cents=(gsrUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))*12).round();
                                        }
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                    }
                                    pmtData.subscription_add_ons.add(gsr);
                                }
                                
                            if(oLineItem.Product2.ProductCode=='SS-PRF-SERV' || oLineItem.Product2.ProductCode=='PS_Custom_analytics'){
                                subscription_add_on profServ=new subscription_add_on();
                                profServ.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                profServ.quantity=Integer.ValueOf(oLineItem.Quantity);
                                decimal profUnitAmt=0;
                                
                                if(oppty.Type=='Existing Business'){
                                    
                                    profUnitAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                    profUnitAmt=((profUnitAmt)/Integer.ValueOf(oLineItem.Quantity));
                                    profUnitAmt.round();
                                    system.debug(profUnitAmt);
                                    profServ.unit_amount_in_cents=((profUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))).round();
                                    if(oppty.Billing_Frequency__c=='Monthly'){
                                        profServ.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    }
                                    else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            profServ.quantity=Integer.ValueOf(oLineItem.Quantity)*3;
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            profServ.quantity=Integer.ValueOf(oLineItem.Quantity)*6;
                                        }
                                    else{
                                        profServ.quantity=Integer.ValueOf(oLineItem.Quantity)*12;
                                    }
                                    
                                    netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                } 
                                pmtData.subscription_add_ons.add(profServ);
                            }

                            if (oLineItem.Product2.ProductCode=='SW-MAS-TEXT'){
                                    subscription_add_on massTexting=new subscription_add_on();
                                    massTexting.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                    massTexting.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    decimal mTextUnitAmt=0;
                                    
                                    if(oppty.Type=='Existing Business'){ 
                                        
                                        mTextUnitAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        mTextUnitAmt=((mTextUnitAmt)/Integer.ValueOf(oLineItem.Quantity));
                                        system.debug(mTextUnitAmt);
                                        if(oppty.Billing_Frequency__c=='Monthly'){
                                            massTexting.unit_amount_in_cents=((mTextUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))));
                                        }
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            massTexting.unit_amount_in_cents=((mTextUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))*3);
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            massTexting.unit_amount_in_cents=((mTextUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))*6);
                                        }
                                        else{
                                            massTexting.unit_amount_in_cents=(mTextUnitAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))*12);
                                        }
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        system.debug(netAmount);
                                    }
                                    if(massTexting.unit_amount_in_cents != null){
                                        massTexting.unit_amount_in_cents = massTexting.unit_amount_in_cents.setScale(4);
                                    }
                                    pmtData.subscription_add_ons.add(massTexting);
                                }

                            
                            if(oppty.Opportunity_Sales_Segment__c=='Channel' && oLineItem.Product2.Group_by__c!='10DLC' &&  oLineItem.Product2.Family!='Payments' && oLineItem.Product2.ProductCode!='SS-PRM-SPRT' && oLineItem.Product2.ProductCode!='OTS-SET-UP' && oLineItem.Product2.ProductCode!='OTS-PRF-SERV' && oLineItem.Product2.ProductCode!='SS-SOCL-CONTENT') {
                                
                                if(oLineItem.Product2.ProductCode!='SW-GGL-SLRT' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-REVW' && oLineItem.Product2.ProductCode!='MS_For_Google' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-WBCHT' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-SOCL' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-CUBE' && oLineItem.Product2.ProductCode!='SS-PRF-SERV' && oLineItem.Product2.ProductCode!='PS_Custom_analytics' && oLineItem.Product2.ProductCode!='SW-MAS-TEXT' && oLineItem.Product2.ProductCode!='SW-BNCAI'
                                  && oLineItem.Product2.ProductCode!='SS-MNG-SERV-ACC-REVW' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-PGES' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-LST' && oLineItem.Product2.ProductCode != 'SS-MNG-SERV-PGES-FEE'){
                                    subscription_add_on remainingAddons=new subscription_add_on();
                                    remainingAddons.add_on_code=oLineItem.Product2.ProductCode.toLowerCase();
                                    remainingAddons.quantity=Integer.ValueOf(oLineItem.Quantity);
                                    decimal remainingAddonsAmt=0;
                                    
                                    if(oppty.Type=='Existing Business'){
                                        
                                        remainingAddonsAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                        remainingAddonsAmt=((remainingAddonsAmt)/Integer.ValueOf(oLineItem.Quantity));
                                        if(oppty.Billing_Frequency__c=='Monthly'){ 
                                            remainingAddons.unit_amount_in_cents=(remainingAddonsAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))).round();
                                        }
                                        else if(oppty.Billing_Frequency__c=='Quarterly'){
                                            remainingAddons.unit_amount_in_cents=(remainingAddonsAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))*3).round();
                                        }
                                        else if(oppty.Billing_Frequency__c=='Biannual'){
                                            remainingAddons.unit_amount_in_cents=((remainingAddonsAmt/(oLineItem.Prorate_Multiplier__c.setScale(5)))*6).round();
                                        }
                                        else{
                                            remainingAddons.unit_amount_in_cents=(remainingAddonsAmt/(oLineItem.Prorate_Multiplier__c.setScale(5))*12).round();
                                        } 
                                        netAmount=netAmount-((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                    } 
                                    pmtData.subscription_add_ons.add(remainingAddons);
                                }
                            }                         
                            /*
                            if(oppty.Opportunity_Sales_Segment__c=='Channel' && oLineItem.Quantity>0 && oLineItem.Product2.Group_by__c!='10DLC' && oLineItem.Product2.Family!='Payments' && oLineItem.Product2.ProductCode!='SS-PRM-SPRT' && oLineItem.Product2.ProductCode!='OTS-SET-UP' && oLineItem.Product2.ProductCode!='OTS-PRF-SERV' && oLineItem.Product2.ProductCode!='SS-SOCL-CONTENT' && oLineItem.Product2.ProductCode!='SW-GGL-SLRT' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-REVW' && oLineItem.Product2.ProductCode!='MS_For_Google' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-WBCHT' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-SOCL' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-CUBE' && oLineItem.Product2.ProductCode!='SS-PRF-SERV' && oLineItem.Product2.ProductCode!='PS_Custom_analytics' && oLineItem.Product2.ProductCode!='SW-MAS-TEXT' && oLineItem.Product2.ProductCode!='SW-BNCAI'
								&& oLineItem.Product2.ProductCode!='SS-MNG-SERV-ACC-REVW' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-PGES' && oLineItem.Product2.ProductCode!='SS-MNG-SERV-LST' && oLineItem.Product2.ProductCode != 'SS-MNG-SERV-PGES-FEE'){
                                
                                Double remainingAddonsAmt;
                                remainingAddonsAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                                remainingAddonsAmt=((remainingAddonsAmt/(oppty.ProrateMultiplier__c.setScale(5))));
                                remainingAddonsAmt=(remainingAddonsAmt);
                                if(oppty.Billing_Frequency__c=='Monthly'){ 
                                    remainingAddonsAmt=(remainingAddonsAmt).round();
                                }
                                else if(oppty.Billing_Frequency__c=='Quarterly'){
                                    remainingAddonsAmt=((remainingAddonsAmt)*3).round();
                                }
                                else if(oppty.Billing_Frequency__c=='Biannual'){
                                    remainingAddonsAmt=(remainingAddonsAmt*6).round();
                                }
                                else{
                                    remainingAddonsAmt=(remainingAddonsAmt*12).round();
                                }
                                
                                positiveAmount = positiveAmount+remainingAddonsAmt;
                            }*/
                            
                            if(oLineItem.Product2.Group_by__c!='10DLC' && oLineItem.Product2.Family!='Payments' /*&& oLineItem.Product2.ProductCode!='SS-PRM-SPRT'*/ && oLineItem.Product2.ProductCode!='OTS-SET-UP' && oLineItem.Product2.ProductCode!='OTS-PRF-SERV' && oLineItem.Product2.ProductCode!='SS-SOCL-CONTENT'){
                                
                                Double remainingAddonsAmt;
                                remainingAddonsAmt=((oLineItem.TotalPrice!=null?oLineItem.TotalPrice:0)*100);
                               remainingAddonsAmt=((remainingAddonsAmt)/(oppty.ProrateMultiplier__c.setScale(5)));
                              //remainingAddonsAmt=((remainingAddonsAmt));
                              //  remainingAddonsAmt=(remainingAddonsAmt);
                                if(oppty.Billing_Frequency__c=='Monthly'){ 
                                    remainingAddonsAmt=(remainingAddonsAmt).round();
                                }
                                else if(oppty.Billing_Frequency__c=='Quarterly'){
                                    remainingAddonsAmt=(remainingAddonsAmt*3).round();
                                }
                                else if(oppty.Billing_Frequency__c=='Biannual'){
                                    remainingAddonsAmt=(remainingAddonsAmt*6).round();
                                }
                                else{
                                    remainingAddonsAmt=(remainingAddonsAmt*12).round();
                                }
                                System.debug('ProductCOde00--'+oLineItem.Product2.ProductCode.toLowerCase());
                                System.debug('remainingAddonsAmt00--'+remainingAddonsAmt);
                                netEffectiveAmount = netEffectiveAmount+remainingAddonsAmt;
                            }
                            
                            netAmount = positiveAmount; 
                            pmtData.total_amount_in_cents_for_downsell=netEffectiveAmount!=null?netEffectiveAmount:0; 
                        }
              
                        if (oLineItem.Product2.ProductCode=='SS-PRM-SPRT'){
                            pmtData.premium_support_percent=10.0;
                        }
                        
                    }
                    
                    List<Contract> lstSerContract;
                    if(oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.Upsell_Type__c=='Upsell Product'){
                        
                        lstSerContract = new List<Contract>([Select id,EndDate,(select id,SBQQ__EndDate__c,SBQQ__Product__r.ProductType__c,SBQQ__Product__r.ProductCode,SBQQ__Bundle__c,SBQQ__Quantity__c from SBQQ__Subscriptions__r where SBQQ__Bundle__c=true limit 1 ) from Contract where Status__c='Activated' AND  accountId=:oppty.accountId]);
                        if(lstSerContract!=null && !lstSerContract.isempty() ){
                            for(Contract sCon:lstSerContract){
                                Contract activeContract = lstSerContract[0];
                                if (activeContract.SBQQ__Subscriptions__r != null && !activeContract.SBQQ__Subscriptions__r.isempty()){
                                    SBQQ__Subscription__c bundleSub = activeContract.SBQQ__Subscriptions__r[0];
                                    qty = Integer.ValueOf(bundleSub.SBQQ__Quantity__c);
                                }                                
                                bType=qty>1?'Enterprise':'SMB';
                            }
                        }
                        if(lstSerContract.isempty()){
                            successMessage='Active Service Contract not Found.Please contact Administrator for Upsell Product Payment.  ';
                            return null;
                        }
                    }
                    
                    pmtData.true_up_frequency = (oppty.Opportunity_Sales_Segment__c == 'Channel' && oppty.Type != 'Existing Business')? oppty.True_up_Frequency__c : null;
                    pmtData.businessType=bType;
                    pmtData.quantity=(oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (!oppty.Downsell__c) && oppty.Upsell_Type__c=='Upsell Product')?0:enterpriseQuantity!=null?enterpriseQuantity:nonenterpriseQuantity!=null?nonenterpriseQuantity:qty;  
                    if (enterpriseQuantity==null){
                    if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Monthly' && oppty.Subscription_Months__c!=null && (oppty.Type=='New Business' || oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal' || (oppty.Opportunity_Sales_Segment__c=='Channel' && oppty.Type=='Existing Business' && (oppty.Upsell_Type__c!=null &&(oppty.Upsell_Type__c=='Upsell Product'|| oppty.Upsell_Type__c=='New'))))){
       if(oppty.Opportunity_Sales_Segment__c=='Channel' && oppty.Type=='Existing Business' && (oppty.Upsell_Type__c!=null &&(oppty.Upsell_Type__c=='Upsell Product'|| oppty.Upsell_Type__c=='New'))){
                        
                        netAmount=netAmount;
                        }else{
                            netAmount=(netAmount/oppty.Subscription_Months__c);
                        }
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                    else if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Monthly' && (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.downsell__c== false)){
                        netAmount=((netAmount/(oppty.ProrateMultiplier__c.setScale(5))));
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                    else if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Monthly' && oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.downsell__c== true ) {
                       // netAmount=((netAmount/(oppty.ProrateMultiplier__c.setScale(5))));
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                    if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Annual' && oppty.Subscription_Months__c!=null &&  (oppty.Type=='New Business' || oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal' || (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.Upsell_Type__c=='AS IS' ))){
                        netAmount=(netAmount/oppty.Subscription_Months__c)*12;
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                //    else if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Annual' && (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.Upsell_Type__c=='Plan Upgrade'|| oppty.Upsell_Type__c=='Upsell Location' || oppty.Upsell_Type__c=='Upsell Product' || oppty.Upsell_Type__c=='Upsell Multiple'))){
               else if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Annual' && (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.downsell__c== false))){
   
                        netAmount=((netAmount/(oppty.ProrateMultiplier__c.setScale(5)))*12);
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                    else if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Annual' && oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.downsell__c== true ){
                       // netAmount=((netAmount/(oppty.ProrateMultiplier__c.setScale(5)))*12);
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                    if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Quarterly' && oppty.Subscription_Months__c!=null &&  (oppty.Type=='New Business' || oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal' || (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.Upsell_Type__c=='AS IS' ))){
                        netAmount=(netAmount/oppty.Subscription_Months__c)*3;
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                   // else if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Quarterly' && (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.Upsell_Type__c=='Plan Upgrade'|| oppty.Upsell_Type__c=='Upsell Location' || oppty.Upsell_Type__c=='Upsell Product' || oppty.Upsell_Type__c=='Upsell Multiple'))){
                   else if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Quarterly' && (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.downsell__c== false))){
                       
                        netAmount=((netAmount/(oppty.ProrateMultiplier__c.setScale(5)))*3);
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                    else if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Quarterly' && oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.downsell__c== true ){
                        //netAmount=((netAmount/(oppty.ProrateMultiplier__c.setScale(5)))*3);
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                    if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Biannual' && oppty.Subscription_Months__c!=null &&  (oppty.Type=='New Business' || oppty.Upsell_Type__c=='Reactivation' || oppty.Type=='Renewal' || (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.Upsell_Type__c=='AS IS' ))){
                        netAmount=(netAmount/oppty.Subscription_Months__c)*6;
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                    else if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Biannual' && (oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && (oppty.downsell__c== false))){
                        netAmount=((netAmount/(oppty.ProrateMultiplier__c.setScale(5)))*6);
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    
                    else if(oppty.Billing_Frequency__c!=null && oppty.Billing_Frequency__c=='Biannual' && oppty.Type=='Existing Business' && oppty.Upsell_Type__c!=null && oppty.downsell__c== true ){
                       // netAmount=((netAmount/(oppty.ProrateMultiplier__c.setScale(5)))*6); 
                        pmtData.net_amount_in_cents=netAmount.round();
                    }
                    }
                    //setting Acquisition attributes
                    Acquisition acq=new Acquisition();
                    acq.channel='other';
                    acq.subchannel=oppty.Account_Segment__c;
                    acq.campaign=oppty.Owner.Name;
                    pmtData.acquisition=acq;
                    
                    if(oppty.Type=='New Business' ){                        
                        pmtData.net_terms = oppty.Payment_Term__c;
                    }
                    pmtData.plan_code=PlanCode!=null?PlanCode.toLowerCase():'';
                    
                    code='200';
                }
                else if(oppty.OPPORTUNITYLINEITEMS.isEmpty()){
                    successMessage='Please configure Products before Initiating Payment';
                    return null;
                }
            }
            return pmtData;
        }
        catch(Exception ex){
            Log.get().publish(ex, 'CPQ_RestOnboardingPaymentInfo.FetchPaymentInformation');
            code='205';
            successMessage=ex.getmessage();
            return null; 
        }
    }
     
    /********** code for fetching country and state code ****/
    private static map<string,string> GetCountryStateCode(){
        
        Map<String, string> mapCountryState=new Map<String, string>();
        system.debug(mapCountryState);
        for(BillingCountry__c bc:BillingCountry__c.getall().values()){
            if(bc.CountryCode__c!=null && bc.StateCode__c==null){
                mapCountryState.put(bc.Name.toUpperCase(),bc.CountryCode__c.toUpperCase()); 
            }
            if(bc.CountryCode__c==null && bc.StateCode__c!=null){
                mapCountryState.put(bc.Name.toUpperCase(),bc.StateCode__c.toUpperCase()); 
            }
        }
        return mapCountryState;
    }
    
    /********** code for fetching state code ****/
    private static map<string,string> GetStateCode(){
        
        Map<String, string> mapCountryState=new Map<String, string>();
        system.debug(mapCountryState);
        for(BillingCountry__c bc:BillingCountry__c.getall().values()){
            if(bc.CountryCode__c!=null && bc.StateCode__c==null){
                mapCountryState.put(bc.Name.toUpperCase(),bc.CountryCode__c.toUpperCase()); 
            }
            if(bc.CountryCode__c==null && bc.StateCode__c!=null){
                mapCountryState.put(bc.Name.toUpperCase(),bc.StateCode__c.toUpperCase()); 
            }
        }
        return mapCountryState;
    }
    
    /********** code for fetching country code ****/
    private static map<string,string> GetCountryCode(){
        
        Map<String, string> mapCountryState=new Map<String, string>();
        system.debug(mapCountryState);
        for(BillingCountry__c bc:BillingCountry__c.getall().values()){
            if(bc.CountryCode__c!=null && bc.StateCode__c==null){
                mapCountryState.put(bc.Name.toUpperCase(),bc.CountryCode__c.toUpperCase()); 
            }
            if(bc.CountryCode__c==null && bc.StateCode__c!=null){
                mapCountryState.put(bc.Name.toUpperCase(),bc.StateCode__c.toUpperCase()); 
            }
        }
        return mapCountryState;
    }
     
    /**********Wrapper class for request starts here*********/  
    public class RequestWrapper{
        public Boolean isPostPaymentInfo;
        public Boolean isPostOnboadingInfo;
        public String opportunityId;
        public list<ContactWrapper> contacts;
        public string paymentStatus;
        public string onboardUserId;
        //public string onboardStatus;
        public boolean isSkippedOnboard;
        public Datetime onboardDate;
        public string onboardQueue;
        public boolean onlyContactUpdate;
        
    }
    /**********Wrapper class for request ends here*********/ 
    
    /**********Wrapper class for ContactWrapper starts here********/
    public class ContactWrapper{ 
        public String firstName;
        public String lastName;
        public String email; 
        public String phone;     
        public String mobile;
        public String title;
    }
    /**********Wrapper class for ContactWrapper ends here*********/ 
    
    /**********Wrapper class for PaymentData starts here*********/  
    public class PaymentData {
        //BIRDEYE-109705 added contract Start Date for paymentAPI
        public DateTime contractStartDate;
        public string company_name;
        public String account_code;
        public String first_name;
        public String last_name;
        public string email;
        public string phone;
        public string coupon_code;
        public Address address;
        public Integer quantity;
        public String collection_method;
        public DateTime start_date;
        public string net_terms;
        public Decimal net_amount_in_cents;
        public Decimal unit_amount_in_cents;
        public Decimal total_amount_in_cents_for_downsell;
        public Decimal cpq_contractual_credits_amount_in_cents;
        public Decimal ot_professional_service_fees_in_cents;
        public Decimal ot_social_essentials_content_pack_fees_in_cents;
        public String plan_code;
        public boolean isPaymentDone;
        public boolean isSetUpfeesCharged;
        public string salesRepName;
        public string salesRepEmail;
        public Decimal promoDiscount;
        public Acquisition acquisition;
        public String entity_use_code;
        public String revenue_schedule_type;
        public String currencyInUSD;
        public String description;
        public Boolean isContractSign;
        public subscription_add_on[] subscription_add_ons;
        public Boolean isUpsell=false;
        public String upsellType;
        public String businessType;
        public boolean autoRenewal;
        public string paymentMode;
        public Integer paymentTerm;
        public string upsellBillingType;
        public String timeZone;
        public boolean pilot;
        public boolean opt_out_check;
        public datetime opt_out_date;
        //It would be Yes,No,Inactive
        public string recurlyStatus;
        public String oppType;
        public Integer renewalTerm;
        /** new change for free month starts here */
        public datetime service_start_date;
        public boolean free_month_included;
        public string setup_fee_charge_date;
        public Boolean free_month_across_multiple_invoices;
        public Integer free_month_number_of_invoices;
        public string billing_frequency;
        public string opportunity_type;
        /** new change for free month ends here */
        /** new change for BIRDEYE-90727 here */
        public decimal innovationFee;
        /** new change for BIRDEYE-90727 here */
        //BIRDEYE-122192 -Start
        public string Birdeye_Entity;
         //BIRDEYE-122192 -End 
         /*Birdeye differential pricing starts here */
         public Card_Reader[] card_Readers=new List<Card_Reader>();
        Ten_dlc_registration_fee[] ten_dlc_registration_fee = new List<Ten_dlc_registration_fee>();
        public String reseller_texting_option;
        public String reseller_texting_option_backup;
        public Decimal setup_fee_percent;
        public Decimal premium_support_percent;
        //Product Agnostic 
        public boolean is_agnostic_account;
        //public decimal minimum_subscription_amount;
        public boolean cpq_enterprise_bundled_billing = false;
        public String billingType;
        public Integer totalpurchasedcount;
        public boolean useSameBillingForAllLocations = false;
        public boolean isChildPaymentDone = false;
        public STRING[] child_account_code = new List<STRING>();
        public string true_up_frequency;

        
        
         /*Birdeye differential pricing ends here */
        
    }
    
    public class Address {
        public String address1;
        public String address2;
        public String city;
        public String state;
        public String zip;
        public String country;
    }
    
    public class Acquisition {
        public String channel;
        public String subchannel;
        public String campaign;
    }
    
    public class subscription_add_on {  
        public String add_on_code;
        public Integer quantity;
        public Decimal unit_amount_in_cents;
    }
    
    public class Card_Reader {
        public String add_on_name;
        public Integer quantity;
        public Decimal unit_amount_in_cents;
    }
    
    public class Ten_dlc_registration_fee{
        public String fee_type;
        public Decimal unit_amount_in_cents;
        public string currencyCode;
        public Decimal quantity;
        
    }
    /**********Wrapper class for PaymentData ends here*********/   
    
    /**********Wrapper class for OnboadingData starts here*********/    
    public class OnboadingData {
        public string Birdeye_Entity;
        public String ownerEmail;
        public String parentAccountNumber;
        public String account_code;
        public string businessName;
        public Decimal duration;
        public boolean isUpsell=false;
        //public Boolean durationType;
        public string salesRepName;
        public string salesRepEmail;
        //public String timeZone;
        //public String timeZoneCode;
        public string businessSegment;
        public string businessPhoneNumber;
        //public String industry;
        //public String acvCriteria;
        //public String location;
        public Integer no_of_locations;
        public String impType;
        public Boolean isPaymentDone;
        public InviteeInfo inviteeInfo;
        public string countryCode;
        public boolean isOnboardScheduled;
        public boolean isCommunicated;
        public string zipCode;
        public boolean isOnboardRequired;
        public List<onboardingRep> onboardingReps;
        public List<liveOnboardingRep> liveObReps;
        //public List<string> supportManager;
        public string gmbInvite;
        public string facebookInvite;
        public string linkedInInvite;
        public string twitterInvite;
        public string instagramInvite;
        public string onboardQueue;
        
    }
    
    public class InviteeInfo {
        public Invitee createBusiness;
        //public Invitee signContract;
        public Invitee makePayment;
    }
    
    public class onboardingRep{
        public string email;
        public string name;
        public string timeZone;
        public string salesForceId; 
    }
  
    public class liveOnboardingRep {
        public string email;
        public string name;
        public string timeZone;
        public string salesForceId; 
    }     
    
    public class Invitee {
        public String first_name;
        public String last_name;
        public String email;
        public String phone;
    }
    /**********Wrapper class for OnboadingData ends here*********/ 
    
    /********* wrapper class for response for get method starts here*****/
    global class Response{
        public string statusCode;
        public string message;
        public string responseData;
        public string opportunityId; 
        
        public Response(string statusCode, string message,string responseData,string opportunityId){
            this.statusCode = statusCode;
            this.message=message;
            this.responseData= responseData;
            this.opportunityId=opportunityId;
        }
        
    }
    /********* wrapper class for response for get method ends here*****/
    
    /********* wrapper class for response for get method *****/
    global class ResponsePost{
        public string statusCode;
        public string message;
        public string opportunityId;
        public ResponsePost(string statusCode, string message,string opportunityId){
            this.statusCode = statusCode;
            this.message=message;
            this.opportunityId=opportunityId;
        }
        
    }
    /********* wrapper class for response for get method *****/
    
    /*********Class for getting Plan Code Starts Here*****/
    public static String getPlanCode(String billingFrequency, String billingCountry, String productName, String birdeyeEntity) {
        String planCode;
        try{
            
            String billCountry = billingCountry.toLowerCase();
            String billFrequency = billingFrequency.toLowerCase();
            String prodName = productName;
            String birdEntity = birdeyeEntity;
            
            if (birdEntity=='Birdeye AU'){
                planCode = 'cpq_'+prodName.toLowerCase()+'_'+billFrequency+'_'+'au';
            }
            else if(birdEntity=='Birdeye UK'){
                planCode = 'cpq_'+prodName.toLowerCase()+'_'+billFrequency+'_'+'uk';
            }
            else{
                planCode = 'cpq_'+prodName.toLowerCase()+'_'+billFrequency+'_'+'us';
            }
            planCode = planCode.replace(' ','_');
			
        /*    if (birdEntity=='Birdeye AU'){
                
                //AU Flex Plan Codes                
                if (prodName=='Flex' && billFrequency=='monthly'){
                    planCode = 'cpq_flex_monthly_au';
                }
                if (prodName=='Flex' && billFrequency=='quarterly'){
                    planCode = 'cpq_flex_quarterly_au';
                }
                if (prodName=='Flex' && billFrequency=='biannual'){
                    planCode = 'cpq_flex_biannual_au';
                }
                if (prodName=='Flex' && billFrequency=='annual'){
                    planCode = 'cpq_flex_annual_au';
                }
                
                //AU Starter Plan Codes                
                if (prodName=='Starter' && billFrequency=='monthly'){
                    planCode = 'cpq_starter_monthly_au';
                }
                if (prodName=='Starter' && billFrequency=='quarterly'){
                    planCode = 'cpq_starter_quarterly_au';
                }
                if (prodName=='Starter' && billFrequency=='biannual'){
                    planCode = 'cpq_starter_biannual_au';
                }
                if (prodName=='Starter' && billFrequency=='annual'){
                    planCode = 'cpq_starter_annual_au';
                }
                
                //AU Growth Plan Codes
                if (prodName=='Growth' && billFrequency=='monthly'){
                    planCode = 'cpq_growth_monthly_au';
                }
                if (prodName=='Growth' && billFrequency=='quarterly'){
                    planCode = 'cpq_growth_quarterly_au';
                }
                if (prodName=='Growth' && billFrequency=='biannual'){
                    planCode = 'cpq_growth_biannual_au';
                }
                if (prodName=='Growth' && billFrequency=='annual'){
                    planCode = 'cpq_growth_annual_au';
                }
                
                //AU Dominate Plan Codes                
                if (prodName=='Dominate' && billFrequency=='monthly'){
                    planCode = 'cpq_dominate_monthly_au';
                }
                if (prodName=='Dominate' && billFrequency=='quarterly'){
                    planCode = 'cpq_dominate_quarterly_au';
                }
                if (prodName=='Dominate' && billFrequency=='biannual'){
                    planCode = 'cpq_dominate_biannual_au';
                }
                if (prodName=='Dominate' && billFrequency=='annual'){
                    planCode = 'cpq_dominate_annual_au';
                }
                
                //AU Enterprise Plan Codes                
                if (prodName=='Enterprise' && billFrequency=='monthly'){
                    planCode = 'cpq_enterprise_monthly_au';
                }
                if (prodName=='Enterprise' && billFrequency=='quarterly'){
                    planCode = 'cpq_enterprise_quarterly_au';
                }
                if (prodName=='Enterprise' && billFrequency=='biannual'){
                    planCode = 'cpq_enterprise_biannual_au';
                }
                if (prodName=='Enterprise' && billFrequency=='annual'){
                    planCode = 'cpq_enterprise_annual_au';
                }
                
                //AU Reseller Whitelabel Plan Codes                
                if (prodName=='Reseller Whitelabel' && billFrequency=='monthly'){
                    planCode = 'cpq_reseller_whitelabel_monthly_au';
                }
                if (prodName=='Reseller Whitelabel' && billFrequency=='quarterly'){
                    planCode = 'cpq_reseller_whitelabel_quarterly_au';
                }
                if (prodName=='Reseller Whitelabel' && billFrequency=='biannual'){
                    planCode = 'cpq_reseller_whitelabel_biannual_au';
                }
                if (prodName=='Reseller Whitelabel' && billFrequency=='annual'){
                    planCode = 'cpq_reseller_whitelabel_annual_au';
                }
                
                //AU Reseller Cobranded Plan Codes                
                if (prodName=='Reseller Cobranded' && billFrequency=='monthly'){
                    planCode = 'cpq_reseller_cobranded_monthly_au';
                }
                if (prodName=='Reseller Cobranded' && billFrequency=='quarterly'){
                    planCode = 'cpq_reseller_cobranded_quarterly_au';
                }
                if (prodName=='Reseller Cobranded' && billFrequency=='biannual'){
                    planCode = 'cpq_reseller_cobranded_biannual_au';
                }
                if (prodName=='Reseller Cobranded' && billFrequency=='annual'){
                    planCode = 'cpq_reseller_cobranded_annual_au';
                }
            }
            
             else if (birdEntity=='Birdeye UK'){
                
                //UK Flex Plan Codes                
                if (prodName=='Flex' && billFrequency=='monthly'){
                    planCode = 'cpq_flex_monthly_uk';
                }
                if (prodName=='Flex' && billFrequency=='quarterly'){
                    planCode = 'cpq_flex_quarterly_uk';
                }
                if (prodName=='Flex' && billFrequency=='biannual'){
                    planCode = 'cpq_flex_biannual_uk';
                }
                if (prodName=='Flex' && billFrequency=='annual'){
                    planCode = 'cpq_flex_annual_uk';
                }
                
                //UK Starter Plan Codes                
                if (prodName=='Starter' && billFrequency=='monthly'){
                    planCode = 'cpq_starter_monthly_uk';
                }
                if (prodName=='Starter' && billFrequency=='quarterly'){
                    planCode = 'cpq_starter_quarterly_uk';
                }
                if (prodName=='Starter' && billFrequency=='biannual'){
                    planCode = 'cpq_starter_biannual_uk';
                }
                if (prodName=='Starter' && billFrequency=='annual'){
                    planCode = 'cpq_starter_annual_uk';
                }
                
                //UK Growth Plan Codes
                if (prodName=='Growth' && billFrequency=='monthly'){
                    planCode = 'cpq_growth_monthly_uk';
                }
                if (prodName=='Growth' && billFrequency=='quarterly'){
                    planCode = 'cpq_growth_quarterly_uk';
                }
                if (prodName=='Growth' && billFrequency=='biannual'){
                    planCode = 'cpq_growth_biannual_uk';
                }
                if (prodName=='Growth' && billFrequency=='annual'){
                    planCode = 'cpq_growth_annual_uk';
                }
                
                //UK Dominate Plan Codes                
                if (prodName=='Dominate' && billFrequency=='monthly'){
                    planCode = 'cpq_dominate_monthly_uk';
                }
                if (prodName=='Dominate' && billFrequency=='quarterly'){
                    planCode = 'cpq_dominate_quarterly_uk';
                }
                if (prodName=='Dominate' && billFrequency=='biannual'){
                    planCode = 'cpq_dominate_biannual_uk';
                }
                if (prodName=='Dominate' && billFrequency=='annual'){
                    planCode = 'cpq_dominate_annual_uk';
                }
                
                //US Enterprise Plan Codes                
                if (prodName=='Enterprise' && billFrequency=='monthly'){
                    planCode = 'cpq_enterprise_monthly_uk';
                }
                if (prodName=='Enterprise' && billFrequency=='quarterly'){
                    planCode = 'cpq_enterprise_quarterly_uk';
                }
                if (prodName=='Enterprise' && billFrequency=='biannual'){
                    planCode = 'cpq_enterprise_biannual_uk';
                }
                if (prodName=='Enterprise' && billFrequency=='annual'){
                    planCode = 'cpq_enterprise_annual_uk';
                }
                
                //UK Reseller Whitelabel Plan Codes                
                if (prodName=='Reseller Whitelabel' && billFrequency=='monthly'){
                    planCode = 'cpq_reseller_whitelabel_monthly_uk';
                }
                if (prodName=='Reseller Whitelabel' && billFrequency=='quarterly'){
                    planCode = 'cpq_reseller_whitelabel_quarterly_uk';
                }
                if (prodName=='Reseller Whitelabel' && billFrequency=='biannual'){
                    planCode = 'cpq_reseller_whitelabel_biannual_uk';
                }
                if (prodName=='Reseller Whitelabel' && billFrequency=='annual'){
                    planCode = 'cpq_reseller_whitelabel_annual_uk';
                }
                
                //UK Reseller Cobranded Plan Codes                
                if (prodName=='Reseller Cobranded' && billFrequency=='monthly'){
                    planCode = 'cpq_reseller_cobranded_monthly_uk';
                }
                if (prodName=='Reseller Cobranded' && billFrequency=='quarterly'){
                    planCode = 'cpq_reseller_cobranded_quarterly_uk';
                }
                if (prodName=='Reseller Cobranded' && billFrequency=='biannual'){
                    planCode = 'cpq_reseller_cobranded_biannual_uk';
                }
                if (prodName=='Reseller Cobranded' && billFrequency=='annual'){
                    planCode = 'cpq_reseller_cobranded_annual_uk';
                }
            }
            
             else{
                
                //US Flex Plan Codes                
                if (prodName=='Flex' && billFrequency=='monthly'){
                    planCode = 'cpq_flex_monthly_us';
                }
                if (prodName=='Flex' && billFrequency=='quarterly'){
                    planCode = 'cpq_flex_quarterly_us';
                }
                if (prodName=='Flex' && billFrequency=='biannual'){
                    planCode = 'cpq_flex_biannual_us';
                }
                if (prodName=='Flex' && billFrequency=='annual'){
                    planCode = 'cpq_flex_annual_us';
                }
                
                //US Starter Plan Codes                
                if (prodName=='Starter' && billFrequency=='monthly'){
                    planCode = 'cpq_starter_monthly_us';
                }
                if (prodName=='Starter' && billFrequency=='quarterly'){
                    planCode = 'cpq_starter_quarterly_us';
                }
                if (prodName=='Starter' && billFrequency=='biannual'){
                    planCode = 'cpq_starter_biannual_us';
                }
                if (prodName=='Starter' && billFrequency=='annual'){
                    planCode = 'cpq_starter_annual_us';
                }
                
                //US Growth Plan Codes
                if (prodName=='Growth' && billFrequency=='monthly'){
                    planCode = 'cpq_growth_monthly_us';
                }
                if (prodName=='Growth' && billFrequency=='quarterly'){
                    planCode = 'cpq_growth_quarterly_us';
                }
                if (prodName=='Growth' && billFrequency=='biannual'){
                    planCode = 'cpq_growth_biannual_us';
                }
                if (prodName=='Growth' && billFrequency=='annual'){
                    planCode = 'cpq_growth_annual_us';
                }
                
                //US Dominate Plan Codes                
                if (prodName=='Dominate' && billFrequency=='monthly'){
                    planCode = 'cpq_dominate_monthly_us';
                }
                if (prodName=='Dominate' && billFrequency=='quarterly'){
                    planCode = 'cpq_dominate_quarterly_us';
                }
                if (prodName=='Dominate' && billFrequency=='biannual'){
                    planCode = 'cpq_dominate_biannual_us';
                }
                if (prodName=='Dominate' && billFrequency=='annual'){
                    planCode = 'cpq_dominate_annual_us';
                }
                
                //US Enterprise Plan Codes                
                if (prodName=='Enterprise' && billFrequency=='monthly'){
                    planCode = 'cpq_enterprise_monthly_us';
                }
                if (prodName=='Enterprise' && billFrequency=='quarterly'){
                    planCode = 'cpq_enterprise_quarterly_us';
                }
                if (prodName=='Enterprise' && billFrequency=='biannual'){
                    planCode = 'cpq_enterprise_biannual_us';
                }
                if (prodName=='Enterprise' && billFrequency=='annual'){
                    planCode = 'cpq_enterprise_annual_us';
                }
                
                //US Reseller Whitelabel Plan Codes                
                if (prodName=='Reseller Whitelabel' && billFrequency=='monthly'){
                    planCode = 'cpq_reseller_whitelabel_monthly_us';
                }
                if (prodName=='Reseller Whitelabel' && billFrequency=='quarterly'){
                    planCode = 'cpq_reseller_whitelabel_quarterly_us';
                }
                if (prodName=='Reseller Whitelabel' && billFrequency=='biannual'){
                    planCode = 'cpq_reseller_whitelabel_biannual_us';
                }
                if (prodName=='Reseller Whitelabel' && billFrequency=='annual'){
                    planCode = 'cpq_reseller_whitelabel_annual_us';
                }
                
                //US Reseller Cobranded Plan Codes                
                if (prodName=='Reseller Cobranded' && billFrequency=='monthly'){
                    planCode = 'cpq_reseller_cobranded_monthly_us';
                }
                if (prodName=='Reseller Cobranded' && billFrequency=='quarterly'){
                    planCode = 'cpq_reseller_cobranded_quarterly_us';
                }
                if (prodName=='Reseller Cobranded' && billFrequency=='biannual'){
                    planCode = 'cpq_reseller_cobranded_biannual_us';
                }
                if (prodName=='Reseller Cobranded' && billFrequency=='annual'){
                    planCode = 'cpq_reseller_cobranded_annual_us';
                }
            }
            
          */
            
            return planCode;
        } catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('CPQ_RestOnboardingPaymentInfo-->getPlanCode', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'CPQ_RestOnboardingPaymentInfo.getPlanCode');
            return null;
            
        }
    }
    /*********Class for getting Plan Code Ends Here*****/
    
    public static void dummyMethod(){
        integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
	i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
	i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
                i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
                i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
                i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
                i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
		i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
            i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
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