@isTest
public class Schedule_SikkaCaseResolveProcess_Test{

    @testSetup
    static void setupData(){
     //List<sObject> ls = Test.loadData(Account_SDR_Assignment__c.sObjectType, 'Assignment_SDR_Test');
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
       
        Account acnt1 = new Account(Name = 'USA', Actual_Locations__c = 1);
        Account acnt2 = new Account(Name = 'NZ', Actual_Locations__c = 2);
        List<Account> acntList = new List<Account>();
        acntList.add(acnt1); 
        acntList.add(acnt2);  
        insert acntList;
        
        
        Integration_Detail__c ID1 = new Integration_Detail__c(Name = 'ID1', Integration_Type__c = '3rd Party - Sikka', Account__c = acntList.get(0).Id, Status__c = 'Active', lastLoadDate__c = Date.Today(), RefreshDate__c = Date.Today());
        Integration_Detail__c ID2 = new Integration_Detail__c(Name = 'ID2', Integration_Type__c = '3rd Party - Sikka', Account__c = acntList.get(1).Id, Status__c = 'Active', lastLoadDate__c = Date.Today(), RefreshDate__c = Date.Today()); 
        List<Integration_Detail__c> Integration_DetailList = new List<Integration_Detail__c>();
        Integration_DetailList.add(ID1);
        Integration_DetailList.add(ID2);        
        insert Integration_DetailList;
        
        
        Case ca1 = new Case(Type='Support', Status='New', Origin='Email', AccountId=acntList.get(0).Id, Subject='Tech Support', Integration_Detail__c=Integration_DetailList.get(0).Id);
        Case ca2 = new Case(Type='Support', Status='New', Origin='Email', AccountId=acntList.get(1).Id, Subject='Tech Support', Integration_Detail__c=Integration_DetailList.get(1).Id);
        List<Case> casList = new List<Case>();
        casList.add(ca1);
        casList.add(ca2);
        insert casList;
        
  
        
    }
    
    static testmethod void testCase1(){
        List<Case> caseList = [SELECT Id,status,Comments,Integration_Detail__r.Account__c FROM Case];
        Batch_SikkaCaseResolveProcess M = new Batch_SikkaCaseResolveProcess();
        Database.executeBatch(M);   
        new Batch_SikkaCaseResolveProcess().execute(null, caseList);
        
        BatchProcessUtil.sendErrorNotificationEmail('test', 'msg');
      
        Test.StartTest();
        
        Schedule_SikkaCaseResolveProcess sh1 = new Schedule_SikkaCaseResolveProcess();
        
        String sch = '0 0 23 * * ?'; system.schedule('Test Territory Check', sch, sh1); 
        
        Test.stopTest();         
            
    }
    
}