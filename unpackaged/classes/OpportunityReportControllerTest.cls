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
private class OpportunityReportControllerTest {

    static testMethod void positiveTest() {
        // TO DO: implement unit test
        Test.startTest();
                Id prospectRT = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Prospect').getRecordTypeId();

        List < Account_SDR_Assignment__c > customSet = new List < Account_SDR_Assignment__c > ();
        customSet.add(new Account_SDR_Assignment__c(Name = 'DefaultOwner', Value__c = userinfo.getUserId()));
        customSet.add(new Account_SDR_Assignment__c(Name = 'EngageStatusA', Value__c = 'New'));
        customSet.add(new Account_SDR_Assignment__c(Name = 'EngageStatusB', Value__c = 'Working'));
        customSet.add(new Account_SDR_Assignment__c(Name = 'EngageStatusC', Value__c = 'Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name = 'EngageStatusD', Value__c = 'Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name = 'isEnabled', Value__c = 'True'));
        customSet.add(new Account_SDR_Assignment__c(Name = 'RecordType', Value__c = prospectRT));
        insert customSet;

        
        
            Integer month = date.today().month();
            Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
            lcount.Dental_SMB_Group_Count__c=0;
            lcount.Legal_SMB_Group_Count__c=0;
            lcount.month__c=month;
            insert lcount;
            
            Lead testLead = new Lead(LastName='Test Lead', Company='test company');
            insert testLead;
            
            testLead.FirstName='Test First';
            update testLead;
            
            Account testAccount = new Account(Name='Test Account');
            insert testAccount;
            
            Opportunity testOppty = new Opportunity(Name='Test Opportunity', AccountId=testAccount.Id, CloseDate=System.today().addDays(5),
                                                    StageName='1. Qualify');
            insert testOppty;
            
            testOppty.Name='Test Oppty';
            update testOppty;
            
            OpportunityReportController objReport = new OpportunityReportController();
            
            objReport.strStartDate = System.today().addDays(-60).format();
            objReport.strEndDate = System.today().addDays(1).format();
            
            objReport.getTouchedData();
            
            objReport.getCSVHeader();
            objReport.exportAsCSV();
            
            objReport = new OpportunityReportController();
            
            ApexPages.currentPage().getParameters().put('startdate', Date.today().addDays(-60).format());
            ApexPages.currentPage().getParameters().put('enddate', Date.today().format());
            objReport = new OpportunityReportController();
            
        Test.stopTest();
    }
    
    static testMethod void negativeTest() {
        // TO DO: implement unit test
        Test.startTest();
            OpportunityReportController objReport = new OpportunityReportController();
            objReport.getTouchedData();
            
            objReport.strStartDate = 'awefawefw';
            objReport.strEndDate = 'awefe';
            objReport.getTouchedData();
            
            objReport.strStartDate = Date.today().addDays(5).format();
            objReport.strEndDate = Date.today().format();
            objReport.getTouchedData();
        Test.stopTest();
    }
}