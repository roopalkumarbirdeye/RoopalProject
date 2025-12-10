public class APIResponse{
    public Integer totalCount{get;set;}//26
    public Integer rank{get;set;} //'1'
    public cls_businessSearchMessages[] businessSearchMessages{get;set;}
    public class cls_businessSearchMessages {
        public String name{get;set;} //Utah Surgical Arts
        public String category{get;set;} //Oral Surgeons
        public cls_address address{get;set;}
        public Integer reviewCount{get;set;} //2
        public double avgRating{get;set;}//5
        public String profileURL{get;set;}//https://demo.birdeye.com/utah-surgical-arts-146121929330517
        public String coverImageURL{get;set;}//https://d3cnqzq0ivprch.cloudfront.net/prod/css/images/profile/dentists.jpg
        public String logoURL{get;set;}//https://d3cnqzq0ivprch.cloudfront.net/prod/css/images/profile/dentists.jpg
        public String phone{get;set;}//(801) 356-2226
        public String businessId{get;set;}//146121929330517
        public String websiteUrl{get;set;}//http://utahsurgicalarts.com/
        public String reviewComment{get;set;}//This place is phenomenal! 
        public String emailId{get;set;}//vandana@birdeye.com
        public String created{get;set;}//2016-04-21 06:14:53
        public double reviewCountGrowth{get;set;}//0
        public double avgRatingGrowth{get;set;}//0
        public double initialReviewCount{get;set;}//0
        public double initialAvgRating{get;set;}//0

    }
    public class cls_address {
        public String address1{get;set;}//1107 UT-198
        public String city{get;set;}//Payson
        public String state{get;set;}//UT
        public String zip{get;set;}//84651
        public String countryCode{get;set;}//US
        public String countryName{get;set;}//United States of America
    }
    public static APIResponse parse(String json){
        return (APIResponse) System.JSON.deserialize(json, APIResponse.class);
    }
}