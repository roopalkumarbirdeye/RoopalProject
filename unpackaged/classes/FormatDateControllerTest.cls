@isTest
private class FormatDateControllerTest {
    
    public static testmethod void testmethod3()
    {
        test.starttest();
        FormatDateController fdC= new FormatDateController();
        
        fdC.getoutText();
        fdC.objDate=system.today();
        fdC.getoutText();
        DateFormateController fd= new DateFormateController();
        
        fd.getoutText();
        fd.objDate=system.today();
        fd.getoutText();
        test.stoptest();    
    }
}