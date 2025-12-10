public class LocationLevelBillingController {

    
    @auraEnabled
    public static ResultWrap getLocationData(String oppId, Integer purchasedLocation){
        ResultWrap resWrap = new ResultWrap();
        resWrap.stausType = 'success';
        resWrap.message = '';
        try{
            
            LIST<LocationDataWrap> listlocationDataWrap = new LIST<LocationDataWrap>();
            Opportunity oppObject = new Opportunity();
            LIST<OPPORTUNITY> listOpp= new LIST<OPPORTUNITY>([SELECT Id,Account.AccountNumber, Type, Billing_Option_Type__c,Location_Level_Billing_Data__c FROM Opportunity WHERE Id=:oppId]);
            if(listOpp.size()>0){
                //resWrap = fetchalllocations('171889840539142');
                resWrap = fetchalllocations(listOpp[0].Account.AccountNumber);
                if(resWrap.stausType=='success'){
                    if(resWrap.message!=''){
                		LIST<LocationDataWrap> LocationDataWrap2  = (LIST<LocationDataWrap>) JSON.deserialize(resWrap.message, LIST<LocationDataWrap>.class);                    
                    	if(!String.isBlank(listOpp[0].Location_Level_Billing_Data__c)){
                        	LIST<LocationDataWrap> listlocationDataWrapExisting = (LIST<LocationDataWrap>) JSON.deserialize(listOpp[0].Location_Level_Billing_Data__c, LIST<LocationDataWrap>.class);                    
                            //Set<String> locations= new set<String>();
                            MAP<STRING,LocationDataWrap> mapListWrap = new MAP<STRING,LocationDataWrap>();
                            if(listlocationDataWrapExisting!=null){
                                for(LocationDataWrap locwrap: listlocationDataWrapExisting){
                                    mapListWrap.put(locwrap.businessnumber,locwrap);
                                }
                            }

                            for(LocationDataWrap locwrap2 : LocationDataWrap2){
                                if(mapListWrap.containsKey(locwrap2.businessnumber)){
                                    listlocationDataWrap.add(new LocationDataWrap(locwrap2.name,locwrap2.businessnumber,mapListWrap.get(locwrap2.businessnumber).paymentStatus,mapListWrap.get(locwrap2.businessnumber).isSelected,purchasedLocation));
                                }else{
                                    listlocationDataWrap.add(new LocationDataWrap(locwrap2.name,locwrap2.businessnumber,'Not Paid',false,purchasedLocation));
                                }
                            }
                            
                        }else{
                            if(LocationDataWrap2!=null && LocationDataWrap2.size()>0){
                               for(LocationDataWrap locwrap2 : LocationDataWrap2){
                                	listlocationDataWrap.add(new LocationDataWrap(locwrap2.name,locwrap2.businessnumber,'Not Paid',false,purchasedLocation));
                            	}
                            }else{
                                resWrap.stausType = 'warning';
                        		resWrap.message= 'Locations not found. Please select the "Create Locations in BE Dashboard" button to proceed.';
                            }
                        }
                    
                    }else{
                        resWrap.stausType = 'warning';
                        resWrap.message= 'Locations not found. Please select the "Create Locations in BE Dashboard" button to proceed.';
                    }
                }
            }
            //[{"businessnumber":"171896355016170","name":"c1data"},{"businessnumber":"171896365167481","name":"c2data"}]    
            //listOpp[0].Location_Level_Billing_Data__c = json.serialize(listlocationDataWrap);
            //update listOpp[0];
            resWrap.oppObject = listOpp[0];
            resWrap.listLocationDataWrap = listlocationDataWrap;
        }catch (Exception ex){
            resWrap.stausType = 'error';
            resWrap.message = ex.getStackTraceString();
        }
        return resWrap ;
    
    }
    
    @auraEnabled
    public static ResultWrap selectLocationData(String oppId, String selectedData, String billingOptionType){
            ResultWrap resWrap = new ResultWrap();
            resWrap.stausType = 'success';
            resWrap.message = '';
       try{
            Opportunity oppObject = new Opportunity();
            oppObject.Id = oppId;
            oppObject.Location_Level_Billing_Data__c = selectedData;
            oppObject.Billing_Option_Type__c = billingOptionType;
           	OpportunityTriggerHandler_New.forResetVRFlag = true;
            update oppObject;
        }catch(Exception ex){
            errorData(ex,resWrap);
            
        }
        return resWrap;
    }
    
    
    @AuraEnabled
    public static ResultWrap fetchalllocations(String accountNumber) {
        ResultWrap resWrap = new ResultWrap();
        resWrap.stausType = 'success';
        resWrap.message = '';
        try{
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            String url = 'https://qabizappsapi.birdeye.com/operations/location/fetchalllocationsfromdashboard?accountCode='+accountNumber;
            API_Config__c apiConfig = API_Config__c.getInstance('fetchalllocationsfromdashboard');
            if(apiConfig!=null && apiConfig.Enabled__c==true){
                url = apiConfig.API_URL__c+accountNumber;
            }
            req.setTimeout(60000);
            req.setEndpoint(url);
            req.setMethod('GET');
            HttpResponse res = h.send(req);
            system.debug('************'+res.getBody());
            if(res.getStatusCode()==200){
                
              resWrap.stausType = 'success';
              resWrap.message = res.getBody();
                
            }else{
				resWrap.stausType = 'error';
            	resWrap.message = res.getBody();
            }

        }catch(Exception ex){
            errorData(ex,resWrap);
        	
        }
        return resWrap;
    }
    
    
    @auraEnabled
    public static ResultWrap addNewLocation(String accountNumber,String locationData){
        ResultWrap resWrap = new ResultWrap();
        resWrap.stausType = 'success';
        resWrap.message = '';
        try{
            MAP<STRING,LIST<LocationWrap>> mapLocations = new MAP<STRING,LIST<LocationWrap>>();
            LIST<LocationWrap> listlocationForInsert = new LIST<LocationWrap>();
        	LIST<LocationWrap> listlocationWrapExisting = (LIST<LocationWrap>) JSON.deserialize(locationData, LIST<LocationWrap>.class);
            for(LocationWrap locWrap: listlocationWrapExisting){
                if(locWrap.message!='Location successfully added.'){
                    if(locWrap.isCorporateVal==true){
                        locWrap.isCorporate = 1;
                    }else{
                        locWrap.isCorporate = 0;
                    }
                    locWrap.phone = locWrap.isdCode+''+locWrap.phoneNumberOnly;
                	listlocationForInsert.add(locWrap);
                }
                
            }

            mapLocations.put('locations',listlocationForInsert);
            system.debug(JSON.serialize(mapLocations));
           // String url = 'https://qabizappsapi.birdeye.com/operations/location/add/enterprisechildlocation?enterpriseId='+accountNumber;
            String url = 'https://qabizappsapi.birdeye.com/operations/location/add/bulk/enterprisechildlocation?enterpriseId='+accountNumber;
            API_Config__c apiConfig = API_Config__c.getInstance('enterprisechildlocation');
            if(apiConfig!=null && apiConfig.Enabled__c==true){
                url = apiConfig.API_URL__c+accountNumber;
            }
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint(url);
            req.setTimeout(60000);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json;charset=UTF-8');
            req.setBody(JSON.serialize(mapLocations));
            HttpResponse res = h.send(req);
            system.debug(res.getBody());
            if(res.getStatusCode()==200){
                resWrap.stausType = 'success';
                resWrap.message = res.getBody();
                
            }else{
                resWrap.stausType = 'error';
                resWrap.message = res.getBody();
            }
           
        }catch(Exception ex){
            errorData(ex,resWrap);
        	
        }
        return resWrap;
    }
    
    @auraEnabled
    public static ResultWrap getLocationCountryCode(){
        ResultWrap resWrap = new ResultWrap();
        resWrap.stausType = 'success';
        resWrap.message = '';
        try{

            String url = 'https://qabizappsapi.birdeye.com/operations/location/countryandphonecode';
            API_Config__c apiConfig = API_Config__c.getInstance('countryandphonecode');
            if(apiConfig!=null && apiConfig.Enabled__c==true){
                url = apiConfig.API_URL__c;
            }
            Http h = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint(url);
            req.setTimeout(60000);
            req.setMethod('GET');
            HttpResponse res = h.send(req);
            if(res.getStatusCode()==200){
                
              resWrap.stausType = 'success';
              resWrap.message = res.getBody();
                
            }else{
				resWrap.stausType = 'error';
            	resWrap.message = res.getBody();
            }
            
        }catch(Exception ex){
            errorData(ex,resWrap);
        	
        }
        return resWrap;
    }
    
    @auraEnabled
    public static ResultWrap isValidForChangeData(String oppId){
        ResultWrap resWrap = new ResultWrap();
        resWrap.stausType = 'success';
        resWrap.message = '';
        try{
            LIST<OPPORTUNITY> listOpp= new LIST<OPPORTUNITY>([SELECT Id, Type, Billing_Option_Type__c,Location_Level_Billing_Data__c FROM Opportunity WHERE Id=:oppId]);
			if(listOpp.size()>0){
            	resWrap.oppObject = listOpp[0];
            }
            
            
        }catch(Exception ex){
           errorData(ex,resWrap);
        	
        }
        return resWrap;
    }
    
    public static void errorData(Exception ex,ResultWrap resWrap){
        resWrap.stausType = 'error';
        resWrap.message = ex.getMessage();
    }
    
	public class ResultWrap{
        @auraEnabled
        public String stausType {get; set;}
        @auraEnabled
        public String message {get; set;}
        @auraEnabled
        public String billingOption {get; set;}
        @auraEnabled
        public LIST<LocationDataWrap> listLocationDataWrap{get; set;}
        @auraEnabled
        public Opportunity oppObject {get; set;}
       
    }
    
    public class LocationDataWrap{
        @auraEnabled
        public String businessnumber {get; set;}
        @auraEnabled
        public String name {get; set;}
        @auraEnabled
        public Boolean isSelected {get; set;}
        @auraEnabled
        public String paymentStatus {get; set;}
        @auraEnabled
        public String remarks {get; set;}
        @auraEnabled
        public Integer numLocation {get; set;}
        
        
        public LocationDataWrap(String locName, String locNumber,String status,Boolean isSelected,Integer noOfLocation){

            this.name = locName;
            this.businessnumber = locNumber;
            this.paymentStatus = status;
            this.isSelected = isSelected;
            this.remarks = '';
            this.numLocation =noOfLocation ;

        }
    }
    

    
    public class LocationWrap{
        @auraEnabled
        public String name {get; set;}
        @auraEnabled
        public String countryCode {get; set;}
        @auraEnabled
        public String phone {get; set;}
        @auraEnabled
        public String phoneNumberOnly {get; set;}
        @auraEnabled
        public String phoneLabel {get; set;}
        @auraEnabled
        public String zip {get; set;}
        @auraEnabled
        public String alias {get; set;}
        @auraEnabled
        public boolean isCorporateVal {get; set;}
        @auraEnabled
        public Integer isCorporate {get; set;}
        @auraEnabled
        public String isdCode {get; set;}
        @auraEnabled
        public String message {get; set;}
        
        
    }
}