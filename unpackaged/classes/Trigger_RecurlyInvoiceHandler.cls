/**
Trigger handler class for Recurly Invoice
**/
Public Class Trigger_RecurlyInvoiceHandler
{
    
    //Update Last Billed on date on related account
    public  static void updateAccount(List<recurly_v2__Recurly_Invoice__c> triggerNew,Map<id,recurly_v2__Recurly_Invoice__c>oldMap)
    {
        List<recurly_v2__Recurly_Invoice__c> lstRInv = new List<recurly_v2__Recurly_Invoice__c>();
        Map<Id,Account> mapAcc;
        Map<Id,Account> mapAcc2;
        Set<Id> setAccIds = new Set<Id>();
        Set<Id> setAccIds2 = new Set<Id>();
        Set<Id> setAccIds3 = new Set<Id>();
        String Recacc1;
        String Recacc2;
        String Recacc3;
        String Recacc4;
        List<Account> AccListtoupdate  =New List<Account>();
        
        for(recurly_v2__Recurly_Invoice__c rInv : triggerNew)
        {
            Set<Id> recinvIds = new Set<Id>();
            Set<Id> recinvIds2 = new Set<Id>();
            Id caserecord;
            Id invoiceIdRec;
            String DateEx;
            String DateNew;
            String Recacc9;
            String Recacc5;
            if(rInv.recurly_v2__Account__c<>null && (oldmap==null || rInv.recurly_v2__Account__c<>oldMap.get(rInv.id).recurly_v2__Account__c))
            {
                setAccIds.add(rInv.recurly_v2__Account__c);
                lstRInv.add(rInv);
            }           
            
        }
        
        if(!setAccIds.isempty())
        {
            List<Account > acclistloop =New List<Account>();
            
            acclistloop=[select id,last_billed_on__c from account where id in: setAccIds];
            mapAcc = new Map<Id,Account>(acclistloop);
            for(recurly_v2__Recurly_Invoice__c rInv : lstRInv)
            {
                Account objAcc = mapAcc.get(rInv.recurly_v2__Account__c);
                
                if(rInv.recurly_v2__Account__c<>null)
                {
                    date dt;
                    date dtnow;
                    dt = (rInv.createddate).date();                
                    if(objAcc.last_billed_on__c==null)
                    {
                        objAcc.last_billed_on__c = date.today();
                    }
                    else if(objAcc.last_billed_on__c<dt)
                    {
                        objAcc.last_billed_on__c=dt;
                    } 
                }            
                
            }
            update mapAcc.values();
        }        
        
    }
    
    //Reset Past Due Email Alert flags on Recurly account
    Public static void resetRecurlyEmailFlags(List<recurly_v2__Recurly_Invoice__c> triggerNew, Map<id,recurly_v2__Recurly_Invoice__c>oldMap)
    {
        Set<id> setRAccId = new Set<Id>();
        Set<id> setRAccId1 = new Set<Id>();
        Set<id> Caseaccid = new Set<Id>();
        
        List<recurly_v2__Recurly_Account__c> lstRAcctoUpdate = new List<recurly_v2__Recurly_Account__c>();
        Date dt;
        Date dtnow;
        Set<id> Invid1 = new Set<Id>();
        Set<id> Invid2 = new Set<Id>();
        for(recurly_v2__Recurly_Invoice__c objRInv : triggerNew)
        { 
            Id caserecord;
            Id invoiceIdRec;
            String Recacc1;
            String Recacc2;
            if(objRInv.Recurly_Account_Status__c=='Active' && (oldMap.get(objRInv.id).recurly_v2__Due_At__c<>objRInv.recurly_v2__Due_At__c ||(oldMap.get(objRInv.id).recurly_v2__Status__c<>objRInv.recurly_v2__Status__c && (objRInv.recurly_v2__Status__c=='Paid' || objRInv.recurly_v2__Status__c=='Failed'))))
            {
                setRAccId.add(objRInv.recurly_v2__Recurly_Account__c);
            }
        }
        
        
        
        if(!setRAccId.isempty())
        {
            //get all >60 past due invoices
            Map<id,recurly_v2__Recurly_Account__c> mapReAcc = new Map<id,recurly_v2__Recurly_Account__c>([select id,(select id from recurly_v2__Recurly_Invoices__r where Invoice_Past_Due_Age__c>=60) from recurly_v2__Recurly_Account__c where id in: setRAccId]);
            
            for(recurly_v2__Recurly_Account__c objRAcc: [select id,Cancellation_Case_Created_90_Days__c,Past_Due_Email_Sent_10Days__c,Past_Due_Email_Sent_30Days__c,Recurly_Past_Due_45_Days__c,Suspension_Email_Sent_60_Days__c,Suspension_Status__c from recurly_v2__Recurly_Account__c where id in: setRAccId and (Past_Due_Email_Sent_10Days__c=true OR Past_Due_Email_Sent_30Days__c=true or Recurly_Past_Due_45_Days__c=true or Suspension_Email_Sent_60_Days__c=true or Suspension_Status__c='User Access Suspended')])
            {
                
                objRAcc.Past_Due_Email_Sent_10Days__c=false;
                objRAcc.Past_Due_Email_Sent_30Days__c=false;
                objRAcc.Recurly_Past_Due_45_Days__c=false;               
                objRAcc.Suspension_Email_Sent_60_Days__c=false;
                objRAcc.Cancellation_Case_Created_90_Days__c=false;
                
                if(mapReAcc.get(objRAcc.id).recurly_v2__Recurly_Invoices__r.size()==0 &&  objRAcc.Suspension_Status__c=='User Access Suspended')
                {                    
                    objRAcc.Suspension_Status__c='Processing Reactivation';
                }
                lstRAcctoUpdate.add(objRAcc);
            }
            
            if(!lstRAcctoUpdate.isempty())
            {
                update lstRAcctoUpdate;
            }
        }
    }
    
    //Closed related case from  Invoice
    public  static void closeRelatedCase(List<recurly_v2__Recurly_Invoice__c> triggerNew,Map<id,recurly_v2__Recurly_Invoice__c>oldMap)
    {
        Set<Id> setAccIds = new Set<Id>();
        String Status ;
        Set<Id> setAccIds2 = new Set<Id>();
        List<Case> lstCase=new List<Case>();
        List<CaseComment> lstCaseComment= new List<CaseComment>();
        String Casestatus;
        String Invoicestatus;
        Date Datenow;
        Date DateCase;
        Set<id> Invid1 = new Set<Id>();
        Set<id> Invid2 = new Set<Id>();
        
        Set<Id> setAccIds3 = new Set<Id>();
        for(recurly_v2__Recurly_Invoice__c rInv : triggerNew)
        {
            Id caserecord;
            Id invoiceIdRec;
            if(rInv.recurly_v2__Account__c<>null && (rInv.recurly_v2__Status__c<>oldMap.get(rInv.id).recurly_v2__Status__c) && (rInv.recurly_v2__Status__c=='Paid'|| rInv.recurly_v2__Status__c=='Closed' || rInv.recurly_v2__Status__c=='Failed' || rInv.recurly_v2__Status__c=='voided') && rInv.Recurly_Account_Status__c=='Active' )
            {
                setAccIds.add(rInv.recurly_v2__Account__c);
            } 
        }
        
        if(!setAccIds.isempty()){
            for(Account objAcc: [select id,Name,(Select id,status from cases WHERE Type='Support' AND (Case_Reason_dependent__c='Billing' OR Case_Reason_dependent__c='Cancellation') AND Modules__c='Past Due' AND isClosed=false ),(Select id FROM recurly_v2__Recurly_Invoices__r WHERE recurly_v2__Status__c='Past Due' ) from account where id in: setAccIds ]){
                if(objAcc.recurly_v2__Recurly_Invoices__r.size()==0){
                    if(objAcc.cases.size()>0 ){
                        for(Case cs:objAcc.cases){
                            cs.status='Closed';
                            lstCase.add(cs);
                            lstCaseComment.add(new CaseComment(ParentId = cs.Id,CommentBody = Label.Past_Dues_Case_comment));
                        }
                    }
                } 
            }
            try{
                
                insert lstCaseComment;
                update lstCase;
                
            }
            catch(Exception ex){
                
                batchProcessUtil.sendErrorNotificationEmail ('Trigger_RecurlyInvoiceHandler:closeRelatedCase', 'Exception is :'+ex.getMessage()+'-'+ex.getStackTraceString());
                Log.get().add(ex, 'Trigger_RecurlyInvoiceHandler.closeRelatedCase');
            }
        }        
        
    }   
    public  static void Accountcalculation(List<recurly_v2__Recurly_Invoice__c> triggerlist){
        Set<Id> recaccIdSet = new Set<id>();
        Set<Id> reaccidset2 =new Set<id>();
        Set<Id> reaccidset3 =new Set<id>();
        Set<Id> reaccidset4 =new Set<id>();
        Boolean result2;
        Boolean result;
        
        
        if(triggerlist != null && triggerlist.size() >0){
            for(recurly_v2__Recurly_Invoice__c objreci : triggerlist){
                if(objreci.recurly_v2__account__c != null){
                    recaccIdSet.add(objreci.recurly_v2__account__c);
                    reaccidset3.add(objreci.recurly_v2__account__c);
                }   
            }
        } 
        Map<id, Account> RecaccMapToUpdate = new Map<id, Account >();
        Map<id, Account> RecaccMapToUpdate2 = new Map<id, Account >();
        //List<recurly_v2__Recurly_Invoice__c> Listrecurlyinvoice=[SELECT id, isdeleted , recurly_v2__account__c, recurly_v2__status__c,recurly_v2__due_at__c FROM recurly_v2__Recurly_Invoice__c WHERE isDeleted = false AND recurly_account_status__c = 'Active'  and recurly_v2__account__c in :recaccIdSet];
        List<AggregateResult> reslist1 =New List<AggregateResult>();
        reslist1=  [SELECT count(id) con,  recurly_v2__Account__c from  recurly_v2__Recurly_Invoice__c WHERE isDeleted = false AND recurly_account_status__c = 'Active' AND recurly_v2__status__c = 'Paid' and recurly_v2__Account__c in :recaccIdSet GROUP BY recurly_v2__Account__c ];
        if(reslist1 != null && reslist1.size() > 0){ 
            for(AggregateResult res : reslist1){
                RecaccMapToUpdate.put((Id)res.get('recurly_v2__Account__c'),new Account(Id=(Id)res.get('recurly_v2__Account__c'),of_Paid_Invoices__c=(Integer)res.get('con'))); 
                reaccidset2.add((Id)res.get('recurly_v2__Account__c'));
            }
        }
        //accountset.removeAll(accountset2);
        
        if(reslist1 != null && reslist1.size() > 0) { 
            result=  recaccIdSet.removeAll(reaccidset2);
        }
        
        if(recaccIdSet !=null && recaccIdSet.size()>0){
            for(id idSet:recaccIdSet){ 
                RecaccMapToUpdate.put((Id)idSet,new Account(Id=(Id)idSet,of_Paid_Invoices__c=0)); 
            }
        }
        
        
        List<AggregateResult> reslist2= New List<AggregateResult>();
        reslist2=  [SELECT sum(total_due__c) con,  recurly_v2__account__c from  recurly_v2__Recurly_Invoice__c WHERE isDeleted = false AND recurly_v2__status__c = 'Past Due' AND recurly_v2__due_at__c <= TODAY AND recurly_account_status__c = 'Active'  and recurly_v2__Account__c in :reaccidset3 GROUP BY recurly_v2__account__c ];
        if(reslist2 != null && reslist2.size() > 0){ 
            for(AggregateResult res : reslist2) {  
                RecaccMapToUpdate2.put((Id)res.get('recurly_v2__Account__c'),new Account(Id=(Id)res.get('recurly_v2__Account__c'),Total_Past_Due__c=(Decimal)res.get('con'))); 
                reaccidset4.add((Id)res.get('recurly_v2__Account__c'));
            }
        }
        
        if(reslist2 != null && reslist2.size() > 0) {
            result2=  reaccidset3.removeAll(reaccidset4); 
        }
        if(reaccidset3 !=null && reaccidset3.size()>0){
            for(id idSet:reaccidset3){ 
                RecaccMapToUpdate2.put((Id)idSet,new Account(Id=(Id)idSet,Total_Past_Due__c=0)); 
            }
        }
        try{
            if(RecaccMapToUpdate !=null && RecaccMapToUpdate.size()>0){
                update RecaccMapToUpdate.values();
            }
            if(RecaccMapToUpdate2 !=null && RecaccMapToUpdate2.size()>0){
                update RecaccMapToUpdate2.values();
            }
        }catch(DmlException de){
            System.debug(de);
        }
    }
    
}