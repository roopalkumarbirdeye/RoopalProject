public class CPQ_ContractAmender {
    public static  CPQ_QuoteModel load(String contractId) {
        String quoteJSON = SBQQ.ServiceRouter.load('SBQQ.ContractManipulationAPI.ContractAmender', contractId, null);
        system.debug('json'+quoteJSON);
        return (CPQ_QuoteModel) JSON.deserialize(quoteJSON, CPQ_QuoteModel.class);
    }
}