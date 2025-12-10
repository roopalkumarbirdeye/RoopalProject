@isTest
Public Class Schedule_CreateCaseSikka_Test
{
    @Testsetup
    public static void testsetup1(){
    
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        //inserting parent account
        Account accObj=new Account(Segment__c='Small Business',account_status__c='Active',Name='Parent Test Account');
        insert accObj;
        
        List<Account> lstaccObj=new List<Account>();
        /*lstaccObj.add( new Account( parentid=accObj.id,Segment__c='Small Business',account_status__c='Active',Name='Test Account',last_load_date__c=datetime.now().adddays(-9),refresh_date__c=datetime.now().adddays(-9)));
        lstaccObj.add( new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account1',last_load_date__c=datetime.now().adddays(-9),refresh_date__c=datetime.now().adddays(-9)));
        lstaccObj.add( new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account2',last_load_date__c=datetime.now().adddays(-9),refresh_date__c=datetime.now().adddays(-9)));*/
        //lstaccObj.add( new Account( parentid=accObj.id,Segment__c='Small Business',account_status__c='Active',Name='Test Account',last_load_date__c=datetime.now().adddays(-9)));
        //lstaccObj.add( new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account1',last_load_date__c=datetime.now().adddays(-9)));
        lstaccObj.add( new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account2'));
        insert lstaccObj; 
        //create one case
        
        
        
    /*    List<Contact> lstobjContact=new List<Contact>();
        for( Integer i=0;i<lstaccObj.size();i++){
        Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test'+i;
        objContact.Email = 'testuser@birdeye.com';
        objContact.Phone = '852768005'+i;
        objContact.accountid=lstaccObj.get(i).id;
        objContact.title='Implementation POC';
        lstobjContact.add(objContact);
        }
        insert lstobjContact; 
        */
        List<Contact> lstobjContact = UtilTestDataCreation.createContactForAccounts(lstaccObj);
        
        insert lstobjContact; 
        
        List<Integration_Detail__c> lstobjID= new List<Integration_Detail__c>();
        lstobjID.add(new Integration_Detail__c(Integration_type__c='3rd Party - Sikka',account__c=lstaccObj.get(0).id,Status__c='Active',lastloaddate__c=datetime.now().adddays(-9),refreshdate__c=datetime.now().adddays(-9),name='D1233'));
        //lstobjID.add(new Integration_Detail__c(Integration_type__c='3rd Party - Sikka',account__c=lstaccObj.get(1).id,Status__c='Active',lastloaddate__c=datetime.now().adddays(-9),name='D1231'));
        //lstobjID.add(new Integration_Detail__c(Integration_type__c='3rd Party - Sikka',account__c=lstaccObj.get(2).id,Status__c='Active',lastloaddate__c=datetime.now().adddays(-9),name='D1231'));
        insert lstobjID; 
        
        Case ca1 = new Case(Type='Support', Status='Resolved', Origin='Email', AccountId=lstaccObj.get(0).id, Subject='Tech Support', Integration_Detail__c=lstobjID.get(0).Id);
        
        List<Case> casList = new List<Case>();
        casList.add(ca1);
        
        insert casList;

        Date checkDt=datetime.now().dategmt().adddays(-7); 
        Date dtToday=datetime.now().dategmt(); 
    }


    public static testmethod void testmethod1()
    {                 
        test.starttest();
        
        Schedule_CreateCaseSikka m1= new Schedule_CreateCaseSikka();
        String sch1 = '0 41 10 ? * * ';
        String jobID1 = system.schedule('Job1', sch1, m1);
        
        test.stoptest();    
        
    }
    
    public static testmethod void testmethod2()
    {                
        test.starttest();
        
        Schedule_CreateCaseSikka m2 = new Schedule_CreateCaseSikka();
        String sch2 = '0 41 10 ? * * ';
        String jobID2 = system.schedule('Job2', sch2, m2);
        
        Batch_CreateCaseSikka bc = new Batch_CreateCaseSikka();
        bc.errors='test';
        database.executebatch(bc);
        
        test.stoptest();    
        
    }   
   
}