@isTest
public class Batch_UpdateUltimateParentChildAcctTest {
    @testSetup
    static void setupdata(){
        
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
        insert SIList;
        
        List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 3];
        Id prospectId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();

        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        //Parent
        Account accObjParent = new Account(
            Actual_Locations__c=2,Segment__c='Small Business',
            segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,
            engagement_status__c='New',account_status__c='Active',Name='Test Account3', 
            Onboard_Implemented_O__c=System.today().addDays(-5)
        );
        accObjParent.RecordTypeId = prospectId;
        insert accObjParent;       
        
        List<Account> accList = new List<Account>();
        //Child
		DateTime dt = System.now();
        Date d = dt.date().addDays(10);
        Time t = dt.time();
        dt = DateTime.newInstance(d, t);
        Account accObj = new Account(
            Actual_Locations__c=2,Segment__c='Small Business',
            segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,
            engagement_status__c='New',account_status__c='Active',Name='Test Account0', 
            Onboard_Implemented_O__c=System.today().addDays(-5),Current_Contract_Start_Date__c = System.today().addDays(-10),
            Current_Contract_End_Date__c = System.today().addDays(10),Auto_Renew__c = true,Next_Invoice_On__c = dt,
            Last_Billed_On__c = System.today().addDays(-10),Account_Ultimate__c = accObjParent.id 
        );
        accObj.RecordTypeId = prospectId;
        accList.add(accObj);
        //Child
        accObj = new Account(
            Actual_Locations__c=2,Segment__c='Small Business',
            segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,
            engagement_status__c='New',account_status__c='Active',Name='Test Account1', 
            Onboard_Implemented_O__c=System.today().addDays(-5),Current_Contract_Start_Date__c = System.today().addDays(-10),
            Current_Contract_End_Date__c = System.today().addDays(10),Auto_Renew__c = true,Next_Invoice_On__c = dt,
            Last_Billed_On__c = System.today().addDays(-10),Account_Ultimate__c = accObjParent.id
        );
        accObj.RecordTypeId = prospectId;
        accList.add(accObj);
        //Child
        accObj = new Account(
            Actual_Locations__c=2,Segment__c='Small Business',
            segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,
            engagement_status__c='New',account_status__c='Active',Name='Test Account2', 
            Onboard_Implemented_O__c=System.today().addDays(-5),Current_Contract_Start_Date__c = System.today().addDays(-10),
            Current_Contract_End_Date__c = System.today().addDays(10),Auto_Renew__c = true,Next_Invoice_On__c = dt,
            Last_Billed_On__c = System.today().addDays(-10),Account_Ultimate__c = accObjParent.id
        );
        accObj.RecordTypeId = prospectId;
        accList.add(accObj);
        Insert accList;
        
    } 
    
    @isTest
    static void TestSomething() { 
        List<Account> accList = [SELECT id,Current_Contract_Start_Date__c,Current_Contract_End_Date__c,Account_Ultimate__c,Last_Billed_On__c,Next_Invoice_On__c,Auto_Renew__c from Account ];
        Database.executeBatch(new Batch_UpdateUltimateParentChildAccount ());
    }
}