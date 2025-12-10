@isTest
public class Trigger_ContentDocumentLink_Test 
{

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
   
  
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
                };
                    insert SIList1;
        
        
        Account acc1=new Account();
        acc1.Domain_Name__c='flipkart.com';
        acc1.Name='test';
        acc1.AccountNumber='1111';
        acc1.type='Prospect';
        acc1.Business_Type__c='Single Location';
        acc1.BillingStreet='St Ann';
        acc1.BillingState='New York';
        acc1.BillingCountry='United States';
        acc1.BillingPostalCode='10001';
        acc1.BillingCity='New York City';
        acc1.Phone='099888888';

        insert acc1;
        
        dsfs__DocuSign_Status__c docusign=new dsfs__DocuSign_Status__c();
       // docusign.Name='DSX-11';
        docusign.dsfs__Company__c=acc1.id;
        insert docusign;
        
        }
        
    static testMethod void validateContentDocumentLink()
    {
        Account acc=[select ID from Account where Name='test' Limit 1];
        dsfs__DocuSign_Status__c dsfs=[select ID from dsfs__DocuSign_Status__c];
        Blob beforeblob=Blob.valueOf('Unit Test Attachment Body');

        ContentVersion cv = new ContentVersion();
        cv.title = 'test content trigger';      
        cv.PathOnClient ='test';           
        cv.VersionData =beforeblob;          
        insert cv;         

        ContentVersion testContent = [SELECT id, ContentDocumentId FROM ContentVersion where Id = :cv.Id];

        ContentDocumentLink contentlink=new ContentDocumentLink();
        contentlink.LinkedEntityId=dsfs.id;
        contentlink.ShareType= 'V';
        contentlink.ContentDocumentId=testcontent.ContentDocumentId;

        insert contentlink;


    }
  
  }