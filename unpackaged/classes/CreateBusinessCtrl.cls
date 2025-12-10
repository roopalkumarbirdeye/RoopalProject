/*
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
* @description CreateBusinessCtrl: Class used for Creating Business from Lightning Component
* @Company : BirdEye
* @modification : As part of BIRDEYE-70140 on June 29,2020
*/

public without sharing class CreateBusinessCtrl {
    
    /*
* @description checkAccountNumber:Method to get Opportunity and Account details
* @return checkAccountNumber
* @param
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
*/
    @AuraEnabled
    public static CommonWrapper checkAccountNumber(String oppId){
        CommonWrapper objWrapper;
        try
        {    
            objWrapper = new CommonWrapper();
            if(String.isNotEmpty(oppId)){
                List<Opportunity> oppobj = [SELECT Account.Id, Business_Contact__r.FirstName, Business_Contact__r.LastName, Business_Contact__r.Email,Business_Type__c,StageName,Type FROM Opportunity WHERE Id =: oppId LIMIT 1];
                System.debug(':: oppobj[0].Account.Id :: '+oppobj[0].Account.Id);
                System.debug(':: oppobj[0].Business_Contact__r.Email :: '+oppobj[0].Business_Contact__r.Email);
                
                if(oppobj.size()>0){
                    
                    List<Account> acc=[SELECT Id, Name,Phone, Actual_Locations__c, AccountNumber,Business_Type__c,Segment__c, BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry,ABN_NZBN_VAT_Number__c,ACV__c,Website,Birdeye_Entity__c FROM Account WHERE Id =: oppobj[0].Account.Id LIMIT 1];
                    
                    if(String.isNotBlank(acc[0].BillingCountry) && (acc[0].BillingCountry.toLowerCase()=='us' || acc[0].BillingCountry.toLowerCase() == 'united states')){
                        acc[0].BillingCountry='United States';
                    }
                    
                    if(acc != null && acc.size() > 0){
                        objWrapper.objAcc = acc[0];
                    }
                    
                    objWrapper.objOpp = oppobj[0];
                    objWrapper.contactEmail=oppobj[0].Business_Contact__r.Email;
                    //objWrapper.businessType=oppobj[0].Business_Type__c;
                    objWrapper.businessType=acc[0].Business_Type__c;
                    /*If(oppobj[0].Add_User_Session__c!=null && oppobj[0].Add_User_Session__c!=''){
                        objWrapper.Token=oppobj[0].Add_User_Session__c;
                    }*/
                }
            }
            System.debug(':: objWrapper :: '+objWrapper);
            return objWrapper;
        }
        catch(Exception e)
        {
            return  objWrapper;    
        }    
        
    }
    
    /*
* @description getAccount:Method for signup callout
* @return getAccount
* @param
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
*/
    
    @AuraEnabled
    public static RestResponseWrapper getAccount(String oppId, String businessType, String objComWrap,String password, String recordTypeName){
        
        System.debug('::RestResponseWrapper oppId :: '+oppId);
        System.debug(':: RestResponseWrapper businessType :: '+businessType);
        CommonWrapper objWrap = (CommonWrapper)Json.deserialize(objComWrap, CommonWrapper.class);
        System.debug(':: RestResponseWrapper objacc :: '+objWrap);
        System.debug('::RestResponseWrapper objacc :: '+objWrap.objCon);
        System.debug(':: type :: '+businessType);
        
        RestResponseWrapper objRestWrap;
        try
        {
            objRestWrap = new RestResponseWrapper();
            String addressVal = '';
            if(String.isNotEmpty(oppId)){
                
                Opportunity objOpp = [SELECT Id,CurrencyISOCode, Account.Id,Business_Contact__c,Business_Contact__r.Email,Business_Contact__r.FirstName,Business_Contact__r.LastName,StageName,Type,Account.Birdeye_Entity__c FROM Opportunity WHERE Id =: oppId];
                System.debug(':: objOpp :: '+objOpp);
                Contact objContact= new Contact(Id = objOpp.Business_Contact__c);
                Account objAcc = new Account(Id=objOpp.Account.Id);
                objAcc.Business_Type__c=businessType;
                objAcc.BillingStreet=objWrap.objacc.BillingStreet;
                objAcc.BillingCity=objWrap.objacc.BillingCity;
                objAcc.BillingState=objWrap.objacc.BillingState;
                objAcc.BillingPostalCode=objWrap.objacc.BillingPostalCode;
                objAcc.BillingCountry=objWrap.objAcc.BillingCountry;
                objAcc.Phone=objWrap.objAcc.Phone;
                //BIRDEYE-116076 -Contract Language Changes for AUS / UK / NZ regions
                if (objAcc.BillingCountry !=null && objAcc.BillingCountry =='United Kingdom'){
                    // String Uk ='VAT GB';
                    String ABNCOde =objWrap.objAcc.ABN_NZBN_VAT_Number__c;
                    //String finalstring =Uk+ABNCOde;
                    ObjAcc.ABN_NZBN_VAT_Number__c=ABNCOde;
                    
                }
                else if (objAcc.BillingCountry !=null && objAcc.BillingCountry =='New Zealand'){
                    // String newzealand = 'NZBN';
                    String ABNCOde =objWrap.objAcc.ABN_NZBN_VAT_Number__c;
                    // String finalstring = newzealand+' '+ABNCOde ;
                    ObjAcc.ABN_NZBN_VAT_Number__c=ABNCOde;
                    
                    
                }
                else if (objAcc.BillingCountry !=null && objAcc.BillingCountry =='Australia'){
                    if(String.isNotBlank(objWrap.objAcc.ABN_NZBN_VAT_Number__c)){
                        String ABNCOde = objWrap.objAcc.ABN_NZBN_VAT_Number__c;                
                        String ABNCOdeformat = ABNCOde.substring(0,2) + ' ' + ABNCOde.substring(2,5) + ' ' + ABNCOde.substring(5,8) + ' ' + ABNCOde.substring(8,11);
                        ObjAcc.ABN_NZBN_VAT_Number__c=ABNCOdeformat;
                    }
                }
                else{
                    ObjAcc.ABN_NZBN_VAT_Number__c=objWrap.objAcc.ABN_NZBN_VAT_Number__c;
                }
                Set<Id> accountIds=new Set<Id>();
                
                Datacloud.FindDuplicatesResult[] results = Datacloud.FindDuplicates.findDuplicates(new List<Account>{objAcc});
                system.debug(results);
                system.debug(results[0].getduplicateresults()[0].getMatchResults()[0].size);
                
                for(Datacloud.FindDuplicatesResult result : results)
                {
                    for(Datacloud.DuplicateResult resultobj : result.duplicateresults)
                    {
                        
                        for(Datacloud.MatchResult mresult : resultobj.getmatchresults())
                        {
                            
                            for(Datacloud.MatchRecord matchRecord : mresult.getMatchRecords())
                            {
                                
                                
                                
                                if(mresult.getentitytype()=='Account')
                                {
                                    accountIds.add(matchRecord.getrecord().id);
                                }
                                
                            }
                        }
                    }
                    
                }                   
                
                
                if(accountIds.size()==0 || test.isRunningtest()){
                    
                    if(objWrap.objacc != null){
                        objRestWrap = signupAPIPostCallout(objWrap.objacc,businessType,password,objOpp.Business_Contact__r.Email, recordTypeName,objOpp.Business_Contact__r.FirstName,objOpp.Business_Contact__r.LastName,oppId, objOpp.StageName, objOpp.Type, objOpp.Account.Birdeye_Entity__c);
                    }
                    
                    System.debug(':: objRestWrap :: '+objRestWrap);
                    if(objRestWrap!=null && objRestWrap.accNumber != null){
                        //objContact.Birdeye_Password__c = password; // Commented for BIRD-8367
                        objAcc.AccountNumber = objRestWrap.accNumber;
                        if(objRestWrap.Token!=null && objRestWrap.Token!=''){
                            //objOpp.Add_User_Session__c=objRestWrap.Token;
                        }
                        
                        
                        System.debug(':: results===dupliate :: '+accountIds);
                        if(objAcc.BillingCountry !=null && objAcc.BillingCountry =='Australia'){	
                            objOpp.CurrencyISOCode='AUD';	
                        }
                        update objOpp;
                        update objAcc;
                        if(objContact.Id!=null){
                            update objContact;
                        }
                    }
                }
                
                else{
                    List<Id> idStrs = (List<Id>)JSON.deserialize(JSON.serialize(accountIds), List<Id>.class);
                    List<Account> acclist=[Select Id,Name,AccountNumber from Account where Id IN:idStrs];
                    objRestWrap.accountIds=acclist;
                    objRestWrap.duplicateAccount=true;
                    
                }     
                System.debug(':: objRestWrap :: '+objRestWrap);
                return objRestWrap;
            }
            else{
                return objRestWrap;
                
            }
        }
        catch(Exception e)
        { 
            batchProcessUtil.sendErrorNotificationEmail ('CreateBusinessCtrl.getAccount', e.getmessage());
            Log.get().publish(e, 'CreateBusinessCtrl.getAccount');
            return objRestWrap; 
            
        }    
    }
    
    /*
* @description signupAPIPostCallout:Method for signup callout
* @return signupAPIPostCallout
* @param
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
*/
    
    private static RestResponseWrapper signupAPIPostCallout(Account objAccount,String acctype,String password,String userName, String recordTypeName,string firstName,string LastName, String oppId, String Stage, String OppType, String BirdeyeEntity){
        System.debug(':: userName userName :: '+userName);
        //try{
        Map<String, Billing_Country__c> mapofCountryCode=Billing_Country__c.getall();
        //System.debug('BillingCountry-->'+mapofCountryCode.get(objAccount.BillingCountry.toUppercase()).CountryCode__c);
        List<API_Config__c> listAPIConfig = [SELECT API_URL__c, Time_Out__c FROM API_Config__c WHERE Type__c = 'SignupAPI'];
        System.debug(':: listMtd :: '+listAPIConfig);
        string region='';
        if(objAccount.BillingCountry.toUppercase() =='UNITED KINGDOM'|| objAccount.BillingCountry.toUppercase() =='UNITED KINGDOM'){
            region='EMEA';
        }
        else if (objAccount.BillingCountry.toUppercase() =='AUSTRALIA' || objAccount.BillingCountry.toUppercase() =='NEW ZEALAND'  ){
            
            region='APAC';
        }
        else {
            region='America';
        }      
        
        RestResponseWrapper objRestWrap = new RestResponseWrapper();
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c:'';
        endPointUrl =endPointUrl+'?&region='+region+'&initial_login_check='+false;
        System.debug(':: endPointUrl :: '+endPointUrl);
        //request.setEndpoint(endPointUrl);
        //request.setMethod('POST');
        //request.setHeader('Content-Type', 'application/json');
        //request.setHeader('Accept', 'application/json');
        //System.debug(':: request :: '+request);
        // Set the body as a JSON object        
        JSONGenerator gen = JSON.createGenerator(true);    
        gen.writeStartObject();
        if(objAccount.Id != null)
        {    
            gen.writeStringField('sfdcAccountID', objAccount.Id);//Added aspart of BIRDEYE-113958
            if(objAccount.Name != null && objAccount.Name != ''){
                gen.writeStringField('businessName', objAccount.Name);
            }
            if(objAccount.AccountNumber != null && objAccount.AccountNumber != ''){
                gen.writeStringField('businessNumber', objAccount.AccountNumber);
            }
            if(objAccount.Type != null && objAccount.Type != ''){
                gen.writeStringField('type', objAccount.Type);
            }
            if(objAccount.BillingStreet != null && objAccount.BillingStreet != ''){
                gen.writeStringField('address', objAccount.BillingStreet);
            }
            if(objAccount.BillingCity != null && objAccount.BillingCity != ''){
                gen.writeStringField('city', objAccount.BillingCity);
            }
            if(objAccount.BillingState != null && objAccount.BillingState != ''){
                gen.writeStringField('state',objAccount.BillingState);
            }
            if(objAccount.BillingPostalCode != null && objAccount.BillingPostalCode != ''){
                gen.writeStringField('zip', objAccount.BillingPostalCode);
            }
            if(objAccount.Phone!= null && objAccount.Phone!= '' && recordTypeName != 'Channel'){
                gen.writeStringField('phone', objAccount.Phone);
            }
            if(objAccount.Segment__c!= null && objAccount.Segment__c!= ''){
                gen.writeStringField('salesSegment', objAccount.Segment__c);
            }
            if(objAccount.Website!= null && objAccount.Website!= ''){
                gen.writeStringField('websiteUrl', objAccount.Website);
            }
            
        }
        
        Opportunity crtOpp = [SELECT id,Owner.FirstName, Owner.LastName, Owner.email,ACV_USD__c FROM Opportunity WHERE ID =: oppId LIMIT 1];
        
        if(firstName!=null){
            gen.writeStringField('userFirstName', crtOpp.Owner.FirstName);
        }
        else{
            gen.writeStringField('userFirstName', '');
        }
        
        if(LastName!=null){
            gen.writeStringField('userLastName', crtOpp.Owner.LastName);
        }
        else{
            gen.writeStringField('userLastName', '');
        }
        
        if(crtOpp.ACV_USD__c != null){
            gen.writeStringField('acv', String.valueOf(crtOpp.ACV_USD__c ));
        }
        if(Stage!=null){
            gen.writeStringField('stage', Stage);
        }
        if(OppType!=null){
            gen.writeStringField('oppType', OppType);
        }
        
        if(recordTypeName == 'Channel'){
            gen.writeStringField('type','Reseller');
        }else{
            if(acctype=='Single Location'){
                gen.writeStringField('type','Business');
            }else if(acctype=='Multiple Location'){
                System.debug('i am in multiple location');
                gen.writeStringField('type','Enterprise-Location');
            } 
        }
        
        
        if(objAccount.BillingCountry!= null && objAccount.BillingCountry!= ''){
            gen.writeStringField('countryCode',mapofCountryCode.get(objAccount.BillingCountry.toUppercase()).CountryCode__c); 
        }
        gen.writeStringField('userEmailId',crtOpp.Owner.email); // Commented for BIRD-8367
        //gen.writeStringField('userPassword',password);// Commented for BIRD-8367
        gen.writeEndObject();    
        String jsonStr = gen.getAsString();
        System.debug(':: jsonStr :: '+jsonStr);
        
        //request.setBody(jsonStr);
        //request.setTimeout(20000);
        request = UtilityClass.createRequest('POST', endPointUrl, null, 20000, jsonStr, BirdeyeEntity);
        HttpResponse response = http.send(request);
        System.debug(':: response body :: '+response.getBody());
        // Parse the JSON response
        if (response.getStatusCode() == 200){
            Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            System.debug(':: mapResults :: '+mapResults);
            System.debug(':: mapResults businessNumber :: '+mapResults.get('businessNumber'));
            objRestWrap.accNumber = String.valueof(mapResults.get('businessNumber'));
            if(mapResults.get('sessionToken')!=null || mapResults.get('sessionToken')!=''){
                objRestWrap.Token=String.valueof(mapResults.get('sessionToken'));
            }
        }
        else if(response.getStatusCode()==503){
            objRestWrap.retMessage='Service Unavailable,Please try after some time!';
        }
        
        else{
            //Deserializes the JSON string into collections of primitive data types.
            Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            System.debug(':: mapResults signupAPIPostCallout :: '+mapResults);
            objRestWrap.retMessage = (String)mapResults.get('message');
            objRestWrap.retCode=String.valueof(mapResults.get('code'));
            objRestWrap.respDetails = (String)mapResults.get('detail');
            objRestWrap.respStatus=String.valueof(mapResults.get('status'));
            
            System.debug(response.getBody());
        }
        //    Log.get().publish('Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'CreateBusinessCtrl.signupAPIPostCallout', objAccount.Id);         
        Log.get().publish('Request : '+request + '\n' +'Request body: '+jsonStr+'\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'CreateBusinessCtrl.signupAPIPostCallout', objAccount.Id); 
        return objRestWrap;
        /*}catch(Exception ex){
System.debug('Some Error occured'+ex.getmessage());
batchProcessUtil.sendErrorNotificationEmail ('CreateBusinessCtrl.signupAPIPostCallout', ex.getmessage());
}*/
        //return null;
    }
    
    
    /*
* @description checkvalidAddress:Method for Validating Address
* @return checkvalidAddress
* @param
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
*/
    
    @AuraEnabled
    public static String checkvalidAddress(String objComWrap){
        String ApiMessage='';
        try{
            System.debug('ValidateAddress Wrapper-->1 '+objComWrap);
            CommonWrapper objWrap = (CommonWrapper)Json.deserialize(objComWrap, CommonWrapper.class);
            System.debug('ValidateAddress Common Wrapper--->2 '+objWrap);
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            List<API_Config__c> listAPIConfig = [SELECT API_URL__c, Time_Out__c FROM API_Config__c WHERE Type__c = 'ValidateAddressAPI'];
            String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c:'';
            //request.setEndpoint(endPointUrl);
            //request.setMethod('POST');
            //request.setHeader('Content-Type', 'application/json');
            //request.setHeader('Accept', 'application/json');
            // Set the body as a JSON object
            
            JSONGenerator gen = JSON.createGenerator(true);    
            gen.writeStartObject();
            if(objWrap.objAcc.BillingStreet != null && objWrap.objAcc.BillingStreet != '')
                gen.writeStringField('line1', objWrap.objAcc.BillingStreet);
            gen.writeStringField('line2','');
            gen.writeStringField('line3','');
            if(objWrap.objAcc.BillingCity != null && objWrap.objAcc.BillingCity != '')
                gen.writeStringField('city', objWrap.objAcc.BillingCity);
            if(objWrap.objAcc.BillingState != null && objWrap.objAcc.BillingState != '')
                gen.writeStringField('region',objWrap.objAcc.BillingState);
            if(objWrap.objAcc.BillingPostalCode != null && objWrap.objAcc.BillingPostalCode != '')
                gen.writeStringField('postalCode', objWrap.objAcc.BillingPostalCode);         
            if(objWrap.objAcc.BillingCountry!= null && objWrap.objAcc.BillingCountry!= '')
                gen.writeStringField('country',objWrap.objAcc.BillingCountry); 
            gen.writeEndObject();    
            String jsonStr = gen.getAsString();      
            //request.setBody(jsonStr);
            System.debug(':: request body :: '+request.getBody());
            //objWrap.objAcc.Birdeye_Entity__c
            request = UtilityClass.createRequest('POST', endPointUrl, null, null, jsonStr, objWrap.objAcc.Birdeye_Entity__c);
            System.debug(':: request :: '+request);
            HttpResponse response = http.send(request);
            System.debug(':: response body :: '+response.getStatusCode() +'-'+response.getStatus());
            System.debug(':: response body :: '+response.getBody());
            // Parse the JSON response
            if (response.getStatusCode() == 200){
                Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                if(mapResults.get('responseCode')==200){
                    ApiMessage='Success';
                }
            }
            else if(response.getStatusCode()==503){
                ApiMessage='Error';
            }
            else if(response.getStatusCode()==500){
                ApiMessage='Error';
            }
            else{
                //Deserializes the JSON string into collections of primitive data types.
                Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                System.debug(':: mapResults ValidateAddress :: '+mapResults);
                if(mapResults.containskey('errorMessage')){
                    ApiMessage=string.valueof(mapResults.get('errorMessage'));
                }
                else {
                    ApiMessage='Error';
                }
            }
            //    Log.get().publish('Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'CreateBusinessCtrl.checkvalidAddress', ''); 
            Log.get().publish('Request : '+request + '\n' +'Request body: '+jsonStr+'\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'CreateBusinessCtrl.checkvalidAddress', objWrap.objOpp.Id);    
        }
        
        catch(Exception ex){
            ApiMessage='Error';
            batchProcessUtil.sendErrorNotificationEmail ('CreateBusinessCtrl.checkvalidAddress', ex.getmessage());
            Log.get().publish(ex, 'CreateBusinessCtrl.checkvalidAddress');
        }
        return ApiMessage;
    }
    
    
    
    /*
* @description validateNumber:Method to validate Phone Number
* @return validateNumber
* @param
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
*/
    @AuraEnabled
    public static string validateNumber(String phoneNum,String CountryCode, String BirdeyeEntity){
        String APIMessage='';
        try
        {
            List<API_Config__c> listAPIConfig = [SELECT API_URL__c, Time_Out__c FROM API_Config__c WHERE Type__c = 'ValidateNumber' LIMIT 1];
            System.debug(':: listMtd :: '+listAPIConfig);
            if(('United States').equalsIgnoreCase(CountryCode)){//CountryCode.equalsIgnoreCase('United States')	
                CountryCode='US';           	
            }	
            else if(('Canada').equalsIgnoreCase(CountryCode)){//CountryCode.equalsIgnoreCase('Canada')	
                CountryCode='CAD';           	
            }
            else if(('Australia').equalsIgnoreCase(CountryCode)){ //CountryCode.equalsIgnoreCase('Australia')
                CountryCode='AU';           
            }
            else if(('United Kingdom').equalsIgnoreCase(CountryCode)){//CountryCode.equalsIgnoreCase('United Kingdom')
                CountryCode='UK';           
            }
            else if(('New Zealand').equalsIgnoreCase(CountryCode)){//CountryCode.equalsIgnoreCase('United Kingdom')
                CountryCode='NZ';           
            }
            
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c:'';
            String phonestr=phoneNum.replaceAll('\\D+','');
            String phoneNu = EncodingUtil.urlEncode(phonestr, 'UTF-8');
            endPointUrl=endPointUrl+'phoneNumber='+phoneNu+'&countryCode='+CountryCode;
            request.setEndpoint(endPointUrl);
            //request.setMethod('GET');
            //request.setHeader('Content-Type', 'application/json');
            //request.setHeader('Accept', 'application/json');
            
            request = UtilityClass.createRequest('GET', endPointUrl, null, null, null, BirdeyeEntity);
            
            HttpResponse response = http.send(request);
            System.debug(':: response body validate Number :: '+response.getStatusCode());
            // Parse the JSON response
            if (response.getStatusCode() == 200){
                ApiMessage='Success';
            }
            
            else if(response.getStatusCode()==503){
                ApiMessage='Error';
            }
            else if(response.getStatusCode()==500){
                ApiMessage='Error';
            }
            else{
                System.debug(':: response response :: '+response);
                Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                System.debug(':: mapResults message :: '+mapResults);
                if(mapResults.containskey('message')){
                    ApiMessage=String.valueof(mapResults.get('message')); 
                }
                else {
                    ApiMessage='Error';
                }
            }
            Log.get().publish('Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'CreateBusinessCtrl.validateNumber', '');
            return ApiMessage;
        }
        catch(Exception ex)
        {       
            ApiMessage='Error';
            batchProcessUtil.sendErrorNotificationEmail('CreateBusinessCtrl.validateNumber', ex.getmessage());
            Log.get().publish(ex, 'CreateBusinessCtrl.validateNumber');
            return  ApiMessage; 
        }    
    }
    
    
    @AuraEnabled
    public static String addUser(String accountNumber,String oppId){
        
        String ApiMessage;
        
        try
        {    
            List<Opportunity> oppobj = [SELECT Account.Id,Business_Contact__r.Email,Business_Contact__r.Phone,Business_Contact__r.firstName,Business_Contact__r.lastname,Business_Type__c, Account.Birdeye_Entity__c FROM Opportunity WHERE Id =: oppId LIMIT 1];
            List<API_Config__c> listAPIConfig = [SELECT API_URL__c, Time_Out__c FROM API_Config__c WHERE Type__c = 'AddUserAPI'];
            System.debug(':: listMtd :: '+listAPIConfig);
            AddUserSMBRequest objrequest=new AddUserSMBRequest();
            
            
            objrequest.firstName=UserInfo.getFirstName();
            objrequest.lastName=UserInfo.getLastName();
            objrequest.userEmailId=UserInfo.getUserEmail();
            objrequest.phone=null;
            objrequest.userRole='owner';
            objrequest.userPassword=null;
            objrequest.sendInvite=true;
            
            
            
            RestResponseWrapper objRestWrap = new RestResponseWrapper();
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            
            String endPointUrl = listAPIConfig[0].API_URL__c;
            System.debug('::Add User endPointUrl :: '+endPointUrl);
            /*request.setEndpoint(endPointUrl);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');
            request.setHeader('business-id', accountNumber);*/
            //    request.setHeader('X-Bazaarify-Session-Token', tokenNumber);
            
            //String strObjRequest=JSON.stringify(objrequest);
            String strObjRequest=System.json.serialize(objrequest);
            //request.setBody(strObjRequest);       
            
            request = UtilityClass.createRequest('POST', endPointUrl, accountNumber, null, strObjRequest, oppobj[0].Account.Birdeye_Entity__c);
            request.setHeader('business-id', accountNumber);
            System.debug('::Add USer request :: '+strObjRequest);
            
            HttpResponse response = http.send(request);
            System.debug('::Add User response body :: '+response.getStatusCode());
            // Parse the JSON response
            if (response.getStatusCode() == 200){
                Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                System.debug(':: mapResults :: '+mapResults);
                System.debug(':: mapResults businessId :: '+mapResults.get('id'));
                if(mapResults.get('id')!=null || mapResults.get('id')!=''){
                    oppobj[0].Add_User_To_Dashboard__c=True;
                    update oppobj[0];
                    ApiMessage='Success';
                }
            }
            else if(response.getStatusCode()==503){
                ApiMessage='Service Unavailable,Please try after some time!';
            }
            else{
                Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                if(mapResults.containskey('message')){
                    ApiMessage=String.valueof(mapResults.get('message'));
                }
                else{
                    ApiMessage='There is some Problem!Please contact System Administrator';
                }
                System.debug(':: Error message in Add User:: '+mapResults.get('message'));
                
            }
            Log.get().publish('Request : '+request + '\n' +'Request body: '+strObjRequest+'\n'+'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'CreateBusinessCtrl.addUser', oppId);
            return ApiMessage;
        }
        catch(Exception ex)
        {    
            ApiMessage='There is some Problem!Please contact System Administrator';
            system.debug('--->>>>'+ex.getmessage());
            batchProcessUtil.sendErrorNotificationEmail('CreateBusinessCtrl.addUser', ex.getmessage());
            Log.get().publish(ex, 'CreateBusinessCtrl.addUser');
            return APiMessage;   
        }    
    }
    
    /*
* @description getCountryStatePickList:Method to get Country and State
* @return getCountryStatePickList
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
*/
    @AuraEnabled
    public static CountryStateWrapper getCountryStatePickList(){
        Map<String,List<string>> dependencyMap = new Map<String,List<string>>();
        List<string> listcountry=new List<string>();
        try{
            CountryStateWrapper wrapperObj=new CountryStateWrapper();
            wrapperObj.countryList.add('--Select--');
            wrapperObj.stateList.add('--Select--');
            
            Map<String, CountryStateDependency__c> mcs = CountryStateDependency__c.getAll();
            System.debug('Hi thsi'+mcs.values());
            
            for(CountryStateDependency__c str:mcs.values()){
                List<String> lststates=new List<string>();
                if(!dependencyMap.containskey(str.Country__c)){
                    lststates.add(str.State__c);
                    dependencyMap.put(str.Country__c,lststates);
                    System.debug('Country value'+str.State__c);
                }
                else{
                    List<String> addedstates=new List<string>();
                    addedstates=dependencyMap.get(str.Country__c);
                    addedstates.add(str.State__c);                   
                    dependencyMap.put(str.Country__c,addedstates);
                }
            }
            
            For(String str:dependencyMap.keyset()){
                wrapperObj.countryList.add(str);
                
            }
            
            For(List<String> strlist:dependencyMap.values()){
                wrapperObj.stateList.addall(strlist);
                
            }
            wrapperObj.stateList.sort();
            return wrapperObj;
            
        }
        catch(Exception e)
        {
            string error = e.getStackTraceString() + '~' + e.getMessage();throw new AuraHandledException(error);
        }
    }
    
    /*
* @description getStateofCountryPickList:Method to get State from Country
* @return getCountryStatePickList
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
* @param
*/
    
    @AuraEnabled
    public static CountryStateWrapper getStateofCountryPickList(String strcountry){
        Map<String,List<string>> dependencyMap = new Map<String,List<string>>();
        List<string> listState=new List<string>();
        try{
            CountryStateWrapper wrapperObj=new CountryStateWrapper();
            List<CountryStateWrapper> listWrap =new List<CountryStateWrapper>();
            Map<String, CountryStateDependency__c> mcs = CountryStateDependency__c.getAll();
            
            List<String> stateList = new List<String>();
            wrapperObj = getCountryStatePickList();
            if(String.isBlank(strcountry)){
                return wrapperObj;
            }
            System.debug('wrapperObj --> '+wrapperObj);
            wrapperObj.stateList = new List<String>();
            wrapperObj.stateList.add('--Select--');
            
            for(CountryStateDependency__c str:mcs.values()){
                List<String> lststates=new List<string>();
                if(String.isNotBlank(str.Country__c)){
                    String country = str.Country__c.toLowercase();
                    if(!dependencyMap.containskey(country)){
                        lststates.add(str.State__c);
                        dependencyMap.put(country,lststates);
                    }
                    else{
                        List<String> addedstates=new List<string>();
                        addedstates=dependencyMap.get(country);
                        addedstates.add(str.State__c);
                        dependencyMap.put(country,addedstates);
                        
                    }
                }
            }
            
            if(strcountry=='--Select--' || !dependencyMap.containsKey(strcountry.toLowercase())){
                //for(List<string> stlist:dependencyMap.values()){
                //  wrapperObj.stateList.addall(stlist);
                //  }
                if(!wrapperObj.stateList.contains('--Select--')) 
                    wrapperObj.stateList.add('--Select--');
                System.debug('When value is null'+listState);
                
            }
            else{
                wrapperObj.stateList.addall(dependencyMap.get(strcountry.toLowercase()));
                wrapperObj.stateList.sort();
            }
            return wrapperObj;
            
        }
        catch(Exception e)
        {
            string error = e.getStackTraceString() + '~' + e.getMessage();throw new AuraHandledException(error);
        }
    }
    
    @AuraEnabled
    public static String getSocialLinks(String accountNumber,String businessType){
        String ApiMessage='';      
        try
        {  
            if(businessType.equalsIgnoreCase('single location')){
                List<Account> listAccount = new List<Account>([SELECT Id, Name,accountNumber,Segment__c,Google_Invite__c,Facebook_Invite__c,LinkedIn_Invite__c,Instagram_Invite__c,ABN_NZBN_VAT_Number__c FROM Account WHERE accountNumber=:accountNumber AND Segment__c!='Channel']);
                AccountTriggerHandler_New.PopulateSocialinksOnAccounts(listAccount);
            }
            ApiMessage='Success';
            return  ApiMessage;
        }
        catch(Exception ex)
        {    
            ApiMessage='There is some Problem!Please contact System Administrator';
            batchProcessUtil.sendErrorNotificationEmail('CreateBusinessCtrl.getSocialLinks', ex.getmessage());
            Log.get().publish(ex, 'CreateBusinessCtrl.getSocialLinks');
            return APiMessage;   
        }    
    }
    
    
    /*@Description : Wrapper class contains the information about all the fields of a FieldSet

public class FieldSetMemberWrapperClass{

@AuraEnabled
public Boolean isDBRequired;
@AuraEnabled
public Boolean isRequired;
@AuraEnabled
public String fieldType;
@AuraEnabled
public String fieldLabel;
@AuraEnabled
public String fieldAPIName;
@AuraEnabled
public Opportunity oppFields;
@AuraEnabled
public List<Schema.PicklistEntry> pickListValues{get;set;}
@AuraEnabled
public List<String> listFieldNames;
}*/
    
    /*
* @description CountryStateWrapper:Method to get State from Country
* @return CountryStateWrapper
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
*/
    
    public class CountryStateWrapper{
        @AuraEnabled
        public List<String > countryList;
        @AuraEnabled
        public List<String > stateList;
        
        public String country;
        public String state;
        public Boolean isSelected;
        
        CountryStateWrapper(){
            this.countryList=new List<String>();
            this.stateList=new List<String>();
        }
    }
    
    /*
* @description RestResponseWrapper:Response Wrapper
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
*/
    public class RestResponseWrapper{
        
        @AuraEnabled
        public String retMessage;
        @AuraEnabled
        public String accNumber;
        @AuraEnabled
        public string token;
        @AuraEnabled
        public String retCode;
        @AuraEnabled
        public boolean duplicateAccount;
        @AuraEnabled
        public list<Account> accountIds;
        @AuraEnabled
        public String respStatus;
        @AuraEnabled
        public String respDetails;
        
        public RestResponseWrapper(){
            this.retMessage = '';
            this.accNumber = '';
            this.retCode='';
            this.duplicateAccount=false;
        }
    }
    
    /*
* @description CommonWrapper:Response Wrapper
* @Created Date:- 30th APRIL 2019
* @Author : Faisal khan
*/
    
    public class CommonWrapper{
        
        @AuraEnabled
        public Account objAcc;
        @AuraEnabled
        public Contact objCon;
        @AuraEnabled
        public Opportunity objOpp;
        @AuraEnabled
        public string contactEmail;
        @AuraEnabled
        public string businessType;
        @AuraEnabled
        public string token;
        
        public CommonWrapper(){
            this.objAcc = new Account();
            this.objCon = new Contact();
            this.objOpp = new Opportunity();
        }
    }
}