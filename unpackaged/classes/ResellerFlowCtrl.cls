public without sharing class ResellerFlowCtrl {
    
    public static void justIncrement(){
        Integer i = 0;
    }
    
/*    public class ResellerFlowWrapper{
        
        @AuraEnabled
        public List<ResellerSelectedPlans> listSelectedPlan;
        @AuraEnabled
        public List<ResellerPlans> listSelectPlan;
        @AuraEnabled
        public List<ResellerProducts> listOptionalProds;
        @AuraEnabled
        public List<ResellerTierPricing> listTierPricing;
        @AuraEnabled
        public List<ResellerTierPricing> originalTierPricing;
        @AuraEnabled
        public Opportunity objOpp;
        @AuraEnabled
        public Boolean modifyPlan;
        @AuraEnabled
        public Map<String, String> appointmentFeatureMap;
        @AuraEnabled
        public String selectedAppointMentFeature;
        
        public ResellerFlowWrapper(){
            
            this.modifyPlan = false;
            this.objOpp = new Opportunity();
            this.listSelectPlan = new List<ResellerPlans>();
            this.listSelectedPlan = new List<ResellerSelectedPlans>();
            this.listOptionalProds = new List<ResellerProducts>();
            this.listTierPricing = new List<ResellerTierPricing>();
            this.originalTierPricing = new List<ResellerTierPricing>();
            this.appointmentFeatureMap = new Map<String, String>();
        }
    }
    
    public class ResellerTierPricing{
        @AuraEnabled
        public PricingRule__c pricingRule;
        @AuraEnabled
        public PricingRule__c originalPricingRule;
        
        public ResellerTierPricing(){
            this.pricingRule = new PricingRule__c();
            this.originalPricingRule = new PricingRule__c();
        }
    }
    public class ApprovalOppWrapper{
        @AuraEnabled
        public Opportunity OppObj;
        @AuraEnabled
        public ApprovalProcessCoupons__c approvalProcessCoupons {get;set;}    
    }
    
    //BIRD-75140
    public class DiscountReasonWrapper{
        public String discountReason ;
        public String setupFeeDiscountReason ;
    }
    
    public class ResellerPlans{
        
        @AuraEnabled
        public Product2 prod2;
        @AuraEnabled
        public OpportunityLineItem planLineItem;
        @AuraEnabled
        public Decimal originalUnitPrice;
        @AuraEnabled
        public Decimal originalListPrice;
        
        public ResellerPlans(){
            this.prod2 = new Product2();
            this.planLineItem = new OpportunityLineItem();
        }
    }
    
    public class ResellerSelectedPlans{
        
        @AuraEnabled
        public Product2 prod2;
        @AuraEnabled
        public OpportunityLineItem planLineItem;
        @AuraEnabled
        public Decimal originalUnitPrice;
        @AuraEnabled
        public Decimal originalListPrice;
        @AuraEnabled
        public Boolean isPlanChanged;
        
        public ResellerSelectedPlans(){
            this.isPlanChanged = false;
            this.prod2 = new Product2();
            this.planLineItem = new OpportunityLineItem();
        }
    }
    public class ResellerProducts{
        
        @AuraEnabled
        public OpportunityLineItem optionalProds;
        @AuraEnabled
        public Boolean isSelectedProd;
        @AuraEnabled
        public Boolean isBenchMarkSelected;
        @AuraEnabled
        public Boolean isProdCalulated;
        @AuraEnabled
        public Boolean isRemoved;
        @AuraEnabled
        public Decimal originalUnitPrice;
        @AuraEnabled
        public Decimal originalListPrice;
        @AuraEnabled
        public Decimal maxSurveyPrice;
        @AuraEnabled
        public String productDisplayStr;
        @AuraEnabled
        public List<ResellerDefaultFeature> defaultFeatures;
        
        public ResellerProducts(){
            this.isRemoved = false;
            this.maxSurveyPrice = 0.00;
            this.isSelectedProd = false;
            this.isProdCalulated = false;
            this.isBenchMarkSelected = false;
            this.optionalProds = new OpportunityLineItem();
            this.defaultFeatures = new List<ResellerDefaultFeature>();
            this.productDisplayStr = 'show';
        }
    }
    
    public class ResellerDefaultFeature{
        
        @AuraEnabled
        public OpportunityLineItem optionalProds;
        
        public ResellerDefaultFeature(){
            this.optionalProds = new OpportunityLineItem();
        }
    }
    */ 
   
    
}