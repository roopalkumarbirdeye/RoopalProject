/**
 * @description : This class is used to make an API callout to send Brand Profile Link data to an external system.
 * @author      : Birdeye
 * @date        : Sep 15, 2025 updated by Om Shankar to send extra params businessNumber to API callout.
 */
public without sharing class BrandProfileLinkAPICallout {
    @InvocableMethod
    /**
     * @description : This method is used to make an API callout to send Brand Profile Link data to an external system.
     * @param       : List of AccountDetailsRequest objects containing account ID and user ID.
     * @return      : List of FlowOutput objects containing the status code of the HTTP response.
     */
    public static FlowOutput[] sendBrandProfileLinkAPI(List<AccountDetailsRequest> requestDataList){
        FlowOutput[] results = new List<FlowOutput>();
        try{
            List<Account> accounts = [SELECT Id,AccountNumber, Location_URL__c,Industry, Root_Domain_Name__c, Sub_Industry1_Name__c,Sub_Industry1__c, Sub_Industry1__r.Name, Actual_Locations__c, Name, Phone, Website, Type, Domain_Name__c, Segment__c,
                                      BillingCity,BillingCountry,BillingPostalCode,BillingState,BillingStreet,Birdeye_Entity__c, OwnerId, Owner.Name, Owner.Email FROM Account WHERE Id =:requestDataList[0].AccId];

            List<User> us = [SELECT Id, Name, Email FROM User WHERE Id =:requestDataList[0].userId LIMIT 1];
            string endPointUrl;
            API_Config__c apiConfig = API_Config__c.getInstance('BrandProfileLinkAPICallout');
            endPointUrl = apiConfig!=null ?apiConfig.API_URL__c:'';
            //address wrapper class object to set the request body
            BillingAddressWrapper baObj = new BillingAddressWrapper();
            baObj.billingCity = accounts[0].BillingCity != null ? accounts[0].BillingCity : '';
            baObj.billingCountry = accounts[0].BillingCountry != null ? accounts[0].BillingCountry : '';
            baObj.billingPostalCode = accounts[0].BillingPostalCode != null ? accounts[0].BillingPostalCode : '';
            baObj.billingState = accounts[0].BillingState != null ? accounts[0].BillingState : '';
            baObj.billingStreet = accounts[0].BillingStreet != null ? accounts[0].BillingStreet : '';
            //main wrapper class object to set the request body
            BrandProfileWrapper wrapObj = new BrandProfileWrapper();
            wrapObj.businessNumber=accounts[0].accountNumber;
            wrapObj.accountId = accounts[0].Id;
            wrapObj.locationURL = accounts[0].Location_URL__c;
            wrapObj.businessLocations = accounts[0].Actual_Locations__c;
            wrapObj.name = accounts[0].Name;
            wrapObj.phoneNumber = accounts[0].Phone;
            wrapObj.type = accounts[0].Type;
            wrapObj.website = accounts[0].Website;
            wrapObj.domainName = accounts[0].Domain_Name__c;
            wrapObj.segment = accounts[0].Segment__c;
            wrapObj.userId = us[0].Id;
            wrapObj.userEmailId = us[0].Email;
            wrapObj.userName = us[0].Name;
            wrapObj.rootDomain = accounts[0].Root_Domain_Name__c;
            wrapObj.industry = accounts[0].Industry;
            wrapObj.subIndustry = (accounts[0].Sub_Industry1__c != null) ? accounts[0].Sub_Industry1__r.Name : '';
            wrapObj.birdeyeEntity = accounts[0].Birdeye_Entity__c;
            wrapObj.accountOwnerId = accounts[0].OwnerId;
            wrapObj.accountOwnerName = accounts[0].Owner.Name;
            wrapObj.accOwnerEmailId = accounts[0].Owner.Email;
            wrapObj.billingAddress = baObj;
            System.debug('setBody : '+JSON.serializepretty(wrapObj));
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            //Utility class method to create the HTTP request
            request = UtilityClass.createRequest('POST', endPointUrl, accounts[0].AccountNumber, 20000, JSON.serializepretty(wrapObj), accounts[0].Birdeye_Entity__c);
            HttpResponse response = http.send(request);
            //System.debug('StatusCode :'+response.getStatusCode());
            results.add(new FlowOutput(String.valueOf(response.getStatusCode())));
            // Parse the JSON response
            /*if (response.getStatusCode() == 200){
                //system.debug('Successfull Request Sent');
            }
            else{
                System.debug('getbody :'+response.getbody());
                //batchProcessUtil.sendErrorNotificationEmail ('BrandProfileLinkAPICallout.sendBrandProfileLinkAPI-->Http callout', request+'\n');
            }*/
            //logging the request and response in custom object
            Log.get().add('Request : '+request+'\n'+'Request body: '+JSON.serializepretty(wrapObj)+'\n'+'Status code : '+response.getStatusCode(), 'BrandProfileLinkAPICallout.sendBrandProfileLinkAPI', requestDataList[0].AccId);
            Log.get().publish();
        }
        catch(exception e){
            results.add(new FlowOutput(''));
            //System.debug('Error : '+e.getmessage());
        }
        return results;
    }
    /**
     * @description : Input class to get the account ID and user ID from flow.
     */
    public class AccountDetailsRequest{
        @InvocableVariable(required=true)
        public String userId;
        @InvocableVariable(required=true)
        public String accId;
    }
   /**
     * @description : Wrapper class to set the account details in request body.
     */
    public class BrandProfileWrapper{
        public Id accountId;
        public String locationURL;
        public double businessLocations;
        public String name;
        public String phoneNumber;
        public String type;
        public String website;
        public String domainName;
        public String segment;
        public Id userId;
        public String userEmailId;
        public String userName;
        public String rootDomain;
        public String industry;
        public String subIndustry;
        public String accountOwnerId;
        public String accountOwnerName;
        public String birdeyeEntity;
        public String accOwnerEmailId;
        public BillingAddressWrapper billingAddress;
        public String businessNumber;
    }
    /**
     * @description : Wrapper class to set the billing address in request body.
     */
    public class BillingAddressWrapper {
        public String billingCity;
        public String billingCountry;
        public String billingPostalCode;
        public String billingState;
        public String billingStreet;
    }
    /**
     * @description : Output class to send the status code of HTTP response to flow.
     */
    public class FlowOutput{
        @InvocableVariable public String statusCode;
        /**
         * @description Constructor for FlowOutput class.
         * @param statusCode The status code of the HTTP response.
         */
        public FlowOutput(String statusCode){
            this.statusCode = statusCode;
            //this.ErrorMsg = ErrorMsg;
        }
    }
}