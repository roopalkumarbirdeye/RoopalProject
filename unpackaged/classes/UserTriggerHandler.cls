/*
Purpose of class: Trigger handler for User Trigger :
Author:Om Shankar
Created Date: Jan 10,2020
*/
public class UserTriggerHandler
{
    public static boolean isMemberUpdated=true;
    public static map<String,String> rolesUsed = GetEligibleRoleNames.populateRoleMap('UserTriggerHandler');
    public static List<UserRole> roleNamesExisting = [Select id,name from UserRole];
    public static map<Id,String> existingRolesMap;
     
    //Changes start here BIRDEYE-59380. Change owner:Om Shankar
    public static void UpdateMemberActiveStatus(List<User> NewList, map<id,User> newMap,map<id,User> oldMap)
    {
        if(isMemberUpdated){
            //Changes start here BIRDEYE-59380. Change owner:Om Shankar
            /*List<Assignment_Group_Member__c> membersToBeUpdate=new List<Assignment_Group_Member__c>();
            set<Id> setOfUsers=new set<Id>();
            try
            {
                
                for(User  temp: NewList)
                {
                    if(temp.Current_Assigned_Leads__c!=null && temp.Current_Assigned_Leads__c !=oldMap.get(temp.id).Current_Assigned_Leads__c )
                    {
                        setOfUsers.add(temp.Id);
                    }  
                }
                
                if(!setOfUsers.isEmpty()){
                    for(Assignment_Group_Member__c member:[SELECT Id,Assignment_Group__r.Maximum_Capping__c,Assignment_Group__r.Minimum_Capping__c,User__c FROM Assignment_Group_Member__c WHERE  User__c IN :setOfUsers ])
                    {
                        
                        if(member.Assignment_Group__r.Maximum_Capping__c!=null && member.Assignment_Group__r.Minimum_Capping__c!=null){
                            
                            if(newMap.get(member.user__c)!=null && member.Assignment_Group__r.Maximum_Capping__c<=  newMap.get(member.user__c).Current_Assigned_Leads__c ){
                                member.Active__c=false;
                                membersToBeUpdate.add(member);
                            }
                            
                            if(newMap.get(member.user__c)!=null && newMap.get(member.user__c).Current_Assigned_Leads__c <= member.Assignment_Group__r.Minimum_Capping__c ){
                                member.Active__c=true;
                                membersToBeUpdate.add(member);
                            }
                        }   
                    }
                    
                } 
                
                if(!membersToBeUpdate.isEmpty())
                {
                    update membersToBeUpdate;
                    isMemberUpdated=false;
                }
                
                
            }
            catch(Exception e)
            {
                system.debug(e.getmessage());
                batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > UserTriggerHandler.UpdateMemberActiveStatus\n',e.getlinenumber()+'\n'+e.getmessage()+'\n'+e.getStackTraceString());
                Log.get().add(e, 'UserTriggerHandler.UpdateMemberActiveStatus');
            } */
        }  
    }
    //Changes Ends here BIRDEYE-59380. Change owner:Om Shankar
    
