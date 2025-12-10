Public Class Trigger_IntegrationDetail_Handler
{ 
    //Mark cases as resolved when Sikka is unmapped
    public void markCasesAsResolved(List<Integration_Detail__c> triggerNew, map<Id,Integration_detail__c> mapOldIDetail)
    {
        Set<Id> setIDetail = new Set<Id>();
        List<case> lstcasetoUpdate = new List<Case>(); 
        List<CaseComment> lstCaseComment = new List<CaseComment>();
        CaseComment objCaseCOmment; 
        List<Account> lstAccounttoUpdate = new List<Account>();

        for(Integration_detail__c objIDetail : triggerNew)
        {
            if(objIDetail.Integration_Type__c<>null && objIDetail.Status__c<>null &&  objIDetail.Integration_Type__c=='3rd Patry - Sikka' && objIDetail.Status__c=='Inactive' && objIDetail.Status__c<>mapOldIDetail.get(objIDetail.id).Status__c)
            {
                setIDetail.add(objIDetail.id);
            }
        }

        system.debug(setIDetail);

        for(case objCase : [select status,accountid from case where integration_detail__c in: SetIDetail and isclosed=false and status<>'Resolved'])
        {
            objCase.status='Resolved';
            lstcasetoUpdate.add(objCase);

            objCaseComment= new CaseComment(parentid=objCase.id,commentbody='Marking Case as resolved as Sikka is inactive');
            lstCaseComment.add(objCaseCOmment);
            Account objAcc = new Account(id=objCase.accountid,integration_Status__c='Not Integrated');
            if(!lstAccounttoUpdate.contains(objAcc))
            lstAccounttoUpdate.add(objAcc);
        }

        if(!lstcasetoUpdate.isempty())
        {
            update lstcasetoUpdate;
            insert lstcaseComment;
            system.debug(lstAccounttoUpdate);
            if(!lstAccounttoUpdate.isempty())
            {
                update lstAccounttoUpdate;
            }
        }
    }
}