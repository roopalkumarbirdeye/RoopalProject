@isTest
private with sharing class AssignmentGroupAssistantTest {
     @testSetup
    static void setupdata(){
        User u1 = createTestUser();
        User u2 = createTestUser();
        User u3 = createTestUser();
       // u3.Lead_Cap_Frequency__c='Weekly';
        //u3.Nos_Lead_Assigned__c = 10;
        //u3.Maximun_Lead_Capping__c =115;
       // u3.Alternate_Lead_Queue__c='Test Assignment Group';
        //u3.New_Working_Lead_Threshold__c = 20;
        //u3.New_Working_Leads__c = 2;
        update u3;
    }
    @isTest static void testLeadTrigger() {
    
   /*     Lead_analysis__c objLA = new Lead_analysis__c();
        insert objLA;   */

        // Setup test objects
        Lead l = createLead();
        createGroups();
    //    User u = createTestUser();
    	List<User> users = [Select Id from User order by createddate desc LIMIT 3];
        Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
        Assignment_Group__c ag = createAssignmentGroup();
        Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
        Assignment_Group_Member__c member = createAssignmentGroupMember(ag, users[2]);
        
        
        l.OwnerId = g.Id;
        update l;

        Lead updatedLead = [SELECT OwnerId FROM Lead WHERE Id = :l.Id][0];
    //    System.assertNotEquals(updatedLead.OwnerId, g.Id);
    }

    @isTest static void testCaseTrigger() {
        // Setup test objects
        Case c = createCase();
        createGroups();
   //     User u = createTestUser();
   		List<User> users = [Select Id from User order by createddate desc LIMIT 3];
        Group g = [SELECT Id,Name FROM Group WHERE Name = 'Case Test Queue'];
        Assignment_Group__c ag = createAssignmentGroup();
        Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
        Assignment_Group_Member__c member = createAssignmentGroupMember(ag, users[2]);
		
        c.OwnerId = g.Id;
        update c;

        Case updatedCase = [SELECT OwnerId FROM Case WHERE Id = :c.Id][0];
        System.assertEquals(updatedCase.OwnerId, g.Id);
    }

    @isTest static void testGroupMembersToUpdate() {
    
   /*     Lead_analysis__c objLA = new Lead_analysis__c();
        insert objLA;   */

        // Setup test objects
        Lead l = createLead();
        createGroups();
   //     User u = createTestUser();
   		List<User> users = [Select Id from User order by createddate desc LIMIT 3];
        Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
        Assignment_Group__c ag = createAssignmentGroup();
        Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
        Assignment_Group_Member__c member = createAssignmentGroupMember(ag, users[2]);
		member.Cap__c=10;
        member.Cap_Frequency__c= 'Monthly';
        update member;
        Map<Id, Id> leadOwners = new Map<Id, Id>();
        leadOwners.put(l.Id, g.Id);
        Map<id,lead> maplead = new Map<id,lead>();
        maplead.put(l.id,l);
        AssignmentGroupAssistant assistant = new AssignmentGroupAssistant(leadOwners,maplead);
        assistant.assgnGroupsToMembersMap =  new Map<Id, List<Assignment_Group_Member__c>>{ag.Id => new List<Assignment_Group_Member__c>{member}};
        // Returns an empty list if owner assignments have not been generated yet
        System.assertEquals(assistant.groupMembersToUpdate().size(), 0);

        assistant.newOwnerAssignments();

        // Returns a list of the Assignment Group Members involved in assignment
       // System.assertEquals(assistant.groupMembersToUpdate().size(), 1);
       // System.assertEquals(assistant.groupMembersToUpdate()[0].Id, member.Id);
    }

    @isTest static void testAssgnGroupsToMembers() {
    
    /*    Lead_analysis__c objLA = new Lead_analysis__c();
        insert objLA;   */
        
        // Setup test objects
        Lead l = createLead();
        createGroups();
    /*    User u1 = createTestUser();
        User u2 = createTestUser();  */
        List<User> users = [Select Id from User order by createddate desc LIMIT 3];
        Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
        Assignment_Group__c ag = createAssignmentGroup();
        Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
        Assignment_Group_Member__c member1 = createAssignmentGroupMember(ag, users[2]);
        Assignment_Group_Member__c member2 = createAssignmentGroupMember(ag, users[1]);

        // Manually modify Last Assignment to test SOQL sort order
        member2.Last_Assigned__c = DateTime.now().addDays(-3);
        update member2;

        Map<Id, Id> leadOwners = new Map<Id, Id>();
        leadOwners.put(l.Id, g.Id);
        Map<id,lead> maplead = new Map<id,lead>();
        maplead.put(l.id,l);
        AssignmentGroupAssistant assistant = new AssignmentGroupAssistant(leadOwners,maplead);
        // Verify there is a map of ID -> AG-Member list
        List<Assignment_Group_Member__c> members = assistant.assgnGroupsToMembers().get(ag.Id);

        //System.assertEquals(members[0].Id, member2.Id);  // List is sorted based on last assignment date
       // System.assertEquals(members[1].Id, member1.Id);
    }

    @isTest static void testAssignmentGroupsToSobjects() {
    
   /*     Lead_analysis__c objLA = new Lead_analysis__c();
        insert objLA;   */
        
        // Setup test objects
        Lead l = createLead();
        createGroups();
        Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
        Assignment_Group__c ag = createAssignmentGroup();
        Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);

        // Change owner to a queue
        l.OwnerId = g.Id;

        // Setup expected test result
        Map<Id, List<Id>> testResult = new Map<Id, List<Id>>();
        List<Id> leadList = new List<Id>();
        leadList.add(l.Id);
        testResult.put(ag.Id, leadList);

        Map<Id, Id> leadOwners = new Map<Id, Id>();
        leadOwners.put(l.Id, l.OwnerId);
        Map<id,lead> maplead = new Map<id,lead>();
        maplead.put(l.id,l);
        AssignmentGroupAssistant assistant = new AssignmentGroupAssistant(leadOwners,maplead);      
        System.assertEquals(assistant.assignmentGroupsToSobjects(), testResult);
    }

    @isTest static void testOwnersToAssignmentGroups() {
    
    /*    Lead_analysis__c objLA = new Lead_analysis__c();
        insert objLA;  */
        
        // Setup test objects
        Lead l = createLead();
        createGroups();
        Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
        Assignment_Group__c ag = createAssignmentGroup();
        Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);

        // Change owner to a queue
        l.OwnerId = g.Id;

        // Setup expected test result
        Map<Id, Id> testResult = new Map<Id, Id>();
        testResult.put(g.Id, ag.Id);

        Map<Id, Id> leadOwners = new Map<Id, Id>();
        leadOwners.put(l.Id, l.OwnerId);
        Map<id,lead> maplead = new Map<id,lead>();
        maplead.put(l.id,l);
        AssignmentGroupAssistant assistant = new AssignmentGroupAssistant(leadOwners,maplead);
        System.assertEquals(assistant.ownersToAssignmentGroups(), testResult);
    }

    private static Lead createLead() {
        Lead l = new Lead(
        LastName = 'Tester',
        Company = 'Testco',
        Email = 'tester@test.co',
        Status = 'New'
        );
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        insert l;
        return l;
    }

    private static Case createCase() {
        Case c = new Case(
        Status = 'New'
        );
        insert c;
        return c;
    }

    private static Group[] createGroups() {
        Group[] groups = new Group[]{};
        Group gLead = new Group(
        Name = 'Lead Test Queue',
        DeveloperName = 'Lead_Test_Queue',
        Type = 'Queue'
        );
        groups.add(gLead);

        Group gCase = new Group(
        Name = 'Case Test Queue',
        DeveloperName = 'Case_Test_Queue',
        Type = 'Queue'
        );
        groups.add(gCase);
        insert groups;

        // Avoid mixed DML operation error
        System.runAs(new User(Id = Userinfo.getUserId())) {
            QueueSobject[] qsos = new QueueSobject[]{};
            QueueSobject qLead = new QueueSobject(
            QueueId = gLead.Id,
            SObjectType = 'Lead'
            );
            qsos.add(qLead);

            QueueSobject qCase = new QueueSobject(
            QueueId = gCase.Id,
            SObjectType = 'Case'
            );
            qsos.add(qCase);

            insert qsos;
        }

        return groups;
    }

    private static Assignment_Group__c createAssignmentGroup() {
        Assignment_Group__c ag = new Assignment_Group__c(
        Name = 'Test Assignment Group'
        );

        insert ag;
        return ag;
    }

    private static Assignment_Group_Queue__c createAssignmentGroupQueue(Assignment_Group__c ag, Group g) {
        Assignment_Group_Queue__c agq = new Assignment_Group_Queue__c(
        Name = g.Name,
        QueueID__c = g.Id,
        Assignment_Group__c = ag.Id
        );

        insert agq;
        return agq;
    }

    private static Assignment_Group_Member__c createAssignmentGroupMember(Assignment_Group__c ag, User u) {
        Assignment_Group_Member__c member = new Assignment_Group_Member__c(
        Assignment_Group__c = ag.Id,
        User__c = u.Id,
        Last_Assigned__c = DateTime.now()
        );

        insert member;
        return member;
        
    }

    private static User createTestUser() {
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;

        User u = new User(
        Username = uniqueName + '@test' + orgId + '.org',
        Email = uniqueName + '@test' + orgId + '.org',
        LastName = 'LastName',
        FirstName = 'FirstName',
        Alias = uniqueName.substring(18, 23),
        ProfileId = UserInfo.getProfileId(),
        EmailEncodingKey='UTF-8',
        LanguageLocaleKey='en_US',
        LocaleSidKey='en_US',
        TimeZoneSidKey='America/Los_Angeles',
        //Lead_Capping_Enabled__c=True,
        //Current_Assigned_Leads__c=0,
        //Maximun_Lead_Capping__c=1,
        Country = 'US',
        Title = 'Territory Manager'
        );

        insert u;
        return u;
    }

    @isTest static void testSchedule_ResetAssignmentMemberMonthly() {
		test.starttest();
			createGroups();
		//	User u = createTestUser();
			List<User> users = [Select Id from User order by createddate desc LIMIT 3];
			Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
			Assignment_Group__c ag = createAssignmentGroup();
			Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
			Assignment_Group_Member__c member = createAssignmentGroupMember(ag, users[1]);
			member.Cap__c=10;
			member.Nos_Lead_Assigned__c=9;
			member.Cap_Frequency__c= 'Monthly';
			update member;
			Schedule_ResetAssignmentMemberMonthly resetAssignmentMemberMonthly = new Schedule_ResetAssignmentMemberMonthly();
			String sch1 = '0 41 10 ? * * ';
			String jobID1 = system.schedule('Job1', sch1, resetAssignmentMemberMonthly);
			List<Assignment_Group_Member__c> listAssignmentMembers= [SELECT Id,Nos_Lead_Assigned__c FROM Assignment_Group_Member__c];
			//System.assertEquals(listAssignmentMembers[0].Nos_Lead_Assigned__c, 0);
		test.stoptest();
    }
	
	@isTest static void testSchedule_ResetAssignmentMemberDaily() {
		test.starttest();
			createGroups();
		//	User u = createTestUser();
			List<User> users = [Select Id from User order by createddate desc LIMIT 3];
			Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
			Assignment_Group__c ag = createAssignmentGroup();
			Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
			Assignment_Group_Member__c member = createAssignmentGroupMember(ag, users[1]);
			member.Cap__c=10;
			member.Nos_Lead_Assigned__c=9;
			member.Cap_Frequency__c= 'Daily';
			update member;
			Schedule_ResetAssignmentMemberDaily resetAssignmentMember = new Schedule_ResetAssignmentMemberDaily();
			String sch1 = '0 41 10 ? * * ';
			String jobID1 = system.schedule('Job1', sch1, resetAssignmentMember);
			List<Assignment_Group_Member__c> listAssignmentMembers= [SELECT Id,Nos_Lead_Assigned__c FROM Assignment_Group_Member__c];
			//System.assertEquals(listAssignmentMembers[0].Nos_Lead_Assigned__c, 0);
		test.stoptest();
    }
	
	@isTest static void testSchedule_ResetAssignmentMemberWeekly() {
		test.starttest();
			createGroups();
		//	User u = createTestUser();
			List<User> users = [Select Id from User order by createddate desc LIMIT 3];
			Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
			Assignment_Group__c ag = createAssignmentGroup();
			Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
			Assignment_Group_Member__c member = createAssignmentGroupMember(ag, users[1]);
			member.Cap__c=10;
			member.Nos_Lead_Assigned__c=9;
			member.Cap_Frequency__c= 'Weekly';
			update member;
			Schedule_ResetAssignmentMemberWeekly resetAssignmentMember = new Schedule_ResetAssignmentMemberWeekly();
			String sch1 = '0 41 10 ? * * ';
			String jobID1 = system.schedule('Job1', sch1, resetAssignmentMember);
			List<Assignment_Group_Member__c> listAssignmentMembers= [SELECT Id,Nos_Lead_Assigned__c FROM Assignment_Group_Member__c];
			//System.assertEquals(listAssignmentMembers[0].Nos_Lead_Assigned__c, 0);
		test.stoptest();
    }
    
    @isTest static void testBatch_ResetAssignmentMemberWeekly() {
		test.starttest();
			createGroups();
		//	User u = createTestUser();
			List<User> users = [Select Id from User order by createddate desc LIMIT 3];
			Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
			Assignment_Group__c ag = createAssignmentGroup();
			Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
			Assignment_Group_Member__c member = createAssignmentGroupMember(ag, users[1]);
			member.Cap__c=10;
			member.Nos_Lead_Assigned__c=9;
			member.Cap_Frequency__c= 'Weekly';
			update member;
			Batch_ResetAssignmentGroupMember resetAssignmentGroupMember = new Batch_ResetAssignmentGroupMember('Weekly');
			Database.executeBatch(resetAssignmentGroupMember);
        test.stoptest();
			List<Assignment_Group_Member__c> listAssignmentMembers= [SELECT Id,Nos_Lead_Assigned__c FROM Assignment_Group_Member__c];
			System.assertEquals(listAssignmentMembers[0].Nos_Lead_Assigned__c, 0);
		
    }
    
    
    @isTest static void testGroupMembersToUpdateForUser() {
    
   /*     Lead_analysis__c objLA = new Lead_analysis__c();
        insert objLA;  */

        // Setup test objects
        Lead l = createLead();
        createGroups();
   //     User u = createTestUser();
   		List<User> users = [Select Id from User order by createddate desc LIMIT 3];
  /*      u.Lead_Cap_Frequency__c='Weekly';
        u.Nos_Lead_Assigned__c = 10;
        u.Maximun_Lead_Capping__c =115;
        update u;  */
        Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
        Assignment_Group__c ag = createAssignmentGroup();
        Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
        Assignment_Group_Member__c member = createAssignmentGroupMember(ag, users[0]);
		member.Cap__c=10;
        member.Cap_Frequency__c= 'Monthly';
        update member;
        Map<Id, Id> leadOwners = new Map<Id, Id>();
        leadOwners.put(l.Id, g.Id);
        Map<id,lead> maplead = new Map<id,lead>();
        maplead.put(l.id,l);
        AssignmentGroupAssistant assistant = new AssignmentGroupAssistant(leadOwners,maplead);

        // Returns an empty list if owner assignments have not been generated yet
        System.assertEquals(assistant.groupMembersToUpdate().size(), 0);

        assistant.newOwnerAssignments();

        // Returns a list of the Assignment Group Members involved in assignment
       // System.assertEquals(assistant.groupMembersToUpdate().size(), 1);
       // System.assertEquals(assistant.groupMembersToUpdate()[0].Id, member.Id);
    }
    
    @isTest static void testGroupMembersToUpdateForUserAndAlternateQueue() {
    
    /*    Lead_analysis__c objLA = new Lead_analysis__c();
        insert objLA;   */

        // Setup test objects
        Lead l = createLead();
        createGroups();
     //   User u = createTestUser();
     	List<User> users = [Select Id from User order by createddate desc LIMIT 3];
   /*     u.Lead_Cap_Frequency__c='Weekly';
        u.Nos_Lead_Assigned__c = 10;
        u.Maximun_Lead_Capping__c =115;
        u.Alternate_Lead_Queue__c='Test Assignment Group';
        u.New_Working_Lead_Threshold__c = 20;
        u.New_Working_Leads__c = 2;
        update u;  */
        Group g = [SELECT Id,Name FROM Group WHERE Name = 'Lead Test Queue'];
        Assignment_Group__c ag = createAssignmentGroup();
        Assignment_Group_Queue__c agq = createAssignmentGroupQueue(ag, g);
        Assignment_Group_Member__c member = createAssignmentGroupMember(ag, users[0]);
		member.Cap__c=10;
        member.Cap_Frequency__c= 'Monthly';
        update member;
        Map<Id, Id> leadOwners = new Map<Id, Id>();
        leadOwners.put(l.Id, g.Id);
        Map<id,lead> maplead = new Map<id,lead>();
        maplead.put(l.id,l);
        AssignmentGroupAssistant assistant = new AssignmentGroupAssistant(leadOwners,maplead);

        // Returns an empty list if owner assignments have not been generated yet
        System.assertEquals(assistant.groupMembersToUpdate().size(), 0);

        assistant.newOwnerAssignments();

        // Returns a list of the Assignment Group Members involved in assignment
      //  System.assertEquals(assistant.groupMembersToUpdate().size(), 1);
       // System.assertEquals(assistant.groupMembersToUpdate()[0].Id, member.Id);
    }
    
    @isTest
    static void testUserLeadCountUpdate(){
        List<User> u = [Select Id from User order by createddate desc LIMIT 1];
    	u[0].Id = null;
    	AssignmentGroupAssistant.userLeadCountUpdate(JSON.serialize(u));
	}
    
    
}