/**
 * This class contains unit tests for validating the behavior of MassUpdateController
 * and triggers.
 */
@isTest
private class MassUpdateSimpleControllerTest {


    static testMethod void singleUpdateTest() {
        Id prospectRT = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
     
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c=userinfo.getUserId()));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c=prospectRT));
        insert customSet;
        
    	Id recId=[Select Id from Recordtype where name='Channel'].Id;
        System.debug('tsttt==Record Id'+recId);
        Account acc1=new Account(name='Test Channel');
        insert acc1;
        Opportunity oppN = new Opportunity(Accountid=acc1.id,RecordTypeId=recId,Type='New Business',Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Term__c='Annual',name='123test',Stagename='Align',CloseDate=datetime.now().date());
    	insert oppN;
        Opportunity o = new Opportunity();
    	List<Opportunity> oppList = [SELECT name FROM Opportunity LIMIT 20];
        System.debug('oppList ' + oppList.size());
		ApexPages.StandardSetController setCtr = new ApexPages.StandardSetController(oppList);
    	setCtr.setSelected(new Opportunity[]{o});
        MassUpdateSimpleController controller = new MassUpdateSimpleController(setCtr);
		System.assertEquals(1, controller.getRecordSize());
		
		System.assert(controller.getFieldTypeOptions().size()>1);
		
		system.assertEquals(1, controller.objsToUpdate.size());
		
		String value = '123test';
		controller.fieldName='name';
		controller.valueToUpdate=value;	
		//controller.convertedFieldData = controller.convertUserInputToFieldData();	
		controller.step4();
		controller.step5();
		
		System.assert(o.name==value);
		
	    value ='123';
	    controller.step3();
	    controller.fieldName='amount';
	    controller.valueToUpdate=value;	
	    controller.step4();
	    controller.step5();
        controller.lexstep2();
        controller.lexstep1();
        controller.generateQuery(Opportunity.getSObjectType(),'',acc1.id);
        controller.generateQuery(Contact.getSObjectType(),'',acc1.id);
        controller.generateQuery(Asset.getSObjectType(),'',acc1.id);
        controller.generateQuery(Case.getSObjectType(),'',acc1.id);
        controller.generateQuery(Campaign.getSObjectType(),'',acc1.id);
        controller.generateQuery(Lead.getSObjectType(),'',acc1.id);
        controller.generateQuery(Product2.getSObjectType(),'',acc1.id);
	    
	    System.assert(o.amount==decimal.valueOf(value));
	    
