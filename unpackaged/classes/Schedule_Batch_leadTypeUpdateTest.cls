@isTest
private class Schedule_Batch_leadTypeUpdateTest
{
    @testSetup
    static void setupdata()
    {
        
        /*List<Subcategory_Configuration__c> scList = new List<Subcategory_Configuration__c>();
        Subcategory_Configuration__c sc = new Subcategory_Configuration__c( Name = 'sc1' , Active__c = true,  Process_Open_Opportunity__c = true );
        scList.add(sc);
        insert scList;
        
        List<Copy_Lead_Attribution_Lead__c> lstConfig= new List<Copy_Lead_Attribution_Lead__c> ();
        lstConfig.add(new Copy_Lead_Attribution_Lead__c(Name='Enabled',enabled__c=True));
        //lstConfig.add(new Copy_Lead_Attribution_Lead__c(Name='LT_Lead_Campaign__c',source_field__c='Lead_Campaign__c'));
        insert lstConfig;
        
        List<sObject> ls = Test.loadData(Lead_Type_Update__c.sObjectType, 'Test_Configuration_Lead_Type');*/

        List<Lead_Type_Update__c> customSet1 = new List<Lead_Type_Update__c>();
        //Small Business Configuration --
        customSet1.add(new Lead_Type_Update__c(Name='LeadSBA',QueryText__c='Assigned_Date_Time__c <:thirtyDaysFromToday'));
        customSet1.add(new Lead_Type_Update__c(Name='LeadSBB',FieldName__c='isconverted',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='FALSE'));
        customSet1.add(new Lead_Type_Update__c(Name='LeadSBC',FieldName__c='status',FieldOperator__c='=',FieldType__c='String',FieldValue__c='New'));
		customSet1.add(new Lead_Type_Update__c(Name='LeadSBD',FieldName__c='status',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Working'));
		customSet1.add(new Lead_Type_Update__c(Name='LeadSBE',FieldName__c='Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Small Business'));
		customSet1.add(new Lead_Type_Update__c(Name='LeadSBF',QueryText__c='MQL_DateTime__c != null'));
        customSet1.add(new Lead_Type_Update__c(Name='LeadSBQueryFilterLogic',FilterLogic__c='LeadSBA AND LeadSBB AND (LeadSBC OR LeadSBD) AND LeadSBE AND LeadSBF'));
        
		customSet1.add(new Lead_Type_Update__c(Name='TaskSBA',QueryText__c='ActivityDate>=:sevenDaysFromToday'));
		customSet1.add(new Lead_Type_Update__c(Name='TaskSBB',QueryText__c='ORDER BY ActivityDate DESC  LIMIT 1'));
        customSet1.add(new Lead_Type_Update__c(Name='TaskSBC',QueryText__c='ActivityDate!=null'));
		customSet1.add(new Lead_Type_Update__c(Name='TaskSBSubQueryFilterLogic',FilterLogic__c='(TaskSBA AND TaskSBC) TaskSBB'));
		
		//Mid-Market Configuration --
		
        customSet1.add(new Lead_Type_Update__c(Name='LeadMMA',QueryText__c='Assigned_Date_Time__c <:fourtyFiveDaysFromToday'));
        customSet1.add(new Lead_Type_Update__c(Name='LeadMMB',FieldName__c='isconverted',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='FALSE'));
        customSet1.add(new Lead_Type_Update__c(Name='LeadMMC',FieldName__c='status',FieldOperator__c='=',FieldType__c='String',FieldValue__c='New'));
		customSet1.add(new Lead_Type_Update__c(Name='LeadMMD',FieldName__c='status',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Working'));
		customSet1.add(new Lead_Type_Update__c(Name='LeadMME',FieldName__c='Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Mid Market'));
        customSet1.add(new Lead_Type_Update__c(Name='LeadMMF',QueryText__c='MQL_DateTime__c != null'));
		customSet1.add(new Lead_Type_Update__c(Name='LeadMMQueryFilterLogic',FilterLogic__c='LeadMMA AND LeadMMB AND (LeadMMC OR LeadMMD) AND LeadMME AND LeadMMF'));
		
		customSet1.add(new Lead_Type_Update__c(Name='TaskMMA',QueryText__c='ActivityDate>=:thirtyDaysFromToday'));
		customSet1.add(new Lead_Type_Update__c(Name='TaskMMB',QueryText__c='ORDER BY ActivityDate DESC  LIMIT 1'));
        customSet1.add(new Lead_Type_Update__c(Name='TaskMMC',QueryText__c='ActivityDate!=null'));
		customSet1.add(new Lead_Type_Update__c(Name='TaskMMSubQueryFilterLogic',FilterLogic__c='(TaskMMA AND TaskMMC) TaskMMB'));
		
		//UpMarket Configuration --
		customSet1.add(new Lead_Type_Update__c(Name='LeadUMA',QueryText__c='Assigned_Date_Time__c <:ninetyDaysFromToday'));
        customSet1.add(new Lead_Type_Update__c(Name='LeadUMB',FieldName__c='isconverted',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='FALSE'));
        customSet1.add(new Lead_Type_Update__c(Name='LeadUMC',FieldName__c='status',FieldOperator__c='=',FieldType__c='String',FieldValue__c='New'));
		customSet1.add(new Lead_Type_Update__c(Name='LeadUMD',FieldName__c='status',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Working'));
		customSet1.add(new Lead_Type_Update__c(Name='LeadUME',FieldName__c='Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Commercial'));
		customSet1.add(new Lead_Type_Update__c(Name='LeadUMF',FieldName__c='Segment__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Enterprise'));
        customSet1.add(new Lead_Type_Update__c(Name='LeadUMG',QueryText__c='MQL_DateTime__c != null'));
		customSet1.add(new Lead_Type_Update__c(Name='LeadUMQueryFilterLogic',FilterLogic__c='LeadUMA AND LeadUMB AND (LeadUMC OR LeadUMD) AND (LeadUME OR LeadUMF) AND LeadUMG'));
		
		customSet1.add(new Lead_Type_Update__c(Name='TaskUMA',QueryText__c='ActivityDate>=:thirtyDaysFromToday'));
		customSet1.add(new Lead_Type_Update__c(Name='TaskUMB',QueryText__c='ORDER BY ActivityDate DESC  LIMIT 1'));
        customSet1.add(new Lead_Type_Update__c(Name='TaskUMC',QueryText__c='ActivityDate!=null'));
		customSet1.add(new Lead_Type_Update__c(Name='TaskUMSubQueryFilterLogic',FilterLogic__c='(TaskUMA AND TaskUMC) TaskUMB'));

		insert customSet1;
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
    }
    
    
    static testMethod void testBatch_leadTypeUpdate()
    {
        Test.StartTest();
        
        List<lead> leadToBeTested = new List<lead> ();
        List<Task> taskToBeTested = new List<Task> ();
        
        Lead leadObj= new Lead();
        leadObj.leadsource='Web Lead';
        leadObj.Marketing_Channel__c='Paid Social';
        leadObj.FirstName='Test Name';
        leadObj.LastName='Test Lead';
        leadObj.Company = 'Test Account'; 
        leadObj.Email = 'tester1@test.com';
        leadObj.Industry='Beauty';
        leadObj.Phone='(899)311-6884';
        leadObj.Business_Location__c=5;
        leadObj.Status = 'New';
        leadObj.Segment__c='Small Business';
        leadObj.MQL_DateTime__c =Datetime.now().dategmt().addDays(-33);
        leadObj.Assigned_Date_Time__c=Datetime.now().dategmt().addDays(-33);
        leadToBeTested .add(leadObj);
        
        Lead leadObj1= new Lead();
        leadObj1.leadsource='Web Lead';
        leadObj1.Marketing_Channel__c='Paid Social';
        leadObj1.FirstName='Test Name1';
        leadObj1.LastName='Test Lead1';
        leadObj1.Company = 'Test Account 1'; 
        leadObj1.Email = 'tester2@zeemail.com';
        leadObj1.Industry='Beauty';
        leadObj1.Phone='(833)094-9678';
        leadObj1.Business_Location__c=10;
        leadObj1.Status = 'New';
        leadObj1.Segment__c='Mid Market';
        leadObj1.MQL_DateTime__c =Datetime.now().dategmt().addDays(-50);
        leadObj1.Assigned_Date_Time__c=Datetime.now().dategmt().addDays(-50);
        leadToBeTested .add(leadObj1);
        
        Lead leadObj2= new Lead();
        leadObj2.leadsource='Web Lead';
        leadObj2.Marketing_Channel__c='Paid Social';
        leadObj2.FirstName='Test Name2';
        leadObj2.LastName='Test Lead2';
        leadObj2.Company = 'Test Account 2'; 
        leadObj2.Email = 'tester3@zeemail.com';
        leadObj2.Industry__c='Beauty';
        leadObj2.Phone='(833)094-9678';
        leadObj2.Business_Location__c=20;
        leadObj2.Status = 'New';
        leadObj2.Segment__c='Commercial';
        leadObj2.MQL_DateTime__c =Datetime.now().dategmt().addDays(-120);
        leadObj2.Assigned_Date_Time__c=Datetime.now().dategmt().addDays(-120);
        leadToBeTested.add(leadObj2);
        
        
        insert leadToBeTested ;
        
        for(lead ld:leadToBeTested )
        {
            Task taskObk = new Task();
            taskObk.Subject='Testing Batch '+ld.id;
            taskObk.Priority='Normal';
            taskObk.Status='Open';
            taskObk.ActivityDate=Datetime.now().dategmt().addDays(-10);
            taskObk.whoid=ld.id;
            taskToBeTested.add(taskObk);
        }
        insert taskToBeTested;
        
        Batch_leadTypeUpdate batchLead= new Batch_leadTypeUpdate('Small Business');
        ID batchprocessid = Database.executeBatch(batchLead,200);
        Test.StopTest();
    }
    
    static testMethod void testSchedule_Batch_leadTypeUpdate()
    {
        Test.StartTest();
        Schedule_Batch_leadTypeUpdate ldUpdate= new Schedule_Batch_leadTypeUpdate();
        String sch = '0 0 23 * * ? ';
        system.schedule('Test_Batch_leadTypeUpdate', sch, ldUpdate);
        Test.StopTest();
    }
}