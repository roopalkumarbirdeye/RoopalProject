public without sharing class Trigger_RecurlySubscriptionUpsellCase
{
    
   //Added below code as part of BIRDEYE-29091    
    public static void createUpsellCase(List<recurly_v2__Recurly_Subscription__c> triggerNew,Map<Id,recurly_v2__Recurly_Subscription__c> oldMap)
    {
        Set<Id> setAccIds = new Set<Id>();
        List<case> lstCaseToInsert = new List<case>();             
        
        for(recurly_v2__Recurly_Subscription__c objRSub : triggerNew)
        {
            if(objRSub.recurly_v2__Quantity__c !=null &&  objRSub.recurly_v2__Quantity__c!= oldMap.get(objRSub.id).recurly_v2__Quantity__c && objRSub.recurly_v2__Quantity__c> oldMap.get(objRSub.id).recurly_v2__Quantity__c  )
            {
                if(objRsub.recurly_v2__Account__c<>null)
                setAccIds.add(objRsub.recurly_v2__Account__c);
            }
        }
        
        if(!setAccIds.isempty())
        {   
            try
            {
                       
                for(Account objAcc : [Select id,Name from Account where id in : setAccIds AND Segment__c!='Channel'])
                {
                    case objCase = new case();
                    objCase.subject = Label.Upsell_Case_Subject+' - '+objAcc.Name;
                    objCase.AccountId = objAcc.id;
                    objCase.Ownerid = Label.Case_Assignee_VA_Team;
                    objCase.Type ='Support';
                    objCase.Case_Reason_dependent__c ='Task';
                    objCase.Modules__c = 'Setup';                    
                    lstCaseToInsert.add(objCase);
                }
                if(lstCaseToInsert.Size()>0)
                {
                    insert lstCaseToInsert;
                }
            }
        catch(Exception e)
        {
            system.debug(e.getmessage());
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > Trigger_RecurlySubscriptionUpsellCase.createUpsellCase\n', e.getStackTraceString());

        } 
        }
    } 
}