@isTest
Public class CampaignCalloutClassTest {
    
    @testsetup
    Public static Void testsetup(){
        List<API_Config__c> lstApiConfig=new List<API_Config__c>();
        lstApiConfig.add(new API_Config__c(name='SfdcWebhook_Campaign',API_URL__c='https://preprod-marketing-leadgen.birdeye.com/leadgen/sfdcWebhook/campaign'));
        insert lstApiConfig;
    }
    
    @isTest static void testCampaignCalloutMethod1(){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpCampaignCallout());
        
        Campaign testCampaign = new Campaign(Name = 'Test Campaign');
        insert testCampaign;
        
        testCampaign.Name = 'Test Campaign Update';
        update testCampaign;
        Test.stopTest();
    }
    
    @isTest static void testCampaignCalloutMethod2(){
        Test.startTest();
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGetFeature ());
        Campaign testCampaign = new Campaign(Name = 'Test Campaign');
        insert testCampaign;
        
        delete testCampaign;
        Test.stopTest();
    }

}