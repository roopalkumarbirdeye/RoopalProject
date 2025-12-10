@isTest
public class Batch_AccountUpdateCustomerType_Test {
    
    @testSetup
    static void setupTestData (){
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
        
        insert scList;
        API_Config__c ap=new API_Config__c(name='GenerateSocialLinks',BirdEye_API_Key__c='',API_URL__c='http://qa1.birdeye.com:8080/resources/v1/social/setup/generate-url/{BusinessNumber}?api_key={BirdEye_API_Key}&channel={channelKey}',Enabled__c=true,Time_Out__c=10);
        insert ap;
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
            msList.add(new Master_Config__c(name = 'UpAccCsmE', FieldValue__c='2023-08-18'));
            msList.add(new Master_Config__c(name = 'CSM_SMB_US_User', FieldValue__c='00536000008H3FLAA0'));
            msList.add(new Master_Config__c(name = 'CSM_SMB_UK_User', FieldValue__c='0055b00000RqKjRAAV'));
            msList.add(new Master_Config__c(name = 'CSM_SMB_AU_User', FieldValue__c='0055b00000Rpa8oAAB'));
        insert msList;
        
        Sub_Industry__c subInd = new Sub_Industry__c();
        subInd.Sub_Industry_Name__c = 'B';
        subInd.Active__c = 'Yes';
        subInd.Industry__c = 'Automotive';
        insert subInd;
        
        Id recorId=Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        Account tempAcc = new Account(name='test 1',Industry='Automotive',recordtypeId=recorId,segment__c='Small Business',BillingPostalCode='303305');
        tempAcc.Account_Status__c = 'Active';
        tempAcc.Type = 'Customer';
        tempAcc.Payment_Status__c = 'Paid';
        tempAcc.Original_Contract_Start_Date__c = System.today().addDays(-400);
        tempAcc.Paid_Since__c = System.today().addDays(-390);
        tempAcc.Customer_Type__c = 'Short Term';
        insert tempAcc;
        System.debug('tempAcc : '+tempAcc);
    }
    
    public static testmethod void positiveScenario(){
        Batch_AccountUpdateCustomerType obj = new Batch_AccountUpdateCustomerType();
        Database.executebatch(obj);
    }
    
    public static testmethod void testmethod1()
    {
        test.starttest();
        String sch = '0 1 1 * * ?';
        System.schedule ('Batch1', sch, new ScheduledBatch_AccountUpdateCustomerType()); 
        test.stoptest();
    }

}