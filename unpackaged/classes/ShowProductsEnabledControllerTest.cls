/**
*Name:Om Shankar
*Date:06-01-2020
*JIRA:
*Change:New
*Description: Test class for ShowProductsEnabledController
*/
@isTest
private class ShowProductsEnabledControllerTest {
    @testSetup
    static void setupdata(){
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        List<Sub_Industry__c> SIList = new List<Sub_Industry__c>();
        Sub_Industry__c SI1 = new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bankruptcy Law', Industry__c = 'Legal' );
        SIList.add(SI1);
        insert SIList;
        
        List<Account> lstAccounts=new List<Account>();               
        List<Sub_Industry__c> subIndustry=[SELECT Id, Active__c, Industry__c, Sub_Industry_Name__c, SubIndustryIndx__c FROM Sub_Industry__c where Industry__c ='Legal' LIMIT 1];
        lstAccounts.add(new Account(Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,industry='Legal',Sub_Industry1__c=subIndustry.get(0).id,engagement_status__c='New',account_status__c='Active',Name='Test Account'
                                    
                                    ));
        lstAccounts.add(new Account(Actual_Locations__c=2,Segment__c='Small Business',segment_override__c=false,industry='Advertising / Media / Agency',engagement_status__c='New',account_status__c='Active',Name='Account Test'
                                    
                                    ));                         
        
    lstAccounts.add(new Account(Segment__c='Small Business',segment_override__c=false,industry='Advertising / Media / Agency',onboard_status__c='Pending',account_status__c='Active',Name='Test Child',actual_locations__c=1));
    insert lstAccounts;    
         
    }
    
    public static testmethod void Products_Enabled_Test()
    {
        Account accObj=[Select id,Segment__c from ACCOUNT WHERE Segment__c='Small Business' ];
        Product_Detail__c prodDetails= new Product_Detail__c(
        Name='Reviews AI',
        Account__c=accObj.id,
        Purchased__c=true,
        Purchased_Quantity__c=5,
        Enabled__c=true,
        Enabled_Quantity__c=5);
        insert prodDetails;
        
        test.starttest();
        PageReference pageRef = Page.Products_Enabled;
        Test.setCurrentPage(pageRef);
        ApexPages.StandardController sc = new ApexPages.standardController(accObj);
        ShowProductsEnabledController cls = new ShowProductsEnabledController(sc);
        
        test.stoptest();    
    }
    
    public static testmethod void Products_Enabled_ChannelTest()
    {
        Account accObjChannel=[Select id,Segment__c from ACCOUNT WHERE Segment__c='Channel' LIMIT 1];
        System.debug(accObjChannel);
        test.starttest();
        PageReference pageRefChannel = Page.Products_Enabled;
        Test.setCurrentPage(pageRefChannel);
        ApexPages.StandardController sc1 = new ApexPages.standardController(accObjChannel);
        ShowProductsEnabledController cls1 = new ShowProductsEnabledController(sc1);
        
        test.stoptest();
    }
    
}