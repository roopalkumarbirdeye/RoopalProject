/*
@Name:Om Shankar
@Change:New
@Created Date:- 19/07/2022
@ as part of BIRDEYE-87162

@Description :Class to Retrial failed auto nps surveys
*/
global class Batch_RetrialAutoNPSSurveys implements Database.Batchable<sObject>, Database.Stateful,Database.AllowsCallouts {
    
    
    public String query; 
    public String taskSubQuery{get;set;}
    global List<String> exception_List = new List<String>();
    global Integer Failed_Retrial_Count_Limit;
    global Batch_RetrialAutoNPSSurveys(){
        initQueryCreate();
        
    }
    public void initQueryCreate(){
        Failed_Retrial_Count_Limit  = Integer.valueof(Label.Failed_Retrial_Count_Limit);
        taskSubQuery='(Select id,Subject,Description,WhatId,OwnerId from TASKS WHERE ';
        taskSubQuery=BatchProcessUtil.initQuery(taskSubQuery,'RTask','SubQuery')+')';
        system.debug('query inside Task SubQuery->'+taskSubQuery );
        query='select id,Name,Account__c,Failed_Retrial_Count__c,Account__r.Account_Status__c,Account__r.Segment__c,Account__r.Onboard_Implemented_O__c,Account__r.Customer_Segment__c,Account__r.Next_NPS_Survey_Date__c,Contact__r.id,Contact__r.name,Contact__r.Notes__c,Contact__r.Email,Contact__r.NPS_Survey_Disabled__c,Contact__r.HasOptedOutOfEmail,Contact__r.MobilePhone,Contact__r.Phone,Account__r.Onboard_Rep__r.Name, Account__r.CC_Rep__r.Name, Account__r.ACV__c, Account__r.Current_Contract_End_Date__c,Account__r.Birdeye_Entity__c, Account__r.Health_Score_Reporting__c, Account__r.AccountNumber,  '+taskSubQuery + '  FROM NPS_Survey_Request__c WHERE ' ;
        query= BatchProcessUtil.initQuery(query,'RANPS','query');
        query = query+ ' and (Failed_Retrial_Count__c = null OR Failed_Retrial_Count__c <'+Failed_Retrial_Count_Limit+')';
        system.debug('query inside initQueryCreate Final->'+query ); 
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator( query );
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        System.debug('--scope--'+scope.size());
        string isSurveyFailed;
        boolean isIncludePhone=true;
        List<Task> lstTask= new List<Task>();
        List<NPS_Survey_Request__c> lstNpsObj = new List<NPS_Survey_Request__c>();
        Map<string,NPS_Send_API__c> cusSetting = NPS_Send_API__c.getall();
        string APICallMessage = '';
        boolean isEmailSent=false;
        boolean isSmsSent=false;
        HttpRequest  objReq;
        HttpResponse objRes;
        String requestBodyJson;
        caseClosurenpsWrapper.RequestWrapper req;
        string isFeatureEnabled='False';
        Map<String,String> BirdeyeEntityToLocationId = new Map<String,String>();
        for(BirdeyeEntityToLocationId__mdt BirdeyeEntityToLocation : [SELECT masterlabel,BideyeEntity__c,LocationID__c FROM BirdeyeEntityToLocationId__mdt]){
            BirdeyeEntityToLocationId.put(BirdeyeEntityToLocation.BideyeEntity__c,BirdeyeEntityToLocation.LocationID__c);
        }    
        try{ 
            
            for(sObject obj:scope){
                NPS_Survey_Request__c objNpsSurvey= (NPS_Survey_Request__c)obj;
                if(objNpsSurvey.Account__r.Customer_Segment__c!='Channel'|| (objNpsSurvey.Account__r.Customer_Segment__c=='Channel' && objNpsSurvey.Contact__r.Notes__c!=null && objNpsSurvey.Contact__r.Notes__c.containsIgnoreCase('CSM Contact'))){                           
                    if('True'==string.valueof(cusSetting.get('isEnabled#').value__c) && (objNpsSurvey.Contact__r.Email!=null || objNpsSurvey.Contact__r.MobilePhone!=null || objNpsSurvey.Contact__r.Phone!=null)){
                        String apiStatus = 'Failed';
                        objReq = new HttpRequest();
                        objRes = new HttpResponse();
                        requestBodyJson = '';            
                        System.debug('name--'+objNpsSurvey.Contact__r.Name+' -- email -- '+objNpsSurvey.Contact__r.Email);
                        req= new caseClosurenpsWrapper.RequestWrapper();
                        caseClosurenpsWrapper.AdditionalParams addparam=new caseClosurenpsWrapper.AdditionalParams();
                        addparam.birdeyeEntity = String.isNotBlank(objNpsSurvey.Account__r.Birdeye_Entity__c) ?  objNpsSurvey.Account__r.Birdeye_Entity__c : '';

                        if(objNpsSurvey.Contact__r.name!=null ){
                            req.name=objNpsSurvey.Contact__r.name;
                        }
                        if(objNpsSurvey.Tasks!=null && !objNpsSurvey.Tasks.isEmpty()  ){
                            Task tObj=objNpsSurvey.Tasks[0];
                            if(tObj!=null && tObj.Description!=null && (tObj.Description.contains(Label.Response_Error_Mesage2_NPS_survey) || tObj.Description.contains(Label.Response_Error_Mesage1_NPS_survey))){
                                isIncludePhone=false;
                            }
                            
                        }
                        if((objNpsSurvey.Contact__r.MobilePhone!=null || objNpsSurvey.Contact__r.Phone!=null) && isIncludePhone )
                        {         
                            if(objNpsSurvey.Contact__r.MobilePhone!=null){
                                //Give preference to Mobile
                                req.phone=objNpsSurvey.Contact__r.MobilePhone.remove('(').remove(')').remove('-').deleteWhitespace();
                                isSmsSent=true;
                            }
                            else if(objNpsSurvey.Contact__r.Phone!=null ) {
                                //Give preference to Phone
                                req.phone=objNpsSurvey.Contact__r.Phone.remove('(').remove(')').remove('-').deleteWhitespace();
                                isSmsSent=true;
                            }
                        }
                        else {
                            req.phone='';
                        }
                        //Use Email template id
                        if(objNpsSurvey.Contact__r.Email<>null)
                        {
                            req.emailId=objNpsSurvey.Contact__r.Email;
                            isEmailSent=true;
                        }
                        if(objNpsSurvey.Account__r.Customer_Segment__c=='Small Business'){
                            
                            addparam.surveyType=cusSetting.get('AutonpsSMB#Tag').value__c;                    
                            
                        }
                        else if(objNpsSurvey.Account__r.Customer_Segment__c=='Mid Market' || objNpsSurvey.Account__r.Customer_Segment__c=='Commercial' || objNpsSurvey.Account__r.Customer_Segment__c=='Enterprise'){
                            addparam.surveyType=cusSetting.get('AutonpsMMENT#Tag').value__c;                    
                            
                        }
                        else if(objNpsSurvey.Account__r.Customer_Segment__c=='Channel'){
                            addparam.surveyType=cusSetting.get('AutonpsChannel#Tag').value__c;                    
                        }
                        addparam.onboardRep = objNpsSurvey.Account__r.Onboard_Rep__r.Name != null ? objNpsSurvey.Account__r.Onboard_Rep__r.Name : '';
                        addparam.csmRep = objNpsSurvey.Account__r.CC_Rep__r.Name != null ? objNpsSurvey.Account__r.CC_Rep__r.Name : '';
                        addparam.customerSegment = objNpsSurvey.Account__r.Customer_Segment__c != null ? objNpsSurvey.Account__r.Customer_Segment__c : '';
                        addparam.acv = objNpsSurvey.Account__r.ACV__c != null ? objNpsSurvey.Account__r.ACV__c : 0;                            
                        addparam.contractEndDate = objNpsSurvey.Account__r.Current_Contract_End_Date__c != null ? String.valueOf(objNpsSurvey.Account__r.Current_Contract_End_Date__c) : '';
                        addparam.adoptionScore = objNpsSurvey.Account__r.Health_Score_Reporting__c != null ? objNpsSurvey.Account__r.Health_Score_Reporting__c : 0;
                        addparam.accountId=objNpsSurvey.Account__c;
                        addparam.Id=objNpsSurvey.id;
                        req.additionalParams=addparam;
                        
                        System.debug('---requestBodyJson--- '+ JSON.serialize(req));
                        string endPoint=cusSetting.get('endPoint#').value__c+'bid='+BirdeyeEntityToLocationId.get(objNpsSurvey.Account__r.Birdeye_Entity__c)+'&api_key='+cusSetting.get('api_key#').value__c;
                        /*objReq.setEndPoint(endPoint);
                        objReq.setMethod('POST');
                        objReq.setHeader('Content-Type', 'application/json');
                        objReq.setHeader('Accept','application/json');
                        requestBodyJson=JSON.serialize(req);
                        system.debug('requestBodyJson---->'+req+'----'+requestBodyJson);
                        objReq.setBody(requestBodyJson);*/
                        
                        requestBodyJson=JSON.serialize(req);
                        objReq = UtilityClass.createRequest('POST', endPoint, objNpsSurvey.Account__r.AccountNumber, null, requestBodyJson, null);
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
                        objNpsSurvey.Check_IN_API_Status_Code__c = String.valueOf(status);
                        if(status==200){   
                            
                            apiStatus = 'Success';
                            //Need to write update on Nps request object
                            objNpsSurvey.Survey_Status__c='Sent';
                            objNpsSurvey.Survey_Send_Date_Time__c=system.now();
                            if(isEmailSent)
                                objNpsSurvey.Email_Status__c='Sent';
                            if(isSmsSent)   
                                objNpsSurvey.SMS_Status__c='Sent';
                            lstNpsObj.add(objNpsSurvey);
                            
                        //    Log.get().add('Request : '+objReq+'\n'+'Status code : '+status+'\n'+'Response body : '+response, 'Batch_RetrialAutoNPSSurveys.execute', obj.Id);
                            Log.get().add('Request : '+objReq+'\n'+'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response, 'Batch_RetrialAutoNPSSurveys.execute', obj.Id);
                        
                        }else{
                            If(objNpsSurvey.Failed_Retrial_Count__c == null || objNpsSurvey.Failed_Retrial_Count__c == 0) objNpsSurvey.Failed_Retrial_Count__c = 1;
                            else if(objNpsSurvey.Failed_Retrial_Count__c < Failed_Retrial_Count_Limit){
                                objNpsSurvey.Failed_Retrial_Count__c = objNpsSurvey.Failed_Retrial_Count__c + 1;
                            }
                            APICallMessage = 'Checked In Failed: \n';
                            objNpsSurvey.Survey_Status__c='Failed';
                            lstNpsObj.add(objNpsSurvey);
                            if(reponseData.containsKey('message')){
                                APICallMessage += String.valueOf( reponseData.get('message') );
                            }
                            exception_List.add('Batch_RetrialAutoNPSSurveys '+'\n'+APICallMessage);
                        //    Log.get().add('Request : '+objReq+'\n'+'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message :'+ APICallMessage, 'Batch_RetrialAutoNPSSurveys.execute', obj.Id);
                            Log.get().add('Request : '+objReq+'\n'+'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message :'+ APICallMessage, 'Batch_RetrialAutoNPSSurveys.execute', obj.Id);
                        }                   
                        
                        lstTask.add(new task(
                            Subject = ('NPS Survey Request: '+objNpsSurvey.Name+' | NPS  Automated API Check-In '+apiStatus+' - '+datetime.now().format('dd/MM/yyyy') ),
                            Description = (apiStatus+'\n\n Endpoint: \n'+ endPoint +'\n\n Request: \n '+ requestBodyJson +' \n\n Response: \n '+response+'\n\n Status:\n'+objRes.getStatusCode()),
                            WhatId = objNpsSurvey.Id
                        ));   
                    }
                }
            }
            
            if(!lstTask.isEmpty()){
                Database.insert(lstTask,false);
            }
            if(!lstNpsObj.isEmpty() ){
                Database.update(lstNpsObj,false) ; 
            }
            Log.get().publish();
        }catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_RetrialAutoNPSSurveys.execute');
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
        // execute any post-processing operations
        if(!exception_List.isempty()){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_RetrialAutoNPSSurveys ', String.join(exception_List,'\n'));
        }
    }
}