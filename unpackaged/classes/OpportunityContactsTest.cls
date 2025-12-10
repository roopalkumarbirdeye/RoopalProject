@isTest
private class OpportunityContactsTest {
    
    @testsetup
    Public static Void testsetup()
    {
        List<Master_Config__c> customSet1=new List<Master_Config__c>();
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchA',FieldName__c='Account_Status__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Active'));
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchB',FieldName__c='Type',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Customer'));
         customSet1.add(new Master_Config__c(Name='Exclude_ChildCalculation',FieldValue__c=UserInfo.getUserId()));
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchC',QueryText__c='Parentid = null'));
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchD',FieldName__c='Auto_Renew__c',FieldOperator__c='=',FieldType__c='Boolean',FieldValue__c='True'));
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchE',QueryText__c='Current_Contract_End_Date__c = THIS_QUARTER'));
         customSet1.add(new Master_Config__c(Name='CustomerSegmentbatchQueryFilterLogic',FilterLogic__c='CustomerSegmentbatchA AND CustomerSegmentbatchB AND CustomerSegmentbatchC AND ( NOT(CustomerSegmentbatchD AND CustomerSegmentbatchE))'));
         
         insert customSet1; 
        
         List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
         customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
         customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
         customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
         customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
         insert customSet;
        
        Account acc = new Account(name='Test',BillingStreet='136 East 64th St., Ste. 1C',BillingCity='New York City',BillingState='New York',BillingCountry='United States',BillingPostalCode='10065',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc;
        
        //Create a contact
        Contact objContact = UtilTestDataCreation.createConRecords(1, acc).get(0);
        objContact.Email = 'om.shankar@birdeye.com';
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        insert objContact;
        /*Contact objContact = new Contact();
        objContact.FirstName = 'user';
        objContact.LastName = 'test';
        objContact.Email = 'om.shankar@birdeye.com';
        objContact.Phone = '9111111122';
        objContact.mobilePhone = '9122111122';
        objContact.accountid= acc.id;
        objContact.title='Implementation POC';
        objContact.campaign_name__c='Chatbot AI';
        insert objContact;*/
        
        List<Opportunity> lstOpportunity=new List<Opportunity>();
        
        lstOpportunity.add( new Opportunity(Accountid=acc.id,Billing_Frequency__c='Monthly',Subscription_Months__c=12,Invoice_Billing__c=true,Payment_Mode__c='ACH',Contract_Start_Date__c=system.today(),Contract_End_Date__c=Datetime.now().dategmt().addMonths(12),Type='New Business',Term__c='Annual',name='Test Opp Contarct',Stagename='Qualify',CloseDate=datetime.now().date()));
        
        
        insert lstOpportunity;
        
        Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc; 
        
    }
    
    private static  testmethod void testGetOppContactRole(){
         
        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct' limit 1];
        System.debug('oppObj---->'+oppObj);
        CONTACT conObj =[Select id, Name,email from CONTACT  WHERE Email='om.shankar@birdeye.com' limit 1];
        System.debug('oppObj---->'+conObj );
        Test.startTest();
            OpportunityContactRole  oppConRole=new OpportunityContactRole ();
            oppConRole.contactId=conObj.id;
            oppConRole.OpportunityId=oppObj.id;
        	oppConRole.Call_Types__c='Demo;';
            insert oppConRole;
            OpportunityContacts.getOppContactRole(oppObj.id,oppObj.stagename); //Nagaraju
        Test.stopTest();
    
    }
    
    private static  testmethod void testAccountContacts(){
         
        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct' limit 1];
        System.debug('oppObj---->'+oppObj);
        CONTACT conObj =[Select id, Name,email,AccountId from CONTACT  WHERE Email='om.shankar@birdeye.com' limit 1];
        System.debug('oppObj---->'+conObj );
        Test.startTest();
            OpportunityContactRole  oppConRole=new OpportunityContactRole ();
            oppConRole.contactId=conObj.id;
            oppConRole.OpportunityId=oppObj.id;
        	oppConRole.Call_Types__c='Demo;';
            insert oppConRole;
            OpportunityContacts.accountContacts(oppObj.id);
        	OpportunityContacts.updateOpportunity(oppObj.id,'Demo;');
        Test.stopTest();
    
    }
    
    private static  testmethod void testGetRolePickListValues(){
        OpportunityContacts.getPickListValuesIntoList();
        OpportunityContacts.getRolePickListValues();
    }
    
    private static  testmethod void testSaveConRole(){
         
        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct' limit 1];
        System.debug('oppObj---->'+oppObj);
        CONTACT conObj =[Select id, Name,email from CONTACT  WHERE Email='om.shankar@birdeye.com' limit 1];
        System.debug('oppObj---->'+conObj );
        Test.startTest();
            OpportunityContactRole  oppConRole=new OpportunityContactRole ();
            oppConRole.contactId=conObj.id;
            oppConRole.OpportunityId=oppObj.id;
        	oppConRole.Call_Types__c='Demo;';
            oppConRole.Role='Economic buyer: Owner, CEO, COO';
            oppConRole.Meeting_Held_On__c = system.today();
            insert oppConRole;
            
        	//OpportunityContacts.createEventonContactRole('['+Json.serialize(oppObj)+']','Demo'); //Nagaraju
        	OpportunityContacts.createEventonContactRole(OpportunityContacts.getOppContactRole(oppObj.id, 'Discovery'),'Demo',OpportunityContacts.getOppContactRole(oppObj.id, 'Discovery'), UserInfo.getUserId());
        
        Test.stopTest();
    
    }
    
    private static  testmethod void testcreateContractRole(){
        
        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct' limit 1];
        System.debug('oppObj---->'+oppObj);
        CONTACT conObj =[Select id, Name,email from CONTACT  WHERE Email='om.shankar@birdeye.com' limit 1];
        conObj.opportunity__c = oppObj.Id;
        System.debug('oppObj---->'+conObj );
        update conObj;
        Test.startTest();
            OpportunityContactRole oppConRole = new OpportunityContactRole ();
        
            /*oppConRole.contactId=conObj.id;
            oppConRole.OpportunityId=oppObj.id;
        	oppConRole.Call_Types__c='Demo;';
            insert oppConRole;*/
            conObj.LastName ='Test123';
        	conObj.Email = 'Test123@testmail.com';
         	conObj.title='Impl POC';
            conObj.campaign_name__c='Chatbot AI';
            conObj.Department__c = 'Sales';
            conObj.Seniority_Level__c  = 'Manager';
            conObj.id=null;
        OpportunityContacts.createContractRole(JSON.serialize(conObj), JSON.serialize(oppConRole), 'Demo;Discovery;', true);
        
        Test.stopTest();
    }
    
    private static  testmethod void testAddContactsRole(){
         
        Opportunity oppObj =[Select id, stagename from Opportunity WHERE Stagename='Qualify' AND Name='Test Opp Contarct' limit 1];
        System.debug('oppObj---->'+oppObj);
        CONTACT conObj =[Select id, Name,email,AccountId from CONTACT  WHERE Email='om.shankar@birdeye.com' limit 1];
        System.debug('oppObj---->'+conObj );
        Test.startTest();
            /*OpportunityContactRole  oppConRole=new OpportunityContactRole ();
            oppConRole.contactId=conObj.id;
            oppConRole.OpportunityId=oppObj.id;
        	oppConRole.Call_Types__c='Demo;';
            insert oppConRole;*/
        
        	String listContactWrapStr = OpportunityContacts.accountContacts(oppObj.id);
        	LIST<OpportunityContacts.ContactWrap> listContactWrap =  (LIST<OpportunityContacts.ContactWrap>) JSON.deserialize(listContactWrapStr,LIST<OpportunityContacts.ContactWrap>.class);
        	for(OpportunityContacts.ContactWrap conWrap: listContactWrap){
                conWrap.isChecked = true;
            }
        	OpportunityContacts.addContactsRole(JSON.serialize(listContactWrap),'Demo;', true);
        Test.stopTest();
    
    }
}