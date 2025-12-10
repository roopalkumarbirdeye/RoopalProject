@isTest
public class Schedule_Batch_overdueOpptyReminderTest {
    
    @testSetup
    static void setupdata(){
        
        Id profileid=[select id from profile where name='Birdeye Sales User' limit 1 ].id;
        Id roleId =  [select id from userrole where name like '%SDR%' limit 1 ].id;
        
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
            //u.Current_Assigned_Accounts__c=0;
            //u.Is_Available_SDR_Routing__c=true;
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
        
        List<Master_Config__c> masterSet=new List<Master_Config__c>();
        masterSet.add(new Master_Config__c(Name='OverdueOptyA',QueryText__c='closedate=today'));
        //masterSet.add(new Master_Config__c(Name='OverdueOptyB',QueryText__c='StageName not in ('Closed Won','Dead','Closed Lost')'));
        masterSet.add(new Master_Config__c(Name='OverdueOptyQueryFilterLogic',FilterLogic__c='OverdueOptyA order by owner.Name'));
		//masterSet.add(new Master_Config__c(Name='OpportunitiesOverduesUrl',FieldValue__c='https://birdeye--pcopy.my.salesforce.com/'));
        insert masterSet;        
    }

    private static void createAccountOpportunityData(){
        User u =[select id,isactive from user where email=:'test.user123@test.com'];
        
        Account acc= new Account(name='test2',Type='Prospect',Account_Status__c='Active',Onboard_Status__c='Pending',Onboard_Scheduled_For__c=Datetime.now().adddays(-31),accountnumber='21132132',Engagement_Status__c='New',Recordtypeid = '01236000000OgawAAC',ownerid=u.id);
        insert acc;
        
        Opportunity opp=new opportunity(Accountid=acc.id,Name='test',Type='New Business',Description_1__c='for testing',StageName='Qualify',CloseDate=Date.today(),OwnerId=u.Id);
        insert opp;
    }

    public static testmethod void testmethod1()
    {
        custsettingInsertion();
        createAccountOpportunityData();
        test.starttest();
        
        String sch = '0 0 11 ? * *';
        System.schedule ('Batch1', sch, new Schedule_Batch_overdueOpptyReminder()); 
        test.stoptest();
    }
    
}