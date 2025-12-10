@isTest
public class Batch_BEConnectorCaseCreationOnAccTest {
    
    
    @testSetup static void setupdata() {
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true );
        scList.add(sc);
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
        
        List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        Sub_Industry__c SI2 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Business Law', Industry__c = 'Legal' );
        SIList.add(SI1);
        SIList.add(SI2);
        insert SIList;
        
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        
        List<Account> accList = new List<Account>();
        List<Account> accList1 = TAF_TestUtilityClass.createAccountRecords(1, prospectId);
        accList1[0].Name='TestAccount1';
        accList1[0].industry='Legal';
        accList1[0].Sub_Industry1__c=SIList[0].id;
        accList1[0].Integration_Type__c = 'BirdEye - VA Team';
        accList1[0].Integration_Status__c = 'Working';
        accList1[0].Latest_Checkin_Date__c = datetime.now().dategmt().addDays(-10);
        accList.addAll(accList1);
        
        insert accList;
    }
    
    @isTest
    static void testMethod1(){
        Account acc = [Select Id, recordtypeId, Sub_Industry1__c From Account Limit 1];
        
        List<Account> accList = new List<Account>();
        List<Account> accList1 = TAF_TestUtilityClass.createAccountRecords(2, acc.recordtypeId);
        accList1[0].Name='TestAccount12';
        accList1[0].industry='Legal';
        accList1[0].Sub_Industry1__c=acc.Sub_Industry1__c;
        accList1[0].ParentId =acc.id;
        accList1[0].Integration_Type__c = 'BirdEye - VA Team';
        accList1[0].Integration_Status__c = 'Working';
        accList1[0].Latest_Checkin_Date__c = datetime.now().dategmt().addDays(-10);
        
        accList1[1].Name='TestAccount23';
        accList1[1].industry='Legal';
        accList1[1].Sub_Industry1__c=acc.Sub_Industry1__c;
        accList1[1].ParentId =acc.id;
        accList1[1].Integration_Type__c = 'BirdEye - VA Team';
        accList1[1].Integration_Status__c = 'Working';
        accList1[1].Latest_Checkin_Date__c = datetime.now().dategmt().addDays(-10);
        
        accList.addAll(accList1);
        insert accList;
        
        Batch_BEConnectorCaseCreationOnAcc bc = new Batch_BEConnectorCaseCreationOnAcc();
        Database.Executebatch(bc,50);
    }
    
    static testMethod void testScheduleMethod2()
    {
        Test.StartTest();
        Schedule_BEConnectorCaseCreationOnAcc dataUpdate= new Schedule_BEConnectorCaseCreationOnAcc();
        String sch = '0 0 23 * * ? ';
        system.schedule('Test_Batch_leadTypeUpdate', sch, dataUpdate);
        Test.StopTest();
    }

}