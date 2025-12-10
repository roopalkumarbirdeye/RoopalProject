public without sharing class AccountAssignmentAssistant {
    Map<Id, Id> sobjectToOwnerMap;         // Sobject ID -> Owner ID
    Map<Id, Id> ownerToAssgnGroupsMap;  // Owner ID -> Assignment Group ID - via Assignment Group Queue
    Map<Id, Id> sobjectToAssgnGroupMap;    // Sobject ID -> Assignment Group ID
    Map<Id, List<Id>> assgnGroupToSobjectMap;    // Assignment Group ID -> Sobject IDs[]
    Map<Id, Id> mapOwnersToAssignmentGroups;
    Map<Id, List<Account_Assignment_Groups__c>> assgnGroupsToMembersMap;  // Assignment Group ID -> Assignment Group Members[]
    Map<Id, Account_Assignment_Groups__c> membersToUpdate;
    
    public AccountAssignmentAssistant(Map<Id, Id> sobjectOwners,Map<Id, Id> accountToGroup) {
        membersToUpdate = new Map<Id, Account_Assignment_Groups__c>();
        sobjectToOwnerMap = sobjectOwners;
        mapOwnersToAssignmentGroups=accountToGroup;
    }

  
    // @return Map{Sobject ID -> User ID}
    public Map<Id, Id> newOwnerAssignments() {
        Map<Id, Id> ownerAssignments = new Map<Id, Id>();
        Map<Id, List<Id>> mapAssignmentGroupsToSobjects = assignmentGroupsToSobjects();
        Map<Id, List<Account_Assignment_Groups__c>> mapAssgnGroupsToMembers = assgnGroupsToMembers();
        for (Id assgnGroupId : mapAssignmentGroupsToSobjects.keyset()) {
            List<Id> sobjectsToAssign = mapAssignmentGroupsToSobjects.get(assgnGroupId);
            List<Account_Assignment_Groups__c> groupMembers = mapAssgnGroupsToMembers.get(assgnGroupId);

            Integer index = 0;
            if(groupMembers<>null && !groupMembers.isempty())
            {
            for (Id lId : sobjectsToAssign) {
                // Pick the next person to be assigned
                if( index == groupMembers.size() ) index = 0;
                
                Account_Assignment_Groups__c member = groupMembers.get( index );
                
                ownerAssignments.put(lId, member.User__c);
                logLastAssignment(member);
                index++;
                
            }
            }
        }

        return ownerAssignments;
    }

    // @return Group members with new last-assigned dates
    public List<Account_Assignment_Groups__c> groupMembersToUpdate() {
        return membersToUpdate.values();
    }

    // If Account_Assignment_Groups__c was used in assignment, change its assignment date and queue for updating
    @TestVisible private void logLastAssignment(Account_Assignment_Groups__c member) {
        // Log last assignment datetime
        DateTime now = DateTime.now();
        member.Last_Assignment__c = now;
        member.Millisecond__c = now.millisecondGMT();

        Account_Assignment_Groups__c tempMember = membersToUpdate.get(member.Id);
        if (tempMember != null) {
            if (tempMember.Last_Assignment__c < member.Last_Assignment__c ||
                (tempMember.Last_Assignment__c == member.Last_Assignment__c &&
                    tempMember.Millisecond__c < member.Millisecond__c)
                ) {  // This Group Member has a later assignment
                membersToUpdate.put(member.Id, member);
            }
        } else {
            membersToUpdate.put(member.Id, member);
        }
    }

    // @return Map{Assignment Group ID -> List<Assignment Group Members>}
    @TestVisible private Map<Id, List<Account_Assignment_Groups__c>> assgnGroupsToMembers() {
        if (assgnGroupsToMembersMap == null) {
            assgnGroupsToMembersMap = new Map<Id, List<Account_Assignment_Groups__c>>();

            for (Account_Assignment_Groups__c member : [SELECT Group_Name__c, User__c, Last_Assignment__c, Millisecond__c
                                                    FROM Account_Assignment_Groups__c
                                                    WHERE Group_Name__c in :assignmentGroupsToSobjects().keyset()
                                                    AND Active__c = 'True' AND User__r.isActive=true
                                                    ORDER BY Last_Assignment__c, Millisecond__c, Group_Member_Number__c]) {
            
            
                List<Account_Assignment_Groups__c> memberList = assgnGroupsToMembersMap.get(member.Group_Name__c);
                if (memberList == null) {
                    memberList = new List<Account_Assignment_Groups__c>();
                }

                memberList.add(member);
                assgnGroupsToMembersMap.put(member.Group_Name__c, memberList);
            }
        }

        return assgnGroupsToMembersMap;
    }

    // Filters the list of sobjects to those who are being reassigned
    // @return Map{Assignment Group ID -> Sobject IDs[]}
    @TestVisible private Map<Id, List<Id>> assignmentGroupsToSobjects() {
        if (assgnGroupToSobjectMap == null) {
            assgnGroupToSobjectMap = new Map<Id, List<Id>>();
            
            //Map<Id, Id> mapOwnersToAssignmentGroups = ownersToAssignmentGroups();
            
            for (Id sobjectId : sobjectToOwnerMap.keySet()) {
                Id assgGroupId = mapOwnersToAssignmentGroups.get( sobjectId );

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

    
}