    // Changes of BIRDEYE-110240
    /*public static void UpdateFirstLineManager(List<User> NewList, map<id,User> oldMap){
        List<Opportunity> oppList = new List<Opportunity>();
        List<Opportunity> oppListToUpdate = new List<Opportunity>();
        Set<Id> userListIdSet = new Set<Id>();
        Set<String> salesSegmentSet= new Set<String>();
        Set<String> userRoleSet = new Set<String>();
        Set<String> userRoleContainsSet = new Set<String>();
        Set<String> countrySet = new Set<String>();
        Map<Id, Id> userIdToManagerIdMap = new Map<Id, Id>();
        Map<Id, Id> userIdToSecondLineManagerIdMap = new Map<Id, Id>();
        try{
            List<Line_Manager__mdt> lineManagerData = [SELECT Id, First_Line_Manager__c, Second_Line_Manager__c, Sales_Segment__c, User_Role__c,User_Role_Contains__c, Country__c From Line_Manager__mdt];
            for(Line_Manager__mdt lmd: lineManagerData){
                if(lmd.First_Line_Manager__c != null || lmd.Second_Line_Manager__c != null){
                    salesSegmentSet.add(lmd.Sales_Segment__c);
                    userRoleSet.add(lmd.User_Role__c);
                    userRoleContainsSet.add(lmd.User_Role_Contains__c);
                    countrySet.add(lmd.Country__c);
                    
                }
                
            }
            for(User tempUser : NewList ){
                if((tempUser.ManagerId != null && tempUser.ManagerId != oldMap.get(tempUser.Id).ManagerId && tempUser.IsActive) || (tempUser.Mgmt_Chain_Level_01__c != null && tempUser.Mgmt_Chain_Level_01__c != oldMap.get(tempUser.Id).Mgmt_Chain_Level_01__c && tempUser.IsActive) ){
                    userListIdSet.add(tempUser.id);
                    if(tempUser.User_Role__c != '' && checkCondition(salesSegmentSet, tempUser.User_Role__c) && checkCondition(userRoleSet, tempUser.User_Role__c) && checkCondition(userRoleContainsSet, tempUser.User_Role__c) && checkCondition(countrySet, tempUser.User_Role__c)){
                        if(lineManagerData.size() > 0){
                            for(Line_Manager__mdt lm: lineManagerData){
                                if (tempUser.User_Role__c.contains(Line_Manager__mdt.getInstance('LM_28_Tradeshow').User_Role__c) && lm.User_Role__c.contains(Line_Manager__mdt.getInstance('LM_28_Tradeshow').User_Role__c)){   
                                    userIdToManagerIdMap.put(tempUser.id, lm.First_Line_Manager__c != null ? lm.First_Line_Manager__c : tempUser.ManagerId); 
                                    userIdToSecondLineManagerIdMap.put(tempUser.id, lm.Second_Line_Manager__c != null ? lm.Second_Line_Manager__c : tempUser.ManagerId);      
                                }else if((lm.Sales_Segment__c != null && tempUser.User_Role__c.contains(lm.Sales_Segment__c)) && tempUser.User_Role__c.contains(lm.User_Role__c) && (lm.User_Role_Contains__c != null && tempUser.User_Role__c.contains(lm.User_Role_Contains__c)) && tempUser.User_Role__c.contains(lm.Country__c)){
                                    userIdToManagerIdMap.put(tempUser.id, lm.First_Line_Manager__c != null ? lm.First_Line_Manager__c : tempUser.ManagerId);
                                    userIdToSecondLineManagerIdMap.put(tempUser.id, lm.Second_Line_Manager__c != null ? lm.Second_Line_Manager__c : tempUser.ManagerId);
                                }
                            }
                        }
                    }else{
                        userListIdSet.add(tempUser.id);
                        userIdToManagerIdMap.put(tempUser.id, tempUser.ManagerId);
                        userIdToSecondLineManagerIdMap.put(tempUser.id, tempUser.Mgmt_Chain_Level_01__c);
                    }
                }
            }
            
            if(userListIdSet.Size() > 0){
                oppList = [SELECT Id, Name, First_line_manager__c, X2nd_line_manager__c, OwnerId FROM Opportunity Where OwnerId IN: userListIdSet AND (First_line_manager__c != null OR X2nd_line_manager__c != null) AND IsClosed = False];
                system.debug('oppList'+oppList);
                for(Opportunity opp : oppList){
                    if(opp.First_line_manager__c != userIdToManagerIdMap.get(opp.OwnerId) || opp.X2nd_line_manager__c != userIdToSecondLineManagerIdMap.get(opp.OwnerId)){
                        opp.First_line_manager__c = userIdToManagerIdMap.get(opp.OwnerId);
                        opp.X2nd_line_manager__c = userIdToSecondLineManagerIdMap.get(opp.OwnerId);
                        oppListToUpdate.add(opp);
                    }
                }
            }
            
            if(oppListToUpdate.size() > 0){
                system.enqueueJob(new Queueable_Opportunity(oppListToUpdate));
                //update oppListToUpdate;
            }
        }catch(exception ex) {
            Log.get().add(ex, 'UserTriggerHandler.UpdateFirstLineManager');
        }        
    }
    // Changes of BIRDEYE-110240
    private Static Boolean checkCondition(Set<String> salesSegmentSet, String userRole){
        Boolean flag = false;
        for(String data : salesSegmentSet){
            if(data!= null && userRole.contains(data)){
                flag = true;
            }
        }
        return flag;
    }*/
    
    public static void updateUserDepartment(List<User> NewList, map<id,User> oldMap){
        List<User> userDeptUpdate = new List<User>();
        
        if (existingRolesMap == null)
        {
            existingRolesMap = new Map<Id,String>();
            for (UserRole ur : roleNamesExisting)
            {
                existingRolesMap.put(ur.Id, ur.Name);  
            }
        }
        
        for (User userInstance : NewList)
        {
            if (oldMap == null || (oldMap != null && userInstance.UserRoleId != oldMap.get(userInstance.Id).UserRoleId))
            {
                userDeptUpdate.add(userInstance);  
            }
        }
        
        if (userDeptUpdate != null && userDeptUpdate.size()>0)
        {
            for (user u : userDeptUpdate)
            {
                if (GetEligibleRoleNames.roleNameContains(existingRolesMap.get(u.UserRoleId),rolesUsed.get('UserTrig-FinanceDepartment')))
                {
                    u.Department = User_Department__mdt.getInstance('Finance').label;
                }
                else if (GetEligibleRoleNames.roleNameContains(existingRolesMap.get(u.UserRoleId),rolesUsed.get('UserTrig-Marketing')))
                {
                    u.Department = User_Department__mdt.getInstance('Marketing').label;
                }
                else if (GetEligibleRoleNames.roleNameContains(existingRolesMap.get(u.UserRoleId),rolesUsed.get('UserTrig-Executive')))
                {
                    u.Department = User_Department__mdt.getInstance('Executive').label;
                }
                else if (GetEligibleRoleNames.roleNameContains(existingRolesMap.get(u.UserRoleId),rolesUsed.get('UserTrig-CustSuccessDepartment')))
                {
                    u.Department = User_Department__mdt.getInstance('Customer_Success').label;
                }
                else if (GetEligibleRoleNames.roleNameContains(existingRolesMap.get(u.UserRoleId),rolesUsed.get('UserTrig-SalesDepartment')))
                {
                    u.Department = User_Department__mdt.getInstance('Sales').label; 
                }
                else
                {
                    u.Department = User_Department__mdt.getInstance('None_From_Above').label;
                }
            }
        }
    }

    /* Change for BIRD-16892 */
    public static void updateUserRoleOnpportunity(List<User> triggerNew, Map<Id,User> userOldMap){
        System.debug('updateUserRoleOnpportunity --> ');
        Map<Id,String> userIdToUserRole = new Map<Id,String>();
        List<Opportunity> oppList = new List<Opportunity>();
        try{
            for(User eachUser : triggerNew){
                if(eachUser.UserRoleId != userOldMap.get(eachUser.Id).UserRoleId){
                    userIdToUserRole.put(eachUser.Id, eachUser.User_Role__c);
                }
            }
            for(Opportunity eachOpp : [SELECT id,Assigned_SDR_Role__c, Assigned_SDR__c FROM Opportunity where Assigned_SDR__c IN: userIdToUserRole.keyset() AND IsClosed = false AND (Type = 'Renewal' OR StageName = 'Qualify' OR StageName = 'Discovery')]){
                if(userIdToUserRole.containsKey( eachOpp.Assigned_SDR__c )){
                    System.debug('eachOpp.Assigned_SDR__c --> '+eachOpp.Assigned_SDR__c);
                    eachOpp.Assigned_SDR_Role__c = userIdToUserRole.get( eachOpp.Assigned_SDR__c );
                    oppList.add(eachOpp);
                }
            }
            updateOpportunities(JSON.serialize(oppList));            
        }catch(exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('UserTriggerHandler.updateUserRoleOnpportunity method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'UserTriggerHandler.updateUserRoleOnpportunity');
            System.debug('Message --> '+ex.getMessage() + ' Stack_trace --> '+ex.getStackTraceString());
        }
        
    }
    
    public static void updateContactOwner(List<User> triggerNew, Map<Id,User> userOldMap){
        List<String> inactiveUserIds = new List<String>();
        Map<String, String> mapContactToOwner = new Map<String, String>();
        try{
            for(User eachUser : triggerNew){
                if(eachUser.IsActive != userOldMap.get(eachUser.Id).IsActive && !eachUser.IsActive){
                    inactiveUserIds.add(eachUser.Id);
                }
            }
            if(inactiveUserIds.size() > 0){
                List<Contact> contactList = new List<Contact>();
                contactList = [Select Id, OwnerId, Account.OwnerId from Contact where Account.Assigned_XDR__c IN: inactiveUserIds AND Account.Type = 'Prospect' AND Account.Segment__c IN ('Commercial', 'Enterprise') AND ((NOT owner.userrole.name like '%-SDR-%') OR (owner.userrole.name like '%-SDR-%' AND owner.isActive = false))];
                for(Contact con : contactList){
                    mapContactToOwner.put(con.Id, con.Account.OwnerId);
                }
                if(!mapContactToOwner.isEmpty()){
                    system.enqueueJob(new Queueable_revertContactOwner(mapContactToOwner));
                }
            }
            
        }
		catch (exception ex) {
            Log.get().add(ex, 'UserTriggerHandler.updateContactOwner');
        }        
       
    }
    
    @future
    public static void updateOpportunities(String OppList){
       try{

           List<Opportunity> opportunityList = (List<Opportunity>)JSON.deserialize(OppList, List<Opportunity>.class);       
           System.debug('opportunityList --> '+opportunityList);
           update opportunityList; 
       }catch(exception ex){
           batchProcessUtil.sendErrorNotificationEmail ('UserTriggerHandler.updateOpportunities method\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
            Log.get().add(ex, 'UserTriggerHandler.updateOpportunities');

       }
       
    }
}