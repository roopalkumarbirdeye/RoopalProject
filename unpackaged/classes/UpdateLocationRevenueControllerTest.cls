@isTest
private class UpdateLocationRevenueControllerTest {
    
    @testsetup
    public static Void testsetup(){
        Account acc = new Account(name='Test',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        insert objContact;
    }
    
    @isTest
    static void testUpdateLocationRevenueController(){
        Account accRec=[Select id,name from Account LIMIT 1];
        UpdateLocationRevenueController.displayAccounts(accRec.Id);
        UpdateLocationRevenueController.updateRecord(accRec.Id, 'Segment Change Request Submitted');
        UpdateLocationRevenueController.updateAccRecord(accRec.Id, 'In Progress');
    }

}