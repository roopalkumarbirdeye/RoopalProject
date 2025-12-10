/*
* Description: Test Class for OpportunityQueueable
*
*/

@isTest
public class OpportunityQueueable_Test {
    @testsetup
    static Void prepareData(){
        Try{
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseFieldSetComp());
            List<Account> acclist  = new List<Account>();
            Account acc=new Account(name='Test Channel',Type='Prospect',Account_Status__c='Demo',Business_Type__c='Single Location',
                                    accountnumber='21132135',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',
                                    BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',
                                    Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',
                                    Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),
                                    Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',
                                    CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration');
            acclist.add(acc);
            
            Account acc1=new Account(name='Test Channel2',Type='Prospect',Account_Status__c='Inactive',Business_Type__c='Single Location',
                                    accountnumber='21132134',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',
                                    BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',
                                    Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',
                                    Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),
                                    Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',
                                    CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration');
            acclist.add(acc1);
            insert acclist;
            
            List<Opportunity> opplist  = new List<Opportunity>();
            Opportunity opp1  = new Opportunity(Accountid=acclist[0].id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
            Opportunity opp2 = new Opportunity(Accountid=acclist[1].id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
            opplist.add(opp1);
            opplist.add(opp2);
            insert opplist;
            
           
        }
        Catch(Exception e){
            system.debug('e message '+e.getMessage());
            system.debug('e stack '+e.getStackTraceString());
        }
    }
     @isTest
     static void testAPIQueuebleJob()
     {
         List<Account> accountsList = [Select Id,accountnumber from Account];
         List<Account> accountList1stBatch  = new List <Account>();
         List<Account> accountList2ndBatch  = new List <Account>();
         for(integer i=0;i<accountsList.size();i++){
                        if(i<accountsList.size()/2){
                            accountList1stBatch.add(accountsList[i]);
                        }
                        else {
                            accountList2ndBatch.add(accountsList[i]);
                        }
         }
         Test.setMock(HttpCalloutMock.class, new MockHttpResponseFieldSetComp());
         Test.startTest();
            System.enqueueJob(new OpportunityQueueable(accountList1stBatch,accountList2ndBatch));
         Test.stopTest();
      }
    
    @isTest 
    static void testTrigger_Opphandler_restoreAccountApiOfOpportunity(){
            Test.starttest();
            Test.setMock(HttpCalloutMock.class, new MockHttpResponseFieldSetComp());
            List<Account> acclist  = new List<Account>();
            Account acc =new Account(name='Test Channel test',Type='Prospect',Account_Status__c='Inactive',Business_Type__c='Single Location',
                                    accountnumber='21132133',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',
                                    BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',
                                    Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',
                                    Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),
                                    Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',
                                    CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration');
         
            Account acc1 =new Account(name='Test Channel test new',Type='Prospect',Account_Status__c='Inactive',Business_Type__c='Single Location',
                                    accountnumber='21132136',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',
                                    BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Channel',
                                    Industry='Advertising / Media / Agency',Subscription_Plan__c='Enterprise Edition, Annual Billing',
                                    Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid(),
                                    Website='ww.google.com',Other_CRM__c='other',Number_of_New_Customers_Month__c=1,Desired_Outcome__c='test',
                                    CRM_Version__c='V10.x and above',Integration_Type__c='BirdEye - Native Integration');
            acclist.add(acc);
            acclist.add(acc1);
            insert acclist;
            List<Opportunity> opplist  = new List<Opportunity>();
            Opportunity opp1  = new Opportunity(Accountid=acclist[0].id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
            Opportunity opp2 = new Opportunity(Accountid=acclist[1].id,Term__c='Annual',name='Test Opp',Stagename='Qualify',CloseDate=datetime.now().date(), Type='New Business', Upsell_Type__c='New');
            opplist.add(opp1);
            opplist.add(opp2);
            insert opplist;
            Test.stoptest();
    }
 }