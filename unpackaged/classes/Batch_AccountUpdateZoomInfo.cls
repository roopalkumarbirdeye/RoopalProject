/*
* @Created Date:- 9th APRIL 2019
* @Description : This batch will call ZoomInfoRestCalloutCtrl to make callout from batch.
* @Company : BirdEye
* @Name : AccountUpdateZoomInfoBatch
*/
global class Batch_AccountUpdateZoomInfo implements Database.Batchable<sObject>, Database.AllowsCallouts, Database.stateful{
    
    public String query{get;set;}
    public API_Config__c apiConfig;
    public map<string,List<ZoomInfoAPI_Mapping__c>> mapTypetoConfig;
    public List<String> exception_List = new List<String>();

    
    public Batch_AccountUpdateZoomInfo(String ObjectType)
    {
        this.query = 'SELECT Id, Name, website, industry, Phone, description, Sub_Industry1__c, AnnualRevenue,'+
        'BillingStreet, BillingCity, BillingState, BillingPostalCode, BillingCountry,  NumberOfEmployees,'+
        'BillingLatitude, BillingLongitude FROM Account WHERE ';
        query = BatchProcessUtil.initQuery(query,ObjectType,'Query');
        System.debug('Final Query'+query);

        apiConfig = [SELECT API_URL__c, Time_Out__c FROM API_Config__c WHERE Type__c = 'ZoomInfo'];
        
        mapTypetoConfig = new map<string,List<ZoomInfoAPI_Mapping__c>>();
        
        for(ZoomInfoAPI_Mapping__c config : ZoomInfoAPI_Mapping__c.getall().values())
        {
            if(!mapTypetoConfig.containskey(config.type__c))
            mapTypetoConfig.put(config.type__c,new List<ZoomInfoAPI_Mapping__c>{config});
            else
            mapTypetoConfig.get(config.type__c).add(config);
        }
    }
    
    global Database.QueryLocator start(Database.BatchableContext startBc){
        return Database.getQueryLocator(query);
    }
    
    global void execute(Database.BatchableContext bc, List<Account> listAccounts){
        
        List<Account> lstacctoUpdate = new List<Account>();
        
        if(listAccounts != null && listAccounts.size() >0){
            try{
                Map<String, Object> mspStrToObj = new Map<String, String>();
                Set<String> setExtIndustry = new Set<String>();
                Httpresponse response;
                
                for(Account objAcc : listAccounts){
                    
                    account accObj = new Account(id=objAcc.id);
                    
                    lstacctoUpdate.add(accObj);                    
                    
                    //string dummy = '{"companyMatchResponse":{"inputParameters":{"parameter":{"name":"outputFieldOptions","value":"companyPhone,companyFax,companyRevenueNumeric,companyEmployeeRange"}},"matchResults":{"companyMatchResults":{"companyMatchResult":{"matchCompanyInput":{"uniqueInputId":"Zoom-1"},"companyMatches":{"companyRecord":[{"zoomCompanyUrl":"http://www.zoominfo.com/s/#!search/profile/company?companyId=56164531&targetid=profile","companyDetailXmlUrl":"https://partnerapi.zoominfo.com/partnerapi/v4/company/detail?CompanyID=56164531&pc=birdeye.client&key=c4896a42-7f2c-495c-b188-c7884560f3e8","companyName":"WoodburyCommonPremiumOutlets","companyPhone":"(845)344-3743","companyWebsite":"www.premiumoutlets.com","companyAddress":{"zip":10917,"country":"UnitedStates","city":"CentralValley","street":"498RedAppleCt.","state":"NewYork"},"companyDescription":"ConvenientlyaccessedfromNYCviatheNewYorkStateThruwayatexit16,Harriman,WoodburyCommonPremiumOutletsfeatures250ofthemostsoughtafter,high-endfashionanddesignerretailbrandsintheworldstoresincludingToryBurch,Nike,Celine,BottegaVeneta,PoloRalphLauren,MichaelKors,Burberry,Coach,TheNorthFaceandmoreallatsavingsof25%to65%everyday.ThenewlyrenovatedMarketHalloffersavarietyofgrab-and-gooptionsincludingChipotle,PretAManger,andPinkberryordineinatYO!Sushi,ShakeShack,andLePainQuotidien.AdditionalamenitiesarealsoofferedsuchasfreeWi-Fi,moreseating,andashoppertrolleytotransportyouaroundtheproperty.SurroundingareaincludesBearMountainStatePark,WestPoint,theNewburghWaterfront,MansionRidgeGolfCourse,StormKingArtCenter,AngryOrchardBrewery,andmore.FromtheentireteamatWoodburyCommonPremiumOutlets.WoodburyCommonPremiumOutletsislocatedinCentralValley,NewYorkat498RedAppleCtCentralValley,NY10917-6619andisopenMonday-Sunday,9AMto9PM.","companyEmployeeCount":49,"companyEmployeeCountRange":"20-50","companyIndustry":["Retail","DepartmentStores,ShoppingCenters&Superstores","Apparel&AccessoriesRetail"],"companyRevenueIn000s":9800,"companyRevenue":"$9.8Million","beIndustry":"Retail","beSubIndustry":"Retail","matchConfidence":100,"companyId":56164531,"companySIC":[513,51,5311,531,53],"companyNAICS":[452,45,4521,42,45211,424]}]}}}}}}';
                    response = ZoomInfoRestCalloutCtrl.makeGetCallout(objAcc,apiConfig);
                    
                    if(response.getstatuscode()==200)
                    {
                        
                        mspStrToObj = (Map<String, Object>)System.JSON.deserializeUntyped(response.getbody());
                        system.debug(mspStrToObj);
                        map<String,Object> companyMatchResponse = mspStrToObj<>null?(Map<String, Object>)mspStrToObj.get('companyMatchResponse'):null;
                        system.debug(companyMatchResponse);
                        map<String,Object> matchResults = companyMatchResponse<>null?(Map<String, Object>)companyMatchResponse.get('matchResults'):null;
                        system.debug(matchResults);
                        map<String,Object> companyMatchResults = matchResults<>null?(Map<String, Object>)matchResults.get('companyMatchResults'):null;
                        
                        map<String,Object> companyMatchResult = companyMatchResults<>null?(Map<String, Object>)companyMatchResults.get('companyMatchResult'):null;
                        system.debug(companyMatchResult );
                        map<String,Object> companyMatches = companyMatchResult<>null?(Map<String, Object>)companyMatchResult.get('companyMatches'):null;
                        List<Object> companyRecord =companyMatches<>null?(List<Object>)companyMatches.get('companyRecord'):null;
                        
                        Map<String,Object> companyRecordmap = companyRecord<>null?(Map<String, Object>)companyRecord.get(0):null;
                        
                        system.debug(companyRecordmap);
                        
                        if(companyMatches <> null)
                        {
                            
                            if(companyRecordmap<>null)
                            {                       
                                
                                for(string str : companyRecordmap.keyset())
                                {
                                    system.debug(Str);
                                    system.debug(mapTypetoConfig.get(str));
                                    system.debug(mapTypetoConfig);
                                    
                                    if(mapTypetoConfig.get(str)<>null)
                                    {
                                        
                                        for(ZoomInfoAPI_Mapping__c config : mapTypetoConfig.get(str))
                                        {
                                            system.debug(config.ZoomAPI_Field_Name__c);
                                            system.debug(companyRecordmap.get(config.ZoomAPI_Field_Name__c));
                                            
                                            if(str=='CompanyAddress')
                                            {
                                                map<string,Object> companyAddressMap =  (Map<String,Object>)companyRecordmap.get('companyAddress');
                                                system.debug(companyAddressMap.get(config.ZoomAPI_Field_Name__c));
                                                if(companyAddressMap <>null && companyAddressMap.get(config.ZoomAPI_Field_Name__c)<>null)
                                                {
                                                    accObj.put(config.ObjectAPI_Field_Name__c,String.valueof(companyAddressMap.get(config.ZoomAPI_Field_Name__c)));
                                                }
                                                
                                            }                                    
                                            else if(companyRecordmap.get(config.ZoomAPI_Field_Name__c)<>null)
                                            {
                                                system.debug(companyRecordmap.get(config.ZoomAPI_Field_Name__c));
                                                if(str=='companyRevenueIn000s')
                                                {
                                                    system.debug(Integer.valueOf(companyRecordmap.get(config.ZoomAPI_Field_Name__c))*1000);
                                                    accObj.put(config.ObjectAPI_Field_Name__c,Integer.valueOf(companyRecordmap.get(config.ZoomAPI_Field_Name__c))*1000);                                        
                                                }
                                                else if(str=='Employees')
                                                {
                                                    accObj.put(config.ObjectAPI_Field_Name__c,Integer.valueOf(companyRecordmap.get(config.ZoomAPI_Field_Name__c)));
                                                }
                                                else if(str=='beSubIndustry')
                                                {
                                                    system.debug(accObj);
                                                    Sub_Industry__c sub1 = new Sub_Industry__c(Sub_Industry_Name__c=String.valueof(companyRecordmap.get(config.ZoomAPI_Field_Name__c)));
                                                    accObj.putsobject(config.ObjectAPI_Field_Name__c,sub1);
                                                }
                                                else                                        
                                                accObj.put(config.ObjectAPI_Field_Name__c,companyRecordmap.get(config.ZoomAPI_Field_Name__c));
                                            }
                                        }
                                    }                
                                    
                                }
                                
                            }  
                        }
                    }  
                } 
                
                if(!lstacctoUpdate.isempty())       
                update lstacctoUpdate;  
                
            }catch(exception ex){
                exception_List.add(ex.getMessage()+'\n'+ex.getStackTraceString());
                Log.get().publish(ex, 'Batch_AccountUpdateZoomInfo.execute'); 
            }
            
        }
    }
    global void finish(Database.BatchableContext bc){
        // execute any post-processing operations
        batchProcessUtil.sendErrorNotificationEmail ('Batch_AccountUpdateZoomInfo', String.join(exception_List,'\n'));

    }
}