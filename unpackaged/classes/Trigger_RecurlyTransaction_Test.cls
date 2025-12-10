@isTest
public class Trigger_RecurlyTransaction_Test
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

    recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
    recurly_v2.PostInstallScript.scheduleSync();
recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=true, 
                                                                        recurly_v2__Subdomain_Name__c = sub.id);
insert rAcc;

recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Due__c=100,recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
insert rInv;

recurly_v2__Recurly_Transaction__c   rT = new recurly_v2__Recurly_Transaction__c(recurly_v2__Collected_At__c=date.today(),recurly_v2__Account__c=acc.id,recurly_v2__Amount__c=100,recurly_v2__Recurly_Account_ID__c=rACC.id,recurly_v2__Status__c='Success');
insert rT;

update rT;

}

}