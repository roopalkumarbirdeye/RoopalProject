/*
purpose of class: Test class of ReferralLinkSignatureController
*/
@isTest
public class ReferralLinkSignatureControllerTest {
    
 static testMethod void myUnitTest() {
 ReferralLinkSignatureController refCtr=new ReferralLinkSignatureController();
     string username =refCtr.getuserName();
     
     System.assertEquals(userinfo.getName(),username );
}

}