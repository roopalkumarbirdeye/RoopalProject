@isTest
Public Class Schedule_ReactAccRecurlyInvPastDue_Test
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

Account acc = new Account(name='test',accountnumber='21132132',segment__c='Enterprise');
insert acc;
recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
recurly_v2.PostInstallScript.scheduleSync();
recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Code__c='2342',recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false,suspension_status__c='Processing Reactivation');
insert rAcc;

recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
insert rInv;

rInv.Invoice_Past_Due__c=True;
update rInv;

rInv.recurly_v2__Due_At__c=datetime.now().adddays(-61);
update rInv;

Suspend_Account_API__c sa = new Suspend_Account_API__c(name='Suspend Account',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Suspend_API__c='http://api.demo10.birdeye.com:8080/resources/v1/business/<AccountNum>/<Action>/users',time_out__c=4);
insert sa;

test.starttest();
Test.setMock(HttpCalloutMock.class, new RecurlyAccountMockHttpResponseGen());
Schedule_ReactivateAccRecurlyInvPastDue m = new Schedule_ReactivateAccRecurlyInvPastDue();
String sch = '0 41 10 ? * * ';
String jobID = system.schedule('Dashboard Job', sch, m);
test.stoptest();


}

}