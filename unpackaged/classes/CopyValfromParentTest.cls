@isTest
private class CopyValfromParentTest {
    @testSetup
    static void setupTestData (){
        List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='False'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        
        Execution_Batch_Size__c copyValBatchSize= new Execution_Batch_Size__c(Name='Copy Val Child Batch Size',Batch_Size__c=999) ;
        insert copyValBatchSize;
        Account accObj = new Account(Segment__c='Small Business',account_status__c='Active',Name='Test Account', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj; 
        
        Account accObj2 = new Account(Segment__c='Small Business',onboard_status__c='Pending',parentid=accObj.id,account_status__c='Active',Name='Test Child',actual_locations__c=1);
        insert accObj2;
    }
    
    //call CopyValfromParent from Trigger
    static testMethod void myUnitTest() { 
        
        Account accObj=[Select Id,Segment__c from ACCOUNT WHERE Name='Test Account'];
        accObj.Segment__c='Channel';
        
        Account accObj1 = new Account(parentId =accObj.Id, Segment__c='Small Business',account_status__c='Active',Name='Test Account9', Onboard_Implemented_O__c=System.today().addDays(-5));
        insert accObj1;
        
        update accObj;
        test.starttest();
        String queryFlds;
                List < String > fldNms = new List < String > ();
                List < Copy_Parent_Values__mdt > lstCopy = [select field_name__c from Copy_Parent_Values__mdt];
                Map < Id, String > mapfldAccId = new Map < Id, String > ();
                
                for (Copy_Parent_Values__mdt objCP: lstcopy) {
                    queryFlds = queryFlds == null ? objCP.field_name__c + ',' + 'parent.' + objCP.field_name__c : queryFlds + ',' + objCP.field_name__c + ',' + 'parent.' + objCP.field_name__c;
                    fldNms.add(objCP.field_name__c);
                }
		Set<Id> accIds = new Set<Id>();
        Set<Id> parIds = new Set<Id>();
        String query = 'Select Id, Name, '+queryFlds+ ' FROM Account'; 
        for(Account acc:database.query(query)){ 
            accIds.add(acc.Id);
            parIds.add(acc.ParentId);
            for(String fldNm : fldNms){
                if (mapfldAccid.get(acc.id) != null) {
                    mapfldAccid.put(acc.id, mapfldAccid.get(acc.id) + ',' + fldNm);
                } else
                    mapfldAccId.put(acc.id, fldNm);
            }            
        }
       
        CopyValfromParent cvp =new CopyValfromParent(accIds, parIds, queryflds, fldNms, mapfldAccId, null);
          System.enqueueJob(cvp);
        CopyValfromParent cvp1 =new CopyValfromParent(parIds, queryflds, fldNms);
          System.enqueueJob(cvp1);
        Test.stoptest();
    }
    
}