public class CpqOppUpdateQueueable implements Queueable,Finalizer,Database.AllowsCallouts {
    
    
    public set<Id> oppIds;
    public string sObjectNm;
    public list<Opportunity> oppsToUpdate = new List<Opportunity>();
    public list<Opportunity> makeCPQOPP = new List<Opportunity>();    
    public list<Opportunity> makeNonCPQOPP = new List<Opportunity>();
    public list<OpportunityLineItem> oppLinesToDelete = new List<OpportunityLineItem>();
    LIST<SBQQ__Quote__c> quoteToUpdate = new LIST<SBQQ__Quote__c>();
    /*public CpqOppUpdateQueueable(Set<id> oppIds,List<OpportunityLineItem> oppLinesToDelete, String sObjectNm) {
        this.oppIds = oppIds; 
        this.oppLinesToDelete = oppLinesToDelete;
        this.sObjectNm = sObjectNm; 
    }*/
    
    public CpqOppUpdateQueueable(Set<id> oppIds, String sObjectNm) {
        this.oppIds = oppIds; 
        this.sObjectNm = sObjectNm; 
    }
    
    public CpqOppUpdateQueueable(list<Opportunity> makeCPQOPP,list<Opportunity> makeNonCPQOPP) {
        this.makeCPQOPP = makeCPQOPP; 
        this.makeNonCPQOPP = makeNonCPQOPP;

    }

    public static void justIncrement(){
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
    
    public void execute(QueueableContext qc) {
        /*try{
            system.debug('CpqOppUpdateQueueable');
            if(sObjectNm == 'Opportunity'){
                if(oppIds.size()>0){
                    for(Opportunity opp : [Select id,Is_CPQ_Opp__c,Pricebook2Id,CPQ_Amount__c,Setup_Fees__c from Opportunity where Id in :oppIds]){
                        opp.Is_CPQ_Opp__c=false;
                        opp.Pricebook2Id='01s3600000404VuAAI';
                        opp.CPQ_Amount__c = 0;
                        opp.Setup_Fees__c = 0;
                        oppsToUpdate.add(opp);
                    }
                    
                    if(oppsToUpdate.size()>0){
                        system.debug('oppsToUpdate'+oppsToUpdate);
                        update oppsToUpdate;
                    }
                }  
            }
            SET<Id> oppId= new SET<Id>();
            LIST<Opportunity> recordToUpdate = new LIST<Opportunity>();
            
            if(makeCPQOPP.size()>0){
                //Non CPQ to CPQ
                for(Opportunity opp : makeCPQOPP){
                   
                   recordToUpdate.add(new Opportunity( Id =opp.Id, Is_CPQ_Opp__c=true,Pricebook2Id=opp.Opportunity_Sales_Segment__c!='Channel'?System.Label.CPQ_Direct_Pricebook_Id:System.Label.CPQ_Channel_Pricebook_Id));
                }
                //update makeCPQOPP;
            }
            
            if(makeNonCPQOPP.size()>0){
                //CPQ to NOn CPQ
                
                Set<Id> lineItemdelete = new Set<Id>();
                for(Opportunity opp : makeNonCPQOPP){
                    if(opp.HasOpportunityLineItem==true){
                        lineItemdelete.add(opp.id);
                    }
                }
                if(lineItemdelete.size()>0){
                    delete [Select Id from OpportunitylineItem where opportunityId=:lineItemdelete];
                }
                
                for(Opportunity opp : makeNonCPQOPP){
                    oppId.add(opp.Id);
                    recordToUpdate.add(new Opportunity( Id =opp.Id,SBQQ__PrimaryQuote__c=null, Is_CPQ_Opp__c=false,Pricebook2Id='01s3600000404VuAAI'));
                    
                }
            }
            
            if(oppId.size()>0){
                //for(SBQQ__Quote__c  sbqq : [SELECT Id from SBQQ__Quote__c where SBQQ__Opportunity2__c=:oppId AND SBQQ__Primary__c=true]){
                   // quoteToUpdate.add( new SBQQ__Quote__c(Id = sbqq.Id , SBQQ__Primary__c=false));
               //} 
            }
            if(recordToUpdate.size()>0){
                update recordToUpdate;
            }
            
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Error: Trigger > CpqOppUpdateQueueable.execute\n',e.getmessage()+'\n'+e.getStackTraceString());
            Log.get().add(e, 'CpqOppUpdateQueueable.execute');
        }*/
        
        /*else if(sObjectNm == 'OpportunityLineItem'){
delete oppLinesToDelete;
System.enqueueJob(new CpqOppUpdateQueueable(oppIds,oppLinesToDelete,'Opportunity'));
}

else {
//system.debug('oppLinesToDelete '+oppLinesToDelete);
//System.enqueueJob(new CpqOppUpdateQueueable(oppIds,oppLinesToDelete,'Opportunity'));
}*/
        
    }
    
    public void execute(FinalizerContext fc) {
        
    }

}