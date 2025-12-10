public without sharing class CPQ_ImplementationDetailsController {

    @AuraEnabled
    public static String getCPQWrapper(String quoteId){
        String objString = '';
        
        
        CPQCommonWrapper cpqWrapper = new CPQCommonWrapper();
        LIST<SBQQ__Quote__c> cpqQuote= new LIST<SBQQ__Quote__c>([SELECT Id,Extend_Opt_Out__c, Opt_Out_Period__c,Auto_renewal__c,Show_individual_lines__c,SBQQ__Opportunity2__r.Onboard_Status__c,SBQQ__Opportunity2__r.Payment_Status__c,Account_Name__c, SBQQ__Primary__c, SBQQ__Opportunity2__r.SOW_Required__c, Tradeshow_flow__c, SBQQ__SalesRep__r.Name, SBQQ__Opportunity2__r.Plan_Name__c, SBQQ__Status__c,Doc_Call_Type__c,Contract_Send_Date_Time__c,SBQQ__Account__r.BillingCountry,Channel_deal_type__c,SBQQ__Type__c,Pilot__c,Name,SBQQ__SalesRep__r.Id,SBQQ__PrimaryContact__r.Id,SBQQ__Account__c,SBQQ__Opportunity2__c,SBQQ__Opportunity2__r.Win_Loss_Reason__c,SBQQ__Opportunity2__r.X10DLC_Texting_Type__c,SBQQ__Opportunity2__r.RecordType.Name,SBQQ__Opportunity2__r.Type,SBQQ__Opportunity2__r.Implementation_Details_Stored__c,SBQQ__Opportunity2__r.Opportunity_Sales_Segment__c,SBQQ__Opportunity2__r.Free_Months_Included__c,SBQQ__Opportunity2__r.Special_Terms__c,SBQQ__Opportunity2__r.Pilot_Type__c,SBQQ__Opportunity2__r.Payment_Mode__c,SBQQ__Opportunity2__r.Id,SBQQ__Opportunity2__r.Prioritized_Requirements__c,SBQQ__Opportunity2__r.Other_Documents__c,SBQQ__Opportunity2__r.Contract_Type__c,SBQQ__Opportunity2__r.LeadSource,SBQQ__Opportunity2__r.Lead_Campaign__c,SBQQ__Opportunity2__r.Upsell_Type__c,SBQQ__Opportunity2__r.Manual_Contract__c,SBQQ__Opportunity2__r.Manual_Contract_Status__c,SBQQ__Opportunity2__r.Contract_Approval_Status__c,SBQQ__Opportunity2__r.Billing_Frequency__c,SBQQ__Opportunity2__r.Reason_for_Non_Annual_Billing__c,SBQQ__Opportunity2__r.Business_Contact__c,SBQQ__Opportunity2__r.Contract_Start_Date__c,SBQQ__Opportunity2__r.Account.Current_Contract_End_Date__c,SBQQ__Opportunity2__r.Business_Contact__r.AccountId,SBQQ__Opportunity2__r.Docusign_Status__c,SBQQ__Opportunity2__r.StageName, SBQQ__Opportunity2__r.Pricing_Confirmed__c,SBQQ__Opportunity2__r.NextStep,SBQQ__Opportunity2__r.Legal_Status__c,SBQQ__Opportunity2__r.Follow_Up_Date__c,SBQQ__Opportunity2__r.Demo_Held__c,SBQQ__Opportunity2__r.ROI_Budget__c,SBQQ__Opportunity2__r.Economic_Impact__c,SBQQ__Opportunity2__r.SQL_VP_Approval_Status__c,Amendment_Start_Date__c,Renewal_Start_Date__c,SBQQ__StartDate__c
                                                                 FROM SBQQ__Quote__c 
                                                                 WHERE Id=:quoteId
                                                                 LIMIT 1]);
        if(cpqQuote.size()>0){
            cpqWrapper.objQuote =cpqQuote[0];
            ACCOUNT acc = [SELECT Id,Integration_Type__c,CRM_Version__c,Website,Number_of_New_Customers_Month__c,
                           		Desired_Outcome__c,Industry,Business_Type__c,Customer_Segment__c,CRM_Detail__c, CRM_Detail__r.Name,No_Texting_Registration__c,ABN_NZBN_VAT_Number__c,BillingCountry,Birdeye_Entity__c,Other_CRM__c,CPQ_Implementation_Details_Stored__c,By_pass_validation__c
                           FROM ACCOUNT 
                           WHERE ID=:cpqQuote[0].SBQQ__Account__c
                           LIMIT 1];
            cpqWrapper.objAcc=acc;
            cpqWrapper.objOpp = cpqQuote[0].SBQQ__Opportunity2__r;
            if(cpqQuote[0].Show_individual_lines__c==false && cpqQuote[0].SBQQ__Opportunity2__r.Type=='New Business'){
                cpqWrapper.purchasedQTY = FieldSetComponentController.getPurchaseLocationCount(cpqQuote[0].SBQQ__Opportunity2__c);
            }
            if(cpqQuote[0].SBQQ__Opportunity2__c!=null){
                
                Opportunity objOpp = new Opportunity();
                objOpp = [SELECT  Id,SBQQ__PrimaryQuote__c,
                          	(SELECT 
                             ID,Product2Id,TotalPrice,Product2.Name,SBQQ__QuoteLine__r.SBQQ__Quote__c,
                           	SBQQ__QuoteLine__r.SBQQ__NetTotal__c,SBQQ__QuoteLine__r.SBQQ__ProrateMultiplier__c
                          	FROM OpportunityLineItems)
                          FROM Opportunity 
                          WHERE Id =: cpqQuote[0].SBQQ__Opportunity2__c 
                          LIMIT 1];
                    Boolean isQuoteMismatch = false;
                    for(OpportunityLineItem oppLine : objOpp.OpportunityLineItems){
                        if(objOpp.SBQQ__PrimaryQuote__c != oppLine.SBQQ__QuoteLine__r.SBQQ__Quote__c){
                            isQuoteMismatch=true;
                            break;
                        }
                        
                    }
                    if(isQuoteMismatch==true){
                        SBQQ__Quote__c quoteObj = new SBQQ__Quote__c(id=objOpp.SBQQ__PrimaryQuote__c,SBQQ__Primary__c=false);
                        update quoteObj;
                        cpqWrapper.isPrimaryQuoteMismatch = true;
                    }
            }
            
            //BIRD-104629 
            if(cpqQuote[0].SBQQ__Opportunity2__r.SOW_Required__c){
                List<ContentDocumentLink> sowDoc = new List<ContentDocumentLink>();
                sowDoc = [SELECT ContentDocument.id, ContentDocument.Title FROM ContentDocumentLink WHERE LinkedEntityId =:quoteId AND ContentDocument.FileExtension = 'docx' AND ContentDocument.Title like '%SOW_%' order by SystemModstamp desc LIMIT 1];    
                if(sowDoc.size() > 0){
                    cpqWrapper.sowID = sowDoc[0].ContentDocument.id;
                }
        	}
            String datetimevalue = FieldSetComponentController.getcountrybasedTimecontract(cpqQuote[0].SBQQ__Account__r.BillingCountry);
        if (datetimevalue !=null){
        cpqQuote[0].Contract_Send_Date_Time__c =datetimevalue;
        }
        cpqQuote[0].Doc_Call_Type__c ='sendDocument';
        //BIRD-84983    
        if(cpqQuote[0].SBQQ__Opportunity2__r.Manual_Contract__c){
        	cpqQuote[0].Manual_contract_doc_call_type__c = 'sendDocument';  
        }
        else{
        	cpqQuote[0].Manual_contract_doc_call_type__c = null;  
        }
        if (cpqQuote[0] !=null ){
        update cpqQuote[0];
        }
        }
        
        objString = JSON.serialize(cpqWrapper);
        return objString;
        
    }

    @AuraEnabled
    public static String getCRMDetail(){
        String objString = '';
        objString = JSON.serialize(FieldSetComponentController.getCRMDetail());
        return objString;
    }
    
    @AuraEnabled
    public static String saveData(String cpqWrapperdata){
        try{
            CPQCommonWrapper wrapObject =  (CPQCommonWrapper) JSON.deserialize(cpqWrapperdata, CPQCommonWrapper.class);
            Opportunity oppObje = wrapObject.objQuote.SBQQ__Opportunity2__r;
            Account accObje = wrapObject.objAcc;
            update accObje;
            
            AccountTriggerHandler_New.isRunTesClass = false;
            Account acc = new Account();
            acc.Id = accObje.Id;
            acc.By_pass_validation__c = false;
            update acc;
            AccountTriggerHandler_New.isRunTesClass = true;
            
            update oppObje;
            return '';
            
        }
        catch(exception e){
            Log.get().publish(e, 'CPQ_ImplementationDetailsController.saveData');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<String> getPicklistOptions(String objectName , String fieldName){
        try{
            LIST<STRING> picklistValues = new LIST<STRING>();
            Schema.SObjectType objSobjectType = Schema.getGlobalDescribe().get(objectName) ;
            Schema.DescribeSObjectResult objDescribeSobject = objSobjectType.getDescribe() ;
            Map<String,Schema.SObjectField> fields = objDescribeSobject.fields.getMap() ;
            Schema.DescribeFieldResult fieldResult = fields.get(fieldName).getDescribe();
            List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
            for( Schema.PicklistEntry pickListVal : ple){
                picklistValues.add(pickListVal.getValue());
            }
            return picklistValues;
        }
        
        catch(exception e){
            Log.get().publish(e, 'CPQ_ImplementationDetailsController.getPicklistOptions');
            throw new AuraHandledException(e.getMessage());
        }  
    }
    
    @AuraEnabled 
    public static String getWinLossReasonFieldValue(){
        LIST<WrapOptions> wrapOptions= new LIST<WrapOptions>();

        Schema.DescribeFieldResult fieldResult = Opportunity.Win_Loss_Reason__c.getDescribe();
        
        List<Schema.PicklistEntry> pValues = fieldResult.getPicklistValues();
        for (Schema.PicklistEntry p: pValues) {
            wrapOptions.add(new WrapOptions(p.getLabel(),p.getValue()));
            //options.put(p.getValue(), p.getLabel());
        }
        return JSON.serialize(wrapOptions);
    }
    
    public class WrapOptions{
        @auraEnabled
        public String label {get;set;}
        @auraEnabled
        public String value {get;set;}
        public WrapOptions(String labelVal, String val){
            this.label=labelVal;
            this.value=val;

        }
    }

    @auraEnabled
    public static Integer sendSbFlowInfo(Id oppId) { 
        try
        {
            Opportunity opp = [Select id,name,Docusign_Status__c,SMB_WebFlow_Date_Time__c,Opportunity_Web_Checkout_Status__c,Prioritized_Requirements__c,Special_Terms__c,Free_Months_Included__c,SMB_Self_Serve_Flow__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c,Type, Account.AccountNumber from Opportunity where id=:oppId];
            
            API_Config__c contractPageLink = API_Config__c.getInstance('ContractPageLink');    
            String url = contractPageLink.API_URL__c+oppId;
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            /*request.setEndpoint(url);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');*/
            
            request = UtilityClass.createRequest('POST', url, opp.Account.AccountNumber, null, null, null);
            
            HttpResponse res = http.send(request);
            system.debug(res.getBody());
            
            integer responseCode = res.getStatusCode();
            system.debug(responseCode);
            
            if (responseCode==202)
            {
               
                opp.Docusign_Status__c='Sent';
                opp.Opportunity_Web_Checkout_Status__c='Contract Sent';
                opp.SMB_WebFlow_Date_Time__c=system.now();
                opp.SMB_Self_Serve_Flow__c = true;
                update opp;
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : '+res, 'CPQ_ImplementationDetailsController.sendSbFlowInfo', oppId);
            }
            else
            {
                system.debug('HTTP Hit failed');
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : SMB Send Contract Hit Failed', 'CPQ_ImplementationDetailsController.sendSbFlowInfo', oppId);  
            }
            return responseCode;
        }
        
        catch(exception e){
            Log.get().publish(e, 'CPQ_ImplementationDetailsController.sendSbFlowInfo');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @auraEnabled
    public static void voidContract(Id oppId) {
        
        try
        {
            Opportunity oppty = [Select id,name,Docusign_Status__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,Account.AccountNumber,Prioritized_Requirements__c,Payment_Status__c,Special_Terms__c,Free_Months_Included__c,SMB_Self_Serve_Flow__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c from Opportunity where id=:oppId];
            API_Config__c voidContract = API_Config__c.getInstance('VoidContract');
            if (oppty.Docusign_Status__c == 'Sent')
            {
                String url = voidContract.API_URL__c+oppty.Account.AccountNumber;
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                /*request.setEndpoint(url);
                request.setMethod('POST');
                request.setHeader('Content-Type', 'application/json');*/
                
                request = UtilityClass.createRequest('POST', url, oppty.Account.AccountNumber, null, null, null);
                
                HttpResponse res = http.send(request);
                integer responseCode = res.getStatusCode();
                
                oppty.Docusign_Status__c = 'Voided';
                oppty.Opportunity_Web_Checkout_Status__c = 'Contract Voided';
                oppty.SMB_WebFlow_Date_Time__c=null;
                oppty.Payment_Status__c=null;
                oppty.SMB_Self_Serve_Flow__c=false;
                
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : '+res, 'CPQ_ImplementationDetailsController.voidContract', oppId);

            }
            update oppty;  
        }
        
        catch(exception e){
            Log.get().publish(e, 'CPQ_ImplementationDetailsController.voidContract');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    
/*    @auraEnabled
    public static String manualContractForDocuSign(String quoteId) {
        String manualURL='';
        try{
       
            SBQQ__Quote__c cpqQuote = [Select id, SBQQ__Opportunity2__r.Account.Name, SBQQ__Opportunity2__r.Business_Contact__r.Name, SBQQ__Opportunity2__r.Business_Contact__c, SBQQ__Opportunity2__r.Business_Contact__r.Email, SBQQ__Opportunity2__r.Owner.Name, SBQQ__Opportunity2__r.OwnerId, SBQQ__Opportunity2__r.Owner.Email from SBQQ__Quote__c WHERE Id=:quoteId LIMIT 1];
            if(cpqQuote!=null){
          		LIST<dsfs__DocuSign_Envelope__c> manualEnvOld = new LIST<dsfs__DocuSign_Envelope__c>();
                manualEnvOld = [SELECT id FROM dsfs__DocuSign_Envelope__c WHERE dsfs__Source_Object__c=:cpqQuote.Id];
                if(manualEnvOld.size() > 0){
                    delete manualEnvOld;
				}
                dsfs__DocuSign_Envelope__c manualEnv= new dsfs__DocuSign_Envelope__c();
                manualEnv.Id = null;
                manualEnv.dsfs__ChatterUpdatesEnabled__c = true;
                manualEnv.dsfs__Days_before_Envelope_is_Expired_Voided__c = 8;
                manualEnv.dsfs__DocumentID__c = 'Select Document ID';
                manualEnv.dsfs__DocuSign_Email_Message__c  = 'Thanks for your interest in BirdEye. Please review and electronically sign your contract.';
                manualEnv.dsfs__DocuSign_Email_Subject__c = 'Your BirdEye Contract for Signature';
                manualEnv.dsfs__Expire_Void_Envelope__c = true;
                manualEnv.dsfs__Source_Object__c = quoteId;
                upsert manualEnv;
                LIST<dsfs__DocuSign_Envelope_Recipient__c> recpList= new LIST<dsfs__DocuSign_Envelope_Recipient__c>([SELECT Id FROM dsfs__DocuSign_Envelope_Recipient__c WHERE dsfs__DocuSign_EnvelopeID__c=:manualEnv.Id]);
                if(recpList.size()>0){
                    delete recpList;
                }
                addEnvRecp(cpqQuote,manualEnv.Id);
                addEnvDocument(cpqQuote,manualEnv.Id);
                manualURL = '/apex/DocuSign_EditEnvelope?SourceID='+cpqQuote.Id+'&DSEID='+manualEnv.Id;
            }
        }catch(exception e){
            Log.get().publish(e, 'CPQ_ImplementationDetailsController.manualContractForDocuSign');
            throw new AuraHandledException(e.getMessage());
        }
        return manualURL;
        
    }
    
    public static void addEnvRecp(SBQQ__Quote__c cpqQuote, String envId) {
        
        List<sobject> signerUser = new List<sobject>();
        if(System.Label.ManualSign.startsWith('003')){
            signerUser = new LIST<Contact>([SELECT Id,Name,Email FROM Contact WHERE ID=:System.Label.ManualSign]);
        }
        else if(System.Label.ManualSign.startsWith('005')){
            signerUser = new LIST<USER>([SELECT Id,Name,Email FROM USER WHERE ID=:System.Label.ManualSign AND isActive=true]);
        }
   
        LIST<dsfs__DocuSign_Envelope_Recipient__c> docuSignRecplist= new LIST<dsfs__DocuSign_Envelope_Recipient__c>(); 
    
        dsfs__DocuSign_Envelope_Recipient__c docuSignRecp1 = new dsfs__DocuSign_Envelope_Recipient__c();
        docuSignRecp1.dsfs__DocuSign_EnvelopeID__c = envId;
        docuSignRecp1.dsfs__DocuSign_Recipient_Role__c = 'Customer 1';
        docuSignRecp1.dsfs__DocuSign_Signature_Name__c = cpqQuote.SBQQ__Opportunity2__r.Business_Contact__r.Name;
        docuSignRecp1.dsfs__DocuSign_Signer_Type__c ='Signer';
   //     docuSignRecp1.dsfs__DSER_UserID__c = opp.Business_Contact__r.Id;
        docuSignRecp1.dsfs__DSER_ContactID__c = cpqQuote.SBQQ__Opportunity2__r.Business_Contact__c;
        docuSignRecp1.dsfs__Email_Body__c = 'I am sending you this request for your electronic signature, please review and electronically sign by following the link below.';
        docuSignRecp1.dsfs__Email_Subject__c = 'Documents for your DocuSign Signature';
        docuSignRecp1.dsfs__Recipient_Email__c = cpqQuote.SBQQ__Opportunity2__r.Business_Contact__r.Email;
        docuSignRecp1.dsfs__RoleName__c = 'Signer 1';
        docuSignRecp1.dsfs__RoleValue__c = 1;
        docuSignRecp1.dsfs__Routing_Order__c = 1;
        docuSignRecp1.dsfs__Salesforce_Recipient_Type__c ='Contact';
        docuSignRecp1.dsfs__SignInPersonEmail__c = cpqQuote.SBQQ__Opportunity2__r.Business_Contact__r.Email;
        
        dsfs__DocuSign_Envelope_Recipient__c docuSignRecp2 = new dsfs__DocuSign_Envelope_Recipient__c();
        docuSignRecp2.dsfs__DocuSign_EnvelopeID__c = envId;
        docuSignRecp2.dsfs__DocuSign_Recipient_Role__c = 'Customer 1';
        docuSignRecp2.dsfs__DocuSign_Signature_Name__c = cpqQuote.SBQQ__Opportunity2__r.Owner.Name;
        docuSignRecp2.dsfs__DocuSign_Signer_Type__c ='CarbonCopy';
        docuSignRecp2.dsfs__DSER_UserID__c =  cpqQuote.SBQQ__Opportunity2__r.OwnerId;
        docuSignRecp2.dsfs__Email_Body__c = 'I am sending you this request for your electronic signature, please review and electronically sign by following the link below.';
        docuSignRecp2.dsfs__Email_Subject__c = 'Documents for your DocuSign Signature';
        docuSignRecp2.dsfs__Recipient_Email__c = cpqQuote.SBQQ__Opportunity2__r.Owner.Email;
        docuSignRecp2.dsfs__RoleName__c = 'Carbon Copy';
        docuSignRecp2.dsfs__RoleValue__c = 0;
        docuSignRecp2.dsfs__Routing_Order__c = 3;
        docuSignRecp2.dsfs__Salesforce_Recipient_Type__c ='User';
        docuSignRecp2.dsfs__SignInPersonEmail__c = cpqQuote.SBQQ__Opportunity2__r.Owner.Email;
        
        docuSignRecplist.add(docuSignRecp1);
        docuSignRecplist.add(docuSignRecp2);
        
        insert docuSignRecplist;
    }
    
    public static void addEnvDocument(SBQQ__Quote__c cpqQuote, String envId) {
        
        List<dsfs__DocuSign_Envelope_Document__c> docEnvDocs = new List<dsfs__DocuSign_Envelope_Document__c>();
        docEnvDocs = [Select Id, dsfs__DocuSign_EnvelopeID__c from dsfs__DocuSign_Envelope_Document__c where dsfs__DocuSign_EnvelopeID__c =: envId];
        List<Attachment> existingAttach = new List<Attachment>();
        existingAttach = [Select Id, ParentId from Attachment where ParentId =: envId];
        if(docEnvDocs.size() > 0){
            delete docEnvDocs;
        }
        if(existingAttach.size() > 0){
            delete existingAttach;
        }
       
        List<SBQQ__Quote__c> dS = new List<SBQQ__Quote__c>(); 
        List<String> attachmentIds = new List<String>();
        List<Attachment> attachments = new List<Attachment>();
        List<dsfs__DocuSign_Envelope_Document__c> docuSignEnvDoclist= new LIST<dsfs__DocuSign_Envelope_Document__c>();
  
        dS = [SELECT Id, (Select Id, Title from CombinedAttachments where FileExtension = 'docx' order by createddate desc limit 1) FROM SBQQ__Quote__c WHERE Id=:cpqQuote.Id LIMIT 1];
     
        if(dS.size() > 0 && ds[0].CombinedAttachments.size() > 0){
            
            for(CombinedAttachment att : ds[0].CombinedAttachments){
                attachmentIds.add(att.Id);
            }
            List<ContentVersion> contents= [Select Id, Title, VersionData FROM ContentVersion WHERE ContentDocumentId In : attachmentIds AND IsLatest = true ];
            for(ContentVersion con : contents){
                Attachment newFile = new Attachment(Name = con.Title, body = con.VersionData, ParentId = envId);
                attachments.add(newFile);
            }
            if(attachments.size() > 0){
                insert attachments;
                for(Attachment att : attachments){
                    dsfs__DocuSign_Envelope_Document__c docuSignEnvDoc1 = new dsfs__DocuSign_Envelope_Document__c();
                    docuSignEnvDoc1.dsfs__DocuSign_EnvelopeID__c = envId;
                    docuSignEnvDoc1.dsfs__Attachment_ID__c = att.Id;
                    docuSignEnvDoc1.dsfs__External_Document_Id__c = att.Id;
                    if(att.Name.length() > 70){
                        docuSignEnvDoc1.dsfs__Attachment_Name__c = att.Name.substring(0,70);
                        docuSignEnvDoc1.dsfs__Document_Name__c = att.Name.substring(0,70);
                        
                    }
                    else{
                        docuSignEnvDoc1.dsfs__Attachment_Name__c = att.Name;
                        docuSignEnvDoc1.dsfs__Document_Name__c = att.Name;
                        
                    }
                    docuSignEnvDoc1.dsfs__Attachment_Name__c = docuSignEnvDoc1.dsfs__Attachment_Name__c+'.docx';
                    docuSignEnvDoc1.dsfs__Document_Name__c = docuSignEnvDoc1.dsfs__Document_Name__c+'.docx';
                    docuSignEnvDoclist.add(docuSignEnvDoc1);
                            
                }
            }
            
        }
        
        if(docuSignEnvDoclist.size() > 0){
            insert docuSignEnvDoclist;
        }
        
    } */   
}