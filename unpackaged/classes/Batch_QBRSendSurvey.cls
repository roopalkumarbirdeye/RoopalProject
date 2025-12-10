global class Batch_QBRSendSurvey implements Database.Batchable<sObject>, Database.Stateful,Database.AllowsCallouts {
    Set<Id> ids = new Set<Id>();
    Map<string,NPS_Send_API__c> cusSetting = NPS_Send_API__c.getall();
    public string surveyType='';
    global List<String> exception_List = new List<String>();
    global Batch_QBRSendSurvey(LIST<NPS_Survey_Request__c> npsRequests, String surveyType){
        this.surveyType =surveyType;
        for(NPS_Survey_Request__c nps : npsRequests ){
            ids.add(nps.id);
        }
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        //system.debug('Inside QueryLocator->'+query );
        return Database.getQueryLocator( 'SELECT Id,Account__c,Account__r.Customer_Segment__c,Contact__r.Name, Contact__r.Email,Contact__r.Phone,Contact__r.MobilePhone,Account__r.Birdeye_Entity__c,Account__r.Onboard_Rep__r.Name, Account__r.CC_Rep__r.Name, Account__r.ACV__c, Account__r.Current_Contract_End_Date__c, Account__r.Health_Score_Reporting__c,Account__r.Months_On_Platform__c,Account__r.Name,Account__r.Owner.Name, Account__r.AccountNumber FROM NPS_Survey_Request__c WHERE Id=:ids' );
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        try{
            HttpRequest  objReq;
            HttpResponse objRes;
            String requestBodyJson;
            boolean isEmailSent=false;
            boolean isSmsSent=false;
            List<NPS_Survey_Request__c> lstNpsObj = new List<NPS_Survey_Request__c>();
            caseClosurenpsWrapper.RequestWrapper req;
            Map<String,String> BirdeyeEntityToLocationId = new Map<String,String>();
            for(BirdeyeEntityToLocationId__mdt BirdeyeEntityToLocation : [SELECT masterlabel,BideyeEntity__c,LocationID__c FROM BirdeyeEntityToLocationId__mdt]){
                BirdeyeEntityToLocationId.put(BirdeyeEntityToLocation.BideyeEntity__c,BirdeyeEntityToLocation.LocationID__c);
            }
            for(sObject obj:scope){
                NPS_Survey_Request__c objNpsSurvey= (NPS_Survey_Request__c)obj;
                String apiStatus = 'Failed';
                string APICallMessage = '';               
                objReq = new HttpRequest();
                objRes = new HttpResponse();
                requestBodyJson = ''; 
                req= new caseClosurenpsWrapper.RequestWrapper();
                caseClosurenpsWrapper.AdditionalParams addparam=new caseClosurenpsWrapper.AdditionalParams();
                addparam.birdeyeEntity = String.isNotBlank(objNpsSurvey.Account__r.Birdeye_Entity__c) ?  objNpsSurvey.Account__r.Birdeye_Entity__c : '';
                if(objNpsSurvey.Contact__r.name!=null ){
                    req.name=objNpsSurvey.Contact__r.name;
                }
                if(objNpsSurvey.Contact__r.MobilePhone!=null || objNpsSurvey.Contact__r.Phone!=null)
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
                
                if(objNpsSurvey.Contact__r.Email<>null)
                {
                    req.emailId=objNpsSurvey.Contact__r.Email;
                    isEmailSent=true;
                }
                
                if(surveyType!=null){
                    if(surveyType=='Autonps' || surveyType=='Churn'){
                        if(objNpsSurvey.Account__r.Customer_Segment__c=='Small Business'){
                            addparam.surveyType=cusSetting.get(surveyType+'SMB#Tag').value__c;
                        }
                        else if(objNpsSurvey.Account__r.Customer_Segment__c=='Mid Market' ){
                            addparam.surveyType = string.valueof(cusSetting.get(surveyType+'MM#Tag').value__c);
                            
                        }
                        else if(objNpsSurvey.Account__r.Customer_Segment__c=='Commercial'){
                            addparam.surveyType = string.valueof(cusSetting.get(surveyType+'COM#Tag').value__c);
                            
                        }
                        else if( objNpsSurvey.Account__r.Customer_Segment__c=='Enterprise'){
                            addparam.surveyType = string.valueof(cusSetting.get(surveyType+'ENT#Tag').value__c);
                            
                        }
                        else if(objNpsSurvey.Account__r.Customer_Segment__c=='Channel'){
                            addparam.surveyType = string.valueof(cusSetting.get(surveyType+'Channel#Tag').value__c);
                            
                        }
                    }else{
                        addparam.surveyType=cusSetting.get(surveyType+'#Tag').value__c;
                    }
                }
                addparam.onboardRep = objNpsSurvey.Account__r.Onboard_Rep__r.Name != null ? objNpsSurvey.Account__r.Onboard_Rep__r.Name : '';
                addparam.csmRep = objNpsSurvey.Account__r.CC_Rep__r.Name != null ? objNpsSurvey.Account__r.CC_Rep__r.Name : '';
                addparam.customerSegment = objNpsSurvey.Account__r.Customer_Segment__c != null ? objNpsSurvey.Account__r.Customer_Segment__c : '';
                addparam.acv = objNpsSurvey.Account__r.ACV__c != null ? objNpsSurvey.Account__r.ACV__c : 0;                            
                addparam.contractEndDate = objNpsSurvey.Account__r.Current_Contract_End_Date__c != null ? String.valueOf(objNpsSurvey.Account__r.Current_Contract_End_Date__c) : '';
                addparam.adoptionScore = objNpsSurvey.Account__r.Health_Score_Reporting__c != null ? objNpsSurvey.Account__r.Health_Score_Reporting__c : 0;
                addparam.accountId=objNpsSurvey.Account__c;
                addparam.Id=objNpsSurvey.id;
                if(surveyType == 'Churn'){
                    addparam.TenureInMonths = objNpsSurvey.Account__r.Months_On_Platform__c != null ? objNpsSurvey.Account__r.Months_On_Platform__c : 0;
                    addparam.BusinessName = objNpsSurvey.Account__r.Name != null ? objNpsSurvey.Account__r.Name : '';
                    addparam.CaseOwner = objNpsSurvey.Account__r.Owner.Name != null ? objNpsSurvey.Account__r.Owner.Name : '';
                    
                }
                req.additionalParams=addparam;
                
                System.debug('---requestBodyJson--- '+ JSON.serialize(req));
                string endPoint=cusSetting.get('endPoint#').value__c+'bid='+BirdeyeEntityToLocationId.get(objNpsSurvey.Account__r.Birdeye_Entity__c)+'&api_key='+cusSetting.get('api_key#').value__c;
                /*objReq.setEndPoint(endPoint);
                objReq.setMethod('POST');
                objReq.setHeader('Content-Type', 'application/json');
                objReq.setHeader('Accept','application/json');
                requestBodyJson=JSON.serialize(req);
                system.debug('requestBodyJson---->'+req+'----'+requestBodyJson);
                objReq.setBody(requestBodyJson);
                objReq.setTimeout(Integer.valueOf(cusSetting.get('Timeout#').value__c));*/
                
                requestBodyJson=JSON.serialize(req);
                objReq = UtilityClass.createRequest('POST', endPoint, objNpsSurvey.Account__r.AccountNumber, Integer.valueOf(cusSetting.get('Timeout#').value__c), requestBodyJson, null);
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
                    
               //     Log.get().add('Request : '+objReq+'\n'+'Status code : '+status+'\n'+'Response body : '+response, 'Batch_QBRSendSurvey.execute', obj.Id);
                    Log.get().add('Request : '+objReq+'\n'+'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response, 'Batch_QBRSendSurvey.execute', obj.Id);
                    
                }else{
                    Map<String, Object> reponseData = (Map<String, Object>)JSON.deserializeUntyped(response);
                    APICallMessage = 'Checked In Failed: \n';
                    objNpsSurvey.Survey_Status__c='Failed';
                    lstNpsObj.add(objNpsSurvey);
                    if(reponseData.containsKey('message')){
                        APICallMessage += String.valueOf( reponseData.get('message') );
                    }
                    exception_List.add('Batch_automatedNPSSurveys '+'\n'+APICallMessage);
                //    Log.get().add('Request : '+objReq+'\n'+'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message :'+ APICallMessage, 'Batch_QBRSendSurvey.execute', obj.Id);
                    Log.get().add('Request : '+objReq+'\n'+'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message :'+ APICallMessage, 'Batch_QBRSendSurvey.execute', obj.Id);
                }
            }

            if(lstNpsObj.size()>0){
                update lstNpsObj; 
            }
            Log.get().publish(); 
        }catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_QBRSendSurvey.execute');
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        if(!exception_List.isempty()){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_automatedNPSSurveys ', String.join(exception_List,'\n'));
        }
    }
}