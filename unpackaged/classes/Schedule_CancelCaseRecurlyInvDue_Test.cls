@isTest
Public Class Schedule_CancelCaseRecurlyInvDue_Test
{

    @testSetup
    static void setupdata(){    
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
        
        List<Master_Config__c> masterSet=new List<Master_Config__c>();
        masterSet.add(new Master_Config__c(Name='PDCCA',FieldName__c='recurly_v2__Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Past Due'));
        masterSet.add(new Master_Config__c(Name='PDCCB',FieldName__c='recurly_v2__Recurly_Account__r.recurly_v2__Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Active'));
        masterSet.add(new Master_Config__c(Name='PDCCC',QueryText__c='recurly_v2__Recurly_Account__r.recurly_v2__Recurly_Email__c!=null'));
        masterSet.add(new Master_Config__c(Name='PDCCD',FieldName__c='recurly_v2__Recurly_Account__r.Suspension_Override__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PDCCE',FieldName__c='recurly_v2__Recurly_Account__r.Cancellation_Case_Created_90_Days__c',FieldType__c='boolean',FieldOperator__c='=',FieldValue__c='False'));
        masterSet.add(new Master_Config__c(Name='PDCCF',QueryText__c='Invoice_Past_Due_Age__c >=60 AND Invoice_Past_Due_Age__c <75'));
        masterSet.add(new Master_Config__c(Name='PDCCG',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Small Business'));
        masterSet.add(new Master_Config__c(Name='PDCCH',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Commercial'));
        masterSet.add(new Master_Config__c(Name='PDCCI',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Channel'));
        masterSet.add(new Master_Config__c(Name='PDCCJ',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Mid Market'));
        masterSet.add(new Master_Config__c(Name='PDCCK',FieldName__c='recurly_v2__Account__r.Customer_Segment__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Enterprise'));
        masterSet.add(new Master_Config__c(Name='PDCCL',QueryText__c='Invoice_Past_Due_Age__c>=75'));
        masterSet.add(new Master_Config__c(Name='PDCCQueryFilterLogic',FilterLogic__c='PDCCA AND PDCCB AND PDCCC AND PDCCD AND PDCCE AND ((PDCCF AND PDCCG) OR ((PDCCH OR PDCCI OR PDCCJ OR PDCCK) AND PDCCL))'));
        insert masterSet;        
    }
    
    public static testmethod void testmethod1()
    {
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Enterprise');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subdomain=new recurly_v2__Subdomain_Names__c(Name='bazarify');
        insert subdomain;
		recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Code__c='2342',recurly_v2__Subdomain_Name__c=subdomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false,suspension_status__c='Processing Reactivation');
        insert rAcc;

        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;

        rInv.Invoice_Past_Due__c=True;
        update rInv;

        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-90);
        update rInv;

        Suspend_Account_API__c sa = new Suspend_Account_API__c(name='Suspend Account',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Suspend_API__c='http://api.demo10.birdeye.com:8080/resources/v1/business/<AccountNum>/<Action>/users',time_out__c=4);
        insert sa;

        test.starttest();
        Schedule_CancellationCaseRecurlyInvDue m = new Schedule_CancellationCaseRecurlyInvDue();
        String sch = '0 41 10 ? * * ';
        String jobID = system.schedule('Dashboard Job', sch, m);
        test.stoptest();

    }


    public static testmethod void testmethod2()
    {
        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Channel');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subdomain=new recurly_v2__Subdomain_Names__c(Name='bazarify');
        insert subdomain;
		recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Code__c='2342',recurly_v2__Subdomain_Name__c=subdomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false,suspension_status__c='Processing Reactivation');
        insert rAcc;

        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;

        rInv.Invoice_Past_Due__c=True;
        update rInv;

        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-90);
        update rInv;

        Suspend_Account_API__c sa = new Suspend_Account_API__c(name='Suspend Account',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Suspend_API__c='http://api.demo10.birdeye.com:8080/resources/v1/business/<AccountNum>/<Action>/users',time_out__c=4);
        insert sa;

        test.starttest();
        Schedule_CancellationCaseRecurlyInvDue m = new Schedule_CancellationCaseRecurlyInvDue();
        String sch = '0 41 10 ? * * ';
        String jobID = system.schedule('Dashboard Job', sch, m);
        test.stoptest();

    }

    public static testmethod void testmethod3()
    {

        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        Account acc = new Account(name='test',accountnumber='21132132');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subdomain=new recurly_v2__Subdomain_Names__c(Name='bazarify');
        insert subdomain;
        recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Code__c='2342',recurly_v2__Subdomain_Name__c=subdomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false,suspension_status__c='Processing Reactivation');
        insert rAcc;

        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;

        rInv.Invoice_Past_Due__c=True;
        update rInv;

        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-90);
        update rInv;

        Suspend_Account_API__c sa = new Suspend_Account_API__c(name='Suspend Account',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Suspend_API__c='http://api.demo10.birdeye.com:8080/resources/v1/business/<AccountNum>/<Action>/users',time_out__c=4);
        insert sa;

        test.starttest();
        Schedule_CancellationCaseRecurlyInvDue m = new Schedule_CancellationCaseRecurlyInvDue();
        String sch = '0 41 10 ? * * ';
        String jobID = system.schedule('Dashboard Job', sch, m);
        test.stoptest();

    }


    public static testmethod void testmethod4()
    {

        User u = [select id,firstname,userrole.name,userroleid,profile.name from user where firstname like '%FirstNameTest%' limit 1];
        
        Account_Assignment_Group__c  ag = createAssignmentGroup();
        Account_Assignment_Groups__c member = createAGMember(ag, u);
        
        Account acc = new Account(name='test',accountnumber='21132132',Customer_Segment__c='Small Business');
        insert acc;
        
        recurly_v2__Subdomain_Names__c subdomain=new recurly_v2__Subdomain_Names__c(Name='bazarify');
        insert subdomain;
		recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Code__c='2342',recurly_v2__Subdomain_Name__c=subdomain.Id,recurly_v2__Recurly_Email__c='test@birdeye.com',recurly_v2__Status__c='Active',recurly_v2__Account__c=acc.id,Recurly_Past_Due_45_Days__c=false,suspension_status__c='Processing Reactivation');
        insert rAcc;

        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;

        rInv.Invoice_Past_Due__c=True;
        update rInv;

        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-90);
        update rInv;

        Suspend_Account_API__c sa = new Suspend_Account_API__c(name='Suspend Account',BirdEye_API_Key__c='uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',Suspend_API__c='http://api.demo10.birdeye.com:8080/resources/v1/business/<AccountNum>/<Action>/users',time_out__c=4);
        insert sa;

        test.starttest();
        Schedule_CancellationCaseRecurlyInvDue m = new Schedule_CancellationCaseRecurlyInvDue();
        String sch = '0 41 10 ? * * ';
        String jobID = system.schedule('Dashboard Job', sch, m);

        Batch_CancellationCaseRecurlyInvoiceDue   bc = new Batch_CancellationCaseRecurlyInvoiceDue();
        bc.errors='test';
        database.executebatch(bc,200);

        test.stoptest();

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
        //Is_Available_SDR_Routing__c=true,
        //Threshold_Count_SDR__c=300,
        Title = 'Territory Manager',
        userroleid=[select id from userrole where name like '%Business%' limit 1 ].id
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

}