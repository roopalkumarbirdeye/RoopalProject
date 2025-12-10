@isTest
private class LeadColorClassTest {    
    @testSetup
    static void setupTestData (){
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        //lcount.month__c=month;
        insert lcount;
    }
    
    static testmethod void testUpdateLeadColoring2(){
        Test.startTest();			
			Lead leadObj2= new Lead( Click_URL__c = 'birdeye.com/surveys/', Lead_URL__c='birdeye.com/cal/ANY', LastName = 'Testing3',Lead_Campaign__c='customer_referral',status='New',website='http://WwW.barkatalan.com', LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Marketing_Channel__c='Customer Referrals', Company = 'Testco',business_location__c=2,zip_code__c='90404');
			insert leadObj2; 
        	LeadColorClass.getLeadRecord(leadObj2.Id);
        test.stopTest();
    }

}