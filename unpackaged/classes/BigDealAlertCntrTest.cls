@isTest
private class BigDealAlertCntrTest {
    
    public static testmethod void testmethod1()
    {
        test.starttest();
        BigDealAlertCntr bigAlert= new BigDealAlertCntr();
        
        bigAlert.getoutText();
        bigAlert.objType='space';
        bigAlert.getoutText();
        bigAlert.objType='Small Business';
        bigAlert.getoutText();
        bigAlert.objType='Existing Business';
        bigAlert.getoutText();
        test.stoptest();    
    }
}