public class Queueable_SendNPSSurvey implements Queueable,Database.AllowsCallouts {
    LIST<Id> caseIds = new LIST<Id>(); 
    
    public Queueable_SendNPSSurvey(LIST<Id> caseIds) { 
        this.caseIds = caseIds; 
    } 
    Map<String,String> countryTocountryCode = new Map<String,String>();
    public void execute(QueueableContext context) {
        Map<string,NPS_Send_API__c> cusSetting = NPS_Send_API__c.getall();
        Set<String> qbrAccountIds = new Set<String>();
        Set<String> churnAccountIds = new Set<String>();
        String apiStatus = 'Failed';
        string APICallMessage = '';
        List<Case> lstCase = [select id,casenumber,ContactId,ContactEmail,Survey_Type__c,AccountId,Account_Customer_Segment__c,ContactMobile,ContactPhone,Contact.NAME,Case_Reason_dependent__c,Modules__c,SendNPSSurvey__c,Contact.Account.BillingCountry,Account.Birdeye_Entity__c,Check_IN_API_Status_Code__c,Account.Onboard_Rep__r.Name, Account.CC_Rep__r.Name, Account.ACV__c, Account.Current_Contract_End_Date__c, Account.Health_Score_Reporting__c,Account.Months_On_Platform__c,Account_Name__c,Owner.Name, Account.AccountNumber from CASE where id in : caseIds];
        List<Case> lstsentNPSCase = new List<Case>();
        List<Task> lstTask = new List<Task>();
        HttpRequest  objReq;
        HttpResponse objRes;
        String requestBodyJson;
        caseClosurenpsWrapper.RequestWrapper req;
        string surveyType;
        string isFeatureEnabled='False';
        try{
            Map<String,String> BirdeyeEntityToLocationId = new Map<String,String>();
            for(BirdeyeEntityToLocationId__mdt BirdeyeEntityToLocation : [SELECT masterlabel,BideyeEntity__c,LocationID__c FROM BirdeyeEntityToLocationId__mdt]){
                BirdeyeEntityToLocationId.put(BirdeyeEntityToLocation.BideyeEntity__c,BirdeyeEntityToLocation.LocationID__c);
            }
            for(CountryToCountryCode__mdt country : [SELECT masterlabel,Country__c,CountryCode__c FROM CountryToCountryCode__mdt]){
                countryTocountryCode.put(country.Country__c,country.CountryCode__c);
            }
            for(Case objCase : lstCase){
                system.debug('---->>>>'+objCase);
                surveyType=objCase.SendNPSSurvey__c.trim();
                if(objCase.SendNPSSurvey__c<>null &&  (surveyType=='Churn' || ( objCase.Modules__c!=null && objCase.Modules__c=='QBR - Yes'))){
                    if(surveyType=='Autonps' && objcase.AccountId!=null){
                        objcase.SendNPSSurvey__c=null;
                        objcase.Survey_Email_Sent__c=true;
                        lstsentNPSCase.add(objcase);
                        qbrAccountIds.add(objcase.AccountId);
                    }
                    if(surveyType=='Churn' && objcase.AccountId!=null){
                        objcase.SendNPSSurvey__c=null;
                        objcase.Survey_Email_Sent__c=true;
                        lstsentNPSCase.add(objcase);
                        churnAccountIds.add(objcase.AccountId);
                    }
                }
                else if(objCase.SendNPSSurvey__c<>null){
                    surveyType=objCase.SendNPSSurvey__c.trim();
                    If(surveyType=='Onboard' || surveyType=='Autonps'){
                        if(objCase.Account_Customer_Segment__c=='Small Business'){                        
                            isFeatureEnabled = string.valueof(cusSetting.get(surveyType+'SMB#isEnabled').value__c);
                        }
                        else if(objCase.Account_Customer_Segment__c=='Mid Market'){
                            isFeatureEnabled = string.valueof(cusSetting.get(surveyType+'MM#isEnabled').value__c);
                            
                        }
                        else if(objCase.Account_Customer_Segment__c=='Commercial'){
                            isFeatureEnabled = string.valueof(cusSetting.get(surveyType+'COM#isEnabled').value__c);
                            
                        }
                        else if(objCase.Account_Customer_Segment__c=='Enterprise'){
                            isFeatureEnabled = string.valueof(cusSetting.get(surveyType+'ENT#isEnabled').value__c);
                            
                        }
                        else if(objCase.Account_Customer_Segment__c=='Channel'){
                            isFeatureEnabled = string.valueof(cusSetting.get(surveyType+'Channel#isEnabled').value__c);
                            
                        }
                    }
                    else{
                        
                        isFeatureEnabled = string.valueof(cusSetting.get(surveyType+'#isEnabled').value__c);
                    }
                    if(isFeatureEnabled=='True' && (objCase.ContactEmail!=null || objCase.ContactMobile!=null || objCase.ContactPhone!=null)){
                        
                        objReq = new HttpRequest();
                        objRes = new HttpResponse();
                        requestBodyJson = '';            
                        System.debug('name--'+objCase.ContactPhone+' -- email -- '+objCase.ContactEmail);
                        
                        req= new caseClosurenpsWrapper.RequestWrapper();
                        caseClosurenpsWrapper.AdditionalParams addparam=new caseClosurenpsWrapper.AdditionalParams();
                        //CS Surveys Changes
                        addparam.birdeyeEntity = String.isNotBlank(objCase.Account.Birdeye_Entity__c) ?  objCase.Account.Birdeye_Entity__c : '';
                        if(objCase.Contact.name!=null ){
                            req.name=objCase.Contact.name;
                        }
                        
                        if(objCase.ContactMobile!=null || objCase.ContactPhone!=null)
                        {         
                            if(objCase.ContactMobile!=null){
                                //Give preference to Mobile
                                req.phone=objCase.ContactMobile.remove('(').remove(')').remove('-').deleteWhitespace();
                            }
                            else if(objCase.ContactPhone!=null ) {
                                //Give preference to Phone
                                req.phone=objCase.ContactPhone.remove('(').remove(')').remove('-').deleteWhitespace();
                            }
                        }
                        else {
                            req.phone='';
                        }

                        if(String.isNotBlank(objCase.Contact.Account.BillingCountry)){
                            req.location = new caseClosurenpsWrapper.Location();
                            req.location.countryCode = countryTocountryCode.containsKey(objCase.Contact.Account.BillingCountry) ? 
                                                       countryTocountryCode.get(objCase.Contact.Account.BillingCountry) : '';
                        }
                        
                        //Use Email template id
                        if(objCase.ContactEmail<>null)
                        {
                            req.emailId=objCase.ContactEmail;
                        }
                        System.debug('Survey value=='+surveyType);          
                        if(surveyType!=null)
                        {
                            if(surveyType=='Onboard' || surveyType=='Autonps'){
                                if(objCase.Account_Customer_Segment__c=='Small Business'){
                                    addparam.surveyType=cusSetting.get(surveyType+'SMB#Tag').value__c;
                                }
                                else if(objCase.Account_Customer_Segment__c=='Mid Market' ){
                                    addparam.surveyType = string.valueof(cusSetting.get(surveyType+'MM#Tag').value__c);
                                    
                                }
                                else if(objCase.Account_Customer_Segment__c=='Commercial'){
                                    addparam.surveyType = string.valueof(cusSetting.get(surveyType+'COM#Tag').value__c);
                                    
                                }
                                else if( objCase.Account_Customer_Segment__c=='Enterprise'){
                                    addparam.surveyType = string.valueof(cusSetting.get(surveyType+'ENT#Tag').value__c);
                                    
                                }
                                else if(objCase.Account_Customer_Segment__c=='Channel'){
                                    addparam.surveyType = string.valueof(cusSetting.get(surveyType+'Channel#Tag').value__c);
                                    
                                }
                            }
                            else{
                                addparam.surveyType=cusSetting.get(surveyType+'#Tag').value__c;
                            }
                        }
                        addparam.onboardRep = objCase.Account.Onboard_Rep__r.Name != null ? objCase.Account.Onboard_Rep__r.Name : '';
                        addparam.csmRep = objCase.Account.CC_Rep__r.Name != null ? objCase.Account.CC_Rep__r.Name : '';
                        addparam.customerSegment = objCase.Account_Customer_Segment__c != null ? objCase.Account_Customer_Segment__c : '';
                        addparam.acv = objCase.Account.ACV__c != null ? objCase.Account.ACV__c : 0;                            
                        addparam.contractEndDate = objCase.Account.Current_Contract_End_Date__c != null ? String.valueOf(objCase.Account.Current_Contract_End_Date__c) : '';
                        addparam.adoptionScore = objCase.Account.Health_Score_Reporting__c != null ? objCase.Account.Health_Score_Reporting__c : 0;
                        addparam.accountId=objCase.AccountId;
                        addparam.Id=objCase.id;
                        req.additionalParams=addparam;
                        system.debug('surveyType---->'+surveyType);
                        
                        
                        System.debug('---requestBodyJson--- '+ JSON.serialize(req));
                        string endPoint=cusSetting.get('endPoint').value__c+'bid='+BirdeyeEntityToLocationId.get(objCase.Account.Birdeye_Entity__c)+'&api_key='+cusSetting.get('api_key=').value__c;
                        if(surveyType=='Autonps'){
                            endPoint=cusSetting.get('endPoint#').value__c+'bid='+BirdeyeEntityToLocationId.get(objCase.Account.Birdeye_Entity__c)+'&api_key='+cusSetting.get('api_key#').value__c;
                        }
                        /*objReq.setEndPoint(endPoint);
                        objReq.setMethod('POST');
                        objReq.setHeader('Content-Type', 'application/json');
                        objReq.setHeader('Accept','application/json');
                        // Get custom setting configuration            
                        //   Case_checkin_config__c checkinconfig = caseCheckinConfig();
                        
                        objReq.setTimeout(120000);
                        
                        //   if(checkinconfig.Api_timeout__c != null)
                        //    objReq.setTimeout((Integer)checkinconfig.Api_timeout__c);
                        
                        requestBodyJson=JSON.serialize(req);
                        system.debug('requestBodyJson---->'+req+'----'+requestBodyJson);
                        objReq.setBody(requestBodyJson);*/
                        
                        // objCase.Account.Birdeye_Entity__c
                        requestBodyJson=JSON.serialize(req);
                        objReq = UtilityClass.createRequest('POST', endPoint, objCase.Account.AccountNumber, 120000, requestBodyJson, null);
                        
                        String response;
                        try{
                            objRes = new Http().send(objReq); 
                        }catch(Exception ex){
                            lstTask.add(new task(
                                Subject = ('Case: '+objcase.casenumber+' | Survey API Check-In '+apiStatus+' - '+datetime.now().format('dd/MM/yyyy') ),
                                Description =('Exception Ocuured while survey Send ::'+ex.getmessage()),
                                WhatId = objcase.Id
                            ));   
                            batchProcessUtil.sendErrorNotificationEmail ('Exception sendSurveyNPS(Case Trigger) > CaseTriggerHandler.sendSurveyNPS\n'+objCase.CaseNumber+'\n'+objCase.id+'\n',APICallMessage );
                            Log.get().add(ex, 'Queueable_SendNPSSurvey.execute');
                        }
                        if(objRes.getBody()!=null){
                            response = objRes.getBody();
                            System.debug('## Resp---' + response);
                            System.debug('Resp---' + response);
                            System.debug('Status Code---'+objRes.getStatusCode());
                            objcase.Check_IN_API_Status_Code__c = String.valueOf(objRes.getStatusCode());
                            if(objRes.getStatusCode()==200){     
                                apiStatus = 'Success';
                                objcase.SendNPSSurvey__c=null;
                                objcase.Survey_Email_Sent__c=true;
                                lstsentNPSCase.add(objcase); 
                            //    Log.get().add('Request : '+objReq + '\n' +'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody(), 'Queueable_SendNPSSurvey.execute', objcase.Id);
                                Log.get().add('Request : '+objReq + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody(), 'Queueable_SendNPSSurvey.execute', objcase.Id);
                            }else{
                                Map<String, Object> reponseData = (Map<String, Object>)JSON.deserializeUntyped(response);
                                APICallMessage = 'Checked In Failed: \n';
                                if(reponseData.containsKey('message')){
                                    APICallMessage += String.valueOf( reponseData.get('message') );
                                    objcase.SendNPSSurvey__c=surveyType+'#Failed'+'#'+String.valueOf( reponseData.get('message'));
                                }
                                
                                lstsentNPSCase.add(objcase);
                                
                                batchProcessUtil.sendErrorNotificationEmail ('sendSurveyNPS(Case Trigger) > CaseTriggerHandler.sendSurveyNPS\n'+objCase.CaseNumber+'\n'+objCase.id+'\n',APICallMessage );
                            //    Log.get().add('Request : '+objReq + '\n' +'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody()+'\n'+'Message : '+APICallMessage, 'Queueable_SendNPSSurvey.execute', objcase.Id);
                                Log.get().add('Request : '+objReq + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+objRes.getStatusCode()+'\n'+'Response body : '+objRes.getBody()+'\n'+'Message : '+APICallMessage, 'Queueable_SendNPSSurvey.execute', objcase.Id);
                            }                   
                            
                            lstTask.add(new task(
                                Subject = ('Case: '+objcase.casenumber+' | Survey API Check-In '+apiStatus+' - '+datetime.now().format('dd/MM/yyyy') ),
                                Description = (apiStatus+'\n\n Endpoint: \n'+ endPoint +'\n\n Request: \n '+ requestBodyJson +' \n\n Response: \n '+response+'\n\n Status:\n'+objRes.getStatusCode()),
                                WhatId = objcase.Id
                            ));
                        }   
                    }
                } 
                
            }
            System.debug('qbrAccountIds --> '+qbrAccountIds);
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('sendSurveyNPS(Case Trigger) > CaseTriggerHandler.sendSurveyNPS\n',ex.getmessage()+'\n'+ex.getStackTraceString());  
            Log.get().add(ex, 'Queueable_SendNPSSurvey.execute');
            System.debug('Message --> '+ex.getMessage()+'Stack_trace --> '+ex.getStackTraceString());
        }
        //write insert and update statement
        if(lstTask.size()>0){
            Database.SaveResult[] srList = Database.insert(lstTask,False); 
            // Iterate through each returned result
            for (Database.SaveResult sr : srList) {
                if (sr.isSuccess()) {
                }
                else {
                    for(Database.Error err : sr.getErrors()) {
                        batchProcessUtil.sendErrorNotificationEmail ('Task Insert sendSurveyNPS(Case Trigger) > CaseTriggerHandler.sendSurveyNPS\n',+err.getmessage()+'\n'+err.getStatusCode()+'\n'+err.getFields()); 
                        Log.get().add('Task Insert error'+err.getmessage()+'\n'+err.getStatusCode()+'\n'+err.getFields(), 'Queueable_SendNPSSurvey.execute', sr.getId());
                    }
                }
            }
        }
        
        if(lstsentNPSCase.size()>0){ 
            Database.SaveResult[] srList =Database.update(lstsentNPSCase,False); 
            for (Database.SaveResult sr : srList) {
                if (sr.isSuccess()) {
                }
                else {
                    // Operation failed, so get all errors                
                    for(Database.Error err : sr.getErrors()) {
                        batchProcessUtil.sendErrorNotificationEmail ('Trigger Case update Error sendSurveyNPS(Case Trigger) > CaseTriggerHandler.sendSurveyNPS\n',sr.getId()+'\n'+err.getmessage()+'\n'+err.getStatusCode()+'\n'+err.getFields()); 
                        Log.get().add('Case update Error'+err.getmessage()+'\n'+err.getStatusCode()+'\n'+err.getFields(), 'Queueable_SendNPSSurvey.execute', sr.getId());
                    }
                }
            }
        } 
        if(qbrAccountIds.size()>0){
            //LIST<Account> listAccount = new LIST<Account>([SELECT Id,(SELECT Id from Contacts) FROM Account where Id=:qbrAccountIds ]);
            LIST<Contact> listContact = new LIST<Contact>([SELECT Id,Email,AccountId FROM Contact where AccountId=:qbrAccountIds AND Account.parentId=null AND NPS_Survey_Disabled__c=false and HasOptedOutOfEmail=false]);
            LIST<NPS_Survey_Request__c> listSurveyReq = new LIST<NPS_Survey_Request__c>();
            System.debug('listContact --> '+listContact);
            for(Contact Con : listContact){
                if(con.Email!=null && !con.Email.contains('@birdeye')){
                    NPS_Survey_Request__c npsObj=new NPS_Survey_Request__c();
                    npsObj.Account__c=Con.AccountId;
                    npsObj.Contact__c=Con.id;
                    npsObj.Survey_Frequency__c='';
                    listSurveyReq.add(npsObj);
                }
            }
            System.debug('listSurveyReq --> '+listSurveyReq);
            if(listSurveyReq.size()>0){
                insert listSurveyReq;
                Database.executeBatch(new Batch_QBRSendSurvey(listSurveyReq, 'Autonps'),1);
            }
        }
        if(churnAccountIds.size()>0){
            //LIST<Account> listAccount = new LIST<Account>([SELECT Id,(SELECT Id from Contacts) FROM Account where Id=:qbrAccountIds ]);
            LIST<Contact> listContact = new LIST<Contact>([SELECT Id,Email,AccountId FROM Contact where AccountId=:churnAccountIds AND Account.parentId=null AND NPS_Survey_Disabled__c=false and HasOptedOutOfEmail=false]);
            LIST<NPS_Survey_Request__c> listSurveyReq = new LIST<NPS_Survey_Request__c>();
            for(Contact Con : listContact){
                if(con.Email!=null && !con.Email.contains('@birdeye')){
                    NPS_Survey_Request__c npsObj=new NPS_Survey_Request__c();
                    npsObj.Account__c=Con.AccountId;
                    npsObj.Contact__c=Con.id;
                    npsObj.Survey_Frequency__c='';
                    listSurveyReq.add(npsObj);
                }
            }
            if(listSurveyReq.size()>0){
                insert listSurveyReq;
                Database.executeBatch(new Batch_QBRSendSurvey(listSurveyReq, 'Churn'),1);
            }
        }
        Log.get().publish();
    }
}