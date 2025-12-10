@isTest
private class createDCORCaseQueuebleJOBTest{
    
    static testmethod void testJIRAmethod()
    {
    Account acc = new Account(Industry='Legal',name='test',segment__c='Small Business');
        insert acc; 
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        insert objContact;
        /*Contact objContact = new Contact();
objContact.accountid=acc.id;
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
    //    c.modules__c='Billing Flow'; 
        c.modules__c='Past Due'; 
        c.accountid=acc.id;
        c.Checkin_request_sent__c=false;
        c.NPS_Score__c=9;
        //c.Account_Status__c='Active';
        //c.ContactEmail='test@gmail.com';
        //c.ContactMobile=12345678;
        c.Survey_Type__c='Training';
        c.Reopen_Case_Counter__c=1;
        c.Origin='Email';
        c.SuppliedEmail='test@gmail.com';
        //insert c;
        
        createDCORCaseQueuebleJOB jobdcor = new createDCORCaseQueuebleJOB(new List<Case>{c});
        Id jobId = System.enqueueJob(jobdcor); 
    }
    
            
}