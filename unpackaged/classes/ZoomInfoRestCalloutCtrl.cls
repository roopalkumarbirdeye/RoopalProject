/*
 * @Created Date:- 9th APRIL 2019
 * @Description : Making callout to take the response from ZoomInfo API and updating Accounts
 * @Company : BirdEye
 * @Name : ZoomInfoRestCalloutCtrl
 */
public class ZoomInfoRestCalloutCtrl {
    public Static Http http;
    public static HttpRequest request;
    public static HttpResponse response;
            
    public static httpresponse makeGetCallout(Account acc,API_Config__c apiConfig) {
        
        Map<String, Object> mapStrToAccount = new Map<String, Object>();
        List<Account> listAcc = new List<Account>();
        if(String.isNotEmpty(acc.Name) && String.isNotEmpty(acc.billingpostalCode)){            
            
            System.debug(':: listMtd :: '+apiConfig);
            
            http = new Http();
            request = new HttpRequest();
            String endPointUrl = apiConfig.API_URL__c;
            endPointUrl+='?companyName='+EncodingUtil.URLEncode(acc.Name,'UTF-8')+'&address='+acc.billingpostalcode;
            System.debug(':: endPointUrl :: '+endPointUrl);
            request.setEndpoint(endPointUrl);
            request.setMethod('GET');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');
            request.setTimeout(Integer.valueOf(apiConfig.Time_Out__c)*1000);            
                        
            System.debug(':: request :: '+request);
            response = http.send(request);
            System.debug(':: response :: '+response);
            System.debug(':: response getBody :: '+response.getBody());
            
        }
        return response;
    }
     
     Class ReqBody
     {
     string name;
     string zip;
     string website;
     }   
     
      public static String convertReqBody(ReqBody objReqBody){
        if(objReqBody!= null)
        return JSON.serialize(objReqBody);
        else
        return '{}';
    }
   }