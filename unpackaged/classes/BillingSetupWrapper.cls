public class BillingSetupWrapper {
   
    public String sfdcOpportunityId;    
    public String sfdcAccountId;   
    public String currencyCode;
    public String setupFees;
    public Integer quantity;
    public String planCode;
    public List<wrapperContact> contactList;
    public List<String> products;
    public List<String> addOns;
    public String billingFrequency;
    public String billingCountry;
    public String birdeyeEntity;
    
   // public String specialTermsIncluded;
  //  public String term;
  //  public String contractStartDate;   
  //  public String contractEndDate; 
    //public List<Contact> contactList; 
  //  public String noOfDomainsGSR;  
  //  public String gsrUnitPerPrice; 
  //  public String noOfSurveysAnnually; 
  //  public String noOfCompetitorLocation;  
  //  public String professionalServicesHours;  
  //  public String corePlatformFee; 
   /* public String professionalServicesFee;  
    public String surveyFees;   
    public String benchmarkingFees; 
    public String onBoardSkippedByBillingFlow;
    public String closedByBillFlow;
    public String insightsCount;
    public String insightsRate;
    public String listingsCount;
    public String listingsRate;
    public String integrationsBasicCount;
    public String integrationsBasicRate;
    public String integrationsPremiumCount;
    public String integrationsPremiumRate;*/
   
    
    public class wrapperContact{
    
    public String firstName;   
    public String lastName;   
    public String phone;   
    public String mobilePhone;   
    public String email;   
    public String title;
         
        public wrapperContact(){
        
        firstName='';   
        lastName='';   
        phone='';   
        mobilePhone='';   
        email='';   
        title='';       
        }  
    }
    
    public BillingSetupWrapper(){
      // specialTermsIncluded='';
       setupFees='';
      // contactList=new List<contact>();
       products=new List<String>();
       addOns=new List<String>();


      /* term='';
       contractStartDate='';
       contractEndDate='';
       quantity='';
       contactList=new List<contact>();
       noOfDomainsGSR='';
       gsrUnitPerPrice='';
       noOfSurveysAnnually='';
       noOfCompetitorLocation='';
       professionalServicesHours='';
       surveyFees='';
       benchmarkingFees='';
       insightsCount='';
       insightsRate='';
       listingsCount='';
       listingsRate='';
       integrationsBasicCount='';
       integrationsBasicRate='';
       integrationsPremiumCount='';
       integrationsPremiumRate='';*/
    
    }
   
   }