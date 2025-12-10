@isTest
public class Batch_PastDueUpdateTest {
@testSetup
    static void setupData()
    { List<Master_Config__c> customSet1=new List<Master_Config__c>();
        customSet1.add(new Master_Config__c(Name='PastdueupdateA',FieldName__c='Account_Status__c',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Active'));
        customSet1.add(new Master_Config__c(Name='PastdueupdateB',QueryText__c='Total_Past_Due__c > 0'));
      customSet1.add(new Master_Config__c(Name='PastdueupdateC',QueryText__c='Parentid = null'));
        customSet1.add(new Master_Config__c(Name='PastdueupdateD',FieldName__c='Type',FieldOperator__c='=',FieldType__c='String',FieldValue__c='Customer'));
        
        customSet1.add(new Master_Config__c(Name='PastdueupdateQueryFilterLogic',FilterLogic__c='PastdueupdateA AND PastdueupdateB AND PastdueupdateC AND PastdueupdateD'));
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
        
    }
     @isTest
    public static void updatepastdue ()
    {   
        Account acc = new Account(name='test11',accountnumber='511321332',segment__c='Enterprise', Account_Status__c ='Active', Total_Past_Due__c =500, Parentid = null ,Type='Customer');
        insert acc;
      /* recurly_v2__Subdomain_Names__c sub= new recurly_v2__Subdomain_Names__c();
        sub.recurly_v2__Description__c='test subdoamin';
        sub.Name='Test';
        insert sub;
     if(sub != null){
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Status__c='Active',recurly_v2__Subdomain__c='Test3',recurly_v2__Subdomain_Name__c=sub.id);
        insert rAcc;
     
        recurly_v2__Recurly_Invoice__c rInv = new recurly_v2__Recurly_Invoice__c(recurly_v2__InvoiceID__c='12334',recurly_v2__Account__c=acc.id,recurly_v2__Status__c='Past Due',recurly_v2__Recurly_Account__c=rACC.id);
        insert rInv;
        
        rInv.Invoice_Past_Due__c=True;
        update rInv;
        
        rInv.recurly_v2__Due_At__c=datetime.now().adddays(-61);
        update rInv;
        
        rInv.recurly_v2__Status__c='Paid';
        update rInv;
     } */
        test.startTest();
        Batch_PastDueUpdate shn = new Batch_PastDueUpdate(); 
        database.executeBatch(shn );
        
        Batch_PastDueUpdate sh1 = new Batch_PastDueUpdate();

String sch = '0 0 23 * * ?';
        system.schedule('Test Past due Check', sch, sh1); 
        test.stopTest();
        
    }
}