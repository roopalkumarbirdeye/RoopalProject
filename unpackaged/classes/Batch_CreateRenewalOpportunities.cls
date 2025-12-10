/**
Purpose of class: Create Renewal Opp in advance before service contract expires
Modified By: Faisal Khan
**/


public class Batch_CreateRenewalOpportunities {
    public static string message = 'remove class';
    public static void justIncrement(){
        Integer i = 0;
    }
   
}
/*global class Batch_CreateRenewalOpportunities implements Database.Batchable<sObject>,Database.Stateful  {
    

    public Date threeMonth;
    public Date sixMonth;

    public string query;
    public string subQuery;
    global List<String> exception_List = new List<String>();
    Map<Id,Boolean> mapofActive=new Map<Id,Boolean>();
    public  Date today {
        get {return today == null ? Date.today() : 
            today;}
        set;}

    global Batch_CreateRenewalOpportunities ()

    {
        
        Map<String,OwnerConfiguration__c> custsetMap=OwnerConfiguration__c.getall();  
        For(User userobj:[Select Id,isactive from User where isactive=:true]){
            mapofActive.put(userobj.id,True);
        }

        threeMonth = datetime.now().dategmt().addmonths(3);
        sixMonth=datetime.now().dategmt().addmonths(6);
        
        
        query='Select id,AccountId,Account.OwnerId,Account.Name,Account.CC_Rep__c,Payment_Term__c,Payment_Mode__c,Tax,Account.Customer_Segment__c,MRR__c,Prior_MRR__c,ContractNumber,ActivationDate,startdate,enddate,OwnerId,ContactId,BillingStreet,BillingCity,BillingState,BillingCountry,BillingPostalCode,Pricebook2id,term  FROM  ServiceContract WHERE '; 

        query=BatchProcessUtil.initQuery(query,'ServiceContractData','Query');

        system.debug('Query===='+query);  

    } 

    global Database.QueryLocator start(Database.BatchableContext BC){

        system.debug('threeMonth=='+threeMonth);
        return Database.getQueryLocator(query); 

    }

    global void execute(Database.BatchableContext BC, List<ServiceContract> scope)

    {   
        Opportunity objOpp;
        Set<id> Setofacc =new Set<Id>();
        List<Opportunity> opportunitiesToInsert=new List<Opportunity>();
        Map<Id,Opportunity> mapOfaccOpp=new Map<Id,Opportunity>();
   //     Id DiretRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct').getRecordTypeId();
        Id DirectSmallBusId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - Small Business').getRecordTypeId();
        Id DirectUpmarketId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Direct - UpMarket').getRecordTypeId();
        Id ChannelRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();


        
        for(ServiceContract sc:scope){
            Setofacc.add(sc.AccountId);
        }

        For(Opportunity opp:[Select Id,AccountId from Opportunity where accountId In:Setofacc and isclosed=false and Type='Renewal']){
            
            mapOfaccOpp.put(opp.AccountId,opp);
        }
        
        try
        {
            for(ServiceContract sc:scope){              
                If(!mapOfaccOpp.containsKey(sc.AccountId)){
                    objOpp = new Opportunity();
                    String Quarter;
                    
                    If(today.month()==1 || today.month()==2 ||  today.month()==3){
                        Quarter='Q1';
                    }
                    else If(today.month()==4 ||  today.month()==5 ||  today.month()==6){
                        Quarter='Q2';
                    }
                    else If(today.month()==7 ||  today.month()==8 ||  today.month()==9){
                        Quarter='Q3';
                    }
                    else If(today.month()==10 ||  today.month()==11 ||  today.month()==12){
                        Quarter='Q4';
                    }
                    
                    objOpp.Name=sc.Account.Name+' Renewal '+Quarter+' '+Date.today().year();
                    objOpp.type='Renewal';
                    //objOpp.Previous_MRR__c=sc.MRR__c;
                    objOpp.Previous_MRR__c=sc.Prior_MRR__c;
                    if(sc.Account.Customer_Segment__c=='Small Business'){
                        objOpp.recordtypeid = DirectSmallBusId;

                    }
                    else if(sc.Account.Customer_Segment__c=='Mid Market' || sc.Account.Customer_Segment__c=='Enterprise' || sc.Account.Customer_Segment__c=='Commercial'){
                        objOpp.recordtypeid = DirectUpmarketId;
                    }
                    else if(sc.Account.Customer_Segment__c=='Channel'){
                        objOpp.recordtypeid = ChannelRecordTypeId;

                    }
                    
                    if(sc.Account.CC_Rep__c!=null && mapofActive.containsKey(sc.Account.CC_Rep__c) && mapofActive.get(sc.Account.CC_Rep__c)){
                        objOpp.OwnerId=sc.Account.CC_Rep__c;
                    }
                    else if(sc.Account.OwnerId!=null && mapofActive.containsKey(sc.Account.OwnerId) && mapofActive.get(sc.Account.OwnerId)){
                        objOpp.OwnerId=sc.Account.OwnerId;
                    }
                    
                    else{
                        if(sc.Account.Customer_Segment__c=='Small Business'){
                            OwnerConfiguration__c myCS1 = OwnerConfiguration__c.getValues('RenewalSMBOwner');
                            If(mapofActive.get(myCS1.OwnerId__c)){
                                objOpp.OwnerId=myCS1.OwnerId__c;
                            }

                        }
                        
                        else if(sc.Account.Customer_Segment__c=='Mid Market'){

                            OwnerConfiguration__c myCS1 = OwnerConfiguration__c.getValues('RenewalMMOwner');
                            If(mapofActive.containsKey(myCS1.OwnerId__c) && mapofActive.get(myCS1.OwnerId__c)){
                                objOpp.OwnerId=myCS1.OwnerId__c;
                            }
                        }
                        else if(sc.Account.Customer_Segment__c=='Commercial'){

                            OwnerConfiguration__c myCS1 = OwnerConfiguration__c.getValues('RenewalComOwner');
                            If(mapofActive.containsKey(myCS1.OwnerId__c) && mapofActive.get(myCS1.OwnerId__c)){
                                objOpp.OwnerId=myCS1.OwnerId__c;
                            }
                        }
                       
                       
                        else if(sc.Account.Customer_Segment__c=='Enterprise'){

                            OwnerConfiguration__c myCS1 = OwnerConfiguration__c.getValues('RenewalEnterPriseOwner');
                            If(mapofActive.containsKey(myCS1.OwnerId__c) && mapofActive.get(myCS1.OwnerId__c)){
                                objOpp.OwnerId=myCS1.OwnerId__c;
                            }
                        }
                        else if(sc.Account.Customer_Segment__c=='Channel'){
                            OwnerConfiguration__c myCS1 = OwnerConfiguration__c.getValues('RenewalChannelOwner');
                            If(mapofActive.containsKey(myCS1.OwnerId__c) && mapofActive.get(myCS1.OwnerId__c)){
                                objOpp.OwnerId=myCS1.OwnerId__c;
                            }
                        }
                    }
                    
                    objOpp.Accountid=sc.AccountId;
                    objOpp.StageName='Qualify';
                    objOpp.CloseDate=sc.Enddate;
                    objOpp.business_Contact__c=sc.ContactId;
           //         objOpp.Payment_Mode__c=sc.Payment_Mode__c;
          //          objOpp.Payment_Term__c=sc.Payment_Term__c;
                    objOpp.Auto_Renewal__c=false;
           //         objOpp.Is_Auto_Created__c=true;
                    opportunitiesToInsert.add(objOpp);

                }

            }
            if(opportunitiesToInsert.size()>0){
                List<database.saveresult> results= database.insert(opportunitiesToInsert,false);
            }
        } 
        catch(Exception e)
        {

            exception_List.add(e.getMessage()+'\n'+e.getStackTraceString()); 
			Log.get().publish(e, 'Batch_CreateRenewalOpportunities.execute');
        } 
		
    }

    global void finish(Database.BatchableContext BC){    

       if(!exception_List.isempty()){

            batchProcessUtil.sendErrorNotificationEmail ('Batch_CreateRenewalOpportunities ', String.join(exception_List,'\n'));

        }

    } 

} */