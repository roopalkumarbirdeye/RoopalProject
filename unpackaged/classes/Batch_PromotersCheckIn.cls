global class Batch_PromotersCheckIn implements Database.Batchable<sObject>, Database.Stateful,Database.AllowsCallouts {

    public Date threeDays;
    public String query; 
    global Integer Failed_Retrial_Count_Limit;
    public  List<String> exception_List = new List<String>();
    Map<string,NPS_Send_API__c> cusSetting = NPS_Send_API__c.getall();
    global Database.QueryLocator start(Database.BatchableContext BC) {
        Failed_Retrial_Count_Limit  = Integer.valueof(Label.Failed_Retrial_Count_Limit);
        threeDays=Datetime.now().dategmt().addDays(-3);
        query=' SELECT Id, Name,Account__r.Customer_Segment__c, Account__r.AccountNumber, Checkin_request_datetime__c,ErrorcheckinFailed__c, Checkin_request_sent__c, contact__c, contact__r.FirstName, contact__r.LastName, Contact__r.Email, contact__r.Phone, contact__r.MobilePhone,Promoter_Checkin_Retrial_Count__c FROM NPS_Survey_Request__c WHERE  ';
        system.debug( query );
        query=batchProcessUtil.initQuery(query,'Promoter','Query');
        query = query+ ' and (Promoter_Checkin_Retrial_Count__c = null OR Promoter_Checkin_Retrial_Count__c <'+Failed_Retrial_Count_Limit+')';
        system.debug('Final Query -->'+query);
        return Database.getQueryLocator( query );
    }
    
    global void execute(Database.BatchableContext BC, List<NPS_Survey_Request__c> scope) {
    
        String APICallMessage = '';
        
        try{
            //Get custom setting configuration            
            Case_checkin_config__c checkinconfig = caseCheckinConfig();            
            List<NPS_Survey_Request__c> lstNpsRequest = new List<NPS_Survey_Request__c>();
            List<Task> Activities = new List<Task>();
            HttpRequest  objReq;
            HttpResponse objRes;
            String requestBodyJson;
            string errorType;
            boolean isIncludePhone;
            Object temp;
            Map<String, Object> mapTemp; 
            for(NPS_Survey_Request__c objNps : scope){
                
                objReq = new HttpRequest();
                objRes = new HttpResponse();
                requestBodyJson = '';
                isIncludePhone = true;
                
                if(objNps.ErrorcheckinFailed__c!=null){
                    if(objNps.ErrorcheckinFailed__c.split('#').size()==2 && objNps.ErrorcheckinFailed__c.split('#')[1] !=null){
                        errorType = objNps.ErrorcheckinFailed__c.split('#')[1].trim();
                    }
                }
                
                if(errorType!=null && (errorType.contains(Label.Response_Error_Mesage2_NPS_survey) || errorType.contains(Label.Response_Error_Mesage1_NPS_survey))){
                    isIncludePhone=false;
                }
                
                System.debug('## name--'+objNps.Contact__c);
                
                Map<String, Object> postData = new Map<String, Object>{
                    'additionalParams'=> new Map<String, Object>{
                        //'contactType'=> checkinconfig.Tag__c
                        
                          }                                    
                };
                
                if(objNps.Account__r.Customer_Segment__c=='Small Business'){
                    system.debug('do nothing');
                    if((String.isNotBlank(objNps.contact__r.Phone) || String.isNotBlank(objNps.contact__r.MobilePhone)) && isIncludePhone){
                        temp = postData.get('additionalParams');
                        mapTemp=new Map<String, Object>();
                        system.debug(temp );
                        mapTemp= (Map<String, Object>)temp; 
                        mapTemp.put('contactType',cusSetting.get('promoterSMB').value__c);
                        postData.put('additionalParams',mapTemp); 
                        postData.put('phone', (String.isNotBlank(objNps.contact__r.Phone) ? objNps.contact__r.Phone : objNps.contact__r.MobilePhone) );
                        postData.put('smsEnabled', ((checkinconfig.Sms_enabled__c) ? 1 : 0) );
                    }
                    else{
                        temp = postData.get('additionalParams');
                        mapTemp=new Map<String, Object>();
                        system.debug(temp );
                        mapTemp= (Map<String, Object>)temp; 
                        mapTemp.put('contactType',cusSetting.get('promoterSMB').value__c);
                        postData.put('additionalParams',mapTemp); 
                        postData.put('phone','');
                        postData.put('smsEnabled',0);
                    } 
                }
                else if(objNps.Account__r.Customer_Segment__c=='Mid Market' || objNps.Account__r.Customer_Segment__c=='Commercial' || objNps.Account__r.Customer_Segment__c=='Enterprise'){
                    temp =postData.get('additionalParams');
                    mapTemp=new Map<String, Object>();
                    system.debug(temp );
                    mapTemp= (Map<String, Object>)temp; 
                    mapTemp.put('contactType',cusSetting.get('promoterMMENT').value__c);
                    postData.put('additionalParams',mapTemp); 
                }
                else if(objNps.Account__r.Customer_Segment__c=='Channel'){
                    temp =postData.get('additionalParams');
                    mapTemp=new Map<String, Object>();
                    system.debug(temp );
                    mapTemp= (Map<String, Object>)temp; 
                    mapTemp.put('contactType',cusSetting.get('promoterChannel').value__c);
                    postData.put('additionalParams',mapTemp);   
                }
                  
                
                if(String.isNotBlank(objNps.contact__r.Email)){
                    postData.put('emailId', objNps.contact__r.Email);
                }
                
                postData.put('name', ((String.isNotBlank(objNps.contact__r.FirstName) ? objNps.contact__r.FirstName : '')+' '+objNps.contact__r.LastName) );
                
                requestBodyJson = JSON.serialize(postData);
                
                System.debug('##---requestBodyJson--- '+ requestBodyJson);
                String apiEndPoint = checkinconfig.Api_url__c+'?api_key='+ checkinconfig.Api_key__c +'&bid='+checkinconfig.BusinessId__c;
                /*objReq.setEndPoint(apiEndPoint);
                
                if(checkinconfig.Api_timeout__c != null)
                    objReq.setTimeout((Integer)checkinconfig.Api_timeout__c);
                
                objReq.setMethod('POST');
                objReq.setHeader('Content-Type', 'application/json');
                objReq.setHeader('Accept','application/json');
                objReq.setBody(requestBodyJson);*/
                
                objReq = UtilityClass.createRequest('POST', apiEndPoint, objNps.Account__r.AccountNumber, (Integer)checkinconfig.Api_timeout__c, requestBodyJson, null );
                
                String response;
                Integer status = null;
                String apiStatus = 'Failed';
                
                if(!Test.isRunningTest()){
                    objRes = new Http().send(objReq); 
                    response = objRes.getBody();     
                    status = objRes.getStatusCode();
                }else{
                    status = 200;
                    response = '{ \"customerId\": \"50841179\", \"checkinUrl\" : null }';
                }                                
                System.debug('## Resp---' + response);
                Map<String, Object> reponseData = (Map<String, Object>)JSON.deserializeUntyped(response);
                if(status == 200){     
                    apiStatus = 'Success';                      
                    objNps.Checkin_request_sent__c = true;
                    objNps.Checkin_request_datetime__c=datetime.now();
                    objNps.ErrorcheckinFailed__c=null;
                    lstNpsRequest.add(objNps);
                //    Log.get().add('Request : '+objReq+'\n'+'Status code : '+status+'\n'+'Response body : '+response, 'Batch_PromotersCheckIn.execute', objNps.Id);
                    Log.get().add('Request : '+objReq+'\n'+'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response, 'Batch_PromotersCheckIn.execute', objNps.Id);
                }else{
                    System.debug('In Else --> ');
                    If(objNps.Promoter_Checkin_Retrial_Count__c == null || objNps.Promoter_Checkin_Retrial_Count__c == 0) objNps.Promoter_Checkin_Retrial_Count__c = 1;
                    else if(objNps.Promoter_Checkin_Retrial_Count__c < Failed_Retrial_Count_Limit){
                        objNps.Promoter_Checkin_Retrial_Count__c = objNps.Promoter_Checkin_Retrial_Count__c + 1;
                    }
                    APICallMessage = 'Checked In Failed: \n';
                    if(reponseData.containsKey('message')){
                        APICallMessage += String.valueOf( reponseData.get('message') );
                        objNps.ErrorcheckinFailed__c='Failed#'+String.valueOf( reponseData.get('message') );
                    }
                    System.debug('objNps --> '+objNps);
                    lstNpsRequest.add(objNps);
                    exception_List.add('Batch_PromotorsCheckIn>execute>'+objNPS.name+'>'+APICallMessage );
                //    Log.get().add('Request : '+objReq+'\n'+'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message : '+objNPS.name+'>'+APICallMessage, 'Batch_PromotersCheckIn.execute', objNps.Id);
                    Log.get().add('Request : '+objReq+'\n'+'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message : '+objNPS.name+'>'+APICallMessage, 'Batch_PromotersCheckIn.execute', objNps.Id);
                }                   
                
                Activities.add(new task(
                    Subject = ('NPS Request: '+objNps.Name+' | Check-In '+apiStatus+' - '+datetime.now().format('dd/MM/yyyy') ),
                    Description = (apiStatus+'\n\n Endpoint: \n'+ apiEndPoint +'\n\n Request: \n '+ requestBodyJson +' \n\n Response: \n '+response+'\n\n Status:\n'+status ),
                    WhatId = objNps.Id
                ));                       
            }
            
            if(Activities.size() > 0){
                insert Activities;
            }
            
            if(lstNpsRequest.size() > 0){
                update lstNpsRequest;
            }
            Log.get().publish();
        }
        catch(Exception ex){
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_PromotersCheckIn.execute');
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        // execute any post-processing operations
        batchProcessUtil.sendErrorNotificationEmail ('Batch_PromotorsCheckIn ', String.join(exception_List,'\n'));
    }
    
    //Case check-In config settings
    public static Case_checkin_config__c caseCheckinConfig(){
        Case_checkin_config__c caseCheckinConfig = new Case_checkin_config__c();
        if(Case_checkin_config__c.getInstance('Closed Case check-in') != null){
            caseCheckinConfig = Case_checkin_config__c.getInstance('Closed Case check-in');
        }
        return caseCheckinConfig;
    }   
}