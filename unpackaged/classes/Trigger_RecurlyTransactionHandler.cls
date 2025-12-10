/**
Trigger handler class for Recurly Transaction
**/
Public Class Trigger_RecurlyTransactionHandler
{

    //Update Last paid on date on related account
    public  static void updateAccount(List<recurly_v2__Recurly_Transaction__c> triggerNew,Map<id,recurly_v2__Recurly_Transaction__c>oldMap)
    {
        List<recurly_v2__Recurly_Transaction__c> lstrTn= new List<recurly_v2__Recurly_Transaction__c>();
        Map<Id,Account> mapAcc;
        Set<Id> setAccIds = new Set<Id>();
 
        for(recurly_v2__Recurly_Transaction__c rTn: triggerNew)
        {
        
            if((rTn.recurly_v2__Account__c<>null && rTn.recurly_v2__Status__c<>null && rTn.recurly_v2__Status__c.equalsIgnoreCase('Success') && rTn.recurly_v2__Amount__c > 0) && (Trigger.oldmap==null || rTn.recurly_v2__Account__c<>oldMap.get(rTn.id).recurly_v2__Account__c || rTn.recurly_v2__Status__c<>oldMap.get(rTn.id).recurly_v2__Status__c))
            {
                setAccIds.add(rTn.recurly_v2__Account__c);
                lstrTn.add(rTn);

            }
        }
       system.debug(lstrTn);
       
        if(!lstrTn.isempty() && !setAccIds.isempty())
        {
            mapAcc = new Map<Id,Account>([select id,last_paid_on__c from account where id in: setAccIds]);
            for(recurly_v2__Recurly_Transaction__c rTn: lstrTn)
            {
                if(rTn.recurly_v2__Account__c<>null)
                {
                    date dt = (rTn.recurly_v2__Collected_At__c).date();                
                    Account objAcc = mapAcc.get(rTn.recurly_v2__Account__c);
                    if(objAcc.last_paid_on__c==null)
                    {
                    objAcc.last_paid_on__c = date.today();
                    }
                    else if(objAcc.last_paid_on__c<dt)
                    {
                    objAcc.last_paid_on__c = dt;
                    }
                 }
              }
            update mapAcc.values();
            }        
    
    }
   
}