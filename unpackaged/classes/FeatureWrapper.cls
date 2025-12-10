/*
@Name:Faisal Khan
@Change:New
@Created Date:- 2nd Feb 2020
@modified by Om Shankar on 09 April 2020.
@modified by Om Shankar on 11 May 2020 as part of BIRDEYE-66932(enableReceptionist)
@modified by Om Shankar on 10 Jun 2020 as part of BIRDEYE-68112(isEmailViaInboxEnabled)
@modified by Om Shankar on 23 June 2020  as part of BIRDEYE-68048
@modified by Om Shankar on 18 Sep 2020  as part of Reseller
@modified by Om Shankar on 29 Oct 2020  as part of BIRDEYE-76107
@modified by Om Shankar on 25 Nov 2020  as part of BIRDEYE-77153
@modified by Om Shankar on 05 Mar 2021  as part of BIRDEYE-80956
@modified by Om Shankar on 06 Sep 2021  as part of BIRDEYE-89509
@modified by Om Shankar on 05 Jan 2022  as part of BIRDEYE-91579 
@modified by Om Shankar on 04 Apr 2022  as part of BIRDEYE-98331
@modified by Om Shankar on 18 May 2022  as part of BIRDEYE-98801
@Description :Wrapper Class to to map values in Request Body for Feature Callout
*/

public class FeatureWrapper {
    
    public class PresenceOpted {
        public Integer enabled;
        public Decimal price;
        public Integer unit;
        public Integer minimumUnit;
        public Integer included;       
        public List<pricingTiers> pricingTiers;
    }
    public class AppointmentProOpted {
        public Integer enabled;
        public Decimal price;
        public Integer unit;
        public Integer minimumUnit;
        public Integer included;
        public List<String> subproduct;
        public List<pricingTiers> pricingTiers;
    }
    
    public static map<String, PresenceOpted> planNameToPresenceOptedMap = new map<String, PresenceOpted>();
	public static map<String, Masstexting> planNameTomassTextingOptedMap = new map<String, Masstexting>();
    
    
    //  public Integer liveChat=0;
    //  public Integer enableReferral=0;
    //  public Integer chatbot=0;
    //  public Integer bulkCustomSms=0;
    //  change starts as part of BIRDEYE-77153
    //  public Integer isVideoEnabled=0;
    //  change ends as part of BIRDEYE-77153
    //  change starts as part of BIRDEYE-80956
    //  public Integer isGoogleMessageEnabled =0;
    //  change ends as part of BIRDEYE-80956
    public Integer websiteIntegration;
    public boolean isCpqOpp;
	public double premiumSupportPercent;
    public PresenceOpted presenceOpted;
    //  public Integer messengerEnabled=0;
    //  public Integer isEmailViaInboxEnabled=0;
    //  public Integer enableReceptionist=0;
    //  public PresenceOpted chatWidgetEnabled;
    public PresenceOpted googleSellerRating;
    public PresenceOpted competitiveAnalysis;
    public PresenceOpted analyticsEnabled;
    public PresenceOpted isSocialCrmEnabled;
    public PresenceOpted isSurveyEnabled;
    public PresenceOpted professionalService;
    public PresenceOpted isSocialEnabled;
    public PresenceOpted reviewResponseManagedService;
    public PresenceOpted chatsManagedService;
    public PresenceOpted googleManagedService;
    public PresenceOpted customAnalyticsProfessionalService;
    public PresenceOpted birdeyePages;
    public PresenceOpted referrals;
    public PresenceOpted basicIntegration;
    public PresenceOpted premiumIntegration;
    public PresenceOpted enterpriseIntegration;
    public PresenceOpted healthcareListings;//As part of #BIRDEYE-118061
    public PresenceOpted socialManagedService;
    public PresenceOpted cubeManagedService;
    public PresenceOpted premiumSupport;
    public PresenceOpted yelpReviews;
    public PresenceOpted yelpListings;
    public PresenceOpted yelpBundle;
    public PresenceOpted accountReviewsManagedService;
 //   public PresenceOpted pageManagedService;
    public PresenceOpted listingManagedService;
    
    //BIRDEYE-109086
    public AppointmentProOpted appointments;
    //BIRDEYE-123091 -Appointments & Appointments Pro - Bizapps
    public PresenceOpted appointmentBookGoogle;
    
    //BIRD-2904
    public PresenceOpted reviewsLite;
    public PresenceOpted listingsLite;
 //   public PresenceOpted listingsHealthcare;
    public PresenceOpted hospitalityListings;
    public PresenceOpted messaging;
    public PresenceOpted reviews;
    
