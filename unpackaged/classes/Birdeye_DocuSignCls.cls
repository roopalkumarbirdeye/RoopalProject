public class Birdeye_DocuSignCls implements Database.Batchable<sObject>, Database.AllowsCallouts {
    
    private static final String USERNAME = Label.DOC_USERNAME;    
    private static final String PASSWORD =  Label.DOC_PWD;   
    private static final String INTEGRATOR_KEY = Label.DOC_INTEGRATOR_KEY;
    private static final String ACCOUNT_ID = Label.DOC_ACCOUNT_ID;
    // for production use 'www.docusign.net/restapi/v2'
    // for sandbox use 'https://demo.docusign.net/restapi/v2'
    //private static final String BASE_URL = Label.DOC_BASEURL;
    private static final String AUTH_TEMPLATE = '<DocuSignCredentials><Username>{0}</Username><Password>{1}</Password><IntegratorKey>{2}</IntegratorKey></DocuSignCredentials>';
    private static final String STATUS_VOID = 'voided';

    public Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator('SELECT Id,dsfs__DocuSign_Envelope_ID__c,dsfs__Opportunity__c,dsfs__Opportunity__r.Account.Auto_Renew__c,dsfs__Opportunity__r.Account.Current_Contract_End_Date__c,dsfs__Opportunity__r.Upsell_Billing_Type__c, dsfs__Opportunity__r.Contract_Start_Date__c, dsfs__Opportunity__r.Docusign_Status__c,dsfs__Envelope_Status__c FROM dsfs__DocuSign_Status__c WHERE (dsfs__Envelope_Status__c=\'Sent\' OR dsfs__Envelope_Status__c=\'Delivered\') and dsfs__Opportunity__c!=null AND dsfs__Opportunity__r.Type in (\'Existing Business\',\'Renewal\')');
    }
    
    public void execute(Database.BatchableContext BC, List<dsfs__DocuSign_Status__c> scope){
        try{
            Boolean isSandbox = [Select IsSandbox from Organization limit 1].IsSandbox;
        	String baseUrl = (isSandbox==true) ? 'https://demo.docusign.net/restapi/v2' : Label.DOC_BASEURL;
            LIST<Opportunity> listOpportunity = new LIST<Opportunity>();
            for(dsfs__DocuSign_Status__c docuSign : scope){
                system.debug('---->>'+docuSign);
                if(docuSign.dsfs__Opportunity__c!=null){
                    Boolean isProcessForVoid = false;
                    if(docuSign.dsfs__Opportunity__r.Account.Auto_Renew__c==true && (docuSign.dsfs__Opportunity__r.Upsell_Billing_Type__c == 'Next Billing Date' || docuSign.dsfs__Opportunity__r.Upsell_Billing_Type__c == 'Contract End Date') && docuSign.dsfs__Opportunity__r.Contract_Start_Date__c < date.today()){
                        isProcessForVoid = true;
                    }else if(docuSign.dsfs__Opportunity__r.Account.Auto_Renew__c==false && ((docuSign.dsfs__Opportunity__r.Upsell_Billing_Type__c == 'Immediately' && docuSign.dsfs__Opportunity__r.Account.Current_Contract_End_Date__c < date.today()) || (docuSign.dsfs__Opportunity__r.Upsell_Billing_Type__c == 'Next Billing Date' && docuSign.dsfs__Opportunity__r.Contract_Start_Date__c < date.today()))){
                        isProcessForVoid = true;
                    }
                    if(isProcessForVoid==true){
                        HttpResponse res = voidEnvelope(docuSign.dsfs__DocuSign_Envelope_ID__c,'Contract Service Start Date is in past so contract has been voided.', baseUrl);
                        if(res!=null && res.getStatusCode()==200){
                            listOpportunity.add(new Opportunity(Id=docuSign.dsfs__Opportunity__c, Docusign_Status__c = 'Voided'));
                        }
                    }
                    
                }
            }
            if(listOpportunity.size()>0){
                update listOpportunity;
            }
            Log.get().publish();
        }Catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Birdeye_DocuSignCls.Execute\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().publish(e, 'Birdeye_DocuSignCls.execute');
        }
        
    }
    
    public void finish(Database.BatchableContext BC){
        
    }
    
    
    public HttpResponse voidEnvelope(String envelopeId, String voidReason, String baseUrlStr){
        HttpResponse res = null;
        try{
            String endpoint = String.format('{0}/accounts/{1}/envelopes/{2}', new String[]{baseUrlStr, ACCOUNT_ID, envelopeId});
            DocusignStatusRequest statusUpdate = new DocusignStatusRequest();
            statusUpdate.status = STATUS_VOID;
            statusUpdate.voidedReason = voidReason;
            Http h = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint(endpoint);
            request.setMethod('PUT');
            request.setHeader('X-DocuSign-Authentication', String.format(AUTH_TEMPLATE, new String[]{USERNAME,PASSWORD,INTEGRATOR_KEY}));
            request.setBody(JSON.serialize(statusUpdate));
            res = h.send(request);
        //    Log.get().add('Request : '+request + '\n' +'Status code : '+res.getStatusCode()+'\n'+'Response body : '+res.getBody(), 'Birdeye_DocuSignCls.voidEnvelope', null);
           Log.get().add('Request : '+request + '\n' +'Request body: '+JSON.serialize(statusUpdate)+'\n'+'Status code : '+res.getStatusCode()+'\n'+'Response body : '+res.getBody(), 'Birdeye_DocuSignCls.voidEnvelope', null); 
        }Catch(Exception e){
            res = null;
            batchProcessUtil.sendErrorNotificationEmail ('Error: Batch > Birdeye_DocuSignCls.voidEnvelope\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'Birdeye_DocuSignCls.voidEnvelope');
        }
        return res;        
    }
    
    public class DocusignStatusRequest{
        public String status {get; set;}
        public String voidedReason {get; set;}
    }
    
}