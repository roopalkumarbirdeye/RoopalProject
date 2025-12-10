@isTest
private class Batch_CreateBusinessReviewCasesTest{

    @testSetup
    static void setupdata(){
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        Date threeMonths;
        threeMonths=Datetime.now().dategmt().addMonths(-3);

        
        
        List<Master_Config__c> customSet1=new List<Master_Config__c>();
        customSet1.add(new Master_Config__c(Name='BRCaseA',FieldName__c='Account_Status__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Active'));
        customSet1.add(new Master_Config__c(Name='BRCaseB',FieldName__c='Customer_Segment__c ',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Mid Market'));
        customSet1.add(new Master_Config__c(Name='BRCaseC',QueryText__c='Original_Contract_Start_Date__c!=null'));
        customSet1.add(new Master_Config__c(Name='BRCaseD',QueryText__c='Original_Contract_Start_Date__c>=2019-05-01'));
        customSet1.add(new Master_Config__c(Name='BRCaseE',QueryText__c='Next_Review_Case_Creation_Date__c=null'));
        customSet1.add(new Master_Config__c(Name='BRCaseF',QueryText__c='Original_Contract_Start_Date__c<=:threeMonths'));
        customSet1.add(new Master_Config__c(Name='BRCaseG',QueryText__c='Next_Review_Case_Creation_Date__c!=null'));
        customSet1.add(new Master_Config__c(Name='BRCaseH',QueryText__c='Next_Review_Case_Creation_Date__c=TODAY'));
        customSet1.add(new Master_Config__c(Name='BRCaseI',QueryText__c='Next_Review_Case_Creation_Date__c!=null'));
        customSet1.add(new Master_Config__c(Name='BRCaseJ',FieldName__c='Customer_Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Small Business'));
        customSet1.add(new Master_Config__c(Name='BRCaseL',FieldName__c='ACV__c',FieldOperator__c='>=',FieldType__c='number',FieldValue__c='6000'));
        customSet1.add(new Master_Config__c(Name='BRCaseM',FieldName__c='Customer_Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Channel'));
        customSet1.add(new Master_Config__c(Name='BRCaseN',FieldName__c='Partner_Tier__c',FieldOperator__c='!=',FieldType__c='String',FieldValue__c='Silver: $0 - $499'));
        customSet1.add(new Master_Config__c(Name='BRCaseQueryFilterLogic',FilterLogic__c='BRCaseA AND (BRCaseB OR (BRCaseJ AND BRCaseL) OR (BRCaseM AND BRCaseN)) AND BRCaseC AND BRCaseD AND (( BRCaseE AND BRCaseF )OR( BRCaseG AND BRCaseH )) AND BRCaseI'));
        customSet1.add(new Master_Config__c(Name='BRCaseINA',FieldName__c='Isclosed',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='false'));
        customSet1.add(new Master_Config__c(Name='BRCaseINB',FieldName__c='Case_Reason_dependent__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Onboard'));
        customSet1.add(new Master_Config__c(Name='BRCaseINSubQueryFilterLogic   ',FilterLogic__c='BRCaseINA AND BRCaseINB'));
        insert customSet1;
        
        List<QuaterLogic__c> customSet2=new List<QuaterLogic__c>();
        customSet2.add(new QuaterLogic__c(Name='1',Quarter__c='Q1'));
        customSet2.add(new QuaterLogic__c(Name='2',Quarter__c='Q1'));
        customSet2.add(new QuaterLogic__c(Name='3',Quarter__c='Q1'));
        customSet2.add(new QuaterLogic__c(Name='4',Quarter__c='Q2'));
        customSet2.add(new QuaterLogic__c(Name='5',Quarter__c='Q2'));
        customSet2.add(new QuaterLogic__c(Name='6',Quarter__c='Q2'));
        customSet2.add(new QuaterLogic__c(Name='7',Quarter__c='Q3'));
        customSet2.add(new QuaterLogic__c(Name='8',Quarter__c='Q3'));
        customSet2.add(new QuaterLogic__c(Name='9',Quarter__c='Q3'));
        customSet2.add(new QuaterLogic__c(Name='10',Quarter__c='Q4'));
        customSet2.add(new QuaterLogic__c(Name='11',Quarter__c='Q4'));
        customSet2.add(new QuaterLogic__c(Name='12',Quarter__c='Q4'));
        insert customSet2;

        
        
        List<Account> lstAccount=new List<Account>();
        lstAccount.add(new Account(name='test 1',segment__c='Mid Market',Customer_Segment__c='Mid Market',account_Status__c='Active',CC_Rep__c=userinfo.getuserid(),Original_Contract_Start_Date__c=Datetime.now().dategmt().addMonths(-3)));
        lstAccount.add(new Account(name='test 2',segment__c='Mid Market',Customer_Segment__c='Mid Market',account_Status__c='Active',CC_Rep__c=Label.Lead_Owner_Assignment,Next_Review_Case_Creation_Date__c=Date.Today(),Original_Contract_Start_Date__c=Datetime.now().dategmt().addMonths(-3)));
        insert lstAccount;
        system.debug('Inserted Accounts'+lstAccount.get(0));
        system.debug('Inserted Accounts'+lstAccount.get(1));
        
    }
    
    
    static testMethod void CreateBusinessReviewCasesBatch(){
        
        Test.StartTest();
        
        Batch_CreateBusinessReviewCases ReviewCases= new Batch_CreateBusinessReviewCases();
        ID batchprocessid = Database.executeBatch(ReviewCases,5);
        Test.StopTest(); 
        
    }
    
    static testMethod void CreateBusinessReviewCasesScheduler(){
        Test.StartTest();
        Schedule_Batch_CreateBusinessReviewCases BRCases= new Schedule_Batch_CreateBusinessReviewCases();
        String sch = '0 0 23 * * ? ';
        system.schedule('Batch_CreateBusinessReviewCasesTest', sch, BRCases);
        
        Test.StopTest(); 
        
    }
    
}