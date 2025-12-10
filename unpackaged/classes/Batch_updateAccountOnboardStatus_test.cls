@isTest
Public Class Batch_updateAccountOnboardStatus_test
{
    
    @testSetup
    static void setupdata(){
        
        Id profileid=[select id from profile where name='System Administrator' limit 1 ].id;
        Id roleId =  [select id from userrole where name like '%Channel%' limit 1 ].id;
        
        test.starttest();
        createTestUser('test123.user123@test.com','test.user123@test.com',profileid,roleId,true,null);
        test.stoptest();        
        
    }
    
    private static void createTestUser(String userName,string emailid, id profileid, id roleId,Boolean userActive,string mangrid) {
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;
        User u;

        
        if(userActive && (mangrid==null || mangrid!=null)){
            u = new User();
            u.isactive=True;
            u.Username = uniqueName + '@test' + orgId + '.org';
            u.Email = emailid;
            u.LastName = 'LastName';
            u.FirstName = 'FirstNameTest';
            u.Alias = uniqueName.substring(18, 23);
            u.ProfileId = profileid;
            u.EmailEncodingKey='UTF-8';
            u.LanguageLocaleKey='en_US';
            u.LocaleSidKey='en_US';
            u.TimeZoneSidKey='America/Los_Angeles';
            u.Country = 'US';
           // u.Current_Assigned_Accounts__c=0;
           // u.Is_Available_SDR_Routing__c=true;
            //u.Threshold_Count_SDR__c=300;
            u.Title = 'Territory Manager';
            
            if(mangrid!=null){
                u.managerid=mangrid;
            }
            u.userroleid=roleId;

        }
        insert u;
    }

    
    
    
    
    public static testmethod void custsettingInsertion()
    {
        User segMgr1= [Select id,name FROM USER WHERE email='test.user123@test.com' LIMIT 1];
        
        
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Account_SDR_Manager__c> customSetMgr=new List<Account_SDR_Manager__c>();
        customSetMgr.add(new Account_SDR_Manager__c(Name='1-9',Value__c=segMgr1.id));
        insert customSetMgr;
        
         List<Execution_Batch_Size__c> custombatch=new List<Execution_Batch_Size__c>();
        custombatch.add(new Execution_Batch_Size__c(Name='Onboard Status',Batch_Size__c=200));
        insert custombatch;
        
        List<Master_Config__c> masterSet=new List<Master_Config__c>();
        masterSet.add(new Master_Config__c(Name='AccOnbDataA',FieldName__c='Onboard_Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Pending'));
        masterSet.add(new Master_Config__c(Name='AccOnbDataB',FieldName__c='Account_Status__c',FieldType__c='string',FieldOperator__c='=',FieldValue__c='Active'));
        masterSet.add(new Master_Config__c(Name='AccOnbDataC',QueryText__c='Onboard_Rescheduled_For__c<=:fourteenDays'));
        masterSet.add(new Master_Config__c(Name='AccOnbDataD',QueryText__c='Onboard_Scheduled_For__c<=:fourteenDays'));
        masterSet.add(new Master_Config__c(Name='AccOnbDataQueryFilterLogic',FilterLogic__c='AccOnbDataA AND AccOnbDataB AND (AccOnbDataC OR AccOnbDataD)'));
        insert masterSet;        
    }

    private static void createAccountData(){
        User u =[select id,isactive from user where email=:'test.user123@test.com'];
        
        Account acc9= new Account(name='test2',Type='Prospect',Account_Status__c='Active',Onboard_Status__c='Pending',Onboard_Scheduled_For__c=Datetime.now().adddays(-31),accountnumber='21132132',Engagement_Status__c='New',Recordtypeid = '01236000000OgawAAC',ownerid=u.id);
        insert acc9;
    }

    public static testmethod void testmethod1()
    {
        custsettingInsertion();
        createAccountData();
        test.starttest();
        
        String sch = '0 1 1 * * ?';
        System.schedule ('Batch1', sch, new Schedule_BatchupdateAccountOnboardStatus() ); 
        test.stoptest();
    }

}