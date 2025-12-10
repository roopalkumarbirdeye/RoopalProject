@IsTest
public class TAF_TestUtilityClass {
	public static List<Account> createAccountRecords(Integer numAccts, string rtTypeId) {
        List<Account> accts = new List<Account>();        
        for(Integer i=0;i<numAccts;i++) {
            Account a = new Account(Name='TestAccount' + i,                                   
                                    account_status__c='Active',
                                    Onboard_Implemented_O__c=System.today().addDays(-5),
                                    engagement_status__c='New',
                                    Segment__c='Small Business',
                                    segment_override__c=false,
                                    Actual_Locations__c=2);
            if(String.isNotBlank(rtTypeId)){
                 a.recordtypeId =rtTypeId;
            }
            accts.add(a);
        }       
       return accts;
    } 
    
    public static List<Contact> createContactRecords(Integer numAccts, string accountId) {
        List<Contact> conts = new List<Contact>();        
        for(Integer i=0;i<numAccts;i++) {
            Contact con = new Contact(FirstName='Test' + i+accountId, 
                                    LastName ='Contact' + i+accountId,
                                    Email='TestContact'+i+accountId+'@gmail.com',
                                    Phone='852768005'+i+accountId,
                                    user_title__c='Implementation POC',
                                    Title='Test Title'+i+accountId,
                                    Seniority_Level__c='Founder/Owner',
                                    Department__c='Executive',
                                    AccountId = accountId);
            conts.add(con);
        }       
       return conts;
    }    
    
    public static User createTestUser(string emailid, id profileid, id roleId) {
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;
        
        User u = new User(
            isactive=true,
            Username = uniqueName + '@test' + orgId + '.org',
            Email = emailid,
            LastName = 'LastName',
            FirstName = 'FirstNameTest',
            Alias = uniqueName.substring(18, 23),
            ProfileId = profileid,
            EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US',
            LocaleSidKey='en_US',
            TimeZoneSidKey='America/Los_Angeles',
            Country = 'US',
            //Current_Assigned_Accounts__c=0,
            //Is_Available_SDR_Routing__c=true,
            //Threshold_Count_SDR__c=300,
            Title = 'Territory Manager',
            
            userroleid=roleId
        );
        
        return u;
    }
    
}