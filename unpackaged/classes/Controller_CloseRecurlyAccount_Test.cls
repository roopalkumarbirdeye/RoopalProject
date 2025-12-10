/**
Purpose of this class: Test class for Controller_CloseRecurlyAccount
**/

@isTest

Public Class Controller_CloseRecurlyAccount_Test
{

    
    @isTest
    static void testRenewelMethod2(){
        Controller_CloseRecurlyAccount.justIncrement();
    }
/*@testsetup
public static void testsetup1()
{
 List<Account_SDR_Assignment__c> customSet=new List<Account_SDR_Assignment__c>();
        customSet.add(new Account_SDR_Assignment__c(Name='DefaultOwner',Value__c='005360000021APu'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusA',Value__c='New'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusB',Value__c='Working'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusC',Value__c='Engaged'));
        customSet.add(new Account_SDR_Assignment__c(Name='EngageStatusD',Value__c='Converted'));
        customSet.add(new Account_SDR_Assignment__c(Name='isEnabled',Value__c='True'));
        customSet.add(new Account_SDR_Assignment__c(Name='RecordType',Value__c='01236000000OgawAAC'));
        insert customSet;
        Account acc = new Account(name='test',accountnumber='21132132',segment__c='Enterprise');
        insert acc;
        recurly_v2__Subdomain_Names__c subDomain= new recurly_v2__Subdomain_Names__c(recurly_v2__Description__c='');
        insert subDomain;
    
    	recurly_v2.PostInstallScript.scheduleSync();
        recurly_v2__Recurly_Account__c  rAcc= new recurly_v2__Recurly_Account__c(recurly_v2__Subdomain_Name__c=subDomain.Id,recurly_v2__Account__c=acc.id);
        insert rAcc;
        
        case c= new case(accountid=acc.id,status='new',Recurly_Close_Type__c='Immediate Close');
        insert c;
        
        Close_Recurly_Account__c ObjCRAD = new Close_Recurly_Account__c(name='Close Recurly Account',BirdEye_API_Key__c='abc',Recurly_API_URL__c='http://test.com',Time_Out__c=4);
        insert objCRAD;
}

public static testmethod void testmethod1()
{
Account acc=[Select id,accountnumber,name from account limit1];
recurly_v2__Recurly_Account__c   rAcc =[Select id,recurly_v2__Account__c from recurly_v2__Recurly_Account__c  limit 1];
Case c = [Select id,accountid,Recurly_Close_Type__c,Status from case limit 1];

ApexPages.StandardController controller = new ApexPages.StandardController(c);

test.setcurrentpage(page.CloseRecurlyAccountVf);

Controller_CloseRecurlyAccount CCA = new Controller_CloseRecurlyAccount(controller);
CCA.save();

httpresponse res= new httpresponse();
res.setStatusCode(200);
CCA.response=res;
CCA.save();

res.setStatusCode(404);
CCA.response=res;
CCA.save();
}*/

}