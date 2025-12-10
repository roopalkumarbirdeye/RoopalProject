/**
 * This class contains unit tests for validating the behavior of Apex classes
 * and triggers.
 *
 * Unit tests are class methods that verify whether a particular piece
 * of code is working properly. Unit test methods take no arguments,
 * commit no data to the database, and are flagged with the testMethod
 * keyword in the method definition.
 *
 * All test methods in an organization are executed whenever Apex code is deployed
 * to a production organization to confirm correctness, ensure code
 * coverage, and prevent regressions. All Apex classes are
 * required to have at least 75% code coverage in order to be deployed
 * to a production organization. In addition, all triggers must have some code coverage.
 * 
 * The @isTest class annotation indicates this class only contains test
 * methods. Classes defined with the @isTest annotation do not count against
 * the organization size limit for all Apex scripts.
 *
 * See the Apex Language Reference for more information about Testing and Code Coverage.
 */
@isTest
private class RestLeadConvertTest {
 
    static testMethod void myUnitTest() {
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
        // TO DO: implement unit test
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
    //    Lead leadObj = new Lead( FirstName='Test', LastName='Lead', Status='New', Company='Test Company', Email='testlead@test.com', LeadSource='Web' );
        Lead leadObj = UtilTestDataCreation.createLeads(1)[0];
        insert leadObj;
        
        Test.startTest();
            RestRequest req = new RestRequest();
            RestResponse res = new RestResponse();
            
            req.requestURI = '/services/apexrest/convertlead/'+leadObj.id;  //Request URL
            req.httpMethod = 'GET';//HTTP Request Type
            RestContext.request = req;
            RestContext.response= res;
            
            //RestLeadConvert restObj = new RestLeadConvert();
            RestLeadConvert.LeadConversionResponse response = RestLeadConvert.doGet();
            System.assertEquals( response.status, 'Success' );
        Test.stopTest();
    }
      static testMethod void myUnitTest2() {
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
        // TO DO: implement unit test
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
    //    Lead leadObj = new Lead( FirstName='Test', LastName='Lead', Status='New', Company='Test Company', Email='testlead@test.com', LeadSource='Web' );
        Lead leadObj = UtilTestDataCreation.createLeads(1)[0];
        insert leadObj;
          
          Account accountObj =UtilTestDataCreation.createAccount();
        insert accountObj;
        Test.startTest();
            RestRequest req = new RestRequest();
            RestResponse res = new RestResponse();
            
            req.requestURI = '/convertleadwithAccount/'+leadObj.id+'/'+accountObj.id;  //Request URL
            req.httpMethod = 'GET';//HTTP Request Type
            RestContext.request = req;
            RestContext.response= res;
            
            //RestLeadConvert restObj = new RestLeadConvert();
            RestLeadConvertWithAccount.LeadConversionResponse response = RestLeadConvertWithAccount.doGet();
            System.assertEquals( response.status, 'Success' );
        Test.stopTest();
    }
	
	static testMethod void myUnitTest3() {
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
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
        msList.add(new Master_Config__c(name = 'FreemiumCaseOwner', FieldValue__c=userinfo.getUserId()));
        msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB'));
        insert msList;
        
        // TO DO: implement unit test
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        //    Lead leadObj = new Lead( FirstName='Test', LastName='Lead', Status='New', Company='Test Company', Email='testlead@test.com', LeadSource='Web' );
        Lead leadObj = UtilTestDataCreation.createLeads(1)[0];
        insert leadObj;
        
        Account accountObj =UtilTestDataCreation.createAccount();
        insert accountObj;
        Test.startTest();
        
        LeadStatus convertStatus = [SELECT Id, MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1];
        Database.LeadConvert lc = new Database.LeadConvert();
        lc.setLeadId(leadObj.Id);
        lc.setConvertedStatus(convertStatus.MasterLabel);
        Database.LeadConvertResult lcr ;
        lcr = Database.convertLead(lc);
        
        
        RestRequest req = new RestRequest();
        RestResponse res = new RestResponse();
        
        req.requestURI = '/convertleadwithAccount/'+leadObj.id+'/'+accountObj.id;  //Request URL
        req.httpMethod = 'GET';//HTTP Request Type
        RestContext.request = req;
        RestContext.response= res;
        
        //RestLeadConvert restObj = new RestLeadConvert();
        RestLeadConvertWithAccount.LeadConversionResponse response = RestLeadConvertWithAccount.doGet();
        System.assertEquals( response.status, 'Success' );
        Test.stopTest();
    }
    
    /*static testMethod void myUnitTestNegative() {
        // TO DO: implement unit test
        //Lead leadObj = new Lead( FirstName='Test', LastName='Lead', Status='New', Company='Test Company', Email='testlead@test.com', LeadSource='Web' );
        //insert leadObj;
        
        Test.startTest();
            RestRequest req = new RestRequest();
            RestResponse res = new RestResponse();
            
            req.requestURI = '/services/apexrest/covertlead/11232331232';  //Request URL
            req.httpMethod = 'GET';//HTTP Request Type
            RestContext.request = req;
            RestContext.response= res;
            
            //RestLeadConvert restObj = new RestLeadConvert();
            RestLeadConvert.LeadConversionResponse response = RestLeadConvert.doGet();
            System.assertEquals( response.status, 'failed' );
        Test.stopTest();
    }*/
}