/*
    @Name:Faisal Khan
    @Userstory:BIRDEYE-61260
    @Change:New
    @Created Date:- 2nd feb 2020
    @Description :Controller class for fetching child accounts List and show their status
    */

public class IntegrationStatusController {

    String businessNumber;
    String product;
    string displayname{get;set;}
    string accountNumber;
    public List<WrapperOfDetail> allChildAccount{get;set;}

    public IntegrationStatusController(ApexPages.StandardController controller) {
        String businessNum= ApexPages.currentPage().getParameters().get('entprise_id');
        String productFeature= ApexPages.currentPage().getParameters().get('feature');
        string name=ApexPages.currentPage().getParameters().get('displayName');
        string enterpriseNumber=ApexPages.currentPage().getParameters().get('enterpriseNumber');
        System.debug('display product Status display'+displayname);
        this.businessNumber=businessNum;
        this.product=productFeature;
        this.accountNumber=enterpriseNumber;
        System.debug('custom consrtc');
        allChildAccount=new List<WrapperOfDetail>();
        System.debug('standard consrtc');
        getChildAccounts();
        
    }

    
    public String getdisplayname()
    {
        displayname =ApexPages.currentPage().getParameters().get('displayName');
        return displayname ;
    }
    
    
    public class WrapperOfDetail{
        public string Name{get;set;}
        public string accNumber{get; set;}
        public string status{get;set;}
        public Id Id{get;set;}
    }
    
    

    public void getChildAccounts(){
        
        try{
            
            List<API_Config__c> listAPIConfig = [SELECT API_URL__c,BirdEye_API_Key__c FROM API_Config__c WHERE Type__c = 'SubAccount_HealthStatus' LIMIT 1];
            System.debug(':: listMtd :: '+listAPIConfig);
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c:'';
           // BIRDEYE-104760 Global API key used in checkin APIs from Salesforce
           // endPointUrl=endPointUrl+'/'+businessNumber+'/'+product+'?api_key='+listAPIConfig[0].BirdEye_API_Key__c ;
           endPointUrl=endPointUrl+'/'+businessNumber+'/'+product;

            System.debug(':: endPointUrl :: '+endPointUrl);
            /*request.setEndpoint(endPointUrl);
            request.setMethod('GET');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');*/
            request = UtilityClass.createRequest('GET', endPointUrl, accountNumber, null, null, null);
            
            HttpResponse response = http.send(request);
            System.debug('Response Body'+response.getBody());

            System.debug(':: response body childaccounts :: '+response.getStatusCode());
            // Parse the JSON response
            if (response.getStatusCode() == 200){
                String s = response.getBody();
                if(s!=null && s!=''){
                    List<IntegrationStatusWrapper> accountWrapper = (List<IntegrationStatusWrapper>) JSON.deserialize(s, List<IntegrationStatusWrapper>.class);
                    System.debug('accountWrapper'+accountWrapper);
                    Set<String> setofBusinessNumber=new set<String>();
                    Map<String,String> mapofBusinessStatus=new Map<string,string>();

                    for(IntegrationStatusWrapper intobj:accountWrapper){
                        setofBusinessNumber.add(string.valueof(intobj.businessNumber));
                        mapofBusinessStatus.put(string.valueof(intobj.businessNumber),intobj.status);
                        System.debug('setofBusinessNumber'+setofBusinessNumber);


                    }
                    for(Account acc:[Select Id,AccountNumber,Name from Account where AccountNumber IN :setofBusinessNumber])    
                    {
                        WrapperOfDetail wrapdetail=new WrapperOfDetail();
                        wrapdetail.Id=acc.Id;
                        wrapdetail.Name=acc.Name;
                        wrapdetail.accNumber=acc.AccountNumber;
                        wrapdetail.status=mapofBusinessStatus.get(acc.AccountNumber);
                        System.debug('wrapdetail-->wrapdetail'+wrapdetail);

                        allChildAccount.add(wrapdetail);
                    }           
                }
                else{
                    ApexPages.addmessage(new ApexPages.message(ApexPages.severity.WARNING,'No records to Display'));          
                }
                
                System.debug('all child account'+allChildAccount);
            }
            
            else{
            
            }
        }
    
        Catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Controller > IntegrationStatusController.getChildAccounts\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'IntegrationStatusController.getChildAccounts'); 
        }
    }    

}