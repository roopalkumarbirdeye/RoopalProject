@isTest
Public Class Schedule_SuspendRecurlyInvPastDue_Test
{
    public static testmethod void testmethod1()
    {
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Master_Config__c> masterSet=new List<Master_Config__c>();
        masterSet.add(new Master_Config__c(Name='PD4A',FieldName__c='recurly_v2__Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Past Due'));
        masterSet.add(new Master_Config__c(Name='PD4B',FieldName__c='recurly_v2__Recurly_Account__r.recurly_v2__Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Active'));
        masterSet.add(new Master_Config__c(Name='PD4C',QueryText__c='recurly_v2__Recurly_Account__r.recurly_v2__Recurly_Email__c!=null'));
        masterSet.add(new Master_Config__c(Name='PD4D',QueryText__c='Invoice_Past_Due_Age__c>=60 AND Invoice_Past_Due_Age__c<75'));
        masterSet.add(new Master_Config__c(Name='PD4J',QueryText__c='Invoice_Past_Due_Age__c>=60 AND Invoice_Past_Due_Age__c<75'));
        masterSet.add(new Master_Config__c(Name='PD4E',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Small Business'));
        masterSet.add(new Master_Config__c(Name='PD4F',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Commercial'));
        masterSet.add(new Master_Config__c(Name='PD4G',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Channel'));
        masterSet.add(new Master_Config__c(Name='PD4H',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Mid Market'));
        masterSet.add(new Master_Config__c(Name='PD4I',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Enterprise'));
        masterSet.add(new Master_Config__c(Name='PD4K',FieldName__c='recurly_v2__Recurly_Account__r.Past_Due_Email_Sent_10Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD4L',FieldName__c='recurly_v2__Recurly_Account__r.Past_Due_Email_Sent_30Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD4M',FieldName__c='recurly_v2__Recurly_Account__r.Recurly_Past_Due_45_Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD4N',FieldName__c='recurly_v2__Recurly_Account__r.Suspension_Email_Sent_60_Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD4QueryFilterLogic',FilterLogic__c='PD4A AND PD4B AND PD4C AND PD4K AND PD4L AND PD4M AND PD4N AND ((PD4D AND PD4E) OR ((PD4F OR PD4G OR PD4H OR PD4I) AND PD4J))'));
        insert masterSet;
           
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Channel');
        insert acc;
        recurly_v2__Subdomain_Names__c rsbdomain=new recurly_v2__Subdomain_Names__c();
        rsbdomain.Name='test';
        insert rsbdomain;
        Customer_Segment__c cs=new Customer_Segment__c(Name='Channel');
        insert cs;

        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=rsbdomain.Id,recurly_v2__Code__c='2342',recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',Suspension_Override__c=false,recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;

        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Due_At__c=datetime.now().adddays(-61),recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;

        //rInv.Invoice_Past_Due__c=True;
      //  update rInv;

       // rInv.recurly_v2__Due_At__c=datetime.now().adddays(-61);
      //  update rInv;

        Suspend_Account_API__c sa = new Suspend_Account_API__c(name='Suspend Account',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Suspend_API__c='http://api.demo10.birdeye.com:8080/resources/v1/business/<AccountNum>/<Action>/users',time_out__c=4);
        insert sa;

        test.starttest();
        Test.setMock(HttpCalloutMock.class, new RecurlyAccountMockHttpResponseGen());
        Schedule_SuspendRecurlyInvoicePastDue m = new Schedule_SuspendRecurlyInvoicePastDue();
        String sch = '0 41 10 ? * * ';
        String jobID = system.schedule('Dashboard Job', sch, m);
        test.stoptest();


    }

}