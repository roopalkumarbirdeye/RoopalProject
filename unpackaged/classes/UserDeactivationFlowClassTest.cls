@isTest
public class UserDeactivationFlowClassTest {
    
    @testsetup
    Public static Void testsetup(){
        UserRole userRole = new UserRole(DeveloperName = 'ChannelSales', Name = 'Channel Sales');
        insert userRole;        
        User user1 = new User(
            ProfileId = [SELECT Id FROM Profile WHERE Name= 'System Administrator'][0].Id,
            LastName = 'last',
            Email = 'puser000@amamama.com',
            Username = 'puser000@amamama.com' + System.currentTimeMillis(),
            CompanyName = 'TEST',
            Title = 'title',
            Alias = 'alias',
            TimeZoneSidKey = 'America/Los_Angeles',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            LocaleSidKey = 'en_US',
            UserRoleId = userRole.Id,
            ManagerId = UserInfo.getUserId(),
            isActive = true
        );
        insert user1;
    }
    
    @isTest
    public static void checkIfLineManagerTest (){
        List<User> userList = [SELECT Id, Name, isActive FROM User WHERE Username LIKE '%puser000@amamama.com%'];
        test.startTest();
        	UserDeactivationFlowClass.checkIfLineManager(userList);
        test.stopTest();                
    }
}