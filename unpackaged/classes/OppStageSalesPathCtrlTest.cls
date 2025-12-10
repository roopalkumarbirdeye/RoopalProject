@isTest
private class OppStageSalesPathCtrlTest {

    @testsetup
    public static Void testsetup()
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
        
        Account acc = new Account(name='Test',segment__c='Mid Market',Subscription_Plan__c='Enterprise Edition, Annual Billing',Onboard_Status__c='Implemented',Onboard_Scheduled_For__c=datetime.now().date(),Onboard_Rep__c=userinfo.getuserid());
        Insert acc;
        
        List<Opportunity> listOpps = new List<Opportunity>();
        Opportunity opp = new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp',Stagename='1. Qualify',CloseDate=datetime.now().date());
     	listOpps.add(opp);
        
        Opportunity opp1 = new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp-upsell',Stagename='1. Qualify',CloseDate=datetime.now().date());
     	listOpps.add(opp1);
        
        Opportunity opp2 = new Opportunity(Accountid=acc.id,Term__c='Annual',name='Test Opp2',Stagename='1. Qualify',CloseDate=datetime.now().date(), Type = 'New Business');
     	listOpps.add(opp2);
        
        insert listOpps;
        
       	Opp_team_config__c otc = new opp_team_config__c(name='Other',opportunity_team__c='Inbound Marketing');
        insert otc;        
    }
    
    static testMethod void getFieldSetNameTest(){        
        
        Test.startTest();
        Opportunity opp=[Select id, name,Stagename from Opportunity WHERE Name='Test Opp'];
        OppStageSalesPathCtrl.getFieldSetName(opp.Stagename,opp.id);
        OppStageSalesPathCtrl.getOppStage(opp.id);
        OppStageSalesPathCtrl.updateOppStageValue('3. Demo',opp.id);
        Test.StopTest(); 
    } 
    
    
    @isTest
    static void testGetPreviousStageName(){        
        
        Test.startTest();
       	Opportunity opp=[Select id, name,Type, StageName from Opportunity WHERE Name='Test Opp2'];
        opp.Type = 'New Business';
        opp.StageName = 'Closed Lost';
        update opp; 
        OppStageSalesPathCtrl.getPreviousStageName(opp.Id);
        Test.stopTest(); 
    }
    
}