/* Description: Helper class to callout different API. to get the discount from Recurly on the basis of CouponCode
Author:Faisal khan
Date: 22-08-2019
*/
public with sharing class SelectProductCalloutHelper{
    
    /*Description: method to get the discount from Recurly on the basis of CouponCode
Author:Faisal khan
Date: 22-08-2019
*/
    @AuraEnabled
    public static ResponseWrapper getDiscount(string plan,string coupon){
        System.debug(': plan :: '+plan);
        System.debug(': coupon :: '+coupon);
        ResponseWrapper dswrap=new ResponseWrapper();
        Http h = new Http();
        HttpRequest req = new HttpRequest();
        String discount;
        String discounttype;
        
        //try{    
            API_Config__c  couponAPI = API_Config__c.getInstance('SelectProd Coupon');
            String couponCode=EncodingUtil.urlEncode(coupon,'UTF-8');
            String planCode=EncodingUtil.URLENCODE(plan,'UTF-8');
            //string urle='https://billing.birdeye.com/addbusiness/validateCoupon?couponCode='+couponCode+'&plan='+planCode;
            string couponApiURL=couponAPI.API_URL__c+couponCode+'&plan='+planCode;
   
            req.setEndpoint(couponApiURL);
            req.setMethod('GET');
            req.setHeader('accept','application/XML');
            HttpResponse res = new HttpResponse();
            res=h.send(req);        
            System.debug('Get getstatus in getstatus'+res.getstatusCode());
            if(res.getstatusCode()==200 || res.getstatusCode()==201){
                DOM.Document doc=new DOM.Document(); 
                doc = res.getBodyDocument();
                System.debug('Get body in Document'+doc);
                //Retrieve the root element for this document.
                Dom.XMLNode address = doc.getRootElement();
                System.debug('getRootElement '+address);
                boolean isPlaneligible=false;
                
                if(address.getChildElement('applies_to_all_plans',null).gettext()=='true'){
                    isPlaneligible=true;                  
                }else{    
                    for(DOM.XmlNode node : address.getChildElement('plan_codes',null).getChildElements()){
                        system.debug(node.gettext());    
                        if(node.gettext()==plancode)   
                            isPlaneligible=true;   
                    }   
                }
                
                if(isPlaneligible){    
                    if(address.getChildElement('discount_type', null).getText()=='percent'){
                        dswrap.discounttype='percent';
                        dswrap.discount=address.getChildElement('discount_percent', null).getText();
                    }
                    else if(address.getChildElement('discount_type', null).getText()=='dollars'){
                        dswrap.discounttype='dollar';
                        dswrap.discount=address.getChildElement('discount_in_cents', null).getChildElement('USD', null).getText();    
                    }
                }
                
                else { 
                    dswrap.discounttype='Not Applicable';
                }
            } 
            
            System.debug('Wrapper is '+dswrap);
            return dswrap;
        /*}
        catch(Exception e){
            dswrap.discounttype='Error';
            return dswrap;             
        }*/
    }
    
    /*Description: Rest Callout to get taxRate on basis of state 
Author:Faisal khan
Date: 22-08-2019
*/
    @AuraEnabled
    public static ResponseWrapper  getTaxrate(Id oppId, String planName){
        
        try{
            List<Opportunity> oppList;
            if(Schema.sObjectType.Opportunity.isAccessible()){
                oppList=[select id,account.billingcountry,account.billingstreet,account.billingcity,account.billingstate,account.billingaddress,account.billingpostalcode,account.Birdeye_Entity__c, Account.AccountNumber from Opportunity where Id=:oppId LIMIT 1];
            }
            // List<recurly_v2__Plan__c> recrlyPlan=[select id,recurly_v2__Plan_Code__c from recurly_v2__Plan__c where recurly_v2__Plan_Code__c=:planName];  
            //System.debug(oppList+':: oppList--planName :: '+planName);
            if(oppList.size()>0 ){
                Body  reqBody=new Body();
                reqBody.planCode=planName;
                //reqBody.planCode =recrlyPlan[0].recurly_v2__Plan_Code__c;
                reqBody.currency1 ='USD';
                reqBody.address =oppList[0].account.billingstreet;
                reqBody.city =oppList[0].account.billingcity;
                reqBody.state =oppList[0].account.billingstate;
                reqBody.zip =oppList[0].account.billingpostalcode;
                reqBody.country =oppList[0].account.billingcountry;
                reqBody.birdeyeEntity  = String.isNotBlank(oppList[0].account.Birdeye_Entity__c) ? oppList[0].account.Birdeye_Entity__c : '' ;
                
                System.debug(':: reqBody :: '+reqBody);
                API_Config__c  taxAPI = API_Config__c.getInstance('SelectProd Tax');
                System.debug(':: taxAPI :: '+taxAPI);

                HTTP auth = new HTTP();
                HTTPRequest r = new HTTPRequest();
                /*r.setHeader('Content-Type','application/JSON');
                r.setHeader('accept','application/JSON');
                r.setEndpoint(taxAPI.API_URL__c);
                r.setMethod('POST');
                r.setBody(JSON.serialize(reqBody).replace('"currency1":', '"currency":'));*/
                
                //oppList[0].account.Birdeye_Entity__c)
                r = UtilityClass.createRequest('POST', taxAPI.API_URL__c, oppList[0].Account.AccountNumber, null, JSON.serialize(reqBody).replace('"currency1":', '"currency":'), null);
                
                HTTPResponse authresp=new HttpResponse();
                authresp = auth.send(r);
                ResponseWrapper wr = (ResponseWrapper)JSON.deserialize(authresp.getBody(),ResponseWrapper.class);
                System.debug(':: reqBody :: '+reqBody);
                System.debug(':: getTaxrate~~addres :: '+wr.taxrate);
                return wr;
            }
        }
        catch(Exception ex){
            System.debug('Exception Maessage'+ex.getlinenumber());
        }
        return null;
        
    }
    
    public class ResponseWrapper {
        @AuraEnabled
        public string taxrate;
        @AuraEnabled
        public string discounttype;
        @AuraEnabled
        public string discount;
    }
    
    public class Body {
        @AuraEnabled
        public String planCode;
        @AuraEnabled
        public String currency1;
        @AuraEnabled
        public String address;
        @AuraEnabled
        public String city;
        @AuraEnabled
        public String state;
        @AuraEnabled
        public String zip;
        @AuraEnabled
        public String country;
        @AuraEnabled
        public String birdeyeEntity ;  
    }
    
}