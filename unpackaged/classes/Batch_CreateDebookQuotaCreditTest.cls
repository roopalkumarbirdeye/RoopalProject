@isTest
private class Batch_CreateDebookQuotaCreditTest {
	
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
        List<Account> lstAccount=new List<Account>();
        lstAccount.add(new Account(name='test 1',segment__c='Mid Market',Customer_Segment__c='Mid Market',account_Status__c='Active',CC_Rep__c=userinfo.getuserid(),Onboard_Status__c='Could not Onboard',Original_Contract_Start_Date__c=Datetime.now().dategmt().addMonths(-3),Current_Contract_Start_Date__c=Datetime.now().dategmt().addDays(-16)));
        insert lstAccount;
        Quota_Credit__c qc = new Quota_Credit__c(Quota_Credit__c=100,OwnerId=userinfo.getUserId(),Account__c=lstAccount.get(0).Id,Type__c='Downsell');
        insert qc;
        system.debug('Inserted Accounts'+lstAccount.get(0));

    }
    
    
    static testMethod void ExecuteBatchAccount(){
        Test.StartTest();        
            Batch_CreateDebookQuotaCredit batchCreate = new Batch_CreateDebookQuotaCredit('Account');
            ID batchCreateId = Database.executeBatch(batchCreate,5);
        Test.StopTest(); 
        
    }
    
    static testMethod void ExecuteBatchOpportunity(){
        
        Test.StartTest();        
            Batch_CreateDebookQuotaCredit batchCreate = new Batch_CreateDebookQuotaCredit('Opportunity');
            ID batchCreateId = Database.executeBatch(batchCreate,5);
        Test.StopTest(); 
        
    }
    
    static testMethod void debookQC(){
        MAP<Id,Quota_Credit__c> mapQuotaCredit = new MAP<Id,Quota_Credit__c>([SELECT Id,Name,OwnerId,Quota_Credit__c FROM Quota_Credit__c
                                                                                      WHERE Debook_Action__c!='Onboard Debook From']);
        Test.StartTest();
        	Batch_CreateDebookQuotaCredit.debookQC(mapQuotaCredit);
        Test.StopTest(); 
        
    }
    
    static testMethod void NewOnboardForDebook(){
        Test.StartTest();
			Account acc = new Account(name='test 1',segment__c='Mid Market',Customer_Segment__c='Mid Market',account_Status__c='Active',CC_Rep__c=userinfo.getuserid(),Onboard_Status__c='Could not Onboard',Original_Contract_Start_Date__c=Datetime.now().dategmt().addMonths(-3),Current_Contract_Start_Date__c=Datetime.now().dategmt().addDays(-5));
        	Batch_CreateDebookQuotaCredit.NewOnboardForDebook(acc);
            acc.Current_Contract_Start_Date__c = Datetime.now().dategmt().addDays(-92);
        	acc.Total_Past_Due__c =5;
        	acc.Onboard_Status__c='In progress';
        	Batch_CreateDebookQuotaCredit.NewOnboardForDebook(acc);
        Test.StopTest(); 
        
    }
    
    static testMethod void ExistingOnboardForDebook(){
        Opportunity opp = new Opportunity(Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=Datetime.now().dategmt().addDays(-92),Type='New Business',Customer_Segment__c='Small Business',Opportunity_Sales_Segment__c='Small Business',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify');
        //opp.Account.Onboard_Status__c=='Upsell - OB Failed';
        Test.StartTest();
        	Batch_CreateDebookQuotaCredit.ExistingOnboardForDebook(opp);
        Test.StopTest(); 
        
    }
    
    static testMethod void Schedule_CreateDebookQuotaCreditACC(){
        Test.StartTest();
        Schedule_CreateDebookQuotaCreditAccount BRCases= new Schedule_CreateDebookQuotaCreditAccount();
        String sch = '0 0 23 * * ? ';
        system.schedule('Batch_CreateDebookQuotaCreditTest', sch, BRCases);
        
        Test.StopTest(); 
        
    }
    
    
   static testMethod void Schedule_CreateDebookQuotaCreditOpp(){
        Test.StartTest();
        Schedule_CreateDebookQuotaCreditOpp BRCases= new Schedule_CreateDebookQuotaCreditOpp();
        String sch = '0 0 23 * * ? ';
        system.schedule('Schedule_CreateDebookQuotaCreditAccount', sch, BRCases);
        
        Test.StopTest(); 
        
    }
    
}