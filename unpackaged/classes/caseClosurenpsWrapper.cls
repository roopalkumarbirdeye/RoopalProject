public class caseClosurenpsWrapper{
    public class RequestWrapper{
     public String name; 
     public String emailId;  
     public String phone;    
     public AdditionalParams additionalParams;
     public Location location;
 }
 
 public class AdditionalParams {
     public String Id;
     public String accountId;
     public String surveyType;
     public String onboardRep;
     public String csmRep;
     public String customerSegment;
     public Decimal acv;
     public String contractEndDate;
     public Decimal adoptionScore;
     public String birdeyeEntity;
     public Decimal TenureInMonths;
     public String BusinessName;
     public String CaseOwner; 


 }

 public class Location {
     public String countryCode;        
 }
}