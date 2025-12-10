global class Batch_syncCRMTable implements Database.Batchable<sObject>,Database.AllowsCallouts,Database.Stateful{
    
    CRM_Sync__c cSync;
    Schema.SObjectField key;
    List<String> exception_List; 
    
    global Batch_syncCRMTable()
    {
        key = CRM_Detail__c.Fields.CRM_NAME__c;
        exception_List=new List<String>();
    }   
    
    global Database.QueryLocator start(Database.BatchableContext BC){
        return Database.getQueryLocator('select Id,Name,API_URL__c,Record_Count__c  ,Time_Out__c FROM CRM_Sync__c LIMIT 1 ');
    }
    
    global void execute(Database.BatchableContext BC, List<CRM_Sync__c> scope)
    {  
        cSync=scope.get(0);
        Set<string> toBeCompare=new Set<string>(); 
        List<CRM_Detail__c> lstToUpsert = new List<CRM_Detail__c>();        
        CRM_Detail__c crmSync;
        try
        {
            Http http = new Http();
            HttpResponse response;
            HttpRequest request = new HttpRequest();
            request.setEndpoint(cSync.API_URL__c);
            
            request.setMethod('GET');
            request.setHeader('Content-Type','application/json');
            request.setHeader('Accept','application/json');            
            system.debug(request);
            response=http.send(request);
            system.debug('Response--->'+response.getbody());
            if(response.getStatusCode()==200)
            {
                String body = response.getbody(); 
                system.debug(body);
                system.debug('deserialize--');
                List<CRM> resp  = (List<CRM>)JSON.deserialize(body, List<CRM>.class);
                system.debug('response--'+resp);
                
                if(resp.size()>0){
                    system.debug('--Inside supported--- ');
                    for(CRM crmWrap:resp ){
                        
                        if(crmWrap!=null){
                            system.debug('--Outside supported--- '+crmWrap.Name);

                            if(!toBeCompare.contains(crmWrap.name.toLowerCase())){
                                system.debug('--Inside supported--- '+crmWrap.Name);

                                crmSync=new CRM_Detail__c();
                                crmSync.Domain__c=crmWrap.domain!=null?crmWrap.domain:'' ;
                                crmSync.Name=crmWrap.name!=null?crmWrap.name: '';
                                toBeCompare.add(crmWrap.name.toLowerCase());
                                crmSync.CRM_NAME__c=crmWrap.name;
                                crmSync.Version__c=crmWrap.version!=null?crmWrap.version:'';
                                crmSync.blurb__c=crmWrap.blurb!=null?crmWrap.blurb:'';
                                crmSync.Url__c=crmWrap.url!=null?crmWrap.url:'';
                                crmSync.Is_Supported__c=crmWrap.enabled;
                                crmSync.Special_Instructions__c=crmWrap.specialInstructions!=null?crmWrap.specialInstructions:'';
                                crmSync.Trigger_Supported__c=crmWrap.triggerSupported!=null ? crmWrap.triggerSupported :'';
                                crmSync.Location__c=crmWrap.location!=null ? crmWrap.location :'';
                                crmSync.Integration_Tier__c=crmWrap.integrationTier!=null ? crmWrap.integrationTier :'';

                                if(crmWrap.availability.size()>0){
                                    crmSync.Availability__c=string.join(crmWrap.availability,',');
                                }
                                if(crmWrap.type.size()>0){
                                    crmSync.Integration_Type__c=string.join(crmWrap.type,',');
                                }
                                if(crmWrap.countries.size()>0){
                                    crmSync.Countries__c = string.join(crmWrap.countries,',');
                                }
                                if(crmWrap.products.size()>0){
                                    String productsVar= '';
                                    for(ProductList tempVar : crmWrap.products){                                        
                                        if(tempVar.is2Way){
                                            productsVar =productsVar+tempVar.label+'{2-way},';
                                        }else{
                                            productsVar =productsVar+tempVar.label+',';
                                        }
                                    }
                                    crmSync.Products__c = productsVar.substring(0, productsVar.length()-1);
                                }                                
                                lstToUpsert.add(crmSync);
                           }
                            
                        }
                        
                    }
                }
                
            }
            if(lstToUpsert.size()>0){
                Database.UpsertResult [] uResult= Database.Upsert(lstToUpsert,key, false);
                for (Database.UpsertResult sr : uResult) {
                    String msg = sr.getid() + '\n'+'Error: "';
                    if (!sr.isSuccess()) {
                        for(Database.Error err : sr.getErrors()) {
                            msg += err.getmessage()+'-'+err.getFields()+'-'+err.getStatusCode()+'"\n\n';
                        }
                        exception_List.add(msg);
                        Log.get().add(msg, 'Batch_syncCRMTable.execute', sr.getid());
                    }
                }
            }
            
            Log.get().publish();
        }
        catch(Exception e){
            System.debug(e.getMessage()); 
            batchProcessUtil.sendErrorNotificationEmail ('Batch_syncCRMTable Batch', 'Exception is :'+e.getMessage()+'-'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_syncCRMTable.execute'); 
        }        
    }   
    
    global void finish(Database.BatchableContext BC){
        
        system.debug(' Call Email, '+  String.join(exception_List,'\n'));
        batchProcessUtil.sendErrorNotificationEmail ('Batch_syncCRMTable Batch', String.join(exception_List,'\n'));
        
    } 
    public class CRM{
        public Integer id {get;set;}
        public String name {get;set;}
        public Integer domainId {get;set;}
        public String domain {get;set;}
        public String version {get;set;}
        public String blurb {get;set;}
        public List<String> type {get;set;}
        public String url {get;set;}
        public List<String> availability {get;set;}
        public String triggerSupported {get;set;}
        public String location {get;set;}
        public String specialInstructions {get;set;}
        public Boolean enabled {get;set;}
        public String integrationTier {get;set;}
        public List<String> countries {get;set;}
        public List<ProductList> products {get;set;}
    }
    
    public class ProductList{
        public String label {get;set;}
        public Boolean is2Way {get;set;}        
    }
    
}