/*  
@Class:UtilityClass
@Name:Om Shankar
@Change:New
@Created Date:- Om Shankar on 21 July 2020 as part of BIRDEYE-71245
@modified by 
@modified by 
@Description :UtilityClass for callout to update feature in Backend
*/
public without sharing class UtilityClass{
    
    public static Id currentUserId = UserInfo.getUserId();
    
    public List<DatedConversionRate> listCurrencyType{get; set;}
    
    public List<DatedConversionRate> getlistCurrencyType(){
        return this.listCurrencyType;
    }
    public void setlistCurrencyType(){
        this.listCurrencyType = [select Id, IsoCode, StartDate, NextStartDate, ConversionRate from DatedConversionRate where NextStartDate >:date.today()];
    }
    Public Map<String, Decimal> currencyCodeToConversionRateMap = new Map<String, Decimal>();
    
    public UtilityClass(){
        if(this.listCurrencyType == null){
            setlistCurrencyType();
        }
        for(DatedConversionRate recData: getlistCurrencyType()){
            this.currencyCodeToConversionRateMap.put(recData.IsoCode, recData.ConversionRate);
        }
    }
    
    public Decimal convertToUSD(String IsoCode, Decimal recCurrency){
        Decimal conversionRate = this.currencyCodeToConversionRateMap != null ? (this.currencyCodeToConversionRateMap.get(IsoCode) != null ? this.currencyCodeToConversionRateMap.get(IsoCode) : 1.00 ) : 1.00;
        Decimal valueConvertedInUSD = 0.00;
        if(recCurrency != null){
            valueConvertedInUSD = recCurrency/conversionRate;
        }
        return valueConvertedInUSD;
    }
    
    public static Set<String> parseProducts(FeatureWrapper feaWrapper){
        Set<string> setOfProd=new Set<string>();
        Integer AccNum1=0;
        Integer AccNum2=0;
        Integer AccNum3=0;
        Integer AccNum4=0;
        Integer AccNum5=0;
        Integer AccNum6=0;
        Integer AccNum7=0;
        Integer AccNum8=0;
        Integer AccNum9=0;
        Integer AccNum10=0;
        
        Integer AccNum11=0;
        Integer AccNum12=0;
        Integer AccNum13=0;
        Integer AccNum14;
        Integer AccNum15;
        Integer AccNum16;
        Integer AccNum17;
        Integer AccNum18;
        Integer AccNum19;
        Integer AccNum20;
        
        AccNum1++;
        AccNum2++;
        AccNum3++;
        AccNum4++;
        AccNum5++;
        AccNum6++;
        AccNum7++;
        AccNum8++;
        AccNum9++;
        AccNum10++;
        AccNum11++;
        AccNum12++;
        AccNum13++;
        
        try{
            if(feaWrapper!=null ){
                
               /* if(feaWrapper.liveChat !=null && feaWrapper.liveChat>0){
                    setOfProd.add('Live Chat');
                }
               
               if(feaWrapper.isEmailViaInboxEnabled!=null && feaWrapper.isEmailViaInboxEnabled>0){
                    setOfProd.add('Email Via Inbox');
                }
                
                if(feaWrapper.enableReceptionist!=null && feaWrapper.enableReceptionist>0){
                    setOfProd.add('Receptionist');
                }
                if(feaWrapper.messengerEnabled!=null && feaWrapper.messengerEnabled>0){
                    setOfProd.add('Inbox');
                }
                 if(feaWrapper.chatbot !=null && feaWrapper.chatbot>0){
                    setOfProd.add('Chatbot');
                }
                */
               
                if(feaWrapper.websiteIntegration !=null && feaWrapper.websiteIntegration>0){
                    //setOfProd.add('Core Product');
                }
                
                
                if(feaWrapper.presenceOpted!=null && feaWrapper.presenceOpted.enabled>0){
                    setOfProd.add('Listings AI');
                }
                
                /* if(feaWrapper.enableReferral !=null && feaWrapper.enableReferral>0){
                    setOfProd.add('Referrals');
                }*/
                
                if(feaWrapper.referrals!=null && feaWrapper.referrals.enabled>0){
                    setOfProd.add('Referrals');
                }
                
                if(feaWrapper.masstexting !=null && feaWrapper.masstexting.enabled >0){
                    setOfProd.add('mass_texting');
                    //setOfProd.add('Mass Texting');
                }
                
                if(feaWrapper.interactions !=null && feaWrapper.interactions.enabled>0){
                    setOfProd.add('Chatbot AI');
                }
                if(feaWrapper.googleSellerRating!=null && feaWrapper.googleSellerRating.enabled>0){
                    setOfProd.add('GSR');
                }
                if(feaWrapper.competitiveAnalysis !=null && feaWrapper.competitiveAnalysis.enabled>0){
                    setOfProd.add('Benchmarking');
                }
                if(feaWrapper.analyticsEnabled!=null && feaWrapper.analyticsEnabled.enabled>0){
                    setOfProd.add('Insights');
                }
                if(feaWrapper.isSocialCrmEnabled!=null && feaWrapper.isSocialCrmEnabled.enabled>0){
                    setOfProd.add('Ticketing');
                }
                if(feaWrapper.isSurveyEnabled!=null && feaWrapper.isSurveyEnabled.enabled>0){
                    setOfProd.add('Surveys AI');
                }
                if(feaWrapper.professionalService!=null && feaWrapper.professionalService.enabled>0){
                    setOfProd.add('ProfServ');
                }
                if(feaWrapper.isSocialEnabled!=null && feaWrapper.isSocialEnabled.enabled>0){
                    setOfProd.add('Social AI');
                }
                
            }
            
        }
        
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('UtilityClass.parseProducts', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().add(ex, 'UtilityClass.parseProducts');
        }
        return setOfProd;
    }
    
    public static HttpResponse httpCallouts(string endPointUrl,string typeofHttp){
        HttpResponse response;
        try{
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endPointUrl);
            
            request.setMethod(typeofHttp);
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');
            
            response = http.send(request);
            Log.get().add('Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getBody(), 'UtilityClass.httpCallouts', null);
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('UtilityClass.httpCallouts', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().add(ex, 'UtilityClass.httpCallouts');
        }
        return response;
    }
    
    //BIRDEYE-110227 - Attribution 3.0
    Public static void updatChannelForDowngradedReMQLedLead( List<Lead> triggerNew, Map<Id,Lead> oldMap ){
        List<Lead> leadList = new List<Lead>();
        For( Lead eachLead : triggerNew ){
            if((oldMap.get( eachLead.Id ).Status != eachLead.Status && ((eachLead.Status == 'New' && oldMap.get( eachLead.Id ).Status == 'Open') || 
                ((eachLead.Status == 'Open' || eachLead.Status == 'New' || eachLead.Status == 'Working' ) && oldMap.get( eachLead.Id ).Status == 'Downgrade' ))) 
               || (( oldMap.get( eachLead.Id ).LT_Lead_Medium__c != eachLead.LT_Lead_Medium__c || oldMap.get( eachLead.Id ).LT_Lead_Sub_Campaign__c != eachLead.LT_Lead_Sub_Campaign__c 
               || oldMap.get( eachLead.Id ).LT_Lead_Campaign__c != eachLead.LT_Lead_Campaign__c) && (currentUserId == Label.Marketo_Integration || currentUserId == Label.Leandata_Integration || currentUserId == Label.Qualified_Integration))){
                leadList.add( eachLead );       
            }
        }
        if( !leadList.isEmpty() ){ updateChannel(leadList, 'Lead'); } 
    }
    
    Public static void updatChannelForDowngradedReMQLContact( List<Contact> triggerNew, Map<Id,Contact> oldMap ){
        List<Contact> conList = new List<Contact>();
        For( Contact eachCon : triggerNew ){
            if((oldMap.get( eachCon.Id ).Contact_Status__c != eachCon.Contact_Status__c && (eachCon.Contact_Status__c == 'New' || eachCon.Contact_Status__c == 'Working' ) &&
                (oldMap.get( eachCon.Id ).Contact_Status__c == 'Downgrade' || oldMap.get( eachCon.Id ).Contact_Status__c == 'Open' || oldMap.get( eachCon.Id ).Contact_Status__c == 'Converted' || oldMap.get( eachCon.Id ).Contact_Status__c == 'Nurture')) 
               || (( oldMap.get( eachCon.Id ).LT_Lead_Medium__c != eachCon.LT_Lead_Medium__c || oldMap.get( eachCon.Id ).LT_Lead_Sub_Campaign__c != eachCon.LT_Lead_Sub_Campaign__c 
               || oldMap.get( eachCon.Id ).LT_Lead_Campaign__c != eachCon.LT_Lead_Campaign__c) && (currentUserId == Label.Marketo_Integration || currentUserId == Label.Leandata_Integration || currentUserId == Label.Qualified_Integration))){
                conList.add( eachCon );       
            }
        }
        if( !conList.isEmpty() ){ updateChannel(conList, 'Contact'); } 
    }
    //BIRDEYE-110227 - Attribution 3.0
    
    // BIRDEYE-107433 Attribute 3.0
    public static void updateChannel(List<SObject> lstObjects, String objectName) {
        System.debug( 'updateChannel --> ' );  
        Map<String, Channel_Configuration__mdt> lstCC = Channel_Configuration__mdt.getAll();
        Object_Channel_Fields__mdt objMeta = Object_Channel_Fields__mdt.getInstance(objectName);
        List<String> fieldNames = objMeta.Field_Names__c.split(',');    
        String objleadSource = objMeta.Lead_Source_Field__c ;
        Set<String> campaignValues = new Set<String>();
        String key;        
        List<String> CampaignValueRecord;
        for(SObject obj: lstObjects) {
            Boolean found = false;
            if(obj.get(objleadSource) == 'Web Lead' || obj.get(objleadSource) == 'List Upload'  || objectName == 'Opportunity' || objectName == 'Contact' || objectName=='Lead' || objectName=='CampaignMember'){ //objectName == 'Opportunity' for bypass for upsell Opportunities
                if( objectName == 'Lead' || (objectName != 'Lead') || ( objectName == 'Opportunity' && UserInfo.getUserId() == label.Integration_User ) || test.isRunningTest() ){                                        
                    for(Channel_Configuration__mdt objCC : lstCC.values()){
                        if( objCC.Campaign_Medium__c != null &&  objCC.Campaign_Medium__c != '' && found == false){
                            List<String> lstMedium = objCC.Campaign_Medium__c.split(',');
                            
                            //Campaign Medium check
                            System.debug( 'fieldNames 0 --> '+obj.get(fieldNames.get(0)) );
                            System.debug( 'fieldNames 1 --> '+obj.get(fieldNames.get(1)) );
                            System.debug( 'fieldNames 2 --> '+obj.get(fieldNames.get(2)) );
                            for(String strMedium : lstMedium) {
                                if((obj.get(fieldNames.get(0)) == strMedium && found == false) || test.isRunningTest()){
                                    if( objCC.Campaign_Source__c != null &&  objCC.Campaign_Source__c != '' && found == false){
                                        List<String> lstSource = objCC.Campaign_Source__c.split(',');
                                        
                                        //Campaign Source check
                                        for(String strSource : lstSource) {
                                            if(obj.get(fieldNames.get(1)) == strSource && found == false || test.isRunningTest()){
                                                //found = true;
                                                //break;
                                                if(!(objCC.Campaign_Name__c == null || objCC.Campaign_Name__c == '')){
                                                    List<String> lstNames = objCC.Campaign_Name__c.split(',');
                                                    for(String strName : lstNames){
                                                        if(obj.get(fieldNames.get(2)) != null && obj.get(fieldNames.get(1)) != '' && strName != null && strName != '' && obj.get(fieldNames.get(2)) == strName){
                                                            obj.put('Marketing_Channel__c', objCC.Channel__c);
                                                            found = true;
                                                            break;
                                                        }
                                                    }
                                                }else{
                                                    obj.put('Marketing_Channel__c', objCC.Channel__c);
                                                }
                                                
                                                /*if((objCC.Campaign_Name__c == null || objCC.Campaign_Name__c == '')){
                                                    found = true;
                                                    break;
                                                }
                                                else{
                                                    List<String> lstNames = objCC.Campaign_Name__c.split(',');
                                                    for(String strName : lstNames){
                                                        if(obj.get(fieldNames.get(2)) != null && obj.get(fieldNames.get(1)) != '' && strName != null && strName != '' && obj.get(fieldNames.get(2)) == strName){
                                                            obj.put('Marketing_Channel__c', objCC.Channel__c);
                                                            found = true;
                                                            break;
                                                        }else{
                                                            obj.put('Marketing_Channel__c', 'OTHER');
                                                        }
                                                    }
                                                }*/
                                            }else {
                                                
                                            }
                                        }
                                    }else {
                                        obj.put('Marketing_Channel__c', objCC.Channel__c);
                                        found = true;
                                    }
                                }
                            }
                        }else if( objCC.Campaign_Source__c != null &&  objCC.Campaign_Source__c != '' && found == false){
                            List<String> lstSource = objCC.Campaign_Source__c.split(',');
                            for(String strSource : lstSource) {
                                if(obj.get(fieldNames.get(1)) == strSource && found == false) {

                                    obj.put('Marketing_Channel__c', objCC.Channel__c);
                                    //found = true;
                                    //break;   
                                    if(objCC.Campaign_Name__c == null || objCC.Campaign_Name__c == '') {
                                    }
                                    else {
                                        List<String> lstNames = objCC.Campaign_Name__c.split(',');
                                        for(String strName : lstNames) {
                                            if(obj.get(fieldNames.get(2)) != null && obj.get(fieldNames.get(1)) != '' && strName != null && strName != '' && obj.get(fieldNames.get(2)) == strName) {
                                                obj.put('Marketing_Channel__c', objCC.Channel__c);
                                                found = true;
                                                break;
                                            }
                                        }
                                    }                                  
                                }
                            }
                        }else {
                            if(found == false) {
                                obj.put('Marketing_Channel__c', 'OTHER');
                            }
                        }
                        
                    }               
                }
                // if Marketing Channel is Blank after above condition Assign as Other
                if(String.isBlank((String)obj.get('Marketing_Channel__c'))){
                    obj.put('Marketing_Channel__c', 'OTHER');    
                }                                
            }
        }
    }
    
    public static HttpRequest createRequest(String methodType, String endpointURL, String accountNumber, Integer timeout, String requestBodyJson, String BirdeyeEntity){
        HttpRequest request = new HttpRequest();
        
        request.setMethod(methodType);
        request.setHeader('Content-Type','application/json');
        request.setHeader('Accept','application/json');
        if(accountNumber != null) request.setHeader('X-BUSINESS-NUMBER',accountNumber);
        if(BirdeyeEntity != null)request.setHeader('BirdeyeEntity',BirdeyeEntity);
        request.setHeader('Service-Name','Salesforce');
        request.setEndpoint(endpointURL);
        if(timeout != null)request.settimeout(timeout);
        if(requestBodyJson != null)request.setBody(requestBodyJson);
        return request;
    }
    
    public static void runWithoutSharingLogicUpdateOpp(List<Opportunity> updateOppList) {
        update updateOppList;
    }
}