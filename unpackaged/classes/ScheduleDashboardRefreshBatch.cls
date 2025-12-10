/**
Purpose of class: Batch class for refreshing dashboard
**/
public class ScheduleDashboardRefreshBatch implements Database.Batchable<sObject>,Database.AllowsCallouts, Database.Stateful {
    public string accesstoken;
    public Database.QueryLocator start(Database.BatchableContext bc) { 
        string orgId = UserInfo.getOrganizationId();
        string suborgId=orgId.substring(0,15);
        String LoginRequest='<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:urn="urn:partner.soap.sforce.com"><soapenv:Header><urn:organizationId>@@@@OrgId@@@@</urn:organizationId></soapenv:Header><soapenv:Body><urn:login><urn:username>@@@@Username@@@@</urn:username><urn:password>@@@@Password@@@@</urn:password></urn:login></soapenv:Body></soapenv:Envelope>';
        string orgbody=LoginRequest.replace('@@@@OrgId@@@@',Label.Org_ID);
        string userbody=orgbody.replace('@@@@Username@@@@',Label.Username);
        Blob cryptoKey = Blob.valueOf('380db410e8b11fa9');
        Blob data = EncodingUtil.base64Decode(Label.DashboardKey);
        Blob decryptedData = Crypto.decryptWithManagedIV('AES128', cryptoKey , data);
        String decryptData = decryptedData.toString();
        System.debug('Printing dryptData '+decryptData);         
        string Pwdbody=userbody.replace('@@@@Password@@@@',decryptData);
        string body = Pwdbody;
        HttpRequest req = new HttpRequest();
        req.setEndpoint(Label.EnvURL+'/services/Soap/u/29.0');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'text/xml;charset=UTF-8');
        req.setHeader('SOAPAction', '""');
        req.setBody(body);
        Http p = new Http();
        HttpResponse res = p.send(req);
        Xmlstreamreader reader = new Xmlstreamreader(res.getbody());
        system.debug(res.getbody());
        if(!Test.isrunningtest())
        {
        while (reader.hasNext()) {
            if (reader.getEventType() == XmlTag.Characters) {
                if (string.valueof(reader.getText()).startswith(suborgId + '!')) {
                    accesstoken = reader.getText();
                }
            }
            reader.next();
        }  
        }
        system.debug(LoginRequest);
        String queryString = 'Select Id from Dashboard'; 
        return Database.getQueryLocator('select Dashboard_ID__c,Recipients__c,Additional_Recipients__c,Template_Name__c from Dashboard_Reports__c');
    }
    public void execute(Database.BatchableContext bc, List<sObject> scope) { 
        try {
            for(Sobject s : scope){
                Dashboard_Reports__c dr = (Dashboard_Reports__c)s;              

                String requestUrl = '/dash/dashboardRefresh.apexp?id='+dr.Dashboard_ID__c;
                Http http = new Http();
                HttpRequest req = new HttpRequest();
                req.setEndpoint(URL.getSalesforceBaseUrl().toExternalForm() + requestUrl);
                req.setMethod('GET');
                req.setHeader('Cookie','sid='+accesstoken+''); 
                HTTPResponse res = http.send(req);
                String output = res.getBody();
                System.debug('>>>>'+output);
            }
        } catch(Exception ex){
            system.debug('>>>>Refresh failed Due to :'+ ex.getmessage());
        }
        
    }
    public void finish(Database.BatchableContext bc) {
    }
}