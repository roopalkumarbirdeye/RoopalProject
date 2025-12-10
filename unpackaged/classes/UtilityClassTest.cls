@isTest
public class UtilityClassTest{
    
    @isTest
    static void testConvertToUSD(){
        UtilityClass uc = new UtilityClass();
        uc.convertToUSD('USD', 2000.00);
    }
    
    @isTest
    static void testUpdatChannelForDowngradedReMQLedLead(){
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;
        
        List<Lead> lstToBeInsert = new List<Lead>();//Status == 'New'
        Map<Id,Lead> oldMap = new Map<Id,Lead>();
        Lead leadObj= new Lead( LastName = 'Tester Dental67', Auto_Assignment__c = true, LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'teste656r@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        lstToBeInsert.add(leadObj);
        insert lstToBeInsert;
        Lead leadObj2= new Lead( LastName = 'Tester Dental67', Auto_Assignment__c = true, LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='bing',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'teste656r@test.com', Status = 'Downgrade',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        oldMap.put(leadObj.Id, leadObj2);
        UtilityClass.updatChannelForDowngradedReMQLedLead(lstToBeInsert, oldMap);
    }
    
    @isTest
    static void testUpdateparseProducts(){
        FeatureWrapper feaWrapper = new FeatureWrapper();
        FeatureWrapper.presenceOpted s1 = new FeatureWrapper.presenceOpted();
        s1.enabled = 3;
        s1.price = 4;
        s1.included = 4;
        s1.minimumUnit= 3;
        s1.unit = 5;
        
        feaWrapper.websiteIntegration = 1;
        // feaWrapper.isSocialEnabled
        UtilityClass.parseProducts(feaWrapper);
        UtilityClass.httpCallouts('https://BirdEye.com','Get');
        
    }
    
    @isTest
    static void testUpdateChannel(){
        List<Sub_Industry__c> SIList1 = new List<Sub_Industry__c>{
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Hats', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Bikes', Industry__c = 'Retail' ),
            new Sub_Industry__c ( Active__c = 'Yes', Name = 'Fashion', Industry__c = 'Retail' )
        };
        insert SIList1;
        
        List<Lead> lstToBeInsert = new List<Lead>();
        List<Lead> lstToBeInsert2 = new List<Lead>();
        Lead leadObj= new Lead( LastName = 'Test Dental',status='Downgrade- Bad/Data',website='www.google.com',LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='DIRECT',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'tester@test.com',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404', Lead_Medium__c = 'ORGANIC', Lead_Sub_Campaign__c = 'FREE PROFILES');
        lstToBeInsert.add(leadObj);
        Lead leadObj2= new Lead( LastName = 'Tester Dental67', Auto_Assignment__c = true,LT_MQL_Date_Time__c=datetime.now().adddays(-10),MQL_DateTime__c=datetime.now().adddays(-5),LeadSource='Web Lead',Lead_Campaign__c ='BDR_GENERATED',Marketing_Channel__c='Direct', Company = 'Testco', Email = 'teste656r@test.com', Status = 'New',industry__c='Retail',Sub_Industry1__c=SIList1.get(0).id,business_location__c=2,zip_code__c='90404');
        lstToBeInsert2.add(leadObj2);
        
        UtilityClass.updateChannel(lstToBeInsert, 'Lead');
        UtilityClass.updateChannel(lstToBeInsert2, 'Lead');
    }
    
}