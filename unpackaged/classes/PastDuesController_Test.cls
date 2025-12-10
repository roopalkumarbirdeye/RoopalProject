@isTest
public class PastDuesController_Test {
    @isTest
    static void PastDuesControllerTest(){
        Account acc = new Account();
        acc.Name = 'Test';
        acc.Total_Past_Due__c = 20;
        insert acc;
        PastDuesController.getPastDueAmount(acc.Id);
    }

}