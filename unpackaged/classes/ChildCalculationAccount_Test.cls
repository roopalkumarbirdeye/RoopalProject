@isTest
public class ChildCalculationAccount_Test {
    @testSetup
    static void setupdata(){        
        List<Account> listofAccs = new List<Account>();
        RecordType rc = [SELECT Id,Name FROM RecordType Where Name = 'Prospect' LIMIT 1];
        RecordType rc1 = [SELECT Id,Name FROM RecordType Where Name = 'Channel' LIMIT 1];
        Account acc =new account(Name = 'Testingacc1',of_Active_Child_Recurly_Accounts__c = 1,Is_need_child_calculation__c =true,of_Active_Recurly_Accounts__c = 0,Segment__c = 'Small Business',account_status__c = 'Active',integration_status__c='Not Working',Engagement_Status__c='Downgrade');
        insert acc;
        List<Account> accountList1 = new List<Account>();
        for(Account acc2: TAF_TestUtilityClass.createAccountRecords(3, rc.Id)){
            acc2.parentId = acc.Id;
            acc2.integration_status__c = 'Not Working';
            acc2.active_subscription__c = true;
            acc2.Quantity__c = 5;
            acc2.Is_need_child_calculation__c =true;
            acc2.of_active_recurly_accounts__c = 3;
            acc2.paid_since__c=system.today();
            acc2.account_status__c='Active';            
            accountList1.add(acc2);
        }
        insert accountList1;
        listofAccs.add(new account(Name = 'Testingacc2',account_status__c = 'Active',integration_status__c = 'Not Working',original_contract_start_date__c= Date.Today(),active_subscription__c=true,Quantity__c=200,Is_need_child_calculation__c =true, parentId = acc.Id,RecordTypeId= rc.Id,accountnumber = '1234',of_active_recurly_accounts__c = 78));
        insert listofAccs;
        
    }
    @isTest
    public static void myUnitTest(){
        List<Account> accRecords = [SELECT Id,Name,LastModifieddate FROM Account];
        set<Id> setAccIds = new Set<Id>();
        
        for(account acc : accRecords){
            setAccIds.add(acc.Id);
        }
        Test.startTest();        
        
        ChildCalculationAccount sh1 = new ChildCalculationAccount(setAccIds);
        String sch1 = '0 41 10 ? * * ';
        system.schedule('Test Territory Check', sch1, sh1);
        Test.stopTest();
    }
    public static void myUnitTest1(){
        
        Test.startTest(); 
        ChildCalculationAccount sh1 = new ChildCalculationAccount();
        String sch1 = '0 41 10 ? * * ';
        system.schedule('Test Territory Check1', sch1, sh1);
        Test.stopTest();
    }
    @isTest static void testBatch_AccChildCal() {
        test.starttest();           
        Batch_AccountChildCalculation resetBatch_AccChildCal = new Batch_AccountChildCalculation();
        Database.executeBatch(resetBatch_AccChildCal);
        test.stoptest();
    }
    @isTest static void testBatch_AccChildCal2() {
        test.starttest();           
        ChildCalculationAccount sh1 = new ChildCalculationAccount('Birdeye US');
        String sch1 = '0 41 10 ? * * ';
        system.schedule('Test Territory Check1', sch1, sh1);
        test.stoptest();
    }
}