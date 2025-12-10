@isTest
public class GetEligibleRoleNames_Test {
    
    @isTest
    public static void testPopulateRoleMap() {
        test.startTest();
        String className = 'UserTriggerHandler';
        Map<String,String> fetchRolesUsed = GetEligibleRoleNames.populateRoleMap(className);
        test.stopTest();
    }
    
    @isTest
    public static void testRoleNameContains()
    {
        test.startTest();
        String roleName = 'IN-CSM-MidMarket-Manager-1';
        String fetchedRoleNames = 'CSM';
		Boolean roleNameContains = GetEligibleRoleNames.roleNameContains(roleName,fetchedRoleNames);
        test.stopTest();
    }
    
    @isTest
    public static void testReturnLikeRoleList()
    {
        test.startTest();
        String roleName = 'CSM,RETENTION,Onboarding,Adoption,Sales,SDR,BDR,US-Sales-SmallBusiness-Manager-TS';
     	Set<String> roleNameList = GetEligibleRoleNames.returnLikeRoleList(roleName);
        test.stopTest();
    }

    @isTest
    public static void testPopulateAttributionDate(){
        test.startTest();
        Map<String,Attribution_Date__mdt> fetchRolesUsed = GetEligibleRoleNames.populateAttributionDate();
        test.stopTest();
    }
}