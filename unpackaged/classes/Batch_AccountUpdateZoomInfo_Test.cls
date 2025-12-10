/*
  Name:Faisal Khan
  Date:05-08-2019
  Change:testClass
  Description:Zoominfo batch callout test
  */

@isTest
public class Batch_AccountUpdateZoomInfo_Test {
    
     @testSetup
    static void setupTestData (){
         
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
              
        List<sObject> ls = Test.loadData(Master_Config__c.sObjectType, 'Master_config_ZoomInfo_Api');
        
        List<ZoomInfoAPI_Mapping__c> zoomInfo = New List<ZoomInfoAPI_Mapping__c>();
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='AnnualRevenue',ObjectAPI_Field_Name__c='AnnualRevenue',Type__c='companyRevenueIn000s',ZoomAPI_Field_Name__c='companyRevenueIn000s'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='BillingCity',ObjectAPI_Field_Name__c='BillingCity',Type__c='companyAddress',ZoomAPI_Field_Name__c='city'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='BillingCountry',ObjectAPI_Field_Name__c='BillingCountry',Type__c='companyAddress',ZoomAPI_Field_Name__c='country'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='BillingLatitude',ObjectAPI_Field_Name__c='BillingLatitude',Type__c='companyAddress',ZoomAPI_Field_Name__c='latitude'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='BillingLongitude',ObjectAPI_Field_Name__c='BillingLongitude',Type__c='companyAddress',ZoomAPI_Field_Name__c='longitude'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='BillingPostalCode',ObjectAPI_Field_Name__c='BillingPostalCode',Type__c='companyAddress',ZoomAPI_Field_Name__c='postalCode'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='BillingState',ObjectAPI_Field_Name__c='BillingState',Type__c='companyAddress',ZoomAPI_Field_Name__c='state'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='BillingStreet',ObjectAPI_Field_Name__c='BillingStreet',Type__c='companyAddress',ZoomAPI_Field_Name__c='street'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='Description',ObjectAPI_Field_Name__c='Description',Type__c='account',ZoomAPI_Field_Name__c='description'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='Industry',ObjectAPI_Field_Name__c='Industry',Type__c='account',ZoomAPI_Field_Name__c='industry'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='NumberOfEmployees',ObjectAPI_Field_Name__c='NumberOfEmployees',Type__c='companyEmployeeCount',ZoomAPI_Field_Name__c='numberOfEmployess'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='Phone',ObjectAPI_Field_Name__c='Phone',Type__c='companyPhone',ZoomAPI_Field_Name__c='phone'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='beSubIndustry1',ObjectAPI_Field_Name__c='Sub_Industry1__r',Type__c='beSubIndustry',ZoomAPI_Field_Name__c='beSubIndustry'));
        zoomInfo.add( new ZoomInfoAPI_Mapping__c( Name='Website',ObjectAPI_Field_Name__c='Website',Type__c='companyWebsite',ZoomAPI_Field_Name__c='website'));
        insert zoomInfo;
        
        Sub_Industry__c subInd = new Sub_Industry__c();
        subInd.Sub_Industry_Name__c = 'B';
        subInd.Active__c = 'Yes';
        subInd.Industry__c = 'Automotive';
        insert subInd;
        
        Id recorId=Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();
        List<Account> lstAccount=new List<Account>();
        lstAccount.add(new Account(name='test 1',Industry='Automotive',recordtypeId=recorId,segment__c='Small Business',BillingPostalCode='303305'));
        insert lstAccount;
        
        API_Config__c apicon = new API_Config__c();
        apicon.API_URL__c = 'https://demoleadgen1.birdeye.com:8443/leadgen/zoomInfo?';
        apicon.Name = 'ZoomInfo';
        apicon.Enabled__c = True;
        apicon.Type__c = 'ZoomInfo';
        apicon.Time_Out__c = 8;
        insert apicon;    
        
    }
    
    public static testmethod void positiveScenario(){
        Account acc=[Select id,name,recordtypeId,Industry,segment__c,BillingPostalCode from Account where name='test 1'];
        API_Config__c apicon=[Select id,API_URL__c,Name,Enabled__c,Type__c,Time_Out__c from API_Config__c where Type__c='ZoomInfo'];
        Test.startTest();
           Test.setMock(HttpCalloutMock.class, new ZoomInfoRestCalloutCtrlTest()); 
           ZoomInfoRestCalloutCtrl.makeGetCallout(acc,apicon);
        Test.stopTest();  
        Schedule_AccountUpdateZoomInfo scheduleb=new Schedule_AccountUpdateZoomInfo();
         String CRON_EXP = '0 0 0 15 3 ? *';
         System.schedule('ScheduleApexClassTest',CRON_EXP,scheduleb);

        Batch_AccountUpdateZoomInfo obj = new Batch_AccountUpdateZoomInfo('ZoomInfoAPI');
        Database.executebatch(obj);
          
    }
}