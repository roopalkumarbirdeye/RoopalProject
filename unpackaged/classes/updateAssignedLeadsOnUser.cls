public  without sharing class updateAssignedLeadsOnUser {
    // update Current_Assigned_Leads__c on user, once lead to assigned to owner whose Maximun_Lead_Capping__c is defined at User level
  public static void updateCurrentAssignedLeadOnUser(map<Id,Integer> mapOwnerIdToAssignedLeads){
       /*   List<User> lstUserToUpdate=new List<User>();
         if(mapOwnerIdToAssignedLeads!=null && mapOwnerIdToAssignedLeads.size()>0){
             for(Id tempObj:mapOwnerIdToAssignedLeads.keySet()){
                 lstUserToUpdate.add(new User(Id=tempObj,Current_Assigned_Leads__c=mapOwnerIdToAssignedLeads.get(tempObj) ));
             }
         }
         if(lstUserToUpdate.size()>0)
             update lstUserToUpdate;
  */
     }
  }