@isTest
public class Batch_Reactivatetest {
    @testSetup
    static void setupData()
    {    
        List<Master_Config__c> customSet1=new List<Master_Config__c>();
        customSet1.add(new Master_Config__c(Name='PD4A',FieldName__c='recurly_v2__Status__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Past Due'));
        customSet1.add(new Master_Config__c(Name='PD4B',FieldName__c='recurly_v2__Recurly_Account__r.recurly_v2__Status__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Active'));
        customSet1.add(new Master_Config__c(Name='PD4C',QueryText__c='recurly_v2__Recurly_Account__r.recurly_v2__Recurly_Email__c!=null'));
        customSet1.add(new Master_Config__c(Name='PD4D',QueryText__c='Invoice_Past_Due_Age__c >=45 AND Invoice_Past_Due_Age__c <60'));
        customSet1.add(new Master_Config__c(Name='PD4E',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Small Business'));
        customSet1.add(new Master_Config__c(Name='PD4F',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Mid Market'));        
        customSet1.add(new Master_Config__c(Name='PD4G',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Commercial'));        
        customSet1.add(new Master_Config__c(Name='PD4H',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Enterprise'));        
        customSet1.add(new Master_Config__c(Name='PD4I',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Channel'));         
        customSet1.add(new Master_Config__c(Name='PD4J',QueryText__c='Invoice_Past_Due_Age__c >=60'));
        customSet1.add(new Master_Config__c(Name='PD4K',FieldName__c='recurly_v2__Recurly_Account__r.Suspension_Override__c',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='False'));         
        customSet1.add(new Master_Config__c(Name='PD4L',FieldName__c='recurly_v2__Recurly_Account__r.Suspension_Email_Sent_60_Days__c',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='False'));         
        customSet1.add(new Master_Config__c(Name='PD4M',FieldName__c='recurly_v2__Recurly_Account__r.Suspension_Status__c',FieldOperator__c='!=',FieldType__c='String',FieldValue__c='User Access Suspended'));
        customSet1.add(new Master_Config__c(Name='PD4QueryFilterLogic',FilterLogic__c='PD4A AND PD4B AND PD4C AND PD4K AND PD4L AND PD4M AND((PD4D AND PD4E) OR((PD4F OR PD4G OR PD4H OR PD4I) AND PD4J))'));
        insert customSet1; 
        
        List<Account_SDR_Assignment__c> customSet2=new List<Account_SDR_Assignment__c>();
        customSet2.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet2.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet2.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet2.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet2;
        
        List<Customer_Segment__c> customerSegment = new List<Customer_Segment__c>();
        customerSegment.add(new Customer_Segment__c(Name='Small Business'));
        customerSegment.add(new Customer_Segment__c(Name='Mid Market'));
        customerSegment.add(new Customer_Segment__c(Name='Commercial'));
        customerSegment.add(new Customer_Segment__c(Name='Channel'));
        insert customerSegment;
        
        List<Suspend_Account_API__c> suspendApi = new List<Suspend_Account_API__c>();
        suspendApi.add(new Suspend_Account_API__c(Name='Suspend Account',Suspend_API__c='https://demo13.bizappsapi.birdeye.com/operations/business/<AccountNum>/<Action>/users',Time_Out__c=4));
        
        insert suspendApi;
    }
    @isTest
    public static void test_Batch_ReactivateAccRecurlyInvoicePastDue ()
    {   
        //Create An account
        Account acc = new Account(
            name='Test',
            Business_Type__c='Single Location',
            BillingStreet='136 East 64th St., Ste. 1C',
            BillingCity='New York City',
            BillingState='New York',
            BillingCountry='United States',
            BillingPostalCode='10065',
            segment__c='Small Business',
            Customer_Segment__c='Small Business',
            Subscription_Plan__c='Enterprise Edition, Annual Billing',
            Onboard_Status__c='Implemented',
            Onboard_Scheduled_For__c=datetime.now().date(),
            Onboard_Rep__c=userinfo.getuserid(),
            AccountNumber='1234567890'
        );
        Insert acc;
        
        recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
        
        recurly_v2__Recurly_Account__c recObj = new recurly_v2__Recurly_Account__c();
        recObj.recurly_v2__Code__c = '1234567890';
        recObj.recurly_v2__Account__c=acc.id;
        recObj.recurly_v2__Subdomain__c='Test Subdomain';
        recObj.recurly_v2__Subdomain_Name__c=sub.id;
        recObj.recurly_v2__Status__c='Active';
        recObj.recurly_v2__Recurly_Email__c='abc@xyz.com';
        recObj.Suspension_Override__c=false;
        recObj.Suspension_Email_Sent_60_Days__c=false;
        recObj.Suspension_Status__c='Processing Reactivation';
        insert recObj;   
        
        Test.setMock(HttpCalloutMock.class, new Batch_SuspendRecurlyInvoicePastDueMock());
        
        Test.startTest();
        Batch_ReactivateAccRecurlyInvoicePastDue shn = new Batch_ReactivateAccRecurlyInvoicePastDue();
        database.executeBatch(shn);
        test.stopTest();
        
    }
    @isTest
    public static void test_Batch_SuspendRecurlyInvoicePastDue()
    {   
        Account acc = new Account(
            name='Test',
            Business_Type__c='Single Location',
            BillingStreet='136 East 64th St., Ste. 1C',
            BillingCity='New York City',
            BillingState='New York',
            BillingCountry='United States',
            BillingPostalCode='10065',
            segment__c='Small Business',
            Customer_Segment__c='Small Business',
            Subscription_Plan__c='Enterprise Edition, Annual Billing',
            Onboard_Status__c='Implemented',
            Onboard_Scheduled_For__c=datetime.now().date(),
            Onboard_Rep__c=userinfo.getuserid(),
            AccountNumber='1234567890'
        );
        Insert acc;
        
        recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
        
        recurly_v2__Recurly_Account__c recObj = new recurly_v2__Recurly_Account__c();
        recObj.recurly_v2__Code__c = '1234567890';
        recObj.recurly_v2__Account__c=acc.id;
        recObj.recurly_v2__Subdomain__c='Test Subdomain';
        recObj.recurly_v2__Subdomain_Name__c=sub.id;
        recObj.recurly_v2__Status__c='Active';
        recObj.recurly_v2__Recurly_Email__c='abc@xyz.com';
        recObj.Suspension_Override__c=false;
        recObj.Suspension_Email_Sent_60_Days__c=false;
        
        insert recObj;   
        
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(
            recurly_v2__Created_At__c=date.today(),
            recurly_v2__InvoiceID__c='12334',
            Invoice_Past_Due__c=false,
            recurly_v2__Due_At__c=datetime.now().adddays(-50),
            recurly_v2__Account__c=acc.id,
            recurly_v2__Status__c='Past Due',
            recurly_v2__Recurly_Account__c=recObj.id
        );
        insert rInv;
        
        Test.setMock(HttpCalloutMock.class, new Batch_SuspendRecurlyInvoicePastDueMock());
        test.startTest();
        Batch_SuspendRecurlyInvoicePastDue shn = new Batch_SuspendRecurlyInvoicePastDue();        
        database.executeBatch(shn);        
        test.stopTest();
        
    }
    
    
}