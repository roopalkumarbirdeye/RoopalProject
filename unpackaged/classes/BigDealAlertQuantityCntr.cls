Public Class BigDealAlertQuantityCntr
{
    public string objId {get;set;}
    public Integer getPlanQuantity()
    {
        Integer value=0;
        if(objId !=null){
            for(OpportunityLineItem oli:[SELECT Id,Opportunity.TYPE,Product2.Name,Opportunity.Upsell_type__c,Quantity FROM OpportunityLineItem  WHERE OpportunityId= :objId  and Product2.ProductType__c='Bundle']){
              value=  Integer.valueOf(oli.Quantity) ;
            }
            
        } 
        return value;
    }
    
}