Public Class WinAlertLineItemsCntr
{
    public string objId {get;set;}
    
    public String getProducts()
    {
        string value='';
        string value2='';
        string value4='';
        string value5='';
        string value6='';
        string value7='';
         string value21='';
        string value41='';
        string value51='';
        string value61='';
        string value71='';
        Set<Id> setOfBundledIds=new set<Id>();
        set<String> setOfProducts=new set<string>();
        if(objId !=null){
            for(OpportunityLineItem oliObj:[Select OpportunityId,Product2.ProductType__c,product2Id,Product2.Name,quantity from OpportunityLineItem   WHERE OpportunityId= :objId ]){
                if(oliObj.Product2.ProductType__c=='Bundle' ){
                    setOfBundledIds.add(oliObj.product2Id);
                    
                }else{
                    setOfProducts.add(oliObj.Product2.Name);
                }
            }
            if(!setOfBundledIds.isempty()){
              /* for(Bundle_Feature__c bunFeature:[SELECT Id, Name, Bundle_Product__c, Feature_Product__c,Feature_Product__r.Name, Included__c FROM Bundle_Feature__c WHERE Included__c=true and Bundle_Product__c In :setOfBundledIds]){
                    setOfProducts.add(bunFeature.Feature_Product__r.Name);
               }*/
            } 
            if(!setOfProducts.isempty()){   value=string.join(new List<string>(setOfProducts), ', '); }   
              
        }   return value ; }
    
}