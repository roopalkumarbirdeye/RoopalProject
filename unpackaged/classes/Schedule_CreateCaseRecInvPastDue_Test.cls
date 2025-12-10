@isTest
Public Class Schedule_CreateCaseRecInvPastDue_Test
{

    @testSetup
    static void setupdata(){
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        createTestUser();
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
    }
    
    public static testmethod void testmethod1()
    {
        
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Enterprise');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-10);
        update rInv;
        
        test.starttest();
        
        Schedule_CreateCaseRecurlyInvoicePastDue m1 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        test.stoptest();
        
    }
    
    
    public static testmethod void testmethod2()
    {
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Small Business');
        insert acc;
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-10);
        update rInv;
        
        test.starttest();
        
        Schedule_CreateCaseRecurlyInvoicePastDue m1 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        test.stoptest();
        
    }
    
    public static testmethod void testmethod3()
    {
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Mid Market');
        insert acc;
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-10);
        update rInv;
        
        test.starttest();
        
        Schedule_CreateCaseRecurlyInvoicePastDue m1 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        acc.segment__c='Channel';
        update acc;
        
        rInv.Invoice_Past_Due__c=false;
        update rInv;
        
        Schedule_CreateCaseRecurlyInvoicePastDue m2 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch2 = '0 46 11 ? * * ';
        String jobID2 = system.schedule('Job2', sch2, m2);
        
        test.stoptest();
        
    }
    
    public static testmethod void testmethod4()
    {
        
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Channel');
        insert acc;
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-10);
        update rInv;
        
        test.starttest();
        
        rInv.Invoice_Past_Due__c=false;
        update rInv;
        
        Schedule_CreateCaseRecurlyInvoicePastDue m4 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch4 = '0 41 10 ? * * ';
        String jobID4 = system.schedule('Job4', sch4, m4);
        
        Test.stoptest();
        
    }
    
    public static testmethod void testmethod5()
    {
        
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        Account acc = new Account(name='test',accountnumber='21132132');
        insert acc;
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-10);
        update rInv;
        
        test.starttest();
        
        rInv.Invoice_Past_Due__c=false;
        update rInv;
        
        Schedule_CreateCaseRecurlyInvoicePastDue m4 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch4 = '0 41 10 ? * * ';
        String jobID4 = system.schedule('Job4', sch4, m4);
        
        Test.stoptest();
        
    }
    

    //exceptions 
    public static testmethod void testmethod6()
    {
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        Account acc = new Account(name='test',accountnumber='21132132',segment__c='Channnel');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-10);
        update rInv;
        
        Case objCase = new Case(Type='Support',accountid=acc.id,Modules__c='Past Due',Status='Resolved',Case_Reason_dependent__c='Billing',Subject='Invoice is Past Due : '+acc.id);
        insert objCase;
        test.starttest();
        
        rInv.Invoice_Past_Due__c=false;
        update rInv;
        
        Batch_CreateCaseRecurlyInvoicePastDue testInRun= new Batch_CreateCaseRecurlyInvoicePastDue();
        testInRun.errors='Throw errors';
        Database.Executebatch(testInRun,5); 
        Test.stopTest ();
    }

    @future
    private static void createTestUser() {
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;

        User u = new User(
        isactive=true,
        Username = uniqueName + '@test' + orgId + '.org',
        Email = uniqueName + '@test' + orgId + '.org',
        LastName = 'LastName',
        FirstName = 'FirstNameTest',
        Alias = uniqueName.substring(18, 23),
        ProfileId = [select id from profile where name='System Administrator' limit 1 ].id,
        EmailEncodingKey='UTF-8',
        LanguageLocaleKey='en_US',
        LocaleSidKey='en_US',
        TimeZoneSidKey='America/Los_Angeles',
        Country = 'US',
        //Current_Assigned_Accounts__c=0,
       // Is_Available_SDR_Routing__c=true,
        //Threshold_Count_SDR__c=300,
        Title = 'Territory Manager',
        userroleid=[select id, name  from userrole  where name like '%SDR%' limit 1].id
        );

        insert u;
    }
    
    private static Account_Assignment_Group__c createAssignmentGroup() {
        Account_Assignment_Group__c ag = new Account_Assignment_Group__c(
        Name = 'Mid Market#10-24'
        );

        insert ag;
        return ag;
    }
    
    private static Account_Assignment_Groups__c createAGMember(Account_Assignment_Group__c ag, User u) {
        Account_Assignment_Groups__c  member = new Account_Assignment_Groups__c(
        Group_Name__c = ag.Id,
        User__c = u.Id,
        Active__c='True',
        Last_Assignment__c = DateTime.now()
        );

        insert member;
        return member;
    }  
    
    @isTest
    static void testStripePaymentCollectionOwner(){
        
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Enterprise');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        recurly_v2__Recurly_Transaction__c transtion = new recurly_v2__Recurly_Transaction__c();
        transtion.recurly_v2__Recurly_Invoice__c = rInv.Id;
        transtion.recurly_v2__Gateway_Name__c = 'Stripe';
        transtion.recurly_v2__Invoice_Status__c = 'past_due';
        transtion.recurly_v2__Gateway_Response_Code__c = 'duplicate_transaction';
        insert transtion;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-10);
        update rInv;
        
        test.starttest();
        
        Schedule_CreateCaseRecurlyInvoicePastDue m1 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        test.stoptest();
        
    }
    
    @isTest
    static void testStripePaymentCSMOwner(){
        
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Enterprise');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        recurly_v2__Recurly_Transaction__c transtion = new recurly_v2__Recurly_Transaction__c();
        transtion.recurly_v2__Recurly_Invoice__c = rInv.Id;
        transtion.recurly_v2__Gateway_Name__c = 'Stripe';
        transtion.recurly_v2__Invoice_Status__c = 'past_due';
        transtion.recurly_v2__Gateway_Response_Code__c = 'do_not_honor';
        insert transtion;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-1);
        update rInv;
        
        test.starttest();
        
        Schedule_CreateCaseRecurlyInvoicePastDue m1 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        test.stoptest();
        
    }
    
    @isTest
    static void testAUAccount(){
        
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        User u1 = [select id,firstname,userrole.name,userroleid,profile.name from user where UserRole.Name like '%AU-%' limit 1];
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Enterprise', OwnerId = u1.Id);
        insert acc;
        
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
    	rInv.recurly_v2__Due_At__c=datetime.now().adddays(-10);
        update rInv;
        
        test.starttest();
        
        Schedule_CreateCaseRecurlyInvoicePastDue m1 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        test.stoptest();
    }
    
    @isTest
    static void testAUAccountNoSegment(){
        
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
   //     User u1 = [select id,firstname,userrole.name,userroleid,profile.name from user where UserRole.Name like '%AU-%' limit 1];
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        
        Account acc = new Account(name='test',accountnumber='21132132');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
    	rInv.recurly_v2__Due_At__c=datetime.now().adddays(-10);
        update rInv;
        
        test.starttest();
        
        Schedule_CreateCaseRecurlyInvoicePastDue m1 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        test.stoptest();
    }
    
    @isTest
    static void testStripePaymentCSMOwnerSMB(){
        
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Small Business');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        recurly_v2__Recurly_Transaction__c transtion = new recurly_v2__Recurly_Transaction__c();
        transtion.recurly_v2__Recurly_Invoice__c = rInv.Id;
        transtion.recurly_v2__Gateway_Name__c = 'Stripe';
        transtion.recurly_v2__Invoice_Status__c = 'past_due';
        transtion.recurly_v2__Gateway_Response_Code__c = 'do_not_honor';
        insert transtion;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-1);
        update rInv;
        
        test.starttest();
        
        Schedule_CreateCaseRecurlyInvoicePastDue m1 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        test.stoptest();
        
    }
    
    @isTest
    static void testStripePaymentCollectionOwnerNoSegment(){
        
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        
        Account acc = new Account(name='test',accountnumber='21132132');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;	
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false);
        insert rAcc;
        
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        recurly_v2__Recurly_Transaction__c transtion = new recurly_v2__Recurly_Transaction__c();
        transtion.recurly_v2__Recurly_Invoice__c = rInv.Id;
        transtion.recurly_v2__Gateway_Name__c = 'Stripe';
        transtion.recurly_v2__Invoice_Status__c = 'past_due';
        transtion.recurly_v2__Gateway_Response_Code__c = 'duplicate_transaction';
        insert transtion;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-10);
        update rInv;
        
        test.starttest();
        
        Schedule_CreateCaseRecurlyInvoicePastDue m1 = new Schedule_CreateCaseRecurlyInvoicePastDue();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        test.stoptest();
        
    }
}