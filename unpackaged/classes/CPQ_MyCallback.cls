global without sharing class CPQ_MyCallback implements SBQQ.CalculateCallback {
  global void callback(String quoteJSON){
      try{
      /*system.debug(quoteJSON);
      CPQ_QuoteModel quoteModel = (CPQ_QuoteModel) JSON.deserialize(quoteJSON, CPQ_QuoteModel.class);
      
      LIST<SBQQ__QuoteLine__c> cpqLineItems = new LIST<SBQQ__QuoteLine__c>();
      for(CPQ_QuoteLineModel cpqLine: quoteModel.lineItems){
          cpqLineItems.add(cpqLine.record);
          
      }
      system.debug(cpqLineItems);*/
      //update quoteModel.record;
      //update cpqLineItems;
       SBQQ.ServiceRouter.save('SBQQ.QuoteAPI.QuoteSaver', quoteJSON);
      }catch(Exception ex){system.debug(ex.getMessage());}
  }
}