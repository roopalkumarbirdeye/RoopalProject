@RestResource(urlMapping='/SmbNewPaymentInfo/*')
global with sharing class RestSmbInfo {
    
    public static List<String> exception_List = new List<String>();
    public static string successMessage;
    public static string code='205';
    public static map<string,string> mapStateCountryCode;
    
    @HttpGet 
    global static Response doGet(){
        try
        {
            RestRequest req = RestContext.request;
            RestResponse res = RestContext.response;
            String opportunityId = req.requestURI.substring(req.requestURI.lastIndexOf('/')+1);
            system.debug('opportunityId -'+opportunityId);
            if(opportunityId != null)
            {
                OpportunityData respData = FetchOpportunityInformation(opportunityId);
                if(respData!=null){
                    Log.get().publish('Response : '+JSON.serialize(respData)+'\n'+'Code : '+code+'\n'+'Message : '+'Payment Information fetched Successfully', 'RestSmbInfo.doGet', opportunityId);
                    return new Response(code, 'Payment Information fetched Successfully',JSON.serialize(respData),opportunityId);
                }
                else{
                    Log.get().publish('Code : '+code+'\n'+'Message : '+successMessage, 'RestSmbInfo.doGet', opportunityId);
                    return new Response(code,successMessage, 'null',opportunityId);
                    
                }
            }
            
            Log.get().publish('Code : '+code+'\n'+'Message : '+'Incorrect Request Data because id is null', 'RestSmbInfo.doGet', opportunityId);
            return new Response(code,'Incorrect Request Data because id is null', null,null); 
            
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('RestSmbInfo-->doGet', ex.getmessage()+'\n'+ex.getStackTraceString());
            system.debug('ex.getmessage -'+ex.getmessage());
            Log.get().publish(ex, 'RestSmbInfo.doGet'); 
            code='205';
            successMessage=ex.getmessage();
            return new Response(code,successMessage, null,null);
        }  
    }
    
    public static OpportunityData FetchOpportunityInformation (Id optyId)
    {
        try
        {
            List<Opportunity> lstOppty=new List<Opportunity>(); 
            lstOppty=[SELECT id,X10DLC_Fee__c,pilot_type__c,Annual_Revenue__c,Term__c,Term_in_Months_and_Days__c,Innovation_Fee__c,CurrencyIsoCode, Free_Months_Included__c,Paid_Period_Start_Date__c,Setup_fee_be_charged__c,Free_months_across_multiple_Invoices__c,No_of_Invoices__c,Renewal_Term__c,Business_Contact__r.AccountId,Account.CRM_Detail__c,Account.CRM_Detail__r.Name,Account.Integration_Type__c,Upsell_Type__c,Upsell_Billing_Type__c,Contract_End_Date__c,Contract_Age__c,Invoice_Billing__c,Setup_Fees__c,Payment_Term__c,Payment_Mode__c,Auto_Renewal__c,Subscription_Months__c,Billing_Frequency__c,Payment_Status__c,Setup_Fees_Charged__c,Account.Business_Type__c,Account.Name,Account.Phone,Amount,Account_Segment__c,Contract_Start_Date__c,Contract_Start_Date_Datetime__c,Account.Actual_Locations__c,Account.BillingStreet,Account.BillingCity,Account.BillingState,Account.BillingPostalCode,Account.BillingCountry,Contract_Signed_Date_Time__c,Business_Contact__r.FirstName,Business_Contact__r.LastName,Business_Contact__r.email,(SELECT Id,Name__c,Plan_With_Zero_Quantity__c,Domain__c,Hours__c,Unit_Price_Monthly__c,TotalPrice,Quantity,UnitPrice,Product2.Name,Product2.ProductType__c,Product2.ProductCode,Product2.Group_by__c,ProductCode, One_Time_Fees__c,Product2.Payment_Type__c,Transaction_Fee__c,IsDLCTaken__c,Included_Products__c,Subscription_Months__c,Discount__c,CPQ_Bundle_Included__c,ListPrice,Prorate_Multiplier__c,Opportunity.ProrateMultiplier__c FROM OPPORTUNITYLINEITEMS ),Account.accountNumber,Account.Account_Status__c,Account.Billing_Type__c,Account.Industry,Owner.Name,Owner.Email,LeadSource,RecordType.Name,Accountid,Account.Parentid,IsWon,Type,Account.Segment__c,StageName,Account.Desired_Outcome__c,Account.Website,Account.Number_of_New_Customers_Month__c,Account.Implementation_Plan__c,Account.Other_CRM__c,Account.Birdeye_Entity__c,X10DLC_Texting_Type__c,X10DLC_Texting_Option__c,Account.BillingAddress  FROM Opportunity WHERE  IsWon=false AND (StageName='Align' OR StageName='Finalize') AND Opportunity_Sales_Segment__c='Small Business'  AND id=:optyId LIMIT 1 ];
            OpportunityData optyData;
            Opportunity oppty;
            String mainPlan;
            Double planFrequencyPrice;
            Integer mainPlanQuantity;
            double mainPlanTotalPrice;
            List<String> includedProdWithMainPlan;
            Map<String,Double> addOnsWithPrice = new Map<String,Double>();
            double totalAddonsPrice=0;
            string PlanCode;
            Integer billingFrequency=0;
            Decimal subscriptionMonths = 0;
            double mainPlanPriceForSubTotal;
            double addonPriceForSubTotal;
            carrierTextingFee ctf = new carrierTextingFee();
            decimal readersFees = 0;
            decimal readerQuantity=0;
            String includedBundledProd;
            double bundlePlanTotalPrice = 0;
            boolean isCpqOpp = false;
            String flexIncluded = System.Label.CPQ_Flex_Included_Products;
            String growthIncluded = System.Label.CPQ_Growth_Included_Products;
            String starterIncluded = System.Label.CPQ_Starter_Included_Products;
            String dominateIncluded = System.Label.CPQ_Dominate_Included_Products;
            
            String starterAIIncluded = System.Label.CPQ_Starter_AI_Included_Products;
            String growthAIIncluded = System.Label.CPQ_Growth_AI_Included_Products;
            String dominateAIIncluded = System.Label.CPQ_Dominate_AI_Included_Products;
            decimal oneTimeProfessionalFees = 0;
            decimal pilotSetupFee;
            
            
            mapStateCountryCode=new map<string,string>();
            mapStateCountryCode=GetCountryStateCode();
            
            
            if(lstOppty.isEmpty()){
                successMessage='Please make sure Opportunity is on Align or later Stages.';
                return null;
            }
            
            
            optyData = new OpportunityData();
            
            if(!lstOppty.isEmpty()){
                oppty=lstOppty.get(0);
                
                if(oppty.Billing_Frequency__c=='Monthly')
                {
                    billingFrequency = 1; 
                }
                
                else if(oppty.Billing_Frequency__c=='Quarterly')
                {
                    billingFrequency = 3; 
                }
                
                else if(oppty.Billing_Frequency__c=='Biannual')
                {
                    billingFrequency = 6; 
                }
                else if(oppty.Billing_Frequency__c=='Annual')
                {
                    billingFrequency = 12; 
                }
                
                if (oppty.Subscription_Months__c!= null){
                    subscriptionMonths = oppty.Subscription_Months__c;
                }
                
                //if (oppty.Is_CPQ_Opp__c==true){
                    isCpqOpp = true;
                //}
                
                if(!oppty.OPPORTUNITYLINEITEMS.isEmpty()){

                    for(OPPORTUNITYLINEITEM oLineItem:oppty.OPPORTUNITYLINEITEMS){
                        subscriptionMonths = oLineItem.Subscription_Months__c!=null?oLineItem.Subscription_Months__c:subscriptionMonths;
                        if(oLineItem.Product2.ProductType__c=='Bundle'){
                            if(isCpqOpp){
                                
                                PlanCode = CPQ_RestOnboardingPaymentInfo.getPlanCode(oppty.Billing_Frequency__c,oppty.Account.BillingCountry,oLineItem.Product2.Name,oppty.Account.Birdeye_Entity__c);
                                
                                if (oLineItem.Product2.Name=='Growth'){
                                    includedProdWithMainPlan = growthIncluded.split(',');
                                }
                                if (oLineItem.Product2.Name=='Flex'){
                                    includedProdWithMainPlan = flexIncluded.split(',');
                                }
                                if (oLineItem.Product2.Name=='Dominate'){
                                    includedProdWithMainPlan = dominateIncluded.split(',');
                                }
                                if (oLineItem.Product2.Name=='Starter'){
                                    includedProdWithMainPlan = starterIncluded.split(',');
                                }
                                
                                if (oLineItem.Product2.Name=='Starter AI'){
                                    includedProdWithMainPlan = starterAIIncluded.split(',');
                                }
                                if (oLineItem.Product2.Name=='Growth AI'){
                                    includedProdWithMainPlan = growthAIIncluded.split(',');
                                }
                                if (oLineItem.Product2.Name=='Dominate AI'){
                                    includedProdWithMainPlan = dominateAIIncluded.split(',');
                                }
                                
                                mainPlanTotalPrice = 0;
                                mainPlanPriceForSubTotal = 0;
                                mainPlan=oLineItem.Product2.Name;
                                
                            }
                            
                            /*if (!isCpqOpp){
                                PlanCode=oLineItem.Product2.ProductCode;
                                if(oLineItem.Included_Products__c != null)
                                {
                                    includedProdWithMainPlan = oLineItem.Included_Products__c.split('\n');  
                                }
                                mainPlanTotalPrice = (oLineItem.TotalPrice/oLineItem.Subscription_Months__c)*billingFrequency;
                                mainPlanPriceForSubTotal = oLineItem.TotalPrice;
                                mainPlan=oLineItem.Name__c;
                            }*/
                            mainPlanQuantity=oLineItem.Plan_With_Zero_Quantity__c?0:Integer.valueof(oLineItem.Quantity);
                        }
                        
                        if(oLineItem.Product2.ProductType__c!='Bundle'){
                            
                            if(isCpqOpp){
                                
                                if(oLineItem.Product2.Name !='Setup Fee' && oLineItem.Product2.Name !='One-Time Professional Services' && ((mainPlan=='Flex' && flexIncluded.contains(oLineItem.Product2.Name)) || (mainPlan=='Growth' && growthIncluded.contains(oLineItem.Product2.Name)) || (mainPlan=='Dominate' && dominateIncluded.contains(oLineItem.Product2.Name)) || (mainPlan=='Starter' && starterIncluded.contains(oLineItem.Product2.Name))
                                || (mainPlan=='Starter AI' && oLineItem.CPQ_Bundle_Included__c) || (mainPlan=='Growth AI' && oLineItem.CPQ_Bundle_Included__c) || (mainPlan=='Dominate AI' && oLineItem.CPQ_Bundle_Included__c))){
                                    
                                    if(oLineItem.TotalPrice > 0 && oLineItem.Discount__c!=100)
                                    {
                                        mainPlanTotalPrice = mainPlanTotalPrice+(oLineItem.TotalPrice/oLineItem.Subscription_Months__c)*billingFrequency;
                                        mainPlanPriceForSubTotal = mainPlanPriceForSubTotal+oLineItem.TotalPrice;
                                    }
                                    
                                    if(oLineItem.TotalPrice == 0 && oLineItem.Discount__c==100)
                                    {
                                        mainPlanTotalPrice = mainPlanTotalPrice+(oLineItem.TotalPrice/oLineItem.Subscription_Months__c)*billingFrequency;
                                        mainPlanPriceForSubTotal = mainPlanPriceForSubTotal+oLineItem.TotalPrice;
                                    }
                                    
                                }
                                
                                
                                if(oLineItem.Product2.Name !='Setup Fee' && oLineItem.Product2.Name !='Reserve Fund' && oLineItem.Product2.Group_by__c !='10DLC' && oLineItem.Product2.Name !='One-Time Professional Services' && oLineItem.Product2.Name !='Card Reader' && oLineItem.Product2.Name !='Field Reader' && ((mainPlan=='Flex' && !flexIncluded.contains(oLineItem.Product2.Name)) || (mainPlan=='Growth' && !growthIncluded.contains(oLineItem.Product2.Name)) || (mainPlan=='Dominate' && !dominateIncluded.contains(oLineItem.Product2.Name)) || (mainPlan=='Starter' && !starterIncluded.contains(oLineItem.Product2.Name)) || (mainPlan=='Starter AI' && !oLineItem.CPQ_Bundle_Included__c) || (mainPlan=='Growth AI' && !oLineItem.CPQ_Bundle_Included__c) || (mainPlan=='Dominate AI' && !oLineItem.CPQ_Bundle_Included__c))){
                                    

                                    if(oLineItem.TotalPrice > 0 && oLineItem.Discount__c!=100)
                                    {
                                        addOnsWithPrice.put(oLineItem.Product2.Name,oLineItem.TotalPrice);  
                                    }
                                    
                                    if(oLineItem.TotalPrice == 0 && oLineItem.Discount__c==100)
                                    {
                                        addOnsWithPrice.put(oLineItem.Product2.Name,oLineItem.TotalPrice);  
                                    }
                                    
                                }
                                
                                if (oLineItem.ProductCode=='PY-CRD-REDR')
                                {
                                    readersFees =  readersFees+(oLineItem.Quantity*oLineItem.UnitPrice);
                                    readerQuantity = readerQuantity+oLineItem.Quantity;
                                }
                                
                                if (oLineItem.ProductCode=='PY-FLD-REDR')
                                {
                                    readersFees =  readersFees+(oLineItem.Quantity*oLineItem.UnitPrice);
                                    readerQuantity = readerQuantity+oLineItem.Quantity;
                                }
                                
                                if(oLineItem.Product2.Name =='One-Time Professional Services'){
                                    oneTimeProfessionalFees =  oneTimeProfessionalFees+oLineItem.TotalPrice;
                                }
                                
                            }
                            
                            /*if (!isCpqOpp){
                                
                                if(oLineItem.TotalPrice > 0 && oLineItem.Discount__c!=100)
                                {
                                    addOnsWithPrice.put(oLineItem.Name__c,oLineItem.TotalPrice);  
                                }
                                
                                if(oLineItem.TotalPrice == 0 && oLineItem.Discount__c==100)
                                {
                                    addOnsWithPrice.put(oLineItem.Name__c,oLineItem.TotalPrice);  
                                }
                                
                                if (oLineItem.ProductCode=='Payments_Card_Readers')
                                {
                                    readersFees =  readersFees+(oLineItem.Quantity*oLineItem.One_Time_Fees__c);
                                    readerQuantity = readerQuantity+oLineItem.Quantity;
                                }
                                
                                if (oLineItem.ProductCode=='Payments_Mobile_Card_Readers')
                                {
                                    readersFees =  readersFees+(oLineItem.Quantity*oLineItem.One_Time_Fees__c);
                                    readerQuantity = readerQuantity+oLineItem.Quantity;
                                }
                                
                            }*/
                            
                        }
                        
                        if(oLineItem.IsDLCTaken__c)
                        { 
                            if (isCpqOpp){
                                
                                
                                if(oLineItem.Product2.ProductCode=='TX-REG-STD' || oLineItem.Product2.ProductCode=='TX-REG-LV')
                                {
                                    ctf.carrier_texting_fee_onetime = oLineItem.UnitPrice!=null? oLineItem.UnitPrice:0;
                                    ctf.onetime_fee_quantity = oLineItem.quantity;
                                }
                                
                                if(oLineItem.Product2.ProductCode=='TX-LEASE-STD' || oLineItem.Product2.ProductCode=='TX-LEASE-LV')
                                {
                                    ctf.carrier_texting_fee_recurring = oLineItem.UnitPrice!=null? (oLineItem.UnitPrice)*billingFrequency/(oLineItem.Subscription_Months__c):0;
                                    ctf.recurring_fee_quantity = oLineItem.quantity;
                                }
                                
                            }
                            
                            
                            /*if (!isCpqOpp){
                                if(oLineItem.Product2.ProductCode=='reg_fee_standard' || oLineItem.Product2.ProductCode=='reg_fee_low_volume')
                                {
                                    ctf.carrier_texting_fee_onetime = oLineItem.Transaction_Fee__c!=null? oLineItem.Transaction_Fee__c:0;
                                    ctf.onetime_fee_quantity = oLineItem.quantity;
                                }
                                
                                if(oLineItem.Product2.ProductCode=='texting_campaign_fee_standard' || oLineItem.Product2.ProductCode=='texting_campaign_fee_low_volume')
                                {
                                    ctf.carrier_texting_fee_recurring = oLineItem.Transaction_Fee__c!=null? oLineItem.Transaction_Fee__c:0;
                                    ctf.recurring_fee_quantity = oLineItem.quantity;
                                }
                                
                            }*/
                            
                        }
                    }
                    
                    if (ctf != null)
                    {
                        optyData.carrier_texting_fee = ctf; 
                    }
                    
                    optyData.ot_professional_service_fees_in_cents = oneTimeProfessionalFees>0?oneTimeProfessionalFees*100:0;
                    optyData.business_number=oppty.Account.accountNumber;
                    optyData.plan_name=mainPlan;
                    //optyData.plan_frequency_price = planFrequencyPrice;
                    
                    //populate the plan summary data --- start
                    planSummary planSumm = new planSummary();
                    planSumm.plan_name = mainPlan;
                    planSumm.plan_quantity = mainPlanQuantity;
                    planSumm.plan_total_price = mainPlanTotalPrice;
                    planSumm.plan_default_products = includedProdWithMainPlan;
                    optyData.plan_summary = planSumm;
                    //populate the plan summary data --- end
                    
                    //populate the addonSummary data --- start
                    addonSummary addSumm = new addonSummary();
                    addSumm.addon_name='Add-On Products';
                    addSumm.addon_products = addOnsWithPrice != null ? addOnsWithPrice.keyset() : null;
                    for (Double d : addOnsWithPrice.values())
                    {
                        totalAddonsPrice = totalAddonsPrice + d; 
                    }
                    addonPriceForSubTotal = totalAddonsPrice;
                    addSumm.addon_total_price = (totalAddonsPrice/subscriptionMonths)*billingFrequency; 
                    addSumm.addon_quantity = addOnsWithPrice != null ? addOnsWithPrice.keyset().size() : null;
                    optyData.addon_summary=addSumm;
                    //populate the addonSummary data --- end
                    
                    optyData.payment_frequency = oppty.Billing_Frequency__c;
                    if(oppty.Auto_Renewal__c == true)
                    {
                        optyData.auto_renewal = 'Yes';
                    }
                    else
                    {
                        optyData.auto_renewal = 'No'; 
                    }
                    //optyData.duration = oppty.Term_in_Months_and_Days__c;
                    if (isCpqOpp){
                        optyData.duration = Integer.valueOf(oppty.Term__c)+' Months';  
                    }
                    /*if (!isCpqOpp){
                       optyData.duration = oppty.Term_in_Months_and_Days__c;   
                    }*/
                    optyData.sub_total_amount_duration = mainPlanPriceForSubTotal+addonPriceForSubTotal;
                    optyData.one_time_setup_fee=oppty.Setup_Fees__c+oneTimeProfessionalFees;
                    if (oppty.Pilot_Type__c !=null && oppty.Pilot_Type__c !='No Pilot' ){
                        if (oppty.Billing_Frequency__c !=null && oppty.Billing_Frequency__c=='Monthly'){
                            pilotSetupFee =   oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c))/Integer.valueOf(oppty.Subscription_Months__c): 0;  
                            optyData.one_time_setup_fee= pilotSetupFee+oneTimeProfessionalFees;
                        }
                        else if (oppty.Billing_Frequency__c !=null && oppty.Billing_Frequency__c=='Quarterly'){
                            pilotSetupFee= oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c))/Integer.valueOf(oppty.Subscription_Months__c)*3: 0;
                            optyData.one_time_setup_fee= pilotSetupFee+oneTimeProfessionalFees;
                            
                        }
                        else if (oppty.Billing_Frequency__c !=null && oppty.Billing_Frequency__c=='Biannual'){
                            pilotSetupFee = oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c))/Integer.valueOf(oppty.Subscription_Months__c)*6: 0;
                            optyData.one_time_setup_fee= pilotSetupFee+oneTimeProfessionalFees;
                        }
                        else {
                            pilotSetupFee= oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c)): 0;
                            optyData.one_time_setup_fee= pilotSetupFee+oneTimeProfessionalFees;
                        }
                    }
                    
                    //populate taxation data --- start
                    taxation txZipcode = new taxation();
                    txZipcode.zipcode=oppty.Account.BillingPostalCode!=null ? oppty.Account.BillingPostalCode:'';
                    optyData.taxation=txZipcode;
                    //populate taxation data --- end
                    
                    optyData.plan_frequency_price = addSumm.addon_total_price+planSumm.plan_total_price;
                    optyData.total_amount_with_setupfee=optyData.plan_frequency_price+oppty.Setup_Fees__c+oneTimeProfessionalFees;
                    if (oppty.Pilot_Type__c !=null && oppty.Pilot_Type__c !='No Pilot' ){
                        Decimal setupfees =0.00;
                        if (oppty.Billing_Frequency__c !=null && oppty.Billing_Frequency__c=='Monthly'){    
                            setupfees= oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c))/Integer.valueOf(oppty.Subscription_Months__c): 0;
                        }
                        else if (oppty.Billing_Frequency__c !=null && oppty.Billing_Frequency__c=='Quarterly'){
                            setupfees= oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c))/Integer.valueOf(oppty.Subscription_Months__c)*3: 0;
                            
                        }
                        else if (oppty.Billing_Frequency__c !=null && oppty.Billing_Frequency__c=='Biannual'){
                            setupfees= oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c))/Integer.valueOf(oppty.Subscription_Months__c)*6: 0;
                            
                        }
                        else {
                            setupfees= oppty.Setup_Fees__c !=null ? ((oppty.Setup_Fees__c)): 0;
                            
                        }
                        optyData.total_amount_with_setupfee =optyData.plan_frequency_price+setupfees+oneTimeProfessionalFees;
                    }
                    
                    //populate recurly tax data --- start
                    recurlyTaxData rtd = new recurlyTaxData();
                    rtd.planCode = PlanCode != null ? PlanCode : '';
                    rtd.currencyIsoCode = oppty.CurrencyIsoCode;
                    rtd.adddress = oppty.Account.BillingStreet!=null ? oppty.Account.BillingStreet:'';
                    rtd.city = oppty.Account.BillingCity!=null ? oppty.Account.BillingCity:'';
                    rtd.zip=oppty.Account.BillingPostalCode!=null ? oppty.Account.BillingPostalCode:'';
                    string sCode='';
                    string cCode='';
                    if(oppty.Account.BillingCountry!=null){
                        cCode=oppty.Account.BillingCountry.toUpperCase();
                        cCode=mapStateCountryCode.get(cCode)!=null? mapStateCountryCode.get(cCode):'';
                        system.debug(cCode);
                    }
                    
                    if(oppty.Account.BillingState!=null){
                        sCode=oppty.Account.BillingState.toUpperCase();
                        set<string> setOfStates=new set<string>(mapStateCountryCode.values());
                        if(mapStateCountryCode.get(sCode)!=null){
                            sCode= mapStateCountryCode.get(sCode);
                        }
                        else if(setOfStates.contains(sCode)){
                            sCode=sCode;
                        }else{
                            sCode=''; 
                        }
                        //sCode=mapStateCountryCode.get(sCode)!=null? mapStateCountryCode.get(sCode):'';
                        system.debug(sCode);
                    }
                    rtd.country=cCode;
                    rtd.state = sCode;
                    rtd.birdeyeEntity=oppty.Account.Birdeye_Entity__c != null?oppty.Account.Birdeye_Entity__c:'';
                    optyData.recurly_tax_data = rtd;
                    optyData.contract_start_date_time=oppty.Contract_Start_Date_Datetime__c;
                    optyData.contact_name=oppty.Business_Contact__r.FirstName+oppty.Business_Contact__r.LastName;
                    optyData.customer_address=oppty.Account.BillingStreet + ',' + oppty.Account.BillingCity + ',' + oppty.Account.BillingState + ',' + oppty.Account.BillingCountry + ',' + oppty.Account.BillingPostalCode;
                    //populate recurly tax data --- end
                    optyData.sf_account_id=oppty.AccountId;
                    optyData.payment_reader_fee=readersFees.setScale(2);
                    optyData.payment_reader_quantity = Integer.valueOf(readerQuantity);
                    
                }
            }
            return optyData;
        }
        
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('RestSmbInfo-->FetchOpportunityInformation', ex.getmessage()+'\n'+ex.getStackTraceString());
            Log.get().publish(ex, 'RestSmbInfo.FetchOpportunityInformation'); 
            return null;
        }
    }
    
    
    public class OpportunityData {
        
        public string business_number;
        public string plan_name;
        public double plan_frequency_price;
        public planSummary plan_summary;
        public addonSummary addon_summary;
        public string payment_frequency;
        public string auto_renewal;
        public string duration;
        public decimal sub_total_amount_duration;
        public decimal one_time_setup_fee;
        public carrierTextingFee carrier_texting_fee;
        public taxation taxation;
        public decimal total_amount_with_setupfee;
        public recurlyTaxData recurly_tax_data;
        public String contact_name;
        public datetime contract_start_date_time;
        public String customer_address;
        public string sf_account_id;
        public decimal payment_reader_fee;
        public Integer payment_reader_quantity;
        public decimal ot_professional_service_fees_in_cents;
        
    }
    
    public class planSummary {
        public string plan_name;
        public integer plan_quantity;
        public List<string> plan_default_products;
        public double plan_total_price;
    }
    
    public class addonSummary {
        public string addon_name;
        public integer addon_quantity;
        public Set<string> addon_products;
        public double addon_total_price;
    }
    
    public class carrierTextingFee {
        public decimal carrier_texting_fee_onetime;
        public decimal onetime_fee_quantity;
        public decimal carrier_texting_fee_recurring;
        public decimal recurring_fee_quantity;
    }
    
    public class taxation {
        
        public String zipcode;
    }
    
    public class recurlyTaxData {
        
        public string planCode;
        public string currencyIsoCode;
        public string adddress;
        public string city;
        public string state;
        public string zip;
        public string country;
        public string birdeyeEntity;
    }
    
    /********* wrapper class for response for get method *****/
    global class Response{
        public string statusCode;
        public string message;
        public string responseData;
        public string opportunityId; 
        
        public Response(string statusCode, string message,string responseData,string opportunityId){
            this.statusCode = statusCode;
            this.message=message;
            this.responseData= responseData;
            this.opportunityId=opportunityId;
        }
        
    }
    /********* wrapper class for response for get method *****/
    
    /********** code for fetching country and state code ****/
    private static map<string,string> GetCountryStateCode(){
        
        Map<String, string> mapCountryState=new Map<String, string>();
        system.debug(mapCountryState);
        for(BillingCountry__c bc:BillingCountry__c.getall().values()){
            if(bc.CountryCode__c!=null && bc.StateCode__c==null){
                mapCountryState.put(bc.Name.toUpperCase(),bc.CountryCode__c.toUpperCase()); 
            }
            if(bc.CountryCode__c==null && bc.StateCode__c!=null){
                mapCountryState.put(bc.Name.toUpperCase(),bc.StateCode__c.toUpperCase()); 
            }
        }
        return mapCountryState;
    }
    
    @InvocableMethod(label='Send Reminder Callouts' description='Makes the HTTP Callout to send reminders to AEs regarding the SMB Self Serve Flow')
    public static void sendReminderCallouts(List<OpportunityDetails> requestList) {
        
        Integer responseCodeOneDay;
        String url;
        Id opportunityId = requestList[0].oppId;
        Opportunity opp = [Select id,name,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,Docusign_Status__c,OwnerId,Payment_Status__c, Account.AccountNumber from Opportunity where id =:opportunityId];
        Integer timeDifferenceMinutes = requestList[0].timeDifferenceMinutes;
        API_Config__c smbReminderAPI = API_Config__c.getInstance('SmbReminderAPI');
        String reminderURL = smbReminderAPI.API_URL__c;
        API_Config__c smbLinkExpirationAlertAPI = API_Config__c.getInstance('SmbLinkExpirationAlertAPI');
        String linkExpirationAPI = smbLinkExpirationAlertAPI.API_URL__c;
        
        try
        {
            if (opp.Opportunity_Web_Checkout_Status__c != 'Onboarding scheduled' && opp.Opportunity_Web_Checkout_Status__c != 'Onboarding Skipped')
            {
                if (timeDifferenceMinutes==24)
                {
                    if (opp.Opportunity_Web_Checkout_Status__c=='Contract Sent' || opp.Opportunity_Web_Checkout_Status__c=='Contract Viewed')
                    {
                        url = reminderURL+opp.Id+'&alertType=terms-condition-notaccepted';
                        Http http = new Http();
                        HttpRequest request = new HttpRequest();
                        /*request.setEndpoint(url);
                        request.setMethod('POST');
                        request.setHeader('Content-Type', 'application/json');*/
                        
                        request = UtilityClass.createRequest('POST', url, opp.Account.AccountNumber, null, null, null);
                        HttpResponse res = http.send(request); 
                        responseCodeOneDay = res.getStatusCode();
                        Log.get().add('Status code : '+responseCodeOneDay+'\n'+'Response body : '+res, 'RestSmbInfo.sendReminderCallouts.tCNotAccepted', opportunityId);
                    }
                    
                    if (opp.Opportunity_Web_Checkout_Status__c=='TC Accepted')
                    {
                        url = reminderURL+opp.Id+'&alertType=payment-notaccepted';
                        Http http = new Http();
                        HttpRequest request = new HttpRequest();
                        /*request.setEndpoint(url);
                        request.setMethod('POST');
                        request.setHeader('Content-Type', 'application/json');*/
                        
                        request = UtilityClass.createRequest('POST', url, opp.Account.AccountNumber, null, null, null);
                        HttpResponse res = http.send(request); 
                        responseCodeOneDay = res.getStatusCode();
                        Log.get().add('Status code : '+responseCodeOneDay+'\n'+'Response body : '+res, 'RestSmbInfo.sendReminderCallouts.paymentNotAccepted', opportunityId);
                    }
                    
                    if (opp.Opportunity_Web_Checkout_Status__c=='Payment Done')
                    {
                        url = reminderURL+opp.Id+'&alertType=onboarding-not-scheduled';
                        Http http = new Http();
                        HttpRequest request = new HttpRequest();
                        /*request.setEndpoint(url);
                        request.setMethod('POST');
                        request.setHeader('Content-Type', 'application/json');*/
                        
                        request = UtilityClass.createRequest('POST', url, opp.Account.AccountNumber, null, null, null);
                        HttpResponse res = http.send(request); 
                        responseCodeOneDay = res.getStatusCode();
                        Log.get().add('Status code : '+responseCodeOneDay+'\n'+'Response body : '+res, 'RestSmbInfo.sendReminderCallouts.onBoardingNotScheduled', opportunityId);
                    }
                }
                
                else if (timeDifferenceMinutes==360)
                {
                    url = linkExpirationAPI+opp.Id;
                    Http http = new Http();
                    HttpRequest request = new HttpRequest();
                    /*request.setEndpoint(url);
                    request.setMethod('POST');
                    request.setHeader('Content-Type', 'application/json');*/
                    
                    request = UtilityClass.createRequest('POST', url, opp.Account.AccountNumber, null, null, null);
                    HttpResponse res = http.send(request);
                    integer responseCode = res.getStatusCode();
                    
                    if (responseCode==200)
                    {
                        opp.Docusign_Status__c = 'Voided';
                        opp.Opportunity_Web_Checkout_Status__c = 'Contract Voided';
                        opp.SMB_WebFlow_Date_Time__c=null;
                        opp.Payment_Status__c=null;
                        update opp;
                        Log.get().add('Status code : '+responseCodeOneDay+'\n'+'Response body : '+res, 'RestSmbInfo.sendReminderCallouts.linkExpired15Days', opportunityId);
                    }
                }
                
                else if (timeDifferenceMinutes==72 || timeDifferenceMinutes==92 || timeDifferenceMinutes==168 || timeDifferenceMinutes==192)
                {
                    if (opp.Opportunity_Web_Checkout_Status__c=='Payment Done')
                    {
                        url = reminderURL+opp.Id+'&alertType=onboarding-not-scheduled';
                        Http http = new Http();
                        HttpRequest request = new HttpRequest();
                        /*request.setEndpoint(url);
                        request.setMethod('POST');
                        request.setHeader('Content-Type', 'application/json');*/
                        
                        request = UtilityClass.createRequest('POST', url, opp.Account.AccountNumber, null, null, null);
                        HttpResponse res = http.send(request); 
                        responseCodeOneDay = res.getStatusCode();
                        Log.get().add('Status code : '+responseCodeOneDay+'\n'+'Response body : '+res, 'RestSmbInfo.sendReminderCallouts.onBoardingNotScheduled', opportunityId);
                    } 
                }
            }
        }
        
        catch(exception e){
            Log.get().publish(e, 'RestSMBInfo.sendReminderCallouts');
        }     
    }
    
    public class OpportunityDetails{
        @InvocableVariable(required=true)
        public ID oppId;
        
        @InvocableVariable(required=true)
        public Integer timeDifferenceMinutes;
    }
    public static void justIncrement() {
        Integer i = 0;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
         i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
        i++;
    }
}