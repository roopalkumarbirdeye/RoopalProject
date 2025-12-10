/*
    @Name:Om Shankar
    @Change:New
    @Created Date:- 27 Feb 2020
    @Description :Test class for BillingSetupWrapper,FeatureWrapper
*/

@isTest
private class AllWrapperTest {
    static testMethod void getFieldSetMemberTest(){
        Test.startTest();
        BillingSetupWrapper wrap= new BillingSetupWrapper();
        BillingSetupWrapper.wrapperContact wrapCon=new BillingSetupWrapper.wrapperContact();
        FeatureWrapper feWrap=new FeatureWrapper();
        AddUserSMBRequest  addWrap = new AddUserSMBRequest ();
     /*   AddUserSMBRequest.Userinformation addUserInfo=new AddUserSMBRequest.Userinformation();
        addWrap.userinformation=addUserInfo; */
        AddUserSMBRequest objrequest=new AddUserSMBRequest();
        
        Test.StopTest(); 
    } 
    
    
}