@IsTest
public class ProductDetailTriggerHandlerTest {
    @testSetup
     static void setupdata(){
        
         List<Master_Config__c> customSet1=new List<Master_Config__c>();
         customSet1.add(new Master_Config__c(Name='ChannelVACaseOwner',FieldValue__c=userinfo.getUserId()));
         customSet1.add(new Master_Config__c(Name='ChannelOnboardCaseOwner',FieldValue__c=userinfo.getUserId()));
         insert customSet1;
         Id prospectRT = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
     
         List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
         customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c=userinfo.getUserId()));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
         customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
         customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c=prospectRT));
         insert customSet;
    }
    @isTest
    static void triggerTest(){
        Test.startTest();
        Account accObj2 = new Account(Customer_Segment__c='Channel', Name = 'Account');
		insert accObj2; 
        Product2 pro1 =   new Product2 (Name = 'Birdeye Prime',productCode='Birdeye Prime', Family = 'Direct', Billing_Frequency__c='Annual', ProductType__c='Bundle', IsActive=true);
        insert pro1;
        Product_Detail__c insertPD = new Product_Detail__c(Enabled__c = true,Product__c = pro1.id, Account__c =accObj2.id);
		insert  insertPD;
        Product_Detail__c updatePD = new Product_Detail__c(Enabled__c = true, Product__c = pro1.id, id = insertPD.id,Account__c =accObj2.id);
		update  updatePD;
        Test.StopTest(); 
    }
    
}