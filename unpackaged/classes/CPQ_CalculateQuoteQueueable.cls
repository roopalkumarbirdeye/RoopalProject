public class CPQ_CalculateQuoteQueueable{
   
    @Future(callout=true)
    public static void calculatePrimaryQuotes(LIST<Id> quoteIds) {
       
            String quoteJSON = SBQQ.ServiceRouter.read('SBQQ.QuoteAPI.QuoteReader', quoteIds[0]);
            CPQ_QuoteModel quoteModel = (CPQ_QuoteModel) JSON.deserialize(quoteJSON, CPQ_QuoteModel.class);            
            QuoteCalculator calculator = new QuoteCalculator();
            calculator.calculate(quoteModel, 'CPQ_MyCallback');
        
    }

    
    
    
}