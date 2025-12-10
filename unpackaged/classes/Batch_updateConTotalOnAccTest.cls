/*
    @Name:Sushant Singh
    @Userstory:BIRD-28437
    @Created Date: 04th April 2024
    @Description : Test class for the Batch class - Batch_updateConTotalOnAcc,Schedule_Batch_updateConTotalOnAcc
*/

@isTest
public class Batch_updateConTotalOnAccTest {
    @testSetup
    static void setupData()
    {
        List<Master_Config__c> customSet1=new List<Master_Config__c>();
        customSet1.add(new Master_Config__c(Name='UpdateConCountA',FieldName__c='Birdeye_Entity__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Birdeye US'));
        customSet1.add(new Master_Config__c(Name='UpdateConCountQueryFilterLogic',FilterLogic__c='UpdateConCountA'));
        insert customSet1;
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        List<Account_SDR_Assignment__c> customSet2=new List<Account_SDR_Assignment__c>();
        customSet2.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet2.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet2.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet2;
        
        List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true );
        scList.add(sc);
        insert scList;
        
       
    }
    
    @isTest
    public static void testDeleteArchivedRecord ()
    {
        test.startTest();
         List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        Sub_Industry__c SI2 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Business Law', Industry__c = 'Legal' );
        Sub_Industry__c SI3 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Contract Law', Industry__c = 'Legal' );
        
        Sub_Industry__c SI4 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Banking', Industry__c = 'Finance' );
        Sub_Industry__c SI5 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Loan', Industry__c = 'Finance' );
        Sub_Industry__c SI6 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Broker', Industry__c = 'Finance' );
        
        SIList.add(SI1);
        SIList.add(SI2);
        SIList.add(SI3);
        SIList.add(SI4);
        SIList.add(SI5);
        SIList.add(SI6);
        SIList.add(new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ));
        insert SIList;			
        List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c 
                                           FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 3];
        
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        Id customerId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        
        List<Account> accList = new List<Account>();
        List<Account> accList1 = TAF_TestUtilityClass.createAccountRecords(1, prospectId);
        accList1[0].Name='TestAccount1';
        accList1[0].industry='Legal';
        accList1[0].Sub_Industry1__c=subIndustry.get(0).id;	
        accList.addAll(accList1);
        List<Account> accList2 = TAF_TestUtilityClass.createAccountRecords(1, prospectId);
        accList2[0].Name='TestAccount2';
        accList2[0].Phone = '98345243';
        accList2[0].Website = 'https://birdeye.com';
        accList.addAll(accList2);
        List<Account> accList3 = TAF_TestUtilityClass.createAccountRecords(1, prospectId);
        accList3[0].Name='TestAccount3';
        accList3[0].Created_from_Lead__c=true;
        accList.addAll(accList3);
        List<Account> accList4 = TAF_TestUtilityClass.createAccountRecords(1, customerId);
        accList4[0].industry='Legal';
        accList4[0].Name='TestAccount4';
        accList4[0].Sub_Industry1__c=subIndustry.get(0).id;	
        accList4[0].ABN_NZBN_VAT_Number__c = '23412434321';
        accList4[0].BillingCountry = 'United Kingdom';
        accList.addAll(accList4);
        List<Account> accList5 = TAF_TestUtilityClass.createAccountRecords(1, customerId);
        accList5[0].Name='TestAccount5';
        accList5[0].ABN_NZBN_VAT_Number__c = '23412434321';
        accList5[0].BillingCountry = 'New Zealand';
        accList.addAll(accList5);
        List<Account> accList6 = TAF_TestUtilityClass.createAccountRecords(1, customerId); 
        accList6[0].Created_from_Lead__c=true;
        accList6[0].Name='TestAccount6';
        accList6[0].domain_name__c='https://www.google9.com/';
        accList6[0].ABN_NZBN_VAT_Number__c = '23412434321';
        accList6[0].BillingCountry = 'Australia';
        accList.addAll(accList6);
        insert accList;
        
        List<Contact> conList = new List<Contact>();
        List<Contact> conList1 = TAF_TestUtilityClass.createContactRecords(1, accList1[0].Id); 
        conList.addAll(conList1);
        List<Contact> conList2 = TAF_TestUtilityClass.createContactRecords(1, accList3[0].Id);
        conList.addAll(conList2);
        List<Contact> conList3 = TAF_TestUtilityClass.createContactRecords(1, accList4[0].Id); 
        conList.addAll(conList3);
        List<Contact> conList4 = TAF_TestUtilityClass.createContactRecords(1, accList6[0].Id);
        conList.addAll(conList4);
        insert conList;
        
        Batch_updateConTotalOnAcc obj = new Batch_updateConTotalOnAcc();
        Database.executeBatch(obj);
        
        test.stopTest();
    }
    
    @isTest
    public static void testBatch_updateConTotalOnAccScheduler()
    {
        String CRON_EXP = '0 0 0 15 3 ? *';
        Schedule_Batch_updateConTotalOnAcc batch = new Schedule_Batch_updateConTotalOnAcc();
        test.startTest();
        String jobId = System.schedule('Batch_updateConTotalOnAcc',  CRON_EXP, batch);
        test.stopTest();
    }
    
    @isTest
    public static void testBatch_updateConTotalOnAccIds()
    {
        
        test.startTest();
        List<String> listIds = new List<String>{'0011Q000022tWczQAE','0011Q0000283ECIQA2','0011Q00002FElHGQA1','001PA000004RmStYAK'};
		Batch_updateConTotalOnAcc obj = new Batch_updateConTotalOnAcc(listIds);
        ID batchprocessid = Database.executeBatch(obj,2000);
        test.stopTest();
    }

}