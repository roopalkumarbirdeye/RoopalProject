public class selfAmendAccountMRRUpdate implements Queueable {
    private List<Opportunity> OpportunityList;

    // Constructor to pass the Opportunity object
    public selfAmendAccountMRRUpdate(List<Opportunity> OpportunityList) {
        this.OpportunityList = OpportunityList;
    }

    public void execute(QueueableContext context) {
        // Query the related Account
        Map<id, Double> MrrAccountMap = New Map<id, Double>();
        Set<id> OppSet =new Set<id>();
        List<Account> AccListtoupdate = new List<Account>();
        for ( opportunity opp :OpportunityList){
            MrrAccountMap.put(opp.Accountid, opp.Mrr__c);
            OppSet.add(Opp.id);
        }
         List<SBQQ__Quote__c> QUotetoupdate =new List<SBQQ__Quote__c>();
        List<SBQQ__Quote__c> QuoteList = [Select id,SBQQ__Status__c,Self_Amend__c from SBQQ__Quote__c where SBQQ__Opportunity2__c IN :OppSet order by createddate desc];

        // Update the status of each quote
        for (SBQQ__Quote__c  Quote: QuoteList) {
            if (Quote.Self_Amend__c ==true ){
                        Quote.SBQQ__Status__c ='Contract Signed';
                        QUotetoupdate.add(Quote);
                    }
        }

       system.debug('MrrAccountMap'+MrrAccountMap);
        
        List<Account> accList = [SELECT Id, mrr__c FROM Account WHERE Id = :MrrAccountMap.keyset() LIMIT 1];

        // Update the Account field
        for (Account acc : accList){
        acc.mrr__c = Acc.Mrr__c + MrrAccountMap.get(Acc.id);
        }
        if (AccListtoupdate !=null && AccListtoupdate.size()>0){
           update  AccListtoupdate;
            
            
        }
         // Perform the DML update
        if (QUotetoupdate !=null && QUotetoupdate.size()>0) {
            update QUotetoupdate;
        }
        
    }
}