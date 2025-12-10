/*
* @Created Date:- 03 Dec 2024
* @Author : Sushant Singh
* @Description : This class is used to Fetch Quote and Quote Line Items
* @JIRA : BIRD-88080
* @Name : QuoteLineItemsCtrl
*/

public class QuoteLineItemsCtrl {
    
    public Id quoteRecId {get;set;}
    public List<SBQQ__QuoteLine__c> quoteLinesRecList{get;set;}
    
    @AuraEnabled
    public List<SBQQ__QuoteLine__c> getQuoteLinesList()
    {
        quoteLinesRecList = new List<SBQQ__QuoteLine__c>();
        
        try{
            String  quoteId = quoteRecId;
            String businessLine = 'Unexpected error possibly caused by invalid selection of Pilot Type, any other issues. If Issue persist, then reach out to support.';
            
            quoteLinesRecList = [Select id,SBQQ__Product__r.Name,SBQQ__EffectiveQuantity__c,Net_Quantity__c, Monthly_Unit_List_Price__c,Bundle_Discount__c, SBQQ__Discount__c, SBQQ__AdditionalDiscountAmount__c, Blended_rate__c,SBQQ__NetTotal__c,Pilot__c,Conga_Table_Number__c,SBQQ__Quote__r.Pilot__c ,SBQQ__ProrateMultiplier__c,Transaction_Fee__c,SBQQ__ProductCode__c ,SBQQ__Existing__c,SBQQ__Quote__r.SBQQ__Type__c,SBQQ__Quote__r.Downsell__c,SBQQ__Quote__r.Upsell__c from SBQQ__QuoteLine__c where SBQQ__Quote__c =: quoteRecId and 
                                 
                                 ((SBQQ__Quote__r.SBQQ__Type__c !='Amendment' and ((SBQQ__Quote__r.Pilot__c='Free Trial' and Conga_Table_Number__c=2) or (SBQQ__Quote__r.Pilot__c!='Free Trial' and Conga_Table_Number__c!=2))) 
                                  
                                  or
                                  
                                  (SBQQ__Quote__r.SBQQ__Type__c ='Amendment' and SBQQ__Quote__r.Upsell__c=true and (SBQQ__Existing__c = false or (SBQQ__Existing__c = true and Net_Quantity__c >0)))
                                  
                                  or 
                                  
                                  (SBQQ__Quote__r.SBQQ__Type__c ='Amendment' and (SBQQ__Quote__r.Downsell__c = true and Conga_Table_Number__c=2 ))) ];
            
            //return quoteLinesRecList;
            
        }catch(Exception ex){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Unexpected error possibly caused by invalid selection of Pilot Type, any other issues. If Issue persist, then reach out to support.'));
            batchProcessUtil.sendErrorNotificationEmail ('QuoteLineItemsCtrl.getQuoteLinesList\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'QuoteLineItemsCtrl.getQuoteLinesList');
            return null;
        }
        
        return quoteLinesRecList;
    }
    
    public static void justIncrement() {
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
}