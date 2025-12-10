public without sharing class AssignmentGroupAssistant {
    Map<Id, Id> sobjectToOwnerMap;         // Sobject ID -> Owner ID
    Map<Id, Id> ownerToAssgnGroupsMap;  // Owner ID -> Assignment Group ID - via Assignment Group Queue
    Map<Id, Id> sobjectToAssgnGroupMap;    // Sobject ID -> Assignment Group ID
    Map<Id, List<Id>> assgnGroupToSobjectMap;    // Assignment Group ID -> Sobject IDs[]
    Map<Id,Sobject> sObjectMap;
    @testvisible Map<Id, List<Assignment_Group_Member__c>> assgnGroupsToMembersMap;  // Assignment Group ID -> Assignment Group Members[]
    Map<Id, Assignment_Group_Member__c> membersToUpdate;
    Map<id,Integer> usersToLeadCapacity=new Map<id,Integer>(); // map for user  to lead capacity 
    public Map<id,User> mapUser =new Map<id,User>();
    Map<Id,Integer> mapOwnerIdToAssignedLeads= new Map<Id,Integer>() ;// map for ownerid to assigned lead on user lavel
    Map<String,Integer> mapAlternateQueueCount = new Map<String,Integer>();

    public AssignmentGroupAssistant(Map<Id, Id> sobjectOwners, Map<id,Sobject> newMap) {
        membersToUpdate = new Map<Id, Assignment_Group_Member__c>();
        sobjectToOwnerMap = sobjectOwners;
        
        sObjectMap = newMap;
    }
    
    // @return Map{Sobject ID -> User ID}
    public Map<Id, Assignment_Group_Member__c> newOwnerAssignments() {
        Map<Id, Assignment_Group_Member__c> ownerAssignments = new Map<Id, Assignment_Group_Member__c>();
        Map<Id, List<Id>> mapAssignmentGroupsToSobjects = assignmentGroupsToSobjects();
        Map<Id, List<Assignment_Group_Member__c>> mapAssgnGroupsToMembers = assgnGroupsToMembers();
        for (Id assgnGroupId : mapAssignmentGroupsToSobjects.keyset()) {
            List<Id> sobjectsToAssign = mapAssignmentGroupsToSobjects.get(assgnGroupId);
            List<Assignment_Group_Member__c> groupMembers = mapAssgnGroupsToMembers.get(assgnGroupId);
            
            if(groupMembers!=null && groupMembers.size()>0)
            {
                system.debug('groupMembers--->'+groupMembers);
                Integer index = 0;
                
                for (Id lId : sobjectsToAssign) {
                    // Pick the next person to be assigned        
                    Lead objLead = (Lead)sObjectMap.get(lId);
                    if( index >= groupMembers.size() ) index = 0;
                    Assignment_Group_Member__c member = groupMembers.get( index );
                    
                    //Skipping last assigned rep in case of reassigning to other rep
                    if((/*objLead.upgraded__c<>null && objLead.upgraded__c==true && */ objLead.ownerid==member.user__c) ||( objLead.Assigned_Date_Time__c<>null) )
                    {
                        system.debug('skip member'+member.user__c);
                        
                        index++;
                        if( index >= groupMembers.size() ) index = 0;
                        member = groupMembers.get( index );
                    }
                    
                    //Assigned if Member_Capacity__c is true 
                    if(usersToLeadCapacity.containsKey(member.User__c))
                    {
                        if(usersToLeadCapacity.get(member.User__c)==0)
                        {     
                            
                            index++;
                            if( index >= groupMembers.size() ) index = 0;
                            member = groupMembers.get(index);                
                            
                        }
                        else
                        {
                            Integer curcap = usersToLeadCapacity.get(member.User__c);            
                            usersToLeadCapacity.put(member.User__c,curcap-1);
                            if(usersToLeadCapacity.get(member.User__c)==0)
                            {
                                groupMembers.remove(index);
                            }
                        }
                    }

                    /*if(member.User__c!=null && member.User__r.Lead_Cap_Frequency__c != null && member.User__r.Maximun_Lead_Capping__c>0){

                        Decimal nosUserLead = (mapUser.get(member.User__c).Nos_Lead_Assigned__c==null) ? 0 : mapUser.get(member.User__c).Nos_Lead_Assigned__c;
                        if((member.User__r.Maximun_Lead_Capping__c-nosUserLead)>0){                            
                            if(member.Assignment_Group__r.Name == member.User__r.Alternate_Lead_Queue__c ){
                                String key = member.User__c+'-'+member.User__r.Alternate_Lead_Queue__c;
                                Integer altenateQueueLead = (mapAlternateQueueCount!=null && mapAlternateQueueCount.containsKey(key)) ?  mapAlternateQueueCount.get(key) : 0;
                                if( (mapUser.get(member.User__c).New_Working_Leads__c-altenateQueueLead) < member.User__r.New_Working_Lead_Threshold__c && member.Cap_Frequency__c != null && member.Cap__c!=null && member.Cap__c>0){
                                    if((member.Cap__c-member.Nos_Lead_Assigned__c)<1){
                                        member=null;
                                    }else{
                                        mapAlternateQueueCount.put(key,altenateQueueLead+1);
                                    }
                                }else{
                                    member=null;  
                                }
                            }else{

                                if(member.Cap_Frequency__c != null && member.Cap__c!=null && member.Cap__c>0){
                                    if((member.Cap__c-member.Nos_Lead_Assigned__c)<1){
                                        member=null;
                                    }
                                }
                            }  
                        }else{
                            member=null;
                        }
                    }else if(member.Cap_Frequency__c != null && member.Cap__c!=null && member.Cap__c>0){                        
                        if((member.Cap__c-member.Nos_Lead_Assigned__c)<1){
                            member=null;
                        }
                    }*/
                    if(member<>null)
                    {
                        ownerAssignments.put(lId, member);
                        //mapUser.get(member.User__c).Nos_Lead_Assigned__c = (mapUser.get(member.User__c).Nos_Lead_Assigned__c==null) ? 1 : mapUser.get(member.User__c).Nos_Lead_Assigned__c+1;
                       // mapUser.get(member.User__c).Current_Assigned_Leads__c = (mapUser.get(member.User__c).Current_Assigned_Leads__c ==null) ? 1 : mapUser.get(member.User__c).Current_Assigned_Leads__c+1;
                       // mapUser.get(member.User__c).New_Working_Leads__c = (mapUser.get(member.User__c).New_Working_Leads__c ==null) ? 1 : mapUser.get(member.User__c).New_Working_Leads__c+1;
                        logLastAssignment(member); 
                    }
                    
                    index++;
                }
            }
        }
        
        return ownerAssignments;
    }
    
    // @return Group members with new last-assigned dates
    public List<Assignment_Group_Member__c> groupMembersToUpdate() {
        return membersToUpdate.values();
    }
    
    // If Assignment_Group_Member__c was used in assignment, change its assignment date and queue for updating
    @TestVisible private void logLastAssignment(Assignment_Group_Member__c member) {
        // Log last assignment datetime
        DateTime now = DateTime.now();
        member.Last_Assigned__c = now;
        member.Last_Assigned_Milliseconds__c = now.millisecondGMT();

        
        if(member.Cap_Frequency__c !=null && member.Cap__c!=null && member.Cap__c>0){
            /*member.Nos_Lead_Assigned__c = (member.Nos_Lead_Assigned__c==null) ? 0 : member.Nos_Lead_Assigned__c;
            if((member.Cap__c-member.Nos_Lead_Assigned__c)>0){
                member.Nos_Lead_Assigned__c= member.Nos_Lead_Assigned__c+1;
            }*/
        }
        Assignment_Group_Member__c tempMember = membersToUpdate.get(member.Id);
        if (tempMember != null) {
            if (tempMember.Last_Assigned__c < member.Last_Assigned__c ||
                (tempMember.Last_Assigned__c == member.Last_Assigned__c &&
                 tempMember.Last_Assigned_Milliseconds__c < member.Last_Assigned_Milliseconds__c)
               ) {  // This Group Member has a later assignment
                   membersToUpdate.put(member.Id, member);
               }
        } else {
            membersToUpdate.put(member.Id, member);
        }
    }
    
    // @return Map{Assignment Group ID -> List<Assignment Group Members>}
    @TestVisible private Map<Id, List<Assignment_Group_Member__c>> assgnGroupsToMembers() {
        if (assgnGroupsToMembersMap == null) {
            assgnGroupsToMembersMap = new Map<Id, List<Assignment_Group_Member__c>>();
            mapUser =new Map<id,User>();
            //User__r.New_Working_Leads__c,, User__r.Alternate_Lead_Queue__c User__r.Nos_Lead_Assigned__c, User__r.New_Working_Lead_Threshold__c,User__r.Current_Assigned_Leads__c,User__r.Lead_Cap_Frequency__c,User__r.Maximun_Lead_Capping__c, 
            List<Assignment_Group_Member__c> members = new List<Assignment_Group_Member__c>([SELECT Assignment_Group__c,Assignment_Group__r.Maximum_Capping__c, Current_Assigned_Leads__c,Last_Assigned__c,
                        Last_Assigned_Milliseconds__c,Assignment_Group__r.Name,Cap__c,Cap_Frequency__c,Nos_Lead_Assigned__c,
                        User__c                                            
                    FROM Assignment_Group_Member__c
                    WHERE Assignment_Group__c in :assignmentGroupsToSobjects().keyset()
                    AND Active__c = True AND Is_Active__c = True // AND User_Out_of_Office__c=false 
                    ORDER BY Last_Assigned__c, Last_Assigned_Milliseconds__c, Assignment_Group_Member_Number__c]);
        
            mapAlternateQueueCount = getAlternateQueueRecordCount(members);
            for (Assignment_Group_Member__c member : members ) {
                                                          
                    List<Assignment_Group_Member__c> memberList = assgnGroupsToMembersMap.get(member.Assignment_Group__c);
                    if (memberList == null) {
                        memberList = new List<Assignment_Group_Member__c>();
                    }
                                                          
                    //BIRDEYE-47125: lead capping logic
                    /*if(member.Assignment_Group__r.Maximum_Capping__c!=null &&  member.User__r.Current_Assigned_Leads__c !=null ){
                        usersToLeadCapacity.put(member.User__c,Integer.valueOf(member.Assignment_Group__r.Maximum_Capping__c-member.User__r.Current_Assigned_Leads__c>0?member.Assignment_Group__r.Maximum_Capping__c-member.User__r.Current_Assigned_Leads__c:0));
                    }*/

                   // mapUser.put(member.User__c,member.User__r);
                   // member.Nos_Lead_Assigned__c = (member.Nos_Lead_Assigned__c==null) ? 0 : member.Nos_Lead_Assigned__c;


                    if(member.User__c!=null ){//&& member.User__r.Lead_Cap_Frequency__c != null && member.User__r.Maximun_Lead_Capping__c>0
                       /* Decimal nosUserLead = (member.User__r.Nos_Lead_Assigned__c==null) ? 0 : member.User__r.Nos_Lead_Assigned__c;

                        if(nosUserLead < member.User__r.Maximun_Lead_Capping__c){
                            if(member.Assignment_Group__r.Name == member.User__r.Alternate_Lead_Queue__c ){
                                String key = member.User__c+'-'+member.User__r.Alternate_Lead_Queue__c;
                                Integer altenateQueueLead = (mapAlternateQueueCount!=null && mapAlternateQueueCount.containsKey(key)) ?  mapAlternateQueueCount.get(key) : 0;
                                //(member.User__r.New_Working_Leads__c - altenateQueueLead)< member.User__r.New_Working_Lead_Threshold__c &&
                                if(member.Cap_Frequency__c != null && member.Cap__c!=null && member.Cap__c>0){
                                    if(member.Nos_Lead_Assigned__c < member.Cap__c){
                                        memberList.add(member);
                                    }
                                }
                            }else{

                                if(member.Cap_Frequency__c != null && member.Cap__c!=null && member.Cap__c>0){
                                    if(member.Nos_Lead_Assigned__c < member.Cap__c){
                                        memberList.add(member);
                                    }
                                }else{
                                    memberList.add(member);
                                }
                            }                                 
                        } */
                    }else if(member.Cap_Frequency__c != null && member.Cap__c!=null && member.Cap__c>0){                        
                       /* if(member.Nos_Lead_Assigned__c < member.Cap__c){
                            memberList.add(member);
                        }*/
                    }else{
                        memberList.add(member);
                    }          
                    assgnGroupsToMembersMap.put(member.Assignment_Group__c, memberList);
                }
        }
        system.debug('usersToLeadCapacity###'+usersToLeadCapacity);
        return assgnGroupsToMembersMap;
    }
    
    private Map<String,Integer> getAlternateQueueRecordCount(List<Assignment_Group_Member__c> members){
        Map<String,Integer> mapAlternateQueueCnt = new Map<String,Integer>();
        Set<Id> userId= new Set<Id>();
        Set<String> alternateQueue= new Set<String>();
        for (Assignment_Group_Member__c member : members ) {
            /*if(member.User__c!=null && member.User__r.Alternate_Lead_Queue__c!=null){
                alternateQueue.add(member.User__r.Alternate_Lead_Queue__c);
                userId.add(member.User__c);
                mapAlternateQueueCnt.put(member.User__c+'-'+member.User__r.Alternate_Lead_Queue__c,0);
            }*/
        }
        if(userId.size()>0 && alternateQueue.size()>0){
            for( AggregateResult ar: [SELECT Count(Id) recordCount, OwnerId FROM Lead WHERE Status in ('New','Working') AND OwnerId=:userId Group by OwnerId LIMIT 20000 ] ){
                String key = ar.get('OwnerId') +'-' /*+ar.get('Previous_Queue_Names__c')*/;
                if( /*ar.get('Previous_Queue_Names__c')!=null && */ mapAlternateQueueCnt.containsKey(key)){
                    Integer cnt = 0;
                    system.debug('ar-----'+ar);
                    cnt = (ar.get('recordCount')==null) ? 0 : Integer.valueOf(ar.get('recordCount'));
                    mapAlternateQueueCnt.put(key,cnt);
                }
            }
        }
        return mapAlternateQueueCnt;
    }
    // Filters the list of sobjects to those who are being reassigned
    // @return Map{Assignment Group ID -> Sobject IDs[]}
    @TestVisible private Map<Id, List<Id>> assignmentGroupsToSobjects() {
        if (assgnGroupToSobjectMap == null) {
            assgnGroupToSobjectMap = new Map<Id, List<Id>>();
            
            for (Id sobjectId : sobjectToOwnerMap.keySet()) {
                Id assgGroupId = ownersToAssignmentGroups().get( sobjectToOwnerMap.get(sobjectId) );
                
                if (assgGroupId != null ) {
                    List<Id> sobjects = assgnGroupToSobjectMap.get(assgGroupId);
                    
                    if (sobjects == null) {
                        sobjects = new List<Id>();
                    }
                    
                    sobjects.add(sobjectId);
                    assgnGroupToSobjectMap.put(assgGroupId, sobjects);
                }
            }
        }
        
        return assgnGroupToSobjectMap;
    }
    
    // @return Map{Owner ID -> Assignment Group ID}
    @TestVisible private Map<Id, Id> ownersToAssignmentGroups() {
        if (ownerToAssgnGroupsMap == null) {
            ownerToAssgnGroupsMap = new Map<Id, Id>();
            
            List<Assignment_Group_Queue__c> agqs = new List<Assignment_Group_Queue__c>(
                [SELECT Id,Name,Assignment_Group__c,QueueId__c
                 FROM Assignment_Group_Queue__c
                 WHERE Active__c = true AND QueueId__c in :sobjectToOwnerMap.values()]
            );
            
            for (Assignment_Group_Queue__c agq : agqs) {
                ownerToAssgnGroupsMap.put(agq.QueueId__c, agq.Assignment_Group__c);
            }
        }
        return ownerToAssgnGroupsMap;
    }

    @future
    public static void userLeadCountUpdate(String StringUserObj)
    {   
        try
        {
            List<User> users = (List<User>) JSON.deserialize(StringUserObj, List<User>.class);
            update users;
        }
        catch (DMLException e) 
        {
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > AssignmentGroupAssistant.userLeadCountUpdate\n',e.getmessage()+'\n'+e.getStackTraceString());
            System.debug('The following exception has occurred: ' + e.getMessage());
            Log.get().publish(e, 'AssignmentGroupAssistant.userLeadCountUpdate');
        }
         
    }
    
}