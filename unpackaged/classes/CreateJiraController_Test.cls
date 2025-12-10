/*
    Name: CreateJiraController_test
    Created Date: 26 Feb 2020
    Author: Faisal Khan
    Description: 
    Related Components: CreateJira (Class)
*/
@isTest
public class CreateJiraController_Test{
    
    @testSetup
    public static void setupData(){
        
        List<Master_Config__c> msList =new List<Master_Config__c>();
            msList.add(new Master_Config__c(name = 'Exclude_ChildCalculation', FieldValue__c='00536000006DRoXAAW;0055b00000NvlolAAB') );
        insert msList;
        
        List<Lead_add_user_config__c> configList = new List<Lead_add_user_config__c>{
            new Lead_add_user_config__c(
                Name = 'Lead Add User',
                Api_Key__c = '',
                Api_Url__c = 'http://api.demo17.birdeye.com:8080/resources/v1/user/signup',
                Api_Timeout__c = 6000
            )         
        };
        insert configList; 
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
          
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        
        Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business');
        insert acc; 
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'Amit';
        objContact.LastName = 'Kushawaha';
        objContact.Email = 'amit.kushawaha@birdeye.com';
        objContact.Phone = '8527680051';
        objContact.accountid=acc.id;
        insert objContact;*/
        
        
        Case c = new Case();
        c.contactId = objContact.id;
        c.Case_Comment__c = 'test';
        c.type='support';
        c.Case_Reason_dependent__c='Billing';
     //   c.modules__c='Billing Flow'; 
        c.modules__c='Past Due';
        c.accountid=acc.id;     
        insert c; 
        
           }
    
   
    //test future method used in CreateJira
    public static testMethod void myUnitTest1(){
        Case caseObj=[Select Id from Case where  type='support' LIMIT 1];   

        test.startTest();
        CreateJiraController.createJIRATask(caseObj.Id);
        CreateJiraController.getCase(caseObj.Id);
        Test.stopTest();
    }
    
}