/*	    value ='true';
	    controller.fieldName='IsPrivate';
	    controller.step3();
	    controller.valueToUpdate=value;		
	    controller.step4();
	    controller.step5();
	    
	    System.assert(o.IsPrivate); */
	    // make sure no exception from display tips
	    System.assertEquals(controller.getFieldInfoToDisplay()!=null,true);
	    	    
	    value ='2009-4-7';
	    controller.fieldName='CloseDate';
	    controller.valueToUpdate=value;		
	    controller.step4();
	    controller.step5();
	    System.assert(o.CloseDate==Date.valueOf(value));
	    
	    value ='Closed';
	    controller.fieldName='StageName';
	    controller.valueToUpdate=value;		
	    controller.step4();
	    controller.step5();
	    System.assert(o.StageName=='Closed');
    }
    
 /*   static testMethod void massUpdateAsStandardUserTest() {
    	
    	Profile p = [select id from profile where name='Standard User'];
        User u = new User(alias = 'standt', email='standarduser@testorg.com',
          emailencodingkey='UTF-8', lastname='Testing', languagelocalekey='en_US',
          localesidkey='en_US', profileid = p.Id,
          timezonesidkey='America/Los_Angeles', username='standarduser@test.com');
    	
    	System.runAs(u) {
    	  Opportunity o = new Opportunity();
    	  List<Opportunity> oppList = [SELECT name FROM Opportunity LIMIT 20];
    	
    	  ApexPages.StandardSetController setCtr = new ApexPages.StandardSetController(oppList);
    	  setCtr.setSelected(new Opportunity[]{o});
          MassUpdateSimpleController controller = new MassUpdateSimpleController(setCtr);
		  System.assertEquals(1, controller.getRecordSize());
		
		  System.assert(controller.getFieldTypeOptions().size()>1);
		
		  system.assertEquals(1, controller.objsToUpdate.size());
		
		  String value = '123test';
		  controller.fieldName='name';
		  controller.valueToUpdate=value;		
		  controller.save();
		
		  System.assert(o.name==value);
		 
    	}
    }  */
    
    static testMethod void linkTest() {
    	Opportunity o = new Opportunity();
    	List<Opportunity> oppList = [SELECT name FROM Opportunity LIMIT 20];
    	
    	ApexPages.StandardSetController setCtr = new ApexPages.StandardSetController(oppList);
    	setCtr.setSelected(new Opportunity[]{o});
        MassUpdateSimpleController controller = new MassUpdateSimpleController(setCtr);
		
		// verify following exceptions will not cause exception
		System.assert(controller.step1()!=null);
		System.assert(controller.step2()!=null);
        controller.getFieldTypeOptions();
		System.assert(controller.step3()!=null);
		System.assert(controller.step4()!=null);
		System.assert(controller.step5()!=null);
		//System.assert(controller.cancel()!=null);
		
		System.assert(controller.getFieldTypeOptions()!=null);
    }
    
    static testMethod void fieldTest() {
    	
    	List<Opportunity> oppList = new Opportunity[]{};
    	
    	ApexPages.StandardSetController setCtr = new ApexPages.StandardSetController(oppList);
        MassUpdateSimpleController controller = new MassUpdateSimpleController(setCtr);
        System.assert(controller.cancel()!=null);
		System.assert(controller.getFieldTypeOptions()==null);
    }
    
    static testMethod void miscTest() {
    	
    	List<Opportunity> oppList = new Opportunity[]{};
    	
    	ApexPages.StandardSetController setCtr = new ApexPages.StandardSetController(oppList);
        MassUpdateSimpleController controller = new MassUpdateSimpleController(setCtr);
		
		System.assert(controller.getNow(true)!=null);
		System.assert(controller.getNow(false)!=null);
		System.assert(controller.getRecordSize()==0);
		System.assert(controller.getPicklistValues()==null);
    }
    
    @isTest
    static void testOpportunityInRelatedList(){
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;

        Account acc = new Account(name='Test',Customer_Segment__c='Small Business',Business_Type__c='Single Location',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),CC_Rep__c=userinfo.getuserid());
        insert acc;
     //   List<Opportunity> oppList = [SELECT name, AccountId FROM Opportunity LIMIT 20];
     	List<Opportunity> oppsToInsert = new List<Opportunity>();
        Opportunity newOpp = new Opportunity();
        newOpp.Name = 'test Opportunity';
        newOpp.StageName = 'Qualify';
        newOpp.CloseDate = System.today();
        newOpp.AccountId = acc.Id;
        newOpp.Matched_Account__c = acc.Id;
        //newOpp.Referred_By_Account__c = acc.Id;
        oppsToInsert.add(newOpp);
        insert oppsToInsert;
        
        Test.startTest();
        List<Opportunity> oppList = [SELECT name, AccountId FROM Opportunity LIMIT 20];
        System.debug('oppList : '+oppList);
        ApexPages.StandardSetController setCtr = new ApexPages.StandardSetController(oppList);
        apexpages.currentpage().getparameters().put('id' , oppList.get(0).AccountId);
        MassUpdateSimpleController controller = new MassUpdateSimpleController(setCtr);
        System.debug('list: ' + oppList);
        
        System.debug('controller.getFieldTypeOptions() : '+controller.getFieldTypeOptions());
        System.assert(controller.getFieldTypeOptions().size()>1);
		
		//system.assertEquals(1, controller.objsToUpdate.size());
		
		String value = '123test';
		controller.fieldName='name';
		controller.valueToUpdate=value;	
		//controller.convertedFieldData = controller.convertUserInputToFieldData();	
		controller.lexstep4();
		controller.lexstep5();
		List<Opportunity> selectList = (List<Opportunity>)setCtr.getSelected();
		System.assert(selectList.get(0).name==value);
        System.assert(controller.displayTexField);
		System.assert(!controller.displayCheckBox);
        System.assert(!controller.displayPicklist);
        System.assert(!controller.displayTextArea);
        
         value ='Closed';
        controller.lexstep3();
	    controller.fieldName='StageName';
	    controller.valueToUpdate=value;		
	    controller.lexstep4();
	    controller.lexstep5();
	    System.assert(selectList.get(0).StageName=='Closed');
        System.assert(!controller.displayTexField);
		System.assert(!controller.displayCheckBox);
        System.assert(controller.displayPicklist);
        System.assert(!controller.displayTextArea);
	    Test.stopTest();
        
    }
}