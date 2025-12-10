@isTest
private class Batch_ResetUserCappingTest {
    
    private static User createTestUser() {
        String orgId = UserInfo.getOrganizationId();
        String dateString = String.valueof(Datetime.now()).replace(' ','').replace(':','').replace('-','');
        Integer randomInt = Integer.valueOf(math.rint(math.random() * 1000000));
        String uniqueName = orgId + dateString + randomInt;

        User u = new User(
        Username = uniqueName + '@test' + orgId + '.org',
        Email = uniqueName + '@test' + orgId + '.org',
        LastName = 'LastName',
        FirstName = 'FirstName',
        Alias = uniqueName.substring(18, 23),
        ProfileId = UserInfo.getProfileId(),
        EmailEncodingKey='UTF-8',
        LanguageLocaleKey='en_US',
        LocaleSidKey='en_US',
        TimeZoneSidKey='America/Los_Angeles',
        //Lead_Capping_Enabled__c=True,
        //Lead_Cap_Frequency__c='Weekly',
        //Nos_Lead_Assigned__c = 10,
       // Current_Assigned_Leads__c=0,
        //Maximun_Lead_Capping__c=1,
        Country = 'US',
        Title = 'Territory Manager'
        );

        insert u;
        return u;
    }

    @isTest static void testSchedule_ResetUserCappingMonthly() {
		test.starttest();
			User u = createTestUser();
			Schedule_ResetUserCappingMonthly resetUserCappingMonthly = new Schedule_ResetUserCappingMonthly();
			String sch1 = '0 41 10 ? * * ';
			String jobID1 = system.schedule('Job1', sch1, resetUserCappingMonthly);
		test.stoptest();
    }
	
	@isTest static void testSchedule_ResetUserCappingDaily() {
		test.starttest();
        	User u = createTestUser();
			Schedule_ResetUserCappingDaily resetUserCappingDaily = new Schedule_ResetUserCappingDaily();
			String sch1 = '0 41 10 ? * * ';
			String jobID1 = system.schedule('Job1', sch1, resetUserCappingDaily);
		test.stoptest();
    }
	
	@isTest static void testSchedule_ResetUserCappingWeekly() {
		test.starttest();
			User u = createTestUser();
			Schedule_ResetUserCappingWeekly resetUserCappingWeekly = new Schedule_ResetUserCappingWeekly();
			String sch1 = '0 41 10 ? * * ';
			String jobID1 = system.schedule('Job1', sch1, resetUserCappingWeekly);
		test.stoptest();
    }
    
    @isTest static void testBatch_ResetUserCapping() {
        User u = createTestUser();
		test.starttest();
			
			Batch_ResetUserCapping resetBatch_ResetUserCapping = new Batch_ResetUserCapping('Weekly');
			Database.executeBatch(resetBatch_ResetUserCapping);
        test.stoptest();
			//List<USER> listUser= [SELECT Id,Nos_Lead_Assigned__c FROM USER WHERE Id=:u.Id];
			//System.assertEquals(listUser[0].Nos_Lead_Assigned__c, 0);
		
    }

}