    public PaymentOpted payments;
    /*New change*/
    public Masstexting masstexting;
    public PresenceOpted interactions;
    
    public PresenceOpted competitorsAI;
    public PresenceOpted insightsAI;
    public PresenceOpted reviewsCoreAI;    
    public PresenceOpted reviewsAI;
    public PresenceOpted bundleManagedService;
    
    public PresenceOpted searchAI;
   
    
    /*BirdeyePrime BIRDEYE-91579 for reseller starts here */
    public BirdeyePrime birdeyePrime;
    /*BirdeyePrime BIRDEYE-91579 for reseller ends here */
      /*Change BIRDEYE-98331  starts here */
    public string customerSegment;
    /*Change BIRDEYE-98331  ends here */
    
    public FeatureWrapper(){
        
        featureWrapper.PresenceOpted listingopted=new FeatureWrapper.PresenceOpted();
        listingopted.enabled=null;
        listingopted.included=null;
        listingopted.price=null;
        listingopted.unit=null;
        listingopted.minimumUnit=null;
        listingopted.pricingTiers=null;
        this.presenceOpted=listingopted;
        
        //BIRDEYE-109086
        featureWrapper.AppointmentProOpted appointment=new FeatureWrapper.AppointmentProOpted();
        appointment.enabled=null;
        appointment.included=null;
        appointment.price=null;
        appointment.unit=null;
        appointment.minimumUnit=null;
        appointment.subproduct = null;
        appointment.pricingTiers=null;
        this.appointments=appointment;
        
        //BIRDEYE-123091 -Appointments & Appointments Pro - Bizapps
        featureWrapper.PresenceOpted appointmentsGoogleBook=new FeatureWrapper.PresenceOpted();
        appointmentsGoogleBook.enabled=null;
        appointmentsGoogleBook.included=null;
        appointmentsGoogleBook.price=null;
        appointmentsGoogleBook.unit=null;
        appointmentsGoogleBook.minimumUnit=null;
        appointmentsGoogleBook.pricingTiers=null;
        this.appointmentBookGoogle=appointmentsGoogleBook;
        
        /*New change*/
        featureWrapper.Masstexting masstextingopted=new FeatureWrapper.Masstexting();
        masstextingopted.enabled=null;
        masstextingopted.included=null;
        masstextingopted.price=null;
        masstextingopted.unit=null;
        masstextingopted.minimumUnit=null;
        masstextingopted.type='';
        masstextingopted.purchased=null;
        masstextingopted.pricingTiers=null;
        this.masstexting=masstextingopted;
       
        featureWrapper.PresenceOpted webChatobj=new FeatureWrapper.PresenceOpted();
        webChatobj.enabled=null;
        webChatobj.included=null;
        webChatobj.price=null;
        webChatobj.unit=null;
        webChatobj.minimumUnit=null;
         webChatobj.pricingTiers=null;
        this.interactions=webChatobj;
        /*New change*/

        //BIRD-2904
        featureWrapper.PresenceOpted reviewsLite=new FeatureWrapper.PresenceOpted();
        reviewsLite.enabled=null;
        reviewsLite.included=null;
        reviewsLite.price=null;
        reviewsLite.unit=null;
        reviewsLite.minimumUnit=null;
        reviewsLite.pricingTiers=null;
        this.reviewsLite=reviewsLite;

        featureWrapper.PresenceOpted listingsLite=new FeatureWrapper.PresenceOpted();
        listingsLite.enabled=null;
        listingsLite.included=null;
        listingsLite.price=null;
        listingsLite.unit=null;
        listingsLite.minimumUnit=null;
        listingsLite.pricingTiers=null;
        this.listingsLite=listingsLite;

  /*      featureWrapper.PresenceOpted listingsHealthcare=new FeatureWrapper.PresenceOpted();
        listingsHealthcare.enabled=null;
        listingsHealthcare.included=null;
        listingsHealthcare.price=null;
        listingsHealthcare.unit=null;
        listingsHealthcare.minimumUnit=null;
        this.listingsHealthcare=listingsHealthcare; */

        featureWrapper.PresenceOpted hospitalityListings=new FeatureWrapper.PresenceOpted();
        hospitalityListings.enabled=null;
        hospitalityListings.included=null;
        hospitalityListings.price=null;
        hospitalityListings.unit=null;
        hospitalityListings.minimumUnit=null;
        hospitalityListings.pricingTiers=null;
        this.hospitalityListings=hospitalityListings;

        featureWrapper.PresenceOpted messaging=new FeatureWrapper.PresenceOpted();
        messaging.enabled=0;
        messaging.included=null;
        messaging.price=null;
        messaging.unit=null;
        messaging.minimumUnit=null;
        messaging.pricingTiers=null;
        this.messaging=messaging;

        featureWrapper.PresenceOpted reviews=new FeatureWrapper.PresenceOpted();
        reviews.enabled=null;
        reviews.included=null;
        reviews.price=null;
        reviews.unit=null;
        reviews.minimumUnit=null;
        reviews.pricingTiers=null;
        this.reviews=reviews;

        
        
  //      this.messengerEnabled=0;
  //      this.isEmailViaInboxEnabled=0;
        
  /*      FeatureWrapper.PresenceOpted webChatOpted=new FeatureWrapper.PresenceOpted();
        webChatOpted.enabled=0;
        webChatOpted.price=0;
        webChatOpted.unit=0;
        webChatOpted.minimumUnit=0;
        this.chatWidgetEnabled=webChatOpted;*/
        
        FeatureWrapper.PresenceOpted googleSellerOpted=new FeatureWrapper.PresenceOpted();
        googleSellerOpted.enabled=null;
        googleSellerOpted.included=null;
        googleSellerOpted.price=null;
        googleSellerOpted.unit=null;
        googleSellerOpted.minimumUnit=null;
        googleSellerOpted.pricingTiers=null;
        this.googleSellerRating=googleSellerOpted;
        
        
        
        FeatureWrapper.PresenceOpted ticketingOpted=new FeatureWrapper.PresenceOpted();
        ticketingOpted.enabled=null;
        ticketingOpted.included=null;
        ticketingOpted.price=null;
        ticketingOpted.unit=null;
        ticketingOpted.minimumUnit=null;
        ticketingOpted.pricingTiers=null;
        this.isSocialCrmEnabled=ticketingOpted;
        
        FeatureWrapper.PresenceOpted benchMarkOpted=new FeatureWrapper.PresenceOpted();
        benchMarkOpted.enabled=null;
        benchMarkOpted.included=null;
        benchMarkOpted.price=null;
        benchMarkOpted.unit=null;
        benchMarkOpted.minimumUnit=null;
        benchMarkOpted.pricingTiers=null;
        this.competitiveAnalysis=benchMarkOpted;
        
        
        
        FeatureWrapper.PresenceOpted insigtOpted=new FeatureWrapper.PresenceOpted();
        insigtOpted.enabled=null;
        insigtOpted.included=null;
        insigtOpted.price=null;
        insigtOpted.unit=null;
        insigtOpted.minimumUnit=null;
        insigtOpted.pricingTiers=null;
        this.analyticsEnabled=insigtOpted;
        
        
        FeatureWrapper.PresenceOpted surveyOpted=new FeatureWrapper.PresenceOpted();
        surveyOpted.enabled=null;
        surveyOpted.included=null;
        surveyOpted.price=null;
        surveyOpted.unit=null;
        surveyOpted.minimumUnit=null;
        surveyOpted.pricingTiers=null;
        this.isSurveyEnabled=surveyOpted;
        
        
        FeatureWrapper.PresenceOpted professionalopted=new FeatureWrapper.PresenceOpted();
        professionalopted.enabled=null;
        professionalopted.included=null;
        professionalopted.price=null;
        professionalopted.unit=null;
        professionalopted.minimumUnit=null;
        professionalopted.pricingTiers=null;
         professionalopted.pricingTiers=null;
        this.professionalService=professionalopted;
        
        FeatureWrapper.PresenceOpted socialOpted=new FeatureWrapper.PresenceOpted();
        socialOpted.enabled=null;
        socialOpted.included=null;
        socialOpted.price=null;
        socialOpted.unit=null;
        socialOpted.minimumUnit=null;
        socialOpted.pricingTiers=null;
       
        this.isSocialEnabled=socialOpted; 
        
        FeatureWrapper.PresenceOpted reviewManagedService=new FeatureWrapper.PresenceOpted();
        reviewManagedService.enabled=null;
        reviewManagedService.included=null;
        reviewManagedService.price=null;
        reviewManagedService.unit=null;
        reviewManagedService.minimumUnit=null;
        reviewManagedService.pricingTiers=null;
        this.reviewResponseManagedService=reviewManagedService;
        
        FeatureWrapper.PresenceOpted chatsService=new FeatureWrapper.PresenceOpted();
        chatsService.enabled=null;
        chatsService.included=null;
        chatsService.price=null;
        chatsService.unit=null;
        chatsService.minimumUnit=null;
         chatsService.pricingTiers=null;
        this.chatsManagedService=chatsService;
        
        FeatureWrapper.PresenceOpted googleService=new FeatureWrapper.PresenceOpted();
        googleService.enabled=null;
        googleService.included=null;
        googleService.price=null;
        googleService.unit=null;
        googleService.minimumUnit=null;
         googleService.pricingTiers=null;
        this.googleManagedService=googleService;
        
        FeatureWrapper.PresenceOpted customAnalytics=new FeatureWrapper.PresenceOpted();
        customAnalytics.enabled=null;
        customAnalytics.included=null;
        customAnalytics.price=null;
        customAnalytics.unit=null;
        customAnalytics.minimumUnit=null;
        customAnalytics.pricingTiers=null;
        this.customAnalyticsProfessionalService=customAnalytics;
        
        FeatureWrapper.PresenceOpted pages=new FeatureWrapper.PresenceOpted();
        pages.enabled=null;
        pages.included=null;
        pages.price=null;
        pages.unit=null;
        pages.minimumUnit=null;
        this.birdeyePages=pages;
        
        FeatureWrapper.PresenceOpted referral=new FeatureWrapper.PresenceOpted();
        referral.enabled=null;
        referral.included=null;
        referral.price=null;
        referral.unit=null;
        referral.minimumUnit=null;
        referral.pricingTiers=null;
        this.referrals=referral;
        
        FeatureWrapper.PresenceOpted basicInt=new FeatureWrapper.PresenceOpted();
        basicInt.enabled=null;
        basicInt.included=null;
        basicInt.price=null;
        basicInt.unit=null;
        basicInt.minimumUnit=null;
        basicInt.pricingTiers=null;
        this.basicIntegration=basicInt;
        
        FeatureWrapper.PresenceOpted premiumInt=new FeatureWrapper.PresenceOpted();
        premiumInt.enabled=null;
        premiumInt.included=null;
        premiumInt.price=null;
        premiumInt.unit=null;
        premiumInt.minimumUnit=null;
        premiumInt.pricingTiers=null;
        this.premiumIntegration=premiumInt;
        
        FeatureWrapper.PresenceOpted yelpReviews=new FeatureWrapper.PresenceOpted();
        yelpReviews.enabled=null;
        yelpReviews.included=null;
        yelpReviews.price=null;
        yelpReviews.unit=null;
        yelpReviews.minimumUnit=null;
        yelpReviews.pricingTiers=null;
        this.yelpReviews=yelpReviews;
        
        FeatureWrapper.PresenceOpted yelpListings=new FeatureWrapper.PresenceOpted();
        yelpListings.enabled=null;
        yelpListings.included=null;
        yelpListings.price=null;
        yelpListings.unit=null;
        yelpListings.minimumUnit=null;
        yelpListings.pricingTiers=null;
        this.yelpListings=yelpListings;
        
        FeatureWrapper.PresenceOpted yelpBundle=new FeatureWrapper.PresenceOpted();
        yelpBundle.enabled=null;
        yelpBundle.included=null;
        yelpBundle.price=null;
        yelpBundle.unit=null;
        yelpBundle.minimumUnit=null;
        yelpBundle.pricingTiers=null;
        this.yelpBundle=yelpBundle;
        
        
        
        FeatureWrapper.PresenceOpted enterpriseInt=new FeatureWrapper.PresenceOpted();
        enterpriseInt.enabled=null;
        enterpriseInt.included=null;
        enterpriseInt.price=null;
        enterpriseInt.unit=null;
        enterpriseInt.minimumUnit=null;
         enterpriseInt.pricingTiers=null;
        this.enterpriseIntegration=enterpriseInt;
        /* As part of #BIRDEYE-118061 start */
        FeatureWrapper.PresenceOpted healthcareLstngs=new FeatureWrapper.PresenceOpted();
        healthcareLstngs.enabled=null;
        healthcareLstngs.included=null;
        healthcareLstngs.price=null;
        healthcareLstngs.unit=null;
        healthcareLstngs.minimumUnit=null;
         healthcareLstngs.pricingTiers=null;
        this.healthcareListings=healthcareLstngs;
        /* As part of #BIRDEYE-118061 end */        
        
        
        FeatureWrapper.PaymentOpted payments=new FeatureWrapper.PaymentOpted();
        payments.enabled=null;
        payments.price=null;
        payments.unit=null;
        payments.minimumUnit=null;
        payments.included=null;
        payments.productPricingTiers=null;
        this.payments=payments;
        /*BirdeyePrime BIRDEYE-91579 for reseller starts here */
        FeatureWrapper.BirdeyePrime bPrime=new FeatureWrapper.BirdeyePrime();
        bPrime.enabled=null;
        bPrime.included=null;
        bPrime.price=null;
        bPrime.unit=null;
        bPrime.minimumUnit=null;
        bPrime.purchased=null;
        bPrime.pricingTiers=null;
        this.birdeyePrime=bPrime;
        /*BirdeyePrime BIRDEYE-91579 for reseller ends here */
        FeatureWrapper.PresenceOpted socialService=new FeatureWrapper.PresenceOpted();
        socialService.enabled=null;
        socialService.included=null;
        socialService.price=null;
        socialService.unit=null;
        socialService.minimumUnit=null;
        this.socialManagedService=socialService;
        FeatureWrapper.PresenceOpted cubeService=new FeatureWrapper.PresenceOpted();
        cubeService.enabled=null;
        cubeService.included=null;
        cubeService.price=null;
        cubeService.unit=null;
        cubeService.pricingTiers=null;
        cubeService.minimumUnit=null;
        this.cubeManagedService=chatsService;
        
        	
        
        FeatureWrapper.PresenceOpted premSupport=new FeatureWrapper.PresenceOpted();
        premSupport.enabled=null;
        premSupport.included=null;
        premSupport.price=null;
        premSupport.unit=null;
        premSupport.pricingTiers=null;
        premSupport.minimumUnit=null;
        this.premiumSupport=premSupport;
        
        this.reviewsAI = premSupport;
        this.reviewsCoreAI = premSupport;
        this.insightsAI = premSupport;
        this.competitorsAI = premSupport;
        
        
        FeatureWrapper.PresenceOpted accountReviewsManagedService=new FeatureWrapper.PresenceOpted();
        accountReviewsManagedService.enabled=null;
        accountReviewsManagedService.included=null;
        accountReviewsManagedService.price=null;
        accountReviewsManagedService.unit=null;
        accountReviewsManagedService.minimumUnit=null;
        accountReviewsManagedService.pricingTiers=null;
        this.accountReviewsManagedService=accountReviewsManagedService;
        
    /*    FeatureWrapper.PresenceOpted pageManagedService=new FeatureWrapper.PresenceOpted();
        pageManagedService.enabled=null;
        pageManagedService.included=null;
        pageManagedService.price=null;
        pageManagedService.unit=null;
        pageManagedService.minimumUnit=null;
        pageManagedService.pricingTiers=null;
        this.pageManagedService=pageManagedService; */
        
        FeatureWrapper.PresenceOpted listingManagedService=new FeatureWrapper.PresenceOpted();
        listingManagedService.enabled=null;
        listingManagedService.included=null;
        listingManagedService.price=null;
        listingManagedService.unit=null;
        listingManagedService.minimumUnit=null;
        listingManagedService.pricingTiers=null;
        this.listingManagedService=listingManagedService;
        
        FeatureWrapper.PresenceOpted searchAI = new FeatureWrapper.PresenceOpted();
        searchAI.enabled=null;
        searchAI.included=null;
        searchAI.price=null;
        searchAI.unit=null;
        searchAI.minimumUnit=null;
        searchAI.pricingTiers=null;
        this.searchAI=searchAI;
        
        
        planNameToPresenceOptedMap.put('Listings AI', this.presenceOpted);
        planNameToPresenceOptedMap.put('Google Seller Ratings', this.googleSellerRating);
        planNameToPresenceOptedMap.put('Ticketing', this.isSocialCrmEnabled);
        planNameToPresenceOptedMap.put('Benchmarking', this.competitiveAnalysis);
        planNameToPresenceOptedMap.put('Insights', this.analyticsEnabled);
        planNameToPresenceOptedMap.put('Surveys AI', this.isSurveyEnabled);
        planNameToPresenceOptedMap.put('Professional Services', this.professionalService);
        planNameToPresenceOptedMap.put('Social AI', this.isSocialEnabled);
        planNameToPresenceOptedMap.put('Managed Services - Location Reviews', this.reviewResponseManagedService);
        planNameToPresenceOptedMap.put('Managed services for Google', this.googleManagedService);
        planNameToPresenceOptedMap.put('Managed services for chats', this.chatsManagedService);
        planNameToPresenceOptedMap.put('Managed Services - Social', this.socialManagedService);
        planNameToPresenceOptedMap.put('Managed services for cube', this.cubeManagedService);
        planNameToPresenceOptedMap.put('Professional services - Custom analytics', this.customAnalyticsProfessionalService);
        planNameToPresenceOptedMap.put('Managed Services - Pages', this.birdeyePages);
        planNameToPresenceOptedMap.put('Chatbot AI', this.interactions);
        planNameToPresenceOptedMap.put('Referrals', this.referrals);
        planNameToPresenceOptedMap.put('Standard Integrations', this.basicIntegration);
        planNameToPresenceOptedMap.put('Premium Integrations', this.premiumIntegration);
        planNameToPresenceOptedMap.put('Enterprise Integrations', this.enterpriseIntegration);
        planNameToPresenceOptedMap.put('Appointments', this.appointmentBookGoogle);
        planNameToPresenceOptedMap.put('Reviews Core', this.reviewsLite);
        planNameToPresenceOptedMap.put('Listings Core AI', this.listingsLite);
        planNameToPresenceOptedMap.put('Listings Healthcare', this.healthcareListings);
        planNameToPresenceOptedMap.put('Listings Hospitality', this.hospitalityListings);
        planNameToPresenceOptedMap.put('Messaging AI', this.messaging);
        planNameToPresenceOptedMap.put('Reviews AI', this.reviews);
        planNameToPresenceOptedMap.put('Premium Support', this.premiumSupport);
		planNameTomassTextingOptedMap.put('Mass Texting', this.masstexting);
        planNameToPresenceOptedMap.put('Reviews AI', this.reviewsAI);
        planNameToPresenceOptedMap.put('Reviews Core AI', this.reviewsCoreAI);
        planNameToPresenceOptedMap.put('Insights AI', this.insightsAI);
        planNameToPresenceOptedMap.put('Competitors AI', this.competitorsAI);
		planNameToPresenceOptedMap.put('Yelp Reviews', this.yelpReviews);
        planNameToPresenceOptedMap.put('Yelp Listings', this.yelpListings);
        planNameToPresenceOptedMap.put('Yelp Bundle', this.yelpBundle);
        planNameToPresenceOptedMap.put('Managed Services - Account Reviews', this.accountReviewsManagedService);
   //     planNameToPresenceOptedMap.put('Managed Services - Pages', this.pageManagedService);
        planNameToPresenceOptedMap.put('Managed Services - Listings', this.listingManagedService);
        planNameToPresenceOptedMap.put('Search AI', this.searchAI);
    }
    
    
    public class PaymentOpted {
        public Integer enabled;
        public Decimal price;
        public Integer unit;
        public Integer minimumUnit;
        public Integer included;
        public List<ProductPricingTier> productPricingTiers;
    }
    
    
    public class ProductPricingTier {
        public Integer startQuantity;
        public Integer endQuantity;
        public CardFee textToPayDC;
        public CardFee textToPayCCNonAmex;
        public CardFee textToPayCCAmex;
        public AchApplicationFee achApplicationFee;
        public CardFee cardReaderDC;
        public CardFee cardReaderCCNonAmex;
        public CardFee cardReaderCCAmex;
        public Integer chargeBackFee;
        public Boolean enableMonthlyBilling;
        public Integer reserveFund;
        
        
    }
     public class pricingTiers {
        public Integer startQuantity;
        public Integer endQuantity;
        public Decimal pricePerUnit;
    }
    /*BirdeyePrime and masstexting BIRDEYE-91579 for reseller starts here */
    public class BirdeyePrime {
        public Integer enabled;
        public Decimal price;
        public Integer unit;
        public Integer minimumUnit;
        public Integer included;
        public Integer purchased;
       public List<pricingTiers> pricingTiers;
    }
    
    public class Masstexting {
        public Integer enabled;
        public Decimal price;
        public Integer unit;
        public Integer minimumUnit;
        public Integer included;
        public Integer purchased;
        public string type;
         public List<pricingTiers> pricingTiers;
    }
    /*BirdeyePrime  and masstextingfor reseller ends here */
    /*Birdeye differential pricing starts here */
    public class AchApplicationFee {
        public Double percFee;
        //in cents
        public Double minFee;
        //in cents
        public Double maxFee;
    }
    public class CardFee  {

        public Double percentFee;
        public Double fixedFee;
    }
    
     /*Birdeye differential pricing ends here */
    
}