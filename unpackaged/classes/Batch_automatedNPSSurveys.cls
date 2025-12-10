/*
@Name:Om Shankar
@Change:New
@Created Date:- 2/22/2019

@modified by Om Shankar on 04/14/2021 as part of BIRDEYE-83295

@Description :Class to create Request Body for Feature Callout
*/
global class Batch_automatedNPSSurveys implements Database.Batchable<sObject>, Database.Stateful,Database.AllowsCallouts {
    
    public String config = 'Create';
    public Date threeMonths;
    
    //public Date sixMonths;
    
    public String query; 
    public String npsSubQuery{get;set;}
    public String contactSubQuery{get;set;}
    global List<String> exception_List = new List<String>();
    
    global Batch_automatedNPSSurveys(){
        initQueryCreate();
        
    }
    
    global Batch_automatedNPSSurveys(String configName){
        if(configName=='Callout'){
            config='Callout';
            system.debug('config--->'+config);
            initQueryCallout();
        }
    } 
    
    public void initQueryCreate(){        
        if(config=='Create'){                           
            threeMonths=Datetime.now().dategmt().addMonths(-3);
            //sixMonths=Datetime.now().dategmt().addMonths(-6);
            npsSubQuery='(Select id,Name,Survey_Status__c from NPS_Survey_Requests__r WHERE ';
            npsSubQuery=initQuery(npsSubQuery,'NPSSurvey','SubQuery')+')';
            system.debug('query inside initQueryCreate->'+npsSubQuery );
            contactSubQuery ='(Select id,name,Notes__c,Email,NPS_Survey_Disabled__c,HasOptedOutOfEmail,MobilePhone,Phone FROM CONTACTS WHERE ';
            contactSubQuery = initQuery(contactSubQuery,'Contact','SubQuery')+')';
            system.debug('query inside initQueryCreate->'+contactSubQuery );  
            query='select id,Name,Account_Status__c,Segment__c,Onboard_Implemented_O__c,Customer_Segment__c,Next_NPS_Survey_Date__c, '+npsSubQuery+' ,' +contactSubQuery + ' FROM ACCOUNT WHERE ' ;
            query= initQuery(query,'Account','SubQuery');
            system.debug('query inside initQueryCreate Final->'+query );      
        }    
        
    }
    public void initQueryCallout(){        
        if(config=='Callout'){                           
            system.debug('config--->'+config);    
            query = 'SELECT Id,Name,Account__c,Comments__c,Survey_Status__c,Contact__c,Email_Status__c,NPS_Score__c,SMS_Status__c,Survey_Received_Date_Time__c  ,Survey_Send_Date_Time__c ,Contact__r.Notes__c, Contact__r.NAME,Contact__r.EMAIL,Contact__r.MobilePhone,Contact__r.Phone,Account__r.Customer_Segment__c,Account__r.Onboard_Rep__r.Name, Account__r.CC_Rep__r.Name, Account__r.ACV__c, Account__r.Current_Contract_End_Date__c, Account__r.Health_Score_Reporting__c,Account__r.Birdeye_Entity__c, Account__r.AccountNumber  FROM NPS_Survey_Request__c WHERE ';
            query=initQuery(query,'NPSSurvey','Query');
            query = query+ ' and Failed_Retrial_Count__c = null';
          //  query += ' AND Account__c = \'0015C00000vrkzgQAA\'';
            system.debug('query inside initQueryCallout->'+query );    
        }    
        
    }
    
    public String initQuery(String query,String objectType,String logic){
        
        List<Automated_NPS_Config__c> lstAFConfig = new List<Automated_NPS_Config__c>();
        if(Automated_NPS_Config__c.getAll() != null){
            lstAFConfig = Automated_NPS_Config__c.getAll().values();   
        }
        else 
            return '';        
        
        String filterLogic = '';
        Map<String, String> dataSet = new Map<String, String>();
        
        for(Automated_NPS_Config__c  lrc : lstAFConfig){
            if(lrc.Name.startsWithIgnoreCase(objectType) && !lrc.Name.contains('FilterLogic')){            
                String fieldValueSet = '';
                if( String.isNotBlank(lrc.QueryText__c) ){
                    fieldValueSet = ' '+lrc.QueryText__c+' ';
                }else if(lrc.FieldType__c.equalsIgnoreCase('number') || lrc.FieldType__c.equalsIgnoreCase('boolean')){
                    fieldValueSet = ' '+lrc.FieldName__c+' '+ lrc.FieldOperator__c+' '+lrc.FieldValue__c+' ';
                }else {   
                    if(lrc.FieldOperator__c.equalsIgnoreCase('not like')){              
                        fieldValueSet = ' ( NOT '+lrc.FieldName__c+' like \''+lrc.FieldValue__c+'\' ) ';
                    }else {
                        fieldValueSet = ' '+lrc.FieldName__c+' '+ lrc.FieldOperator__c+' \''+lrc.FieldValue__c+'\' ';
                    }
                }
                system.debug(' field value set > '+fieldValueSet );
                dataSet.put(lrc.Name.toLowerCase(), fieldValueSet);    
            } 
            if(lrc.Name.equalsIgnoreCase(objectType+logic+'FilterLogic')){
                filterLogic = lrc.FilterLogic__c.toLowerCase();
            }              
        }
        system.debug('filterLogic '+filterLogic );
        system.debug(' dataSet '+dataSet);
        for(String fieldIndex : dataSet.keySet()){
            filterLogic = filterLogic.replace(fieldIndex, dataSet.get(fieldIndex));    
        }
        
        if(String.isNotBlank(filterLogic)){
            query +=filterLogic;  
        }
        System.debug(' Query -- '+query);
        
        return query;
    }
    
    global Database.QueryLocator start(Database.BatchableContext BC) {
        system.debug('Inside QueryLocator->'+query );

        return Database.getQueryLocator( query );
    }
    
    global void execute(Database.BatchableContext BC, List<sObject> scope) {
        System.debug('--scope--'+scope);
        
        List<Task> lstTask= new List<Task>();
        List<NPS_Survey_Request__c> lstNpsObj = new List<NPS_Survey_Request__c>();
        
        List<Account> lstAccount= new List<Account>();
        Map<String,String> BirdeyeEntityToLocationId = new Map<String,String>();
        for(BirdeyeEntityToLocationId__mdt BirdeyeEntityToLocation : [SELECT masterlabel,BideyeEntity__c,LocationID__c FROM BirdeyeEntityToLocationId__mdt]){
            BirdeyeEntityToLocationId.put(BirdeyeEntityToLocation.BideyeEntity__c,BirdeyeEntityToLocation.LocationID__c);
        }
        try{ 
            if(config=='Create'){
                String strMonth='';
                
                for(sObject sObj :scope){
                    Account objAccount=(Account)sObj;
                    if(objAccount.NPS_Survey_Requests__r.size()==0){
                        if(objAccount.contacts.size()>0){
                            
                            if((objAccount.Customer_Segment__c=='Small Business' || objAccount.Customer_Segment__c=='Channel')){   //&& objAccount.Onboard_Implemented_O__c==threeMonths
                                objAccount.Next_NPS_Survey_Date__c=Datetime.now().dategmt().addMonths(3);
                                lstAccount.add(objAccount);
                                strMonth='Three';
                            }
                            else if((objAccount.Customer_Segment__c=='Mid Market' || objAccount.Customer_Segment__c=='Commercial'|| objAccount.Customer_Segment__c=='Enterprise')){ //&& objAccount.Onboard_Implemented_O__c==sixMonths
                                objAccount.Next_NPS_Survey_Date__c=Datetime.now().dategmt().addMonths(3);
                                lstAccount.add(objAccount);
                                
                            }
                            
                            for(Contact Con:objAccount.contacts){
                                NPS_Survey_Request__c npsObj=new NPS_Survey_Request__c();
                                npsObj.Account__c=objAccount.id;
                                npsObj.Contact__c=Con.id;
                                npsObj.Survey_Frequency__c=strMonth;
                                lstNpsObj.add(npsObj);
                            }
                        }
                    }
                }
                
                Database.SaveResult[] SaveResultList = Database.insert(lstNpsObj,false); 
                for(Database.SaveResult sr:SaveResultList){
                    if(!sr.isSuccess()){
                        for(Database.Error err : sr.getErrors()) {
                            exception_List.add('Failed to Create NPS Request Object for Account'+'\n'+err.getStatusCode() + ': ' + err.getMessage()+'fields that affected this error:'+ err.getFields()+'\n');                   
                            Log.get().add('Failed to Create NPS Request Object for Account'+'\n'+err.getStatusCode() + ': ' + err.getMessage()+'fields that affected this error:'+ err.getFields(), 'Batch_automatedNPSSurveys.execute', sr.getId());
                        }
                    } 
                }
            } 
          
            if(config=='Callout'){
                Map<string,NPS_Send_API__c> cusSetting = NPS_Send_API__c.getall();
                string APICallMessage = '';
                boolean isEmailSent=false;
                boolean isSmsSent=false;
                HttpRequest  objReq;
                HttpResponse objRes;
                String requestBodyJson;
                caseClosurenpsWrapper.RequestWrapper req;
                string isFeatureEnabled='False';
                
                for(sObject obj:scope){
                    System.debug('obj --> '+obj);
                    NPS_Survey_Request__c objNpsSurvey= (NPS_Survey_Request__c)obj;
        if(objNpsSurvey.Account__r.Customer_Segment__c!='Channel'|| (objNpsSurvey.Account__r.Customer_Segment__c=='Channel' && objNpsSurvey.Contact__r.Notes__c!=null && objNpsSurvey.Contact__r.Notes__c.containsIgnoreCase('CSM Contact'))){      
                       
                        if('True'==string.valueof(cusSetting.get('isEnabled#').value__c) && (objNpsSurvey.Contact__r.Email!=null || objNpsSurvey.Contact__r.MobilePhone!=null || objNpsSurvey.Contact__r.Phone!=null)){
                          
                            String apiStatus = 'Failed';
                            //objReq = new HttpRequest();
                            objRes = new HttpResponse();
                            requestBodyJson = '';            
                            System.debug('name--'+objNpsSurvey.Contact__r.Name+' -- email -- '+objNpsSurvey.Contact__r.Email);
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
                            //Use Email template id
                            if(objNpsSurvey.Contact__r.Email<>null)
                            {
                                req.emailId=objNpsSurvey.Contact__r.Email;
                                isEmailSent=true;
                            }    
                            
                            /*BIRDEYE-71101*/        
                            
                            if(objNpsSurvey.Account__r.Customer_Segment__c=='Small Business'){
                                
                                addparam.surveyType=cusSetting.get('AutonpsSMB#Tag').value__c;                    
                                
                            }
                            else if(objNpsSurvey.Account__r.Customer_Segment__c=='Mid Market' || objNpsSurvey.Account__r.Customer_Segment__c=='Commercial' || objNpsSurvey.Account__r.Customer_Segment__c=='Enterprise'){
                                addparam.surveyType=cusSetting.get('AutonpsMMENT#Tag').value__c;                    
                                
                            }
                            
                            else if(objNpsSurvey.Account__r.Customer_Segment__c=='Channel'){
                                addparam.surveyType=cusSetting.get('AutonpsChannel#Tag').value__c;                    
                            }
                            
                            //addparam.surveyType=cusSetting.get('Autonps#Tag').value__c; 
                            /*BIRDEYE-71101*/  
                       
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
                            objReq.setBody(requestBodyJson);
                            objReq.setTimeout(Integer.valueOf(cusSetting.get('Timeout#').value__c));*/
                            
                            requestBodyJson=JSON.serialize(req);
                            objReq = UtilityClass.createRequest('POST', endPoint, objNpsSurvey.Account__r.AccountNumber, Integer.valueOf(cusSetting.get('Timeout#').value__c), requestBodyJson, null );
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
                                
                            //    Log.get().add('Request : '+objReq + '\n' +'Status code : '+status+'\n'+'Response body : '+response, 'Batch_automatedNPSSurveys.execute', objNpsSurvey.Id);
                               Log.get().add('Request : '+objReq + '\n' + 'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response, 'Batch_automatedNPSSurveys.execute', objNpsSurvey.Id);
                                
                            }else{
                                APICallMessage = 'Checked In Failed: \n';
                                objNpsSurvey.Survey_Status__c='Failed';
                                lstNpsObj.add(objNpsSurvey);
                                if(reponseData.containsKey('message')){
                                    APICallMessage += String.valueOf( reponseData.get('message') );
                                }
                                exception_List.add('Batch_automatedNPSSurveys '+'\n'+APICallMessage);
                                
                            //    Log.get().add('Request : '+objReq + '\n' +'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message : '+APICallMessage, 'Batch_automatedNPSSurveys.execute', objNpsSurvey.Id);
                                Log.get().add('Request : '+objReq + '\n' +'Request body: '+requestBodyJson+'\n'+'Status code : '+status+'\n'+'Response body : '+response+'\n'+'Message : '+APICallMessage, 'Batch_automatedNPSSurveys.execute', objNpsSurvey.Id);
                            }
                            
                            lstTask.add(new task(
                                Subject = ('NPS Survey Request: '+objNpsSurvey.Name+' | NPS  Automated API Check-In '+apiStatus+' - '+datetime.now().format('dd/MM/yyyy') ),
                                Description = (apiStatus+'\n\n Endpoint: \n'+ endPoint +'\n\n Request: \n '+ requestBodyJson +' \n\n Response: \n '+response+'\n\n Status:\n'+objRes.getStatusCode()),
                                WhatId = objNpsSurvey.Id
                            ));   
                        }
                    }
                }
            }
            if(lstTask.size()>0){
                insert lstTask;
            }
            if(lstNpsObj.size()>0 && config=='Callout' ){
                update lstNpsObj; 
            }
            
            if(lstAccount.size()>0){
                update lstAccount;                
            }
            Log.get().publish();
            
        }catch(Exception ex){
            System.debug('Message --> '+ex.getMessage()+' Stack_trace --> '+ex.getStackTraceString());
            exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'Batch_automatedNPSSurveys.execute');
        }
    }
    
    global void finish(Database.BatchableContext BC) {
        
        // execute any post-processing operations
        if(!exception_List.isempty())
            batchProcessUtil.sendErrorNotificationEmail ('Batch_automatedNPSSurveys ', String.join(exception_List,'\n'));
        
        if(config == 'Create'){
            Integer batchsize = Execution_Batch_Size__c.getinstance('Auto NPS Callout')<>null?(Integer)Execution_Batch_Size__c.getinstance('Auto NPS Callout').batch_size__c:100;
            Database.executeBatch( new Batch_automatedNPSSurveys('Callout'),batchsize); 
           
        }
    }
}