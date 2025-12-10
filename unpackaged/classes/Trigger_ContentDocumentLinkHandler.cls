public class Trigger_ContentDocumentLinkHandler {
    
    public static void createFileOnAccount(List<ContentDocumentLink> listCDocument){
        try{
            if(listCDocument != null && listCDocument.Size() >0){
                
                Set<Id> setLinkedIds = new Set<Id>();
                Map<Id, Id> mapLinkedIdToAccountId = new Map<Id, Id>();
                List<ContentDocumentLink> listCDoc = new List<ContentDocumentLink>();
                List<dsfs__DocuSign_Status__c> listDocuSignStatus = new List<dsfs__DocuSign_Status__c>();
                
                for(ContentDocumentLink objD : listCDocument){
                    if(String.isNotEmpty(objD.LinkedEntityId)){
                        setLinkedIds.add(objD.LinkedEntityId);
                    }
                }
                
                if(setLinkedIds.size() > 0){
                    listDocuSignStatus = [SELECT Id, dsfs__Company__c FROM dsfs__DocuSign_Status__c where Id IN: setLinkedIds and (dsfs__Company__c != null Or dsfs__Company__c != '')];
                    
                    for(dsfs__DocuSign_Status__c objD : listDocuSignStatus){
                        mapLinkedIdToAccountId.put(objD.Id, objD.dsfs__Company__c);
                        /*if(String.isNotEmpty(objD.dsfs__Company__c)){
                            mapLinkedIdToAccountId.put(objD.Id, objD.dsfs__Company__c);
                        }*/
                    }
                    
                    System.debug(':: mapLinkedIdToAccountId :: '+mapLinkedIdToAccountId);
                    for(ContentDocumentLink objD : listCDocument){
                        if(String.isNotEmpty(objD.LinkedEntityId)){
                            if(mapLinkedIdToAccountId.containskey(objD.LinkedEntityId)){
                                ContentDocumentLink objNewCont = objD.clone(false);
                                objNewCont.Id = null;
                                objNewCont.LinkedEntityId = mapLinkedIdToAccountId.get(objD.LinkedEntityId);
                                listCDoc.add(objNewCont);
                            }
                        }
                    }
                    
                    if(listCDoc != null && listCDoc.size() > 0){
                        insert listCDoc;
                    }
                }
            }
        }
        Catch(Exception e){system.debug(e);}    
    }

    public static void updateCheckboxOnPDFCreation(List<ContentDocumentLink> listCDocument){

        Set<Id> opportunityIds = new Set<Id>();
		Set<Id> cdlIds = new Set<Id>();
        //Set<Id> contentDocumentIdsSet = new Set<Id>();
        //Set<Id> linkedEntityIdsSet = new Set<Id>();
        
        for (ContentDocumentLink cdl : listCDocument) {
            cdlIds.add(cdl.id);
            //contentDocumentIdsSet.add(cdl.ContentDocumentId);
            //linkedEntityIdsSet.add(cdl.LinkedEntityId);
        }
        
        if(cdlIds.size() > 0){
            List<ContentDocumentLink> relevantCDLs = [SELECT Id, LinkedEntityId, LinkedEntity.Type, ContentDocument.FileType, ContentDocument.Title FROM ContentDocumentLink WHERE Id IN :cdlIds];
            
            /*List<ContentDocumentLink> relevantCDLs = [SELECT Id, LinkedEntityId, LinkedEntity.Type, ContentDocument.FileType, ContentDocument.Title FROM ContentDocumentLink 
                                                      WHERE Id IN :cdlIds and ContentDocumentId IN: contentDocumentIdsSet and LinkedEntityId IN :linkedEntityIdsSet and 
                                                      LinkedEntity.Type = 'Opportunity' and ContentDocument.FileType = 'PDF' and (ContentDocument.Title like 'BirdEye Web Checkout Contract%' or ContentDocument.Title like 'BirdEye Web Checkout Pilot%')];*/
            
            for (ContentDocumentLink cdl : relevantCDLs) {
                if (cdl.LinkedEntity.Type == 'Opportunity' && cdl.ContentDocument.FileType == 'PDF' && (cdl.ContentDocument.Title.startsWith('BirdEye Web Checkout Contract') ||cdl.ContentDocument.Title.startsWith('BirdEye Web Checkout Pilot'))) {
                   opportunityIds.add(cdl.LinkedEntityId);             
                }
            }
        }
        
        if(opportunityIds.size() > 0){
            List<Opportunity> opportunitiesToUpdate = [SELECT Id, Web_Checkout_Contract_Generated__c FROM Opportunity WHERE Id IN :opportunityIds];
            for (Opportunity opp : opportunitiesToUpdate) {
                opp.Web_Checkout_Contract_Generated__c = true;
            }
            
            try {
                TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass=true;
                TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass=true;
                update opportunitiesToUpdate;
            }catch (Exception ex){batchProcessUtil.sendErrorNotificationEmail('Trigger_ContentDocumentLinkHandler.updateCheckboxOnPDFCreation\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'Trigger_ContentDocumentLinkHandler.updateCheckboxOnPDFCreation');
            }
        }
    }

	public static void updateCheckboxOnPDFCreationCPQ(List<ContentDocumentLink> listCDocument){

        Set<Id> opportunityIds = new Set<Id>();
		Set<Id> quoteIds = new Set<Id>();
		Set<Id> cdlIds = new Set<Id>();
        
        for (ContentDocumentLink cdl : listCDocument) {
            cdlIds.add(cdl.id);
        }
        
        if(cdlIds.size() > 0){
            List<ContentDocumentLink> relevantCDLs = [SELECT Id, LinkedEntityId, LinkedEntity.Type, ContentDocument.FileType, ContentDocument.Title FROM ContentDocumentLink WHERE Id IN :cdlIds];
            
            /*List<ContentDocumentLink> relevantCDLs = [SELECT Id, LinkedEntityId, LinkedEntity.Type, ContentDocument.FileType, ContentDocument.Title FROM ContentDocumentLink 
                                                      WHERE Id IN :cdlIds and ContentDocumentId IN: contentDocumentIdsSet and LinkedEntityId IN :linkedEntityIdsSet and 
                                                      LinkedEntity.Type = 'Opportunity' and ContentDocument.FileType = 'PDF' and (ContentDocument.Title like 'BirdEye Web Checkout Contract%' or ContentDocument.Title like 'BirdEye Web Checkout Pilot%')];*/
            
            for (ContentDocumentLink cdl : relevantCDLs) {
                if (cdl.LinkedEntity.Type == 'SBQQ__Quote__c' && cdl.ContentDocument.FileType == 'PDF' && (cdl.ContentDocument.Title.startsWith('BirdEye Web Checkout Contract') ||cdl.ContentDocument.Title.startsWith('BirdEye Web Checkout Pilot'))) {
                   quoteIds.add(cdl.LinkedEntityId);             
                }
            }
        }

		List<SBQQ__Quote__c> quotes = [SELECT Id, SBQQ__Opportunity2__c FROM SBQQ__Quote__c WHERE Id IN :quoteIds];
		
        for (SBQQ__Quote__c quoteRec : quotes){
            opportunityIds.add(quoteRec.SBQQ__Opportunity2__c);
        }
        
        if(opportunityIds.size() > 0){
            List<Opportunity> opportunitiesToUpdate = [SELECT Id, Web_Checkout_Contract_Generated__c FROM Opportunity WHERE Id IN :opportunityIds];
            for (Opportunity opp : opportunitiesToUpdate) { opp.Web_Checkout_Contract_Generated__c = true;   }
            
            try {  TAF_Opportunity_BeforeUpdate.isOpportunityTriggerBypass=true;   TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass=true;         update opportunitiesToUpdate;
            }catch (Exception ex){batchProcessUtil.sendErrorNotificationEmail('Trigger_ContentDocumentLinkHandler.updateCheckboxOnPDFCreationCPQ\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'Trigger_ContentDocumentLinkHandler.updateCheckboxOnPDFCreation');
            }
        }
    }
   
    public static void handleAfterInsert(List<ContentDocumentLink> newContentLinks) {
        Set<Id> quoteIds = new Set<Id>();
         Set<Id> quoteIds2 = new Set<Id>();
         Set<Id> quoteIds3 = new Set<Id>();
         Set<Id> quoteIds4 = new Set<Id>();
         Set<Id> quoteIds5 = new Set<Id>();
        integer a=0;
        integer b=0;
        integer c=0;
        integer d=0;
        integer e=0;
         Set<Id> quoteIds6 = new Set<Id>();
         Set<Id> quoteIds7 = new Set<Id>();
         Set<Id> quoteIds8 = new Set<Id>();
         Set<Id> quoteIds9 = new Set<Id>();
         Set<Id> quoteIds10 = new Set<Id>();
        integer f=0;
        integer g=0;
        integer h=0;
        integer k=0;
        integer l=0;

        // Gather all Quote IDs from the newly added ContentDocumentLinks
        for (ContentDocumentLink cdl : newContentLinks) {
            if (cdl.LinkedEntityId != null && cdl.LinkedEntityId.getSObjectType() == SBQQ__Quote__c.SObjectType) {  quoteIds.add(cdl.LinkedEntityId);
            }
        }

        if (!quoteIds.isEmpty()) {
            // Query related quotes and their opportunities
            List<SBQQ__Quote__c> quotesWithOpp = [SELECT Id, SBQQ__Opportunity2__c FROM SBQQ__Quote__c WHERE Id IN :quoteIds and SBQQ__Opportunity2__r.Web_Checkout_Active_Link__c !=null];  Map<Id, Id> quoteToOppMap = new Map<Id, Id>();

            // Map Quote IDs to Opportunity IDs
            for (SBQQ__Quote__c quote : quotesWithOpp) {if (quote.SBQQ__Opportunity2__c != null) {     quoteToOppMap.put(quote.Id, quote.SBQQ__Opportunity2__c);      }        }         List<ContentDocumentLink> newLinks = new List<ContentDocumentLink>();

            // Create new ContentDocumentLinks for each related opportunity
            for (ContentDocumentLink cdl : newContentLinks) { Id oppId = quoteToOppMap.get(cdl.LinkedEntityId);
                if (oppId != null) {    newLinks.add(new ContentDocumentLink(           ContentDocumentId = cdl.ContentDocumentId, LinkedEntityId = oppId,  ShareType = 'V'                ));
                } }

            // Insert the new links
            if (!newLinks.isEmpty()) {     insert newLinks;}
        }
    }
}