@isTest
Public Class CreateCaseRecurlyInvoicePastDue_Test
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
    
    Account acc = new Account(name='test',accountnumber='21132132',segment__c='Enterprise',Customer_Segment__c='Small Business');
    insert acc;
    recurly_v2__Subdomain_Names__c subd=new recurly_v2__Subdomain_Names__c();
    insert subd;
    
    recurly_v2.PostInstallScript.scheduleSync();
    recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subd.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
    insert rAcc;
    
    recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Created_At__c=date.today(),recurly_v2__InvoiceID__c='12334',Invoice_Past_Due__c=false,recurly_v2__Due_At__c=datetime.now().adddays(-10),recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
    insert rInv;
    
    system.debug(rInv);
    
    
    test.starttest();
    
    Schedule_CreateCaseRecurlyInvoicePastDue m = new Schedule_CreateCaseRecurlyInvoicePastDue();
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
    
    Account acc = new Account(name='test',accountnumber='21132132',segment__c='Enterprise');
    insert acc;
    recurly_v2__Subdomain_Names__c subd=new recurly_v2__Subdomain_Names__c();
    insert subd;
    
    recurly_v2.PostInstallScript.scheduleSync();
    recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subd.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
    insert rAcc;
    
    recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Created_At__c=date.today(),recurly_v2__InvoiceID__c='12334',Invoice_Past_Due__c=false,recurly_v2__Due_At__c=datetime.now().adddays(-10),recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
    insert rInv;
    
    system.debug(rInv);
    
    
    test.starttest();
    
    Schedule_CreateCaseRecurlyInvoicePastDue m = new Schedule_CreateCaseRecurlyInvoicePastDue();
    String sch = '0 41 10 ? * * ';
    String jobID = system.schedule('Job', sch, m);
    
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
    
    Account acc = new Account(name='test',accountnumber='21132132',segment__c='Enterprise',Customer_Segment__c='Channel');
    insert acc;
    recurly_v2__Subdomain_Names__c subd=new recurly_v2__Subdomain_Names__c();
    insert subd;
    
    recurly_v2.PostInstallScript.scheduleSync();
    recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subd.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
    insert rAcc;
    
    recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Created_At__c=date.today(),recurly_v2__InvoiceID__c='12334',Invoice_Past_Due__c=false,recurly_v2__Due_At__c=datetime.now().adddays(-10),recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
    insert rInv;
    
    system.debug(rInv);
    
    
    test.starttest();
    
    Schedule_CreateCaseRecurlyInvoicePastDue m = new Schedule_CreateCaseRecurlyInvoicePastDue();
    String sch = '0 41 10 ? * * ';
    String jobID = system.schedule('Job', sch, m);
    
    test.stoptest();
}


public static testmethod void testmethod4()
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
        
        Account acc = new Account(name='test',accountnumber='21132132',segment__c='Enterprise',Customer_Segment__c='Channel');
        insert acc;
        Case c = new Case();
        c.type='Support';
        c.Case_Reason_dependent__c='Billing';
        c.modules__c='Aggregation';
        c.subject='Case Created #';
        c.Modules__c='Past Due';       
        c.accountid=acc.id; 
        c.origin='Email';
        c.status = 'Resolved';
        insert c;
        recurly_v2__Subdomain_Names__c subd=new recurly_v2__Subdomain_Names__c();
        insert subd;
        
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subd.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__Created_At__c=date.today(),recurly_v2__InvoiceID__c='12334',Invoice_Past_Due__c=false,recurly_v2__Due_At__c=datetime.now().adddays(-10),recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        system.debug(rInv);
        
        
        test.starttest();
        
        Schedule_CreateCaseRecurlyInvoicePastDue m = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch = '0 41 10 ? * * ';
        String jobID = system.schedule('Job', sch, m);
        
        test.stoptest();
}
}