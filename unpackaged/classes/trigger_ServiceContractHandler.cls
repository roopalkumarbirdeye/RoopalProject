Public class trigger_ServiceContractHandler

{ 
    
    public static boolean isManualOppInserted=false;
    public static void justIncrement(){
        Integer i = 0;
    }

 
    /*
Name:Faisal Khan
Date:18-09-2020
Userstory:BIRDEYE-72020
Change:New
Description: update Manual Renewal Opportunity Previous MRR
*/
    
 /*   public static void onchangeServiceContract(List<ServiceContract> triggerNew, Map<Id,ServiceContract> oldMap){
        
        if(!isManualOppInserted){
            
            try{
                List<Opportunity> lstOpportunity=new List<Opportunity>();
                //Set<Id> setOfServiceContractIds=new Set<Id>();
                Set<Id> setOfAccountIds=new Set<Id>();
                Map<Id,Opportunity> mapOfaccOpp=new Map<Id,Opportunity>();
                Map<Id,ServiceContract> mapOfservContract=new Map<Id,ServiceContract>();
                
                
                for(ServiceContract serv : triggerNew){
                    if(serv.TotalPrice!=oldMap.get(serv.Id).TotalPrice || serv.LineItemMRR__c!=oldMap.get(serv.Id).LineItemMRR__c){
                        // setOfServiceContractIds.add(serv.Id);
                        mapOfservContract.put(serv.AccountId,serv);
                        setOfAccountIds.add(serv.AccountId);
                    }
                }
                
                if(setOfAccountIds.size()>0){
                    for(Opportunity opp : [Select Id,AccountId from Opportunity where accountId In:setOfAccountIds and isclosed=false and Type='Renewal']){
                        opp.Previous_MRR__c=mapOfservContract.get(opp.Accountid).MRR__c;
                        lstOpportunity.add(opp);
                    }
                    isManualOppInserted=true;
                    
                    update lstOpportunity;
                }
                
                
            }  
            catch(Exception e){
                batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > trigger_ServiceContractHandler.onchangeServiceContract\n',e.getmessage()+'\n'+e.getStackTraceString());
                Log.get().add(e, 'trigger_ServiceContractHandler.onchangeServiceContract');
            }

        }
  
    } */
    
    //BIRDEYE-112630-WF on Service Contract : Service Contract Update-Sushant-Start
 /*   public static void updateServiceContract (List<ServiceContract> triggerNew, Map<Id,ServiceContract> oldMap)
    {
        try
        {
           for (ServiceContract sCon : triggerNew) 
           {
               if ((oldMap == null || (oldMap != null && sCon.Payment_Mode__c!=oldMap.get(sCon.Id).Payment_Mode__c)) && sCon.Is_Active_Contract__c==false)
               {
                   sCon.Is_Active_Contract__c = true;
                   sCon.Payment_Type__c = sCon.Payment_Mode__c;
               }
           }
        }
        catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > trigger_ServiceContractHandler.updateServiceContract\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'trigger_ServiceContractHandler.updateServiceContract');
        }
    } */
    //BIRDEYE-112630-End

}