/*  
@Class:PricingTierWrapper
@Name:Om Shankar
@Change:New
@Created Date:- 23 Sep 2020

*/


public class PricingTierWrapper {

    //public TierData tierData;
    //public String businessNumber;
    public String minSubscriptionQuantity;
    public String discountType;
    public List<Messages> messages;
    public class Messages {
        public Integer startQty;
        public Integer endQty;
        public Decimal pricePerUnit;
    }
    /*
    public class TierData {
        public List<Messages> messages;
        public String minSubscriptionQuantity;
        public String discountType;
    }
    */
    
    
}