public class ClosedLostAccountClass {
   // public static Boolean stopRecursion = false;
    public static Set<Id> Recursionset = new Set<id>();
    
    public static void updateRecAccount(List<recurly_v2__Recurly_Account__c > recAccounts,map<Id,recurly_v2__Recurly_Account__c> mapOld){
        //if(!stopRecursion ) {
        //stopRecursion = true;
        Set<Id> setAccountIds = new Set<Id>();
        
        for(recurly_v2__Recurly_Account__c recAccount:recAccounts){
            if(recAccount.recurly_v2__Status__c<>null && recAccount.recurly_v2__Status__c<>mapold.get(recAccount.id).recurly_v2__Status__c && recAccount.recurly_v2__Status__c.equals('Inactive')){
                if(!Recursionset.contains(recAccount.recurly_v2__Account__c)){
                    setAccountIds .add(recAccount.recurly_v2__Account__c); 
                    Recursionset.add(recAccount.recurly_v2__Account__c);
                }
            }
        }
        if(setAccountIds !=null && setAccountIds.size()>0){
            //BIRD-28476, for Hybrid hierarchy
        /*    Map<id , String> Accountparentmap = new map<id, String>();
            Map<id , Account> setmap = new map<id, Account>();
            for(Account Accone :[select id,parentid, Parent.Account_Status__c from Account where id in : setAccountIds And parentid != null]){
                setmap.put(accone.parentid, accone);
               
            }
            if (setmap != null && setmap.size()>0){
                for( recurly_v2__Recurly_Account__c recacc : [select Id,recurly_v2__Account__c,recurly_v2__Status__c  from recurly_v2__Recurly_Account__c  where recurly_v2__Account__c in : setmap.keySet() And recurly_v2__Status__c = 'Active'  ]){
                    Accountparentmap.put(setmap.get(recacc.recurly_v2__Account__c).id,recacc.recurly_v2__Status__c ) ;
                  
                }
            }
           */
            if (setAccountIds !=null && setAccountIds.size()>0){
                List<recurly_v2__Recurly_Account__c> objAccounts = [select Id,recurly_v2__Code__c,recurly_v2__Account__c,Call_CloseLost_Case_API__c  from recurly_v2__Recurly_Account__c where recurly_v2__Account__c in :setAccountIds ];
                if(objAccounts != null && objAccounts.size() > 0){
                    for(recurly_v2__Recurly_Account__c objAccount : objAccounts){
                    //    if(!( Accountparentmap != null && Accountparentmap.get(objAccount.recurly_v2__Account__c)== 'Active')){
                            objAccount.Call_CloseLost_Case_API__c = true;    
                    //    }
                    }
                }
                if(objAccounts !=null && objAccounts.size()>0)
                    update objAccounts;
            }
            // }        
            
        }
    }
    
}