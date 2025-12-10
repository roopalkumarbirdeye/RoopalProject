@isTest
private class OutofOfficeCtlrTests {
    
    @testsetup
    public static Void testsetup()
    {
    }
    
    public static testmethod void testGetUser(){
        Test.startTest();
            OutofOfficeCtlr.getUser(userinfo.getUserId());       
        Test.stopTest();
    }
    
    public static testmethod void testsetUserData(){
        
        Test.startTest();
        	List<User> listuser= [SELECT Id,Name FROM User WHERE Id=:userinfo.getUserId()]; //Out_of_Office_Start_Date__c,Out_of_Office_End_Date__c
            OutofOfficeCtlr.setUserData(listuser[0]);       
        Test.stopTest();
    }
    
    public static testmethod void testsetUserDataException(){
        
        Test.startTest();
        	List<User> listuser= [SELECT Id,Name FROM User WHERE Id=:userinfo.getUserId()];//Out_of_Office_Start_Date__c,Out_of_Office_End_Date__c
        	listuser[0].Id = null;
        	OutofOfficeCtlr.setUserData(listuser[0]);       
        Test.stopTest();
    }
    

}