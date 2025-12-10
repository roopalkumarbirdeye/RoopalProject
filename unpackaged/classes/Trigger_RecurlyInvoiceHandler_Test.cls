@isTest
Public Class Trigger_RecurlyInvoiceHandler_Test
{  
   @testsetup
    public static void testsetupmethod()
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
       

    Profile profileId = [SELECT Id FROM Profile WHERE Name = 'Birdeye Read Only' LIMIT 1];
        
    
    User usr = new User(LastName = 'TEST',
                           FirstName='Fail',
                           Alias = 'ftest',
                           Email = 'f.test@asdf.com',
                           Username = 'f.test@asdf.com',
                           ProfileId = profileId.id,
                           TimeZoneSidKey = 'GMT',
                           LanguageLocaleKey = 'en_US',
                           EmailEncodingKey = 'UTF-8',
                           LocaleSidKey = 'en_US'
                           );
    insert usr;
    }
    
    public static testmethod void testmethod1()
    {
        
        Account acc = new Account(name='test',accountnumber='21132132',segment__c='Enterprise', last_billed_on__c=  Date.newInstance(2022, 02, 02));
        insert acc;
        recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
        
       // recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id);
       // Insert rAcc;
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due');
        insert rInv;
        
        rInv.Invoice_Past_Due__c=True;
        update rInv;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-61);
        update rInv;
        
        rInv.recurly_v2__Status__c='Paid';
        update rInv;
    }
   
    //test Method for closeRelatedCase 
    public static testmethod void testmethod12()
    {
        
        Account acc = new Account(name='test',accountnumber='21132132',segment__c='Enterprise');
        insert acc;
        recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
        //recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=true,recurly_v2__Subdomain__c='Test Subdomain',recurly_v2__Subdomain_Name__c=sub.id);
        //insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due');
        insert rInv;
        Case caseToInsert = new case(Type='Support',Case_Reason_dependent__c='Billing',Modules__c='Past Due',accountid=acc.id,Status='New',subject='Test case Past Dues');
        insert caseToInsert ;
        rInv.Invoice_Past_Due__c=True;
        update rInv;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-61);
        update rInv;
        
        rInv.recurly_v2__Status__c='Paid';
        update rInv;
    } 
    
    @isTest
     static void testCloseRelatedCase(){
        
        Account acc = new Account(name='test',accountnumber='21132132',segment__c='Enterprise', last_billed_on__c=  Date.newInstance(2022, 02, 02));
        insert acc;
        
        Case c = new case();
        c.Subject = 'Test';
        c.Origin = 'Phone';
        c.Status = 'New';
        c.AccountId = acc.Id;
        c.Case_Reason_dependent__c = 'Billing';
        c.Type = 'Support';
        c.Modules__c = 'Past Due';
        insert c;
        recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
        
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id, recurly_v2__Subdomain_Name__c = sub.Id);
        Insert rAcc;
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due', recurly_v2__Recurly_Account__c = rAcc.Id);
        insert rInv;
        
        rInv.Invoice_Past_Due__c=True;
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-61);
        rInv.recurly_v2__Status__c='Paid';
        
        update rInv;
    }

    
    
}