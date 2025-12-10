global class Batch_SendSurveyFailed implements Database.Batchable<sObject>, Database.Stateful,Database.AllowsCallouts {
    
    
    global List<String> exception_List = new List<String>();
    global Integer Failed_Retrial_Count_Limit  = Integer.valueof(Label.Failed_Retrial_Count_Limit);
    global Database.QueryLocator start(Database.BatchableContext BC) {
        String query = 'select id,AccountId,Failed_Retrial_Count__c,casenumber,ContactEmail,ContactMobile,ContactPhone,Contact.NAME,Case_Reason_dependent__c,Modules__c,SendNPSSurvey__c,Account_Customer_Segment__c,Contact.Account.BillingCountry,Account.Birdeye_Entity__c,Account.Onboard_Rep__r.Name, Account.CC_Rep__r.Name, Account.ACV__c, Account.Current_Contract_End_Date__c, Account.Health_Score_Reporting__c, Account.AccountNumber from CASE WHERE  SendNPSSurvey__c like \'%Failed%\' AND (NOT ContactEmail like \'%birdeye.com%\')'; 
        query = query+ 'AND (Failed_Retrial_Count__c = null OR Failed_Retrial_Count__c < '+Failed_Retrial_Count_Limit+')';
        system.debug( 'query-->'+query );
        
        return Database.getQueryLocator( query );
    }
    
    global void execute(Database.BatchableContext BC, List<Case> CaseList) {
        System.debug('--caseIds--'+CaseList.size());
        Map<string,NPS_Send_API__c> cusSetting = NPS_Send_API__c.getall();
        Map<String,String> countryTocountryCode = new Map<String,String>();
        Map<String,String> BirdeyeEntityToLocationId = new Map<String,String>();
        string APICallMessage = '';
        
        List<Case> lstsentNPSCase = new List<Case>();
        List<Task> lstTask = new List<Task>();
        HttpRequest  objReq;
        HttpResponse objRes;
        String requestBodyJson;
        caseClosurenpsWrapper.RequestWrapper req;
        string surveyType;
        string errorType;
        boolean isIncludePhone=true;
        string isFeatureEnabled='False';
        try{ 
            for(CountryToCountryCode__mdt country : [SELECT masterlabel,Country__c,CountryCode__c FROM CountryToCountryCode__mdt]){
                countryTocountryCode.put(country.Country__c,country.CountryCode__c);
            }
            for(BirdeyeEntityToLocationId__mdt BirdeyeEntityToLocation : [SELECT masterlabel,BideyeEntity__c,LocationID__c FROM BirdeyeEntityToLocationId__mdt]){
                BirdeyeEntityToLocationId.put(BirdeyeEntityToLocation.BideyeEntity__c,BirdeyeEntityToLocation.LocationID__c);
            }
            
            for(Case objCase:CaseList){
                 
                if(objCase.SendNPSSurvey__c.split('#').size()>1 && objCase.SendNPSSurvey__c.split('#')[0] !=null){
                surveyType=objCase.SendNPSSurvey__c.split('#')[0].trim();
                }
                if(objCase.SendNPSSurvey__c.split('#').size()>2 && objCase.SendNPSSurvey__c.split('#')[2] !=null){
                 errorType= objCase.SendNPSSurvey__c.split('#')[2].trim();
                }
                
                if(errorType!=null && ( errorType.contains(Label.Response_Error_Mesage2_NPS_survey) || errorType.contains(Label.Response_Error_Mesage1_NPS_survey)) ){
                    isIncludePhone=false;
                }                
                
                 If(surveyType=='Onboard'){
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
                    String apiStatus = 'Failed';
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
                    
                    if((objCase.ContactMobile!=null || objCase.ContactPhone!=null) && isIncludePhone )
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
                    //Use Email template id
                    if(objCase.ContactEmail<>null)
                    {
                        req.emailId=objCase.ContactEmail;
                    }            
                    if(String.isNotBlank(objCase.Contact.Account.BillingCountry)){
                        req.location = new caseClosurenpsWrapper.Location();
                        req.location.countryCode = countryTocountryCode.containsKey(objCase.Contact.Account.BillingCountry) ? 
                                                   countryTocountryCode.get(objCase.Contact.Account.BillingCountry) : '';
                    }
                    //string surveyType=objCase.SendNPSSurvey__c.trim();
                    system.debug('surveyType---->'+surveyType);
                     if(surveyType!=null)
                     {
                      if(surveyType=='Onboard'){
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
                    System.debug('---requestBodyJson--- '+ JSON.serialize(req));
                    string endPoint=cusSetting.get('endPoint').value__c+'bid='+BirdeyeEntityToLocationId.get(objCase.Account.Birdeye_Entity__c)+'&api_key='+cusSetting.get('api_key=').value__c;
                    /*objReq.setEndPoint(endPoint);
                    objReq.setMethod('POST');
                    objReq.setHeader('Content-Type', 'application/json');
                    objReq.setHeader('Accept','application/json');
                    objReq.settimeout(60000);
                    
                    requestBodyJson=JSON.serialize(req);
                    system.debug('requestBodyJson---->'+req+'----'+requestBodyJson);
                    objReq.setBody(requestBodyJson);*/
                    
                    requestBodyJson=JSON.serialize(req);
                    objReq = UtilityClass.createRequest('POST', endPoint, objCase.Account.AccountNumber, 60000, requestBodyJson, null);
                    Integer status = null;
                    String response;
                    if(!Test.isRunningTest()){
                    objRes = new Http().send(objReq); 
                    
                    response = objRes.getBody();
                    status = objRes.getStatusCode();
                    }
                    else{
                    status = 200;
                    response = '{ \"customerId\": \"50841179\", \"checkinUrl\" : null }';
                    }
                    System.debug('## Resp---' + response);
                    Map<String, Object> reponseData = (Map<String, Object>)JSON.deserializeUntyped(response);
                    System.debug('Resp---' + response);
                    System.debug('Status Code---'+objRes.getStatusCode());
                    objcase.Check_IN_API_Status_Code__c = String.valueOf(status);
                    if(status==200){     
                        apiStatus = 'Success';
                        objcase.SendNPSSurvey__c=null;
                        objcase.Survey_Email_Sent__c=true;
                        lstsentNPSCase.add(objcase);
                        
                    //    Log.get().add('Request : '+objReq+'\n'+'Status code : '+status+'\n'+'Response body : '+response, 'Batch_SendSurveyFailed.execute', objCase.Id);
                        Log.get().add('Request : '+objReq+'\n'+'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response, 'Batch_SendSurveyFailed.execute', objCase.Id);
                    }else{
                        If(objCase.Failed_Retrial_Count__c == null || objCase.Failed_Retrial_Count__c == 0) objCase.Failed_Retrial_Count__c = 1;
                        else if(objCase.Failed_Retrial_Count__c < Failed_Retrial_Count_Limit){
                            objCase.Failed_Retrial_Count__c = objCase.Failed_Retrial_Count__c + 1;
                        }
                        lstsentNPSCase.add(objcase);
                        APICallMessage = 'Checked In Failed: \n';
                        if(reponseData.containsKey('message')){
                            APICallMessage += String.valueOf( reponseData.get('message') );
                        }
                        exception_List.add('Batch_SendSurveyFailed>'+objCase.casenumber+'> '+APICallMessage );
                    //    Log.get().add('Request : '+objReq+'\n'+'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message :'+ APICallMessage, 'Batch_SendSurveyFailed.execute', objCase.Id);
                        Log.get().add('Request : '+objReq+'\n'+'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message :'+ APICallMessage, 'Batch_SendSurveyFailed.execute', objCase.Id);
                    }
                    
                    lstTask.add(new task(
                        Subject = ('Case: '+objcase.casenumber+' | Survey API Check-In '+apiStatus+' - '+datetime.now().format('dd/MM/yyyy') ),
                        Description = (apiStatus+'\n\n Endpoint: \n'+ endPoint +'\n\n Request: \n '+ requestBodyJson +' \n\n Response: \n '+response+'\n\n Status:\n'+objRes.getStatusCode()),
                        WhatId = objcase.Id
                    ));   
                }
            }
            if(lstTask.size()>0){
                
                insert lstTask;
                update lstsentNPSCase;                
            }
            Log.get().publish();
            
        }catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_SendSurveyFailed.execute');
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
        batchProcessUtil.sendErrorNotificationEmail ('failSafeUpdateNPS Batch', String.join(exception_List,'\n'));
    }
    
}