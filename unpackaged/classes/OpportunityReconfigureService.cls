public without sharing class OpportunityReconfigureService {

    @AuraEnabled
    public static void reconfigureOpportunity(
        Id opportunityId,
        String stageName,
        String paymentStatus,
        String docusignStatus,
        String pilottype
    ) {
        // Enforce null checks for the parameters before using them
        if (opportunityId == null) {
            throw new AuraHandledException('Opportunity ID cannot be null.');
        }

        Opportunity oppToUpdate = new Opportunity();
        oppToUpdate.Id = opportunityId;
        
        // Only assign values if they are not null to avoid overwriting with nulls
        if (stageName != null) {
            oppToUpdate.StageName = stageName;
        }
      //  if (paymentStatus != null) {
            oppToUpdate.Payment_Status__c = paymentStatus;
//        }
      //  if (docusignStatus != null) {
            oppToUpdate.Docusign_Status__c = docusignStatus;
        if (pilottype == 'Full Rollout'){
           oppToUpdate.Onboard_Status__c = null; 
       //oppToUpdate.Onboard_Skipped_by_Billing_Flow__c = false;
            oppToUpdate.Setup_Fees_Charged__c =false;
        }
//}

        try {
            // Use a try-catch block to handle any potential DML exceptions
            update oppToUpdate;
        } catch (DmlException e) {
            // Throw an AuraHandledException to send a user-friendly error message back to the LWC
            throw new AuraHandledException(e.getMessage());
        }
    }
     @AuraEnabled(cacheable=false)
    public static Id getLatestPilotOrOptOutQuote(Id opportunityId) {
        SBQQ__Quote__c q = [
            SELECT Id 
            FROM SBQQ__Quote__c 
            WHERE (Pilot__c = 'Paid Pilot' OR Opt_Out_Period__c > 0)
              AND SBQQ__Status__c = 'Contract Signed'
              AND SBQQ__Opportunity2__c = :opportunityId
            ORDER BY CreatedDate DESC 
            LIMIT 1
        ];
        return q != null ? q.Id : null;
    }
}