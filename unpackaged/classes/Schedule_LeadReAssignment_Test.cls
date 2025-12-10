@istest
public class Schedule_LeadReAssignment_Test
{

    static testMethod void myUnitTest() {
    
        List<Lead_Reassignment_Config__c> Lead_Reassignment_Configs = new List<Lead_Reassignment_Config__c>{
        
          /*  new Lead_Reassignment_Config__c(
                Name = 'EntFilterLogic', ConfigType__c = 'ent', FilterLogic__c = ' ent1 AND ent2 AND ent3 '
            ),
            new Lead_Reassignment_Config__c(
                Name = 'ent1', ConfigType__c = 'ent', FieldName__c = 'LeadSource', FieldValue__c = 'Web Lead', FieldOperator__c = '=', FieldType__c = 'string'
            ),
            new Lead_Reassignment_Config__c(
                Name = 'ent2', ConfigType__c = 'ent', FieldName__c = 'Business_Location__c', FieldValue__c = '100', FieldOperator__c = '=', FieldType__c = 'number'
            ),
            new Lead_Reassignment_Config__c(
                Name = 'ent3', ConfigType__c = 'ent', querytext__c = ' AnnualRevenue >= 1000 '
            ),*/
            
            new Lead_Reassignment_Config__c(
                Name = 'SMBFilterLogic', ConfigType__c = 'smb', FilterLogic__c = ' smb1 AND smb2 AND smb3 '
            ),
            new Lead_Reassignment_Config__c(
                Name = 'smb1', ConfigType__c = 'smb', FieldName__c = 'LeadSource', FieldValue__c = 'Web Lead', FieldOperator__c = '=', FieldType__c = 'string'
            ),
            new Lead_Reassignment_Config__c(
                Name = 'smb2', ConfigType__c = 'smb', FieldName__c = 'Business_Location__c', FieldValue__c = '100', FieldOperator__c = '=', FieldType__c = 'number'
            ),
            new Lead_Reassignment_Config__c(
                Name = 'smb3', ConfigType__c = 'smb', querytext__c = ' AnnualRevenue >= 1000 '
            )
            
            
        };
        
        Insert Lead_Reassignment_Configs;
        List<Master_Config__c> mconf=new List<Master_Config__c>();
        mconf.add(new Master_Config__c(Name='BusinessHours',FieldValue__c='01m36000000XcYb'));
        insert mconf;
        List<Lead_Escalations__c> ldConfig=new List<Lead_Escalations__c>();
        ldConfig.add(new Lead_Escalations__c(Name='Small Business',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Channel',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Commercial',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Enterprise',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Mid Market',Escalation_Level1__c=120,Escalation_Level2__c=240));
        insert ldConfig;
        
    /*    List<Lead_Analysis__c> lAnalysis= new List<Lead_Analysis__c>();
        lAnalysis.add(new Lead_Analysis__c( Name='Dental',Lead_Value__c=1000,Industry1__c='Dental',isValueChanged__c=true,Segment__c='Small Business') );
        lAnalysis.add(new Lead_Analysis__c( Name='Retail',Lead_Value__c=100,Industry1__c='Retail',isValueChanged__c=true,Segment__c='Small Business') );
        insert lAnalysis;  */
        
        
        Lead_Duplicate_Check_Access__c lDCA=new Lead_Duplicate_Check_Access__c();
        lDCA.SetupOwnerId=UserInfo.getUserId();
        insert lDCA;
        
        list<Copy_Lead_Attribution_Lead__c> lstclc = new List<Copy_Lead_Attribution_Lead__c>();
        Copy_Lead_Attribution_Lead__c clc = new Copy_Lead_Attribution_Lead__c(name='Enabled',enabled__c=true);
        lstclc.add(clc);
        Copy_Lead_Attribution_Lead__c clc1 = new Copy_Lead_Attribution_Lead__c(name='Lead_campaign__c',source_field__c='Lead_campaign__c');
        lstclc.add(clc1);
        
        Clone_Converted_Lead_Config__c ccc = new Clone_Converted_Lead_Config__c(name='Small Business',enabled__c=true);
        insert ccc;
        
        Lead_Clone_Config__c lcc = new Lead_Clone_Config__c(name='clone1',source_field__c='lastname',target_field__c='lastname');
        insert lcc;
        
        Lead_Clone_Config__c lcc1 = new Lead_Clone_Config__c(name='remove1',source_field__c='phone');
        insert lcc1;
        
        insert lstclc;        
        
        
        
    
        // TO DO: implement unit test
         Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
            lcount.Dental_SMB_Group_Count__c=0;
            lcount.Legal_SMB_Group_Count__c=0;
            lcount.month__c=month;
            insert lcount;
        User birdeyeAdminUser = [SELECT ID FROM User WHERE Id=:Label.Super_Admin_User_Id limit 1];
       // datetime dtasigned= datetime.now().adddays(-1);
       
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Legal' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Legal' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Legal' )
                };
                    insert SIList1;
      
        Lead leadObj = new Lead(email='test@test.com',status='New',Segment__c='Mid Market',Industry__c='Legal',Assigned_Date_Time__c=datetime.now().addhours(-5),LastName='test lead', company='test company', LeadSource='Web Lead', Business_Location__c = 100, AnnualRevenue = 10000, OwnerId=birdeyeAdminUser.Id,
                               Sub_Industry1__c=SIList1.get(0).id);
        insert leadObj;
        
        leadObj.Assigned_Date_Time__c=datetime.now().addhours(-50);
        update leadObj;
        

      System.debug('Test==='+leadObj);        
      //  BatchProcessUtil.sendErrorNotificationEmail('test', 'msg');


        Test.startTest();
          String sch = '0 1 1 * * ?'; 
          System.schedule ('Batch', sch, new Schedule_LeadReAssignment());  
  
      Test.stopTest();
    }
    
    @isTest
    static void testExecute() {
    
        List<Lead_Reassignment_Config__c> Lead_Reassignment_Configs = new List<Lead_Reassignment_Config__c>{
        
            
            new Lead_Reassignment_Config__c(
                Name = 'SMBFilterLogic', ConfigType__c = 'smb', FilterLogic__c = ' smb1 AND smb2 AND smb3 '
            ),
            new Lead_Reassignment_Config__c(
                Name = 'smb1', ConfigType__c = 'smb', FieldName__c = 'LeadSource', FieldValue__c = 'Web Lead', FieldOperator__c = '=', FieldType__c = 'string'
            ),
            new Lead_Reassignment_Config__c(
                Name = 'smb2', ConfigType__c = 'smb', FieldName__c = 'Business_Location__c', FieldValue__c = '100', FieldOperator__c = '=', FieldType__c = 'number'
            ),
            new Lead_Reassignment_Config__c(
                Name = 'smb3', ConfigType__c = 'smb', querytext__c = ' AnnualRevenue >= 1000 '
            )
            
            
        };
        
        Insert Lead_Reassignment_Configs;
        List<Master_Config__c> mconf=new List<Master_Config__c>();
        mconf.add(new Master_Config__c(Name='BusinessHours',FieldValue__c='01m36000000XcYb'));
        insert mconf;
        List<Lead_Escalations__c> ldConfig=new List<Lead_Escalations__c>();
        ldConfig.add(new Lead_Escalations__c(Name='Small Business',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Channel',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Commercial',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Enterprise',Escalation_Level1__c=120,Escalation_Level2__c=240));
        ldConfig.add(new Lead_Escalations__c(Name='Mid Market',Escalation_Level1__c=120,Escalation_Level2__c=240));
        insert ldConfig;
     
        
        Lead_Duplicate_Check_Access__c lDCA=new Lead_Duplicate_Check_Access__c();
        lDCA.SetupOwnerId=UserInfo.getUserId();
        insert lDCA;
        
        list<Copy_Lead_Attribution_Lead__c> lstclc = new List<Copy_Lead_Attribution_Lead__c>();
        Copy_Lead_Attribution_Lead__c clc = new Copy_Lead_Attribution_Lead__c(name='Enabled',enabled__c=true);
        lstclc.add(clc);
        Copy_Lead_Attribution_Lead__c clc1 = new Copy_Lead_Attribution_Lead__c(name='Lead_campaign__c',source_field__c='Lead_campaign__c');
        lstclc.add(clc1);
        
        Clone_Converted_Lead_Config__c ccc = new Clone_Converted_Lead_Config__c(name='Small Business',enabled__c=true);
        insert ccc;
        
        Lead_Clone_Config__c lcc = new Lead_Clone_Config__c(name='clone1',source_field__c='lastname',target_field__c='lastname');
        insert lcc;
        
        Lead_Clone_Config__c lcc1 = new Lead_Clone_Config__c(name='remove1',source_field__c='phone');
        insert lcc1;
        
        insert lstclc;        
        
        
        
    
        // TO DO: implement unit test
         Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
            lcount.Dental_SMB_Group_Count__c=0;
            lcount.Legal_SMB_Group_Count__c=0;
            lcount.month__c=month;
            insert lcount;
        User birdeyeAdminUser = [SELECT ID FROM User WHERE Id=:Label.Super_Admin_User_Id limit 1];
       
       
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Legal' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Legal' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Legal' )
                };
                    insert SIList1;
      
        Lead leadObj = new Lead(email='test@test.com',status='New',Segment__c='Mid Market',Industry__c='Legal',Assigned_Date_Time__c=datetime.now().addhours(-5),LastName='test lead', company='test company', LeadSource='Web Lead', Business_Location__c = 100, AnnualRevenue = 10000, OwnerId=birdeyeAdminUser.Id,
                               Sub_Industry1__c=SIList1.get(0).id);
        insert leadObj;
        
        leadObj.Assigned_Date_Time__c=datetime.now().addhours(-50);
        update leadObj;
        

        List<Lead> leads = [SELECT ID,Assigned_Date_Time__c,auto_assignment__c,ownerid, LT_Lead_URL__c,Lead_URL__c FROM Lead WHERE Assigned_Date_Time__c != null];
      System.debug('Test==='+leadObj);        
      
		Test.startTest();
            Batch_LeadReAssignment batch = new Batch_LeadReAssignment();
        	batch.execute(null, leads);
   
      	Test.stopTest();
    }
    
   
}