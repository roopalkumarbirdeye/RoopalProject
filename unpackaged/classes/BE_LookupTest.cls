@isTest
private class BE_LookupTest {	
    public static testmethod void testsearchDB(){
        test.startTest();
			BE_Lookup.searchDB('User','Id','Name',4,'Name', userinfo.getName());
        test.stopTest();
    }
}