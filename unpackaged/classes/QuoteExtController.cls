public with sharing class QuoteExtController {
    private Id quoteId;
    public QuoteExtController(ApexPages.StandardController stdController) {
        quoteId = stdController.getId();
    }
    public PageReference onSubmit() {
        // Query the Quote to get the Owner's Name
        SBQQ__Quote__c quote = [SELECT SBQQ__SalesRep__r.Name,SBQQ__SalesRep__r.Manager.IsActive,SBQQ__SalesRep__r.Manager.Name,SBQQ__StartDate__c,SBQQ__Type__c,Amendment_Start_Date__c,Renewal_Start_Date__c,Auto_renewal__c,SBQQ__Account__r.Current_Contract_End_Date__c FROM SBQQ__Quote__c WHERE Id = :quoteId];
        
        // Check if the Owner's Name is 'Marketing user' or 'Integration User'
        if (quote.SBQQ__SalesRep__r.Name == 'Marketing user' || quote.SBQQ__SalesRep__r.Name == 'Integration User') {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Please ensure Sales rep on the quote is assigned to the right Quote owner and not the Marketing user before submitting the quote for approvals.')); return null;
        }

        if (quote.SBQQ__SalesRep__r.Manager != null && !quote.SBQQ__SalesRep__r.Manager.IsActive) {
            ApexPages.addMessage(new ApexPages.Message(
                ApexPages.Severity.ERROR,
                'The Sales Rep\'s Manager (' + quote.SBQQ__SalesRep__r.Manager.Name + ') is inactive. Please get the right manager updated before submitting the quote for approval.'
            ));
            return null;
        }
        
        //BIRDEYE-106553
        if(quote.SBQQ__StartDate__c<system.today() && ((quote.SBQQ__Type__c=='Amendment' && quote.Amendment_Start_Date__c=='Next Billing Date') || (quote.SBQQ__Type__c=='Renewal' && quote.Renewal_Start_Date__c=='Next Billing Date'))){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'The Quote is configured with Next Billing Date but the Quote Start Date (' +quote.SBQQ__StartDate__c+ ') is in the past. Please reconfigure the Quote to select the correct dates before sending the Quote for Approvals.'));  return null;  
        }
        
        if(quote.SBQQ__StartDate__c<system.today() && quote.Auto_renewal__c==true && ((quote.SBQQ__Type__c=='Amendment' && quote.Amendment_Start_Date__c=='Contract End Date') || (quote.SBQQ__Type__c=='Renewal' && quote.Renewal_Start_Date__c=='Contract End Date'))){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'The Quote is configured with Contract End Date but the Quote Start Date (' +quote.SBQQ__StartDate__c+ ') is in the past. Please reconfigure the Quote to select the correct dates before sending the Quote for Approvals.')); return null;  
        }
        
        if(quote.SBQQ__Account__r.Current_Contract_End_Date__c<system.today() && quote.Auto_renewal__c==false && ((quote.SBQQ__Type__c=='Amendment' && quote.Amendment_Start_Date__c=='Immediately') || (quote.SBQQ__Type__c=='Renewal' && quote.Renewal_Start_Date__c=='Immediately'))){
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'The Quote is configured to start Immediately but the Contract End Date on the Account (' +quote.SBQQ__Account__r.Current_Contract_End_Date__c+ ') is of the past . Please make sure Start date on quote is selected as Contract end date to proceed further on the same.')); return null;  
        }
        
        try { 
            ApprovalsTriggerHandler.runApprovalRequiredOnQuote = true;
            SBAA.ApprovalAPI.submit(quoteId, SBAA__Approval__c.Quote__c);
            ApprovalsTriggerHandler.runApprovalRequiredOnQuote = false;
       	} 
        catch (Exception e) { ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, e.getMessage())); return null;}
        return new PageReference('/' + quoteId);
    }
    public PageReference onRecall() {
        if (quoteId != null) {
            SBAA.ApprovalAPI.recall(quoteId, SBAA__Approval__c.Quote__c);
        }
        return new PageReference('/' + quoteId);
    }
}