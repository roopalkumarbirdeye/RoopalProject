Public Class Trigger_ExtCaseComments_Handler
{
    //update last activity date on case if created by case owner
    public static void UpdateLastActivityDt(List<External_Case_Comment__c> triggerNew)
    {
        Set<Id> caseIds = new Set<Id>();
        map<Id,Case> mapCase;
        List<External_Case_Comment__c> lstObjExcc = new List<External_Case_Comment__c>();

        for(External_Case_Comment__c objExcc: triggerNew)
        {
            if(objExcc.Case__c<>null)
            {
                caseIds.add(objExcc.Case__c);
                lstObjExcc.add(objExcc);
            }
        }

        if(!caseIds.isempty())
        {
            mapCase=new map<id,case>([Select ownerid,last_activity_date_time__c from case where id in: caseids]);

            for(External_Case_Comment__c objExcc: lstObjExcc)
            {
                if(((string)mapCase.get(objExcc.case__c).ownerid).Substring(0,15)==objExcc.createdbyid)
                {
                    mapCase.get(objExcc.case__c).last_activity_date_time__c=datetime.now();
                }
            }

            update mapCase.values();

        }

    }

}