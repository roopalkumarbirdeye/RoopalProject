public class ExistingProductsCtrl {
    
    public Id quoteRecId {get;set;}
    
    public List<SBQQ__Subscription__c> subscriptions{get;set;}
    
    @AuraEnabled
    public List<SBQQ__Subscription__c> getSubscriptionsList()
    {
        
        subscriptions = new List<SBQQ__Subscription__c>();
        List<SBQQ__Quote__c> quoteRec = new List<SBQQ__Quote__c>();
        try{
            String  quoteId = quoteRecId;
         	// get contract
            quoteRec = [Select Id, Opportunity_Type__c, RenewedContract__c, SBQQ__Opportunity2__r.SBQQ__AmendedContract__c from SBQQ__Quote__c where Id=:quoteId];
            if(quoteRec[0].Opportunity_Type__c == 'Renewal' && quoteRec[0].RenewedContract__c != null){
                subscriptions = [Select Id,CurrencyIsoCode,SBQQ__ProductName__c,SBQQ__Quantity__c,SBQQ__StartDate__c,SBQQ__EndDate__c,Blended_rate__c,SBQQ__NetPrice__c,Net_Total__c from SBQQ__Subscription__c where SBQQ__Contract__c =:quoteRec[0].RenewedContract__c];
            }
            else if(quoteRec[0].Opportunity_Type__c == 'Existing Business' && quoteRec[0].SBQQ__Opportunity2__r.SBQQ__AmendedContract__c != null){
                subscriptions = [Select Id,CurrencyIsoCode,SBQQ__ProductName__c,SBQQ__Quantity__c,SBQQ__StartDate__c,SBQQ__EndDate__c,Blended_rate__c,SBQQ__NetPrice__c,Net_Total__c from SBQQ__Subscription__c where SBQQ__Contract__c =:quoteRec[0].SBQQ__Opportunity2__r.SBQQ__AmendedContract__c];
            }
        }catch(Exception ex){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Unexpected error occurred'));
            batchProcessUtil.sendErrorNotificationEmail ('ExistingProductsCtrl.getSubscriptionsList\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'ExistingProductsCtrl.getSubscriptionsList');
            return null;
        }
        
        return subscriptions;
    }

}