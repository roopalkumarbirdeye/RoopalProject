public class  UtilTestDataCreation {
    
    public static List<Contact> createConRecords(Integer numCon, Account acc){
        List<Contact> conList = new List<Contact>();
        for(Integer i=0; i<numCon ;i++) {
            Contact objContact = new Contact();
            objContact.FirstName = 'user';
            objContact.LastName = 'test'+i;
            objContact.Email = 'test.shankar'+i+'@birdeye.com';
            objContact.Phone = '911111112'+i;
            objContact.mobilePhone = '912211112'+i;
            objContact.accountid= acc.id;
            objContact.title='Implementation POC';
            objContact.campaign_name__c='Chatbot AI';
            objContact.Department__c = 'Sales';
            objContact.Seniority_Level__c  = 'Manager';
            conList.add(objContact);
        }
        return conList;
    }
    
    
    public static List<Contact> createContactForAccounts(List<Account> listAccounts){
        List<Contact> conList = new List<Contact>();
        Integer i=0;
        for(Account acc : listAccounts){
            Contact objContact = new Contact();
            objContact.FirstName = 'user';
            objContact.LastName = 'test '+i;
            objContact.Email = 'test.shankar'+i+'@birdeye.com';
            objContact.Phone = '911111112'+i;
            objContact.mobilePhone = '912211112'+i;
            objContact.accountid = acc.id;
            objContact.Title='Implementation POC';
            objContact.campaign_name__c='Chatbot AI';
            objContact.Department__c = 'Sales'+i;
            objContact.Seniority_Level__c  = 'Manager';
            conList.add(objContact);
            i++;
        }
        return conList;
    }
    
    public static List<Lead> createLeads(Integer count){
        List<Lead> leadList = new List<Lead>();
        for(Integer i = 0; i < count; i++) {
            Lead newLead = new Lead();
            newLead.LastName = 'Tester Dental';
            newLead.Web_Submit_Date_Time__c = datetime.now();
            newLead.Phone='+2121321';
            newLead.LT_MQL_Date_Time__c = datetime.now().adddays(-10);
            newLead.MQL_DateTime__c = datetime.now().adddays(-5);
            newLead.LeadSource = 'Web Lead';
            newLead.Lead_Campaign__c ='bing';
            newLead.Marketing_Channel__c='Other';
            newLead.Company = 'Testco';
            newLead.Email = 'tester@test.com';
            newLead.Status = 'New';
            newLead.Industry__c='Retail';
            newLead.Business_location__c = 2;
            newLead.Zip_code__c = '90404';
            newLead.Title = 'Implementation POC';
            newLead.Department__c = 'Sales';
            newLead.Seniority__c = 'Manager';
            leadList.add(newLead);
        }
        return leadList;
    }

    public static Account createAccount(){
        Account acc = new Account();
        acc.Name = 'Test Account';
        acc.Actual_Locations__c = 2;
        acc.Segment__c = 'Small Business';
        acc.Segment_override__c = false;
        acc.Industry = 'Legal';
        acc.Engagement_status__c = 'New';
        acc.Account_status__c = 'Active';
        acc.Onboard_Implemented_O__c = System.today().addDays(-5);
        return acc;
    }
    
    public static Opportunity createOpportunity(){
        List<CRM_Detail__c> lstCRMDetails=new List<CRM_Detail__c>();
        lstCRMDetails.add(new CRM_Detail__c(Name='Eaglesoft',Integration_Type__c='BirdEye Windows Connector,Sikka Implementation',Version__c='V9.0, V10.0, V11.0, V12.0, V13.0, V14.0, V15.0, V16.0, V17.0, V18.0, V19.0, V20.0, V21.0'));
        lstCRMDetails.add(new CRM_Detail__c(Name='ABELDent',Integration_Type__c='BirdEye Windows Connector,Sikka Implementation',Version__c='V9.0, V10.0, V11.0, V12.0, V13.0, V14.0, V15.0, V16.0, V17.0, V18.0'));
        insert lstCRMDetails;
        
        Opportunity opp = new Opportunity();
        opp.Name='Test Opportunity';
    //    opp.Business_Locations__c = '1';
        opp.CRM_Detail__c = lstCRMDetails.get(1).Id;
        opp.CRM_Tool_Other__c = 'Salesforce';
     //   opp.Number_of_New_Customers_Month__c = 5;
     //   opp.Total_Customers__c = 100;
        //opp.Onboard_Case_Created__c = false;
        opp.Term__c='Annual';
    //    opp.Segment__c = 'Small Business';
        opp.CloseDate=datetime.now().date();
        return opp ;
    }
}