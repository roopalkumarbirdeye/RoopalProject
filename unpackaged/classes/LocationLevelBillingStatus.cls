@RestResource(urlMapping='/LocationLevelBillingStatus/V2/*') 
global with sharing class LocationLevelBillingStatus {
    
       /***********************Method starts here***************************
* Method Name : doPost
* Arguments   : none
* Purpose     : To be called on POST request
**********************************************************************/
    @HttpPost 
    global static CPQ_RestOnboardingPaymentInfo.ResponsePost doPost(){
        string successMessage;
        string code='400';
        try
        {
            String bodyStr = RestContext.request.requestBody.toString();
            system.debug('Request Body--->'+bodyStr );
            RequestWrapper request = (RequestWrapper)JSON.deserialize(bodyStr, RequestWrapper.class);
            String opportunityId;
            string responsecode;
            
            if(request.opportunityId<> null)
            {   
                responsecode=UpdatePostData(request);
                if(responsecode=='200'){
                    code=responsecode;
                    Log.get().publish('Request :'+JSON.serialize(request)+'\n'+'Code : '+code+'\n'+'Message : '+successMessage, 'RestOnboadingPaymentInfo.doPost', request.opportunityId);
                    return new CPQ_RestOnboardingPaymentInfo.ResponsePost(code, successMessage,request.opportunityId);
                }
                
                else{
                    code=responsecode;
                    Log.get().publish('Request :'+JSON.serialize(request)+'\n'+'Code : '+code+'\n'+'Message : '+successMessage, 'RestOnboadingPaymentInfo.doPost', request.opportunityId);
                    return new CPQ_RestOnboardingPaymentInfo.ResponsePost(code,successMessage,request.opportunityId);
                }
                
            }
            code='400';
            Log.get().publish('Request :'+JSON.serialize(request)+'\n'+'Code : '+code+'\n'+'Message : '+'Incorrect Request Data', 'LocationLevelBillingStatus.doPost', request.opportunityId);
            return new CPQ_RestOnboardingPaymentInfo.ResponsePost(code,'Incorrect Request Data',null); 
            
            
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('LocationLevelBillingStatus-->doPost', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'LocationLevelBillingStatus.doPost'); 
            code='400';
            successMessage=ex.getmessage();
            return new CPQ_RestOnboardingPaymentInfo.ResponsePost(code,'Please contact Your System Administrator',null);
        }  
    }
    
    public static string UpdatePostData(RequestWrapper req){
        String returnCode = '400';
        try{
            
            LIST<Opportunity> lstOppty = new LIST<Opportunity>([SELECT id,Billing_Option_Type__c,Location_Level_Billing_Data__c,Payment_Status__c From Opportunity WHERE Id=:req.opportunityId]);
            if(lstOppty.size()>0){
                if(!String.isBlank(lstOppty[0].Billing_Option_Type__c) && !String.isBlank(lstOppty[0].Location_Level_Billing_Data__c)){
                    LIST<LocationLevelBillingController.LocationDataWrap> listlocationDataWrapExisting = (LIST<LocationLevelBillingController.LocationDataWrap>) JSON.deserialize(lstOppty[0].Location_Level_Billing_Data__c, LIST<LocationLevelBillingController.LocationDataWrap>.class); 
                    Integer noPurchasedLoc = 0;
                    Integer noPiadStatus = 0;
                    for(LocationLevelBillingController.LocationDataWrap dataWrap : listlocationDataWrapExisting ){
                        if(dataWrap.businessnumber == req.locationCode){
                            dataWrap.paymentStatus = req.paymentStatus;
                        }
                        noPurchasedLoc = dataWrap.numLocation;
                        if(dataWrap.paymentStatus=='Paid'){
                            noPiadStatus = noPiadStatus+1;
                        }
                    }
                    lstOppty[0].Location_Level_Billing_Data__c = JSON.serialize(listlocationDataWrapExisting);
                    lstOppty[0].Payment_Status__c = (noPurchasedLoc>0 && noPiadStatus==noPurchasedLoc) ? 'Paid' : 'In progress';
                    update lstOppty;
                    returnCode = '200';
                }
            }
        }catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('LocationLevelBillingStatus-->doPost', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'LocationLevelBillingStatus.doPost'); 
            returnCode='400';
        }
        return returnCode;
    }
    
    public class RequestWrapper{
        public String opportunityId;
        public string paymentStatus;
        public string locationCode;
        public string remarks;
    }

}