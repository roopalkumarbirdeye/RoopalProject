@isTest
Public Class Batch_BEConnectorEmailTrigger_Test
{
    
    @testSetup
    static void setupdata(){
        
        Id profileid=[select id from profile where name='System Administrator' limit 1 ].id;
        Id roleId =  [select id from userrole where name like '%SDR%' limit 1].id;
        test.starttest();
        createTestUser('test123.user123@test.com','test.user123@test.com',profileid,roleId,'1-9',true,null);
        test.stoptest();       
        
    }
    
    private static void createTestUser(String userName,string emailid, id profileid, id roleId,string subSegment,Boolean userActive,string mangrid) {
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
        customSetMgr.add(new Account_SDR_Manager__c(Name='Channel',Value__c=segMgr1.id));
        insert customSetMgr;
      List<sObject> ls = Test.loadData(Master_Config__c.sObjectType, 'Master_config_Zapier');
        
    }

    private static void createData(){
        User u =[select id,isactive from user where email=:'test.user123@test.com'];
        Account acc= new Account(name='test2',Type='Prospect',Account_Status__c='Active',Industry='Advertising / Media / Agency',accountnumber='21132132',Engagement_Status__c='New',Recordtypeid = '01236000000OgawAAC',ownerid=u.id,Segment__c='Channel');
        insert acc;
        
        //Create a contact
        Contact cn = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert cn;
        /*contact cn=new contact();
        cn.lastname='test';
        cn.Zapier_Email_Alert__c=True;
        cn.accountid=acc.id;
        cn.Email='test@test.com';
        insert cn;*/
        
        System.debug('Hi this is test Account Id'+acc.Id);
        CRM_Detail__c crm=new CRM_Detail__c();
        crm.Name='Zapier';
        insert crm;
        
            System.debug('Hi this is test crm'+crm);

            Integration_Detail__c intg=new Integration_Detail__c();
                intg.Account__c=acc.Id;
                intg.Authorized__c='Yes';
                intg.CRM__c=crm.Id;
                intg.Case_Creation_Resume_Date__c=NULL;
                intg.Status__c='Active';
            insert intg;
   
           Trigger_Detail__c td=new Trigger_Detail__c();
           td.Integration_Detail__c= intg.Id;
           td.Email_Send_Date__c=date.today();
           td.Trigger_Type__c='Pull';
           td.Trigger_Status__c='Active';
           td.Issue_Description__c='This is for testing';
           insert td;          
          
          findZapierAccounts fz=new findZapierAccounts();
          fz.accountId=acc.id;
          fz.getlstTD();
          findZapierAccounts fz1=new findZapierAccounts();
          fz1.accountId='dssfdsfdf';
          fz1.getlstTD();

        }

    public static testmethod void testmethod1()
      { try{
        custsettingInsertion();
        createData();
          List<Account> accList = [SELECT Id,(SELECT Id,Email FROM COntacts) FROM Account];
         new Batch_BEConnectorEmailTrigger().execute(null,accList);
        Test.startTest();
        String CRON_EXP = '0 0 0 15 3 ? *';
        String jobId = System.schedule('ScheduleApexClassTest',  CRON_EXP, new Schedule_Batch_BEConnectorEmailTrigger());
        CronTrigger ct = [SELECT Id, CronExpression, TimesTriggered, NextFireTime FROM CronTrigger WHERE id = :jobId];
        System.assertEquals(CRON_EXP, ct.CronExpression);
        System.assertEquals(0, ct.TimesTriggered);
        Test.stopTest();
          }catch(Exception e){
              
          }
      }

}