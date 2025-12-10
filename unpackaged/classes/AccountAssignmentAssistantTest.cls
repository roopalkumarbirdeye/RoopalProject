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
private class AccountAssignmentAssistantTest {
   @testSetup
    static void setupdata(){
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
            msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
            insert msList;
    
        List<sObject> ls = Test.loadData(Account_SDR_Assignment__c.sObjectType, 'Assignment_SDR_Test');
        //List<sObject> ls1 = Test.loadData(Account_SDR_Assignment__c.sObjectType, 'DefaultOwner');
        List<Account_SDR_Assignment__c> listAccSDR = new List< Account_SDR_Assignment__c>();
        listAccSDR.add(new Account_SDR_Assignment__c(Name='DefaultOwner'));
        listAccSDR.add(new Account_SDR_Assignment__c(Name='RecordType'));
        insert listAccSDR;

        List<Account_SDR_Manager__c> customSetMgr=new List<Account_SDR_Manager__c>();
        customSetMgr.add(new Account_SDR_Manager__c(Name='1-4',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='10-24',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='100+',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='25-99',Value__c='005360000021APu'));
        customSetMgr.add(new Account_SDR_Manager__c(Name='5-9',Value__c='005360000021APu'));
        insert customSetMgr;
        
       
    }

    @isTest static void testAccountTrigger() {
      // Setup test objects
      
        User u = createTestUser();
        
        system.runAs(u){
            Account accObj = createAccount();
      
            Account_Assignment_Group__c  ag = createAssignmentGroup();
            Account_Assignment_Groups__c member = createAGMember(ag, u);
            
            //BIRDEYE-116142  
            //accObj.SDR_Assignment_Group__c = ag.Id;
            Update accObj;
            
            Account updatedAccount = [SELECT OwnerId FROM ACCOUNT WHERE Id = :accObj.Id][0];
        }
      //System.assertNotEquals(updatedCase.OwnerId, g.Id);
    }
  
    @isTest static void testGroupMembersToUpdate() {
      // Setup test objects
     
      
      User u = createTestUser();
      system.runAs(u){
           Account accObj = createAccount();
          Account_Assignment_Group__c  ag = createAssignmentGroup();
          Account_Assignment_Groups__c member = createAGMember(ag, u);
      
          Map<Id, Id> accountOwners = new Map<Id, Id>();
          Map<Id, Id> assgnGroupId = new Map<Id, Id>();
          accountOwners.put(accObj.Id, accObj.OwnerId);
          assgnGroupId.put(accObj.Id, ag.Id);
          AccountAssignmentAssistant assistant = new AccountAssignmentAssistant(accountOwners,assgnGroupId);
      
          // Returns an empty list if owner assignments have not been generated yet
          System.assertEquals(assistant.groupMembersToUpdate().size(), 0);
      
          assistant.newOwnerAssignments();
      }
      // Returns a list of the Assignment Group Members involved in assignment
      //System.assertEquals(assistant.groupMembersToUpdate().size(), 1);
      //System.assertEquals(assistant.groupMembersToUpdate()[0].Id, member.Id);
    }
  
    @isTest static void testAssgnGroupsToMembers() {
        // Setup test objects
        /*  Account accObj = createAccount();

User u1 = createTestUser();
User u2 = createTestUser();

Account_Assignment_Group__c ag = createAssignmentGroup();

Account_Assignment_Groups__c member1 = createAGMember(ag, u1);
Account_Assignment_Groups__c member2 = createAGMember(ag, u2);

// Manually modify Last Assignment to test SOQL sort order
member2.Last_Assignment__c = DateTime.now().addDays(-3);
update member2;

Map<Id, Id> accountOwners = new Map<Id, Id>();
Map<Id, Id> assgnGroupId = new Map<Id, Id>();
accountOwners.put(accObj.Id, accObj.ownerId);
assgnGroupId.put(accObj.Id, ag.Id);
AccountAssignmentAssistant assistant = new AccountAssignmentAssistant(accountOwners,assgnGroupId);

// Verify there is a map of ID -> AG-Member list
List<Account_Assignment_Groups__c> members = assistant.assgnGroupsToMembers().get(ag.Id);

//System.assertEquals(members[0].Id, member2.Id);  // List is sorted based on last assignment date
//System.assertEquals(members[1].Id, member1.Id);
*/
        
        
        User u1 = createTestUser();
        User u2 = createTestUser();
        Map<Id, Id> accountOwners = new Map<Id, Id>();
        Map<Id, Id> assgnGroupId = new Map<Id, Id>();
        system.runAs(u1){
            Account accObj = createAccount();
            Account_Assignment_Group__c ag1 = createAssignmentGroup();
            
            Account_Assignment_Groups__c member1 = createAGMember(ag1, u1);
            accountOwners.put(accObj.Id, accObj.ownerId);
            assgnGroupId.put(accObj.Id, ag1.Id);
            AccountAssignmentAssistant assistant = new AccountAssignmentAssistant(accountOwners,assgnGroupId);
            // Verify there is a map of ID -> AG-Member list
            List<Account_Assignment_Groups__c> members = assistant.assgnGroupsToMembers().get(ag1.Id);
            
        }
        
        system.runAs(u2){
            Account accObj = createAccount();
            Account_Assignment_Group__c ag = createAssignmentGroup();
            Account_Assignment_Groups__c member2 = createAGMember(ag, u2);  
            // Manually modify Last Assignment to test SOQL sort order
            member2.Last_Assignment__c = DateTime.now().addDays(-3);
            update member2;
            accountOwners.put(accObj.Id, accObj.ownerId);
            assgnGroupId.put(accObj.Id, ag.Id);
            AccountAssignmentAssistant assistant = new AccountAssignmentAssistant(accountOwners,assgnGroupId);
            // Verify there is a map of ID -> AG-Member list
            List<Account_Assignment_Groups__c> members = assistant.assgnGroupsToMembers().get(ag.Id);
            
        }
    }
    
    
    private static Account createAccount() {
      Account accObj = new Account(recordTypeid='01236000000OgawAAC',Segment__c='Small Business',segment_override__c=false,industry='Legal',engagement_status__c='New',Downgrade_Reason__c='',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj;
      return accObj;
    }
    
    private static Account_Assignment_Group__c createAssignmentGroup() {
      Account_Assignment_Group__c ag = new Account_Assignment_Group__c(
        Name = 'Test Assignment Group'
      );
  
      insert ag;
      return ag;
    }
  
    
  
    private static Account_Assignment_Groups__c createAGMember(Account_Assignment_Group__c ag, User u) {
      Account_Assignment_Groups__c  member = new Account_Assignment_Groups__c(
        Group_Name__c = ag.Id,
        User__c = u.Id,
        Active__c='True',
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
        //Current_Assigned_Accounts__c=0,
       // Is_Available_SDR_Routing__c=true,
       // Threshold_Count_SDR__c=200,
        Title = 'Territory Manager'
      );
  
      insert u;
      return u;
    }
}