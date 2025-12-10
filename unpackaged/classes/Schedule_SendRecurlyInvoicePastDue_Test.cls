@isTest
Public Class Schedule_SendRecurlyInvoicePastDue_Test
{
public static testmethod void testmethod1()
{

List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
insert customSet;

        List<Master_Config__c> masterSet=new List<Master_Config__c>();
        masterSet.add(new Master_Config__c(Name='PDIA',FieldName__c='recurly_v2__Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Past Due'));
        masterSet.add(new Master_Config__c(Name='PDIB',FieldName__c='recurly_v2__Recurly_Account__r.recurly_v2__Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Active'));
        masterSet.add(new Master_Config__c(Name='PDIC',QueryText__c='recurly_v2__Recurly_Account__r.recurly_v2__Recurly_Email__c!=null'));
        masterSet.add(new Master_Config__c(Name='PDID',QueryText__c='Invoice_Past_Due_Age__c>=10 AND Invoice_Past_Due_Age__c<30'));
        masterSet.add(new Master_Config__c(Name='PDIJ',QueryText__c='Invoice_Past_Due_Age__c>=10 AND Invoice_Past_Due_Age__c<30'));
        masterSet.add(new Master_Config__c(Name='PDIE',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Small Business'));
        masterSet.add(new Master_Config__c(Name='PDIF',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Commercial'));
        masterSet.add(new Master_Config__c(Name='PDIG',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Channel'));
        masterSet.add(new Master_Config__c(Name='PDIH',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Mid Market'));
        masterSet.add(new Master_Config__c(Name='PDII',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Enterprise'));
        masterSet.add(new Master_Config__c(Name='PDIK',FieldName__c='recurly_v2__Recurly_Account__r.Past_Due_Email_Sent_10Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PDIL',FieldName__c='recurly_v2__Recurly_Account__r.Past_Due_Email_Sent_30Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PDIM',FieldName__c='recurly_v2__Recurly_Account__r.Recurly_Past_Due_45_Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PDIN',FieldName__c='recurly_v2__Recurly_Account__r.Suspension_Email_Sent_60_Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PDIQueryFilterLogic',FilterLogic__c='PDIA AND PDIB AND PDIC AND PDIK AND PDIL AND PDIM AND PDIN AND ((PDID AND PDIE) OR ((PDIF OR PDIG OR PDIH OR PDII) AND PDIJ))'));
        insert masterSet;        

Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Enterprise');
insert acc;
recurly_v2__Subdomain_Names__c rcc=new recurly_v2__Subdomain_Names__c(Name='Test',recurly_v2__Description__c='TEst');
insert rcc;
recurly_v2.PostInstallScript.scheduleSync();
recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=rcc.id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false,Past_Due_Email_Sent_10Days__c=false,Past_Due_Email_Sent_30Days__c=false,Suspension_Email_Sent_60_Days__c=false);
insert rAcc;

recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Created_At__c=date.today(),recurly_v2__Due_At__c=datetime.now().adddays(-21),recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
insert rInv;

//rInv.Invoice_Past_Due__c=True;
//update rInv;

//rInv.recurly_v2__Due_At__c=datetime.now().adddays(-21);
//update rInv;

system.debug(rInv);


test.starttest();

Schedule_SendRecurlyInvoicePastDue m = new Schedule_SendRecurlyInvoicePastDue();
String sch = '0 41 10 ? * * ';
String jobID = system.schedule('Job', sch, m);

test.stoptest();
}

public static testmethod void testmethod2()
{
List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
insert customSet;


        List<Master_Config__c> masterSet=new List<Master_Config__c>();
        masterSet.add(new Master_Config__c(Name='PD2A',FieldName__c='recurly_v2__Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Past Due'));
        masterSet.add(new Master_Config__c(Name='PD2B',FieldName__c='recurly_v2__Recurly_Account__r.recurly_v2__Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Active'));
        masterSet.add(new Master_Config__c(Name='PD2C',QueryText__c='recurly_v2__Recurly_Account__r.recurly_v2__Recurly_Email__c!=null'));
        masterSet.add(new Master_Config__c(Name='PD2D',QueryText__c='Invoice_Past_Due_Age__c>=30 AND Invoice_Past_Due_Age__c<45'));
        masterSet.add(new Master_Config__c(Name='PD2J',QueryText__c='Invoice_Past_Due_Age__c>=30 AND Invoice_Past_Due_Age__c<45'));
        masterSet.add(new Master_Config__c(Name='PD2E',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Small Business'));
        masterSet.add(new Master_Config__c(Name='PD2F',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Commercial'));
        masterSet.add(new Master_Config__c(Name='PD2G',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Channel'));
        masterSet.add(new Master_Config__c(Name='PD2H',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Mid Market'));
        masterSet.add(new Master_Config__c(Name='PD2I',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Enterprise'));
        masterSet.add(new Master_Config__c(Name='PD2K',FieldName__c='recurly_v2__Recurly_Account__r.Past_Due_Email_Sent_10Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD2L',FieldName__c='recurly_v2__Recurly_Account__r.Past_Due_Email_Sent_30Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD2M',FieldName__c='recurly_v2__Recurly_Account__r.Recurly_Past_Due_45_Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD2N',FieldName__c='recurly_v2__Recurly_Account__r.Suspension_Email_Sent_60_Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD2QueryFilterLogic',FilterLogic__c='PD2A AND PD2B AND PD2C AND PD2K AND PD2L AND PD2M AND PD2N AND ((PD2D AND PD2E) OR ((PD2F OR PD2G OR PD2H OR PD2I) AND PD2J))'));
        insert masterSet;

Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Enterprise');
insert acc;
recurly_v2__Subdomain_Names__c rcc=new recurly_v2__Subdomain_Names__c(Name='Test',recurly_v2__Description__c='TEst');
insert rcc;
recurly_v2.PostInstallScript.scheduleSync();
recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=rcc.id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
insert rAcc;

recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Created_At__c=date.today(),recurly_v2__Due_At__c=datetime.now().adddays(-31),recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
insert rInv;

//rInv.Invoice_Past_Due__c=True;
//update rInv;

//rInv.recurly_v2__Due_At__c=datetime.now().adddays(-21);
//update rInv;

system.debug(rInv);


test.starttest();

//rInv.recurly_v2__Due_At__c=datetime.now().adddays(-31);
//update rInv;

Schedule_SendRecurlyInvPastDue_30days m1 = new Schedule_SendRecurlyInvPastDue_30days();
String sch1 = '0 41 10 ? * * ';
String jobID1 = system.schedule('Job1', sch1, m1);

test.stoptest();

}

public static testmethod void testmethod3()
{
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;

       List<Master_Config__c> masterSet=new List<Master_Config__c>();
        masterSet.add(new Master_Config__c(Name='PD3A',FieldName__c='recurly_v2__Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Past Due'));
        masterSet.add(new Master_Config__c(Name='PD3B',FieldName__c='recurly_v2__Recurly_Account__r.recurly_v2__Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Active'));
        masterSet.add(new Master_Config__c(Name='PD3C',QueryText__c='recurly_v2__Recurly_Account__r.recurly_v2__Recurly_Email__c!=null'));
        masterSet.add(new Master_Config__c(Name='PD3D',QueryText__c='Invoice_Past_Due_Age__c>=45 AND Invoice_Past_Due_Age__c<60'));
        masterSet.add(new Master_Config__c(Name='PD3J',QueryText__c='Invoice_Past_Due_Age__c>=45 AND Invoice_Past_Due_Age__c<60'));
        masterSet.add(new Master_Config__c(Name='PD3E',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Small Business'));
        masterSet.add(new Master_Config__c(Name='PD3F',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Commercial'));
        masterSet.add(new Master_Config__c(Name='PD3G',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Channel'));
        masterSet.add(new Master_Config__c(Name='PD3H',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Mid Market'));
        masterSet.add(new Master_Config__c(Name='PD3I',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Enterprise'));
        masterSet.add(new Master_Config__c(Name='PD3K',FieldName__c='recurly_v2__Recurly_Account__r.Past_Due_Email_Sent_10Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD3L',FieldName__c='recurly_v2__Recurly_Account__r.Past_Due_Email_Sent_30Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD3M',FieldName__c='recurly_v2__Recurly_Account__r.Recurly_Past_Due_45_Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD3N',FieldName__c='recurly_v2__Recurly_Account__r.Suspension_Email_Sent_60_Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PD3QueryFilterLogic',FilterLogic__c='PD3A AND PD3B AND PD3C AND PD3K AND PD3L AND PD3M AND PD3N AND ((PD3D AND PD3E) OR ((PD3F OR PD3G OR PD3H OR PD3I) AND PD3J))'));
        insert masterSet;

Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Enterprise');
insert acc;
recurly_v2__Subdomain_Names__c rcc=new recurly_v2__Subdomain_Names__c(Name='Test',recurly_v2__Description__c='TEst');
insert rcc;
recurly_v2.PostInstallScript.scheduleSync();
recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=rcc.id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
insert rAcc;

recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Created_At__c=date.today(),recurly_v2__Due_At__c=datetime.now().adddays(-46),recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
insert rInv;

//rInv.Invoice_Past_Due__c=True;
//update rInv;

//rInv.recurly_v2__Due_At__c=datetime.now().adddays(-21);
//update rInv;

system.debug(rInv);


test.starttest();

//rInv.recurly_v2__Due_At__c=datetime.now().adddays(-46);
//update rInv;

Schedule_SendRecurlyInvPastDue_45days m2 = new Schedule_SendRecurlyInvPastDue_45days();
String sch2 = '0 41 10 ? * * ';
String jobID2 = system.schedule('Job2', sch2, m2);
test.stoptest();

}

}