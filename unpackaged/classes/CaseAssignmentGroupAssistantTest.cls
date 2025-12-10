/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class CaseAssignmentGroupAssistantTest {

    @isTest static void testCaseTrigger() {
	    // Setup test objects
	    Case caseObj = createCase();
	    createGroups();
	    User u = createTestUser();
	    Group g = [SELECT Id,Name FROM Group WHERE Name = 'Case Test Queue'];
	    Assignment_Group_Name__c ag = createAssignmentGroup();
	    Assignment_Group_Queues__c agq = createAGQueue(ag, g);
	    Assignment_Groups__c member = createAGMember(ag, u);
	
	    caseObj.OwnerId = g.Id;
	    Update caseObj;
	
	    Case updatedCase = [SELECT OwnerId FROM Case WHERE Id = :caseObj.Id][0];
	    //System.assertNotEquals(updatedCase.OwnerId, g.Id);
	  }
	
	  /*@isTest static void testCaseTrigger() {
	    // Setup test objects
	    Case c = createCase();
	    createGroups();
	    User u = createTestUser();
	    Group g = [SELECT Id,Name FROM Group WHERE Name = 'Case Test Queue'];
	    Assignment_Group_Name__c ag = createAssignmentGroup();
	    Assignment_Group_Queues__c agq = createAGQueue(ag, g);
	    Assignment_Groups__c member = createAGMember(ag, u);
	
	    c.OwnerId = g.Id;
	    update c;
	
	    Case updatedCase = [SELECT OwnerId FROM Case WHERE Id = :c.Id][0];
	    System.assertEquals(updatedCase.OwnerId, g.Id);
	  }*/
	
	  @isTest static void testGroupMembersToUpdate() {
	    // Setup test objects
	    Case caseObj = createCase();
	    createGroups();
	    User u = createTestUser();
	    Group g = [SELECT Id,Name FROM Group WHERE Name = 'Case Test Queue'];
	    Assignment_Group_Name__c ag = createAssignmentGroup();
	    Assignment_Group_Queues__c agq = createAGQueue(ag, g);
	    Assignment_Groups__c member = createAGMember(ag, u);
	
	    Map<Id, Id> CaseOwners = new Map<Id, Id>();
	    CaseOwners.put(caseObj.Id, g.Id);
	    CaseAssignmentGroupAssistant assistant = new CaseAssignmentGroupAssistant(CaseOwners);
	
	    // Returns an empty list if owner assignments have not been generated yet
	    System.assertEquals(assistant.groupMembersToUpdate().size(), 0);
	
	    assistant.newOwnerAssignments();
	
	    // Returns a list of the Assignment Group Members involved in assignment
	    System.assertEquals(assistant.groupMembersToUpdate().size(), 1);
	    System.assertEquals(assistant.groupMembersToUpdate()[0].Id, member.Id);
	  }
	
	  @isTest static void testAssgnGroupsToMembers() {
	    // Setup test objects
	    Case caseObj = createCase();
	    createGroups();
	    User u1 = createTestUser();
	    User u2 = createTestUser();
	    Group g = [SELECT Id,Name FROM Group WHERE Name = 'Case Test Queue'];
	    Assignment_Group_Name__c ag = createAssignmentGroup();
	    Assignment_Group_Queues__c agq = createAGQueue(ag, g);
	    Assignment_Groups__c member1 = createAGMember(ag, u1);
	    Assignment_Groups__c member2 = createAGMember(ag, u2);
	
	    // Manually modify Last Assignment to test SOQL sort order
	    member2.Last_Assignment__c = DateTime.now().addDays(-3);
	    update member2;
	
	    Map<Id, Id> CaseOwners = new Map<Id, Id>();
	    CaseOwners.put(caseObj.Id, g.Id);
	    CaseAssignmentGroupAssistant assistant = new CaseAssignmentGroupAssistant(CaseOwners);
	
	    // Verify there is a map of ID -> AG-Member list
	    List<Assignment_Groups__c> members = assistant.assgnGroupsToMembers().get(ag.Id);
	
	    System.assertEquals(members[0].Id, member2.Id);  // List is sorted based on last assignment date
	    System.assertEquals(members[1].Id, member1.Id);
	  }
	
	  @isTest static void testAssignmentGroupsToSobjects() {
	    // Setup test objects
	    Case caseObj = createCase();
	    createGroups();
	    Group g = [SELECT Id,Name FROM Group WHERE Name = 'Case Test Queue'];
	    Assignment_Group_Name__c ag = createAssignmentGroup();
	    Assignment_Group_Queues__c agq = createAGQueue(ag, g);
	
	    // Change owner to a queue
	    caseObj.OwnerId = g.Id;
	
	    // Setup expected test result
	    Map<Id, List<Id>> testResult = new Map<Id, List<Id>>();
	    List<Id> CaseList = new List<Id>();
	    CaseList.add(caseObj.Id);
	    testResult.put(ag.Id, CaseList);
	
	    Map<Id, Id> CaseOwners = new Map<Id, Id>();
	    CaseOwners.put(caseObj.Id, caseObj.OwnerId);
	    CaseAssignmentGroupAssistant assistant = new CaseAssignmentGroupAssistant(CaseOwners);
	    System.assertEquals(assistant.assignmentGroupsToSobjects(), testResult);
	  }
	
	  @isTest static void testOwnersToAssignmentGroups() {
	    // Setup test objects
	    Case caseObj = createCase();
	    createGroups();
	    Group g = [SELECT Id,Name FROM Group WHERE Name = 'Case Test Queue'];
	    Assignment_Group_Name__c ag = createAssignmentGroup();
	    Assignment_Group_Queues__c agq = createAGQueue(ag, g);
	
	    // Change owner to a queue
	    caseObj.OwnerId = g.Id;
	
	    // Setup expected test result
	    Map<Id, Id> testResult = new Map<Id, Id>();
	    testResult.put(g.Id, ag.Id);
	
	    Map<Id, Id> CaseOwners = new Map<Id, Id>();
	    CaseOwners.put(caseObj.Id, caseObj.OwnerId);
	    CaseAssignmentGroupAssistant assistant = new CaseAssignmentGroupAssistant(CaseOwners);
	    System.assertEquals(assistant.ownersToAssignmentGroups(), testResult);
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
	      QueueSobject qCase = new QueueSobject(
	        QueueId = gCase.Id,
	        SObjectType = 'Case'
	      );
	      qsos.add(qCase);

	      insert qsos;
	    }
	
	    return groups;
	  }
	
	  private static Assignment_Group_Name__c createAssignmentGroup() {
	    Assignment_Group_Name__c ag = new Assignment_Group_Name__c(
	      Name = 'Test Assignment Group'
	    );
	
	    insert ag;
	    return ag;
	  }
	
	  private static Assignment_Group_Queues__c createAGQueue(Assignment_Group_Name__c ag, Group g) {
	    Assignment_Group_Queues__c agq = new Assignment_Group_Queues__c(
	      Name = g.Name,
	      QueueID__c = g.Id,
	      Assignment_Group_Name__c = ag.Id
	    );
	
	    insert agq;
	    return agq;
	  }
	
	  private static Assignment_Groups__c createAGMember(Assignment_Group_Name__c ag, User u) {
	    Assignment_Groups__c member = new Assignment_Groups__c(
	      Group_Name__c = ag.Id,
	      User__c = u.Id,
	      Last_Assignment__c = DateTime.now()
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
	      Country = 'US',
	      Title = 'Territory Manager'
	    );
	
	    insert u;
	    return u;
	  }
}