@isTest
private class addCampaignMembersClassTest {
    @isTest
    static void testAddCampaignMembersClass(){
        
        Test.setMock(HttpCalloutMock.class, new MockHttpCampaignCallout());
		
        List<Campaign> listCampaigns = new List<Campaign>();
        Campaign CampaignObj= new Campaign();
        CampaignObj.Name='Testing3';
        CampaignObj.IsActive=true;
        CampaignObj.StartDate=system.today();
        CampaignObj.EndDate=Datetime.now().dategmt().addMonths(1);
        CampaignObj.status='Planned';
    	listCampaigns.add(CampaignObj);
        
        Campaign CampaignObj1= new Campaign();
        CampaignObj1.Name='Testing2';
        CampaignObj1.IsActive=true;
        CampaignObj1.StartDate=system.today();
        CampaignObj1.EndDate=Datetime.now().dategmt().addMonths(1);
        CampaignObj1.status='Planned';
    	listCampaigns.add(CampaignObj1);
        
        insert listCampaigns;
        
        
        List<Lead_add_user_config__c> configList = new List<Lead_add_user_config__c>{
            new Lead_add_user_config__c(
                Name = 'Lead Add User',
                Api_Key__c = 'uu7qrdki2HkQ7H7yf3diI92dkQ6uy7Hd',
                Api_Url__c = 'http://api.demo17.birdeye.com:8080/resources/v1/user/signup',
                Api_Timeout__c = 6000,
                enabled__c=true
            )         
                };
                    insert configList;
        
        list<Copy_Lead_Attribution_Lead__c> lstclc = new List<Copy_Lead_Attribution_Lead__c>();
        Copy_Lead_Attribution_Lead__c clc = new Copy_Lead_Attribution_Lead__c(name='Enabled',enabled__c=false);
        lstclc.add(clc);
        Copy_Lead_Attribution_Lead__c clc1 = new Copy_Lead_Attribution_Lead__c(name='Lead_campaign__c',source_field__c='Lead_campaign__c');
        lstclc.add(clc1);
        insert lstclc;
        
        Integer month = date.today().month();
        Lead_Counter__c lcount = Lead_Counter__c.getorgdefaults();
        
        lcount.Dental_SMB_Group_Count__c=0;
        lcount.Legal_SMB_Group_Count__c=0;
        lcount.month__c=month;
        insert lcount;
        
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
                new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
                };
                    insert SIList1;
        
        List<Lead> leadList = new List<Lead>();
        Lead leadObj1= new Lead( LastName = 'Test Dental',status='Downgrade- Bad/Data',website='www.google.com', OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@test.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404',Campaign_id__c = listCampaigns[0].Id);
    	leadList.add(leadObj1);
        
        Lead leadObj2= new Lead( LastName = 'Test Dentl',status='Downgrade- Bad/Data',website='www.google.com', OwnerId=Label.assignment_user,LT_MQL_Date_Time__c=datetime.now().adddays(-20),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'teste56r@test.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404',Campaign_id__c =listCampaigns[1].Id );
    	leadList.add(leadObj2);
        insert leadList;
        
        Lead lead1 = new Lead();
        lead1.Id = leadList[0].Id;
        lead1.Campaign_id__c = listCampaigns[1].Id;
   
    
        Lead lead2 = new Lead();
        lead2.Id = leadList[1].Id;
        lead2.Campaign_id__c = listCampaigns[0].Id;
   
   		leadList.clear();
   		leadList.add(lead1);
        leadList.add(lead2);
        update leadList;
        
   	}
    
}