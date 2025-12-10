public class CompAPIResponse {

    public class Geometry {
        public Location location;
    }

    public List<Results> results{get;set;}
    public Boolean businessInTop10{get;set;}
    public integer rank{get;set;}

    public class Results {
        public String name{get;set;}
        public String isPaid{get;set;}
        public String isLead{get;set;}
        public String rating{get;set;}
        public Integer reviewCount{get;set;}
        public Geometry geometry;
        public Double distance{get;set;}
        public String url;
        public String website{get;set;}
        public String phone{get;set;}
        public String zipCode{get;set;}
        public String place_id{get;set;}
        public String formatted_address{get;set;}
    }

    public class Location {
        public Double lat;
        public Double lng;
    }

    
    public static CompAPIResponse parse(String json) {
        return (CompAPIResponse) System.JSON.deserialize(json, CompAPIResponse.class);
    }
}