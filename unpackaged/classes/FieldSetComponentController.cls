/*
* @Created Date:- 30th APRIL 2019
* @Author : Naresh Kumar
* @Description : Class used for the lightning component which illustrate how to use Field Set in
*              : Salesforce Lightning Component
* @Company : BirdEye
* @Name : FieldSetComponentController
*/
public class FieldSetComponentController {
    
    /*
* @Created Date:- 30th APRIL 2019
* @Author : Naresh Kumar
* @Name : getFieldSetMember
* @ReturnType : String
* @param : String objectName , String fieldSetName
* @Description : List all the Fields that are added into the FielsSet
*/
    @AuraEnabled //@future
    public static List<String> getFieldSetMember(String objectName , String fieldSetName){
        
        System.debug(':: objectName :: '+objectName);
        System.debug(':: fieldSetName :: '+fieldSetName);       
        List<FieldSetMemberWrapperClass> wrapperList = new List<FieldSetMemberWrapperClass>();
        Schema.SObjectType sObj = Schema.getGlobalDescribe().get(objectName);
        System.debug(':: sObj :: '+sObj);
        List<String> fieldApiName = new List<String>();
        for(Schema.FieldSetMember fieldMember : sObj.getDescribe().fieldSets.getMap().get(fieldSetName).getFields()){
            System.debug(':: fieldMember :: '+fieldMember);
            FieldSetMemberWrapperClass wrapper = new FieldSetMemberWrapperClass();
            wrapper.isDBRequired = fieldMember.getDbRequired();
            wrapper.isRequired = fieldMember.getRequired();
            wrapper.fieldType = String.valueOf(fieldMember.getType());
            wrapper.fieldLabel = fieldMember.getLabel();
            wrapper.fieldAPIName = fieldMember.getFieldPath();
            fieldApiName.add(fieldMember.getFieldPath());
            
            if(String.valueOf(fieldMember.getType()) == 'PICKLIST' ||
               String.valueOf(fieldMember.getType()) == 'MULTIPICKLIST'){
                   wrapper.pickListValues = sObj.getDescribe().fields.getMap().get(fieldMember.getFieldPath())
                       .getDescribe().getPicklistValues();
               }
            wrapperList.add(wrapper);
        }
        System.debug('#### wrapperList '+wrapperList);
        if(!wrapperList.isempty())
            wrapperList[0].listFieldNames = fieldApiName;
        return fieldApiName;
    }
    
    @AuraEnabled
    public static List<String> getPicklistOptions(String objectName , String fieldName){
        LIST<STRING> picklistValues = new LIST<STRING>();
        Schema.SObjectType objSobjectType = Schema.getGlobalDescribe().get(objectName) ;
        Schema.DescribeSObjectResult objDescribeSobject = objSobjectType.getDescribe() ;
        Map<String,Schema.SObjectField> fields = objDescribeSobject.fields.getMap() ;
        Schema.DescribeFieldResult fieldResult = fields.get(fieldName).getDescribe();
        List<Schema.PicklistEntry> ple = fieldResult.getPicklistValues();
        for( Schema.PicklistEntry pickListVal : ple){
            //System.debug(pickListVal.getLabel() +' '+pickListVal.getValue());
            picklistValues.add(pickListVal.getValue());
        }
        return picklistValues;
    }
    
    @AuraEnabled
    public static String getDocuSignStatus(String oppId){
        
        String status = '';
        try{
            if(String.isNotEmpty(oppId)){
                status = [SELECT dsfs__Envelope_Status__c FROM dsfs__DocuSign_Status__c WHERE dsfs__Opportunity__c =: oppId].dsfs__Envelope_Status__c;
            }
        }catch(Exception e){}
        
        return status;
    }
    
    @AuraEnabled
    public static CRMWrapper getCRMDetail(){
        CRMWrapper crmWrapObj=new CRMWrapper();
        List<CRM_Detail__c> crmList=[SELECT Id,Name,Integration_Type__c,Version__c FROM CRM_Detail__c where Is_Supported__c=true Order By Name ASC];
        List<string> listOfIntegration;
        List<string> listOfVersion;
        List<String> listOfIntegrationV1;
        List<string> listOfVersionV1;
        
        
        
        for(CRM_Detail__c crmObj:crmList){
            listOfIntegration=new List<string>();
            listOfVersion=new List<string>();
            listOfIntegrationV1=new List<string>();
            listOfVersionV1=new List<string>();
            
            if(string.isNotBlank(crmObj.Integration_Type__c) && string.isNotBlank(crmObj.Version__c)){
                if(string.valueof(crmObj.Integration_Type__c).contains(',') && string.valueof(crmObj.Version__c).contains(',')){  
                    listOfIntegration=crmObj.Integration_Type__c.split(',');
                    for(String s:listOfIntegration){
                        listOfIntegrationV1.add(s.trim());
                    }
                    listOfVersion=crmObj.Version__c.split(',');
                    for(String s1:listOfVersion){
                        listOfVersionV1.add(s1.trim());
                    }
                    listOfVersionV1.sort();
                    listOfIntegrationV1.sort();
                    crmWrapObj.mapofCRMIntgeration.put(crmObj.Name,listOfIntegrationV1);
                    crmWrapObj.mapofCRMNameToId.put(crmObj.Name,crmObj.Id);
                    crmWrapObj.mapofCRMVersion.put(crmObj.Name,listOfVersionV1);
                }
                else if(string.valueof(crmObj.Integration_Type__c).contains(',') && !string.valueof(crmObj.Version__c).contains(',')){
                    listOfIntegration=crmObj.Integration_Type__c.split(',');
                    for(String s:listOfIntegration){
                        listOfIntegrationV1.add(s.trim());
                    }
                    
                    listOfIntegrationV1.sort();
                    crmWrapObj.mapofCRMIntgeration.put(crmObj.Name,listOfIntegrationV1);
                    crmWrapObj.mapofCRMNameToId.put(crmObj.Name,crmObj.Id);
                    listOfVersion.add(crmObj.Version__c.trim());
                    listOfVersion.sort();
                    crmWrapObj.mapofCRMVersion.put(crmObj.Name,listOfVersion);
                }
                else if(!string.valueof(crmObj.Integration_Type__c).contains(',') && string.valueof(crmObj.Version__c).contains(',')){
                    listOfVersion=crmObj.Version__c.split(',');
                    
                    for(String s1:listOfVersion){
                        listOfVersionV1.add(s1.trim());
                    }
                    listOfIntegration.add(crmObj.Integration_Type__c.trim());
                    listOfVersionV1.sort();
                    listOfIntegration.sort();
                    
                    crmWrapObj.mapofCRMIntgeration.put(crmObj.Name,listOfIntegration);
                    crmWrapObj.mapofCRMNameToId.put(crmObj.Name,crmObj.Id);
                    crmWrapObj.mapofCRMVersion.put(crmObj.Name,listOfVersionV1);
                }
                else{
                    listOfVersion.add(crmObj.Version__c.trim());
                    listOfIntegration.add(crmObj.Integration_Type__c.trim());
                    listOfVersion.sort();
                    listOfIntegration.sort();
                    
                    crmWrapObj.mapofCRMIntgeration.put(crmObj.Name,listOfIntegration);
                    crmWrapObj.mapofCRMNameToId.put(crmObj.Name,crmObj.Id);
                    crmWrapObj.mapofCRMVersion.put(crmObj.Name,listOfVersion);
                }
                
            }
            else if(string.isNotBlank(crmObj.Integration_Type__c) && string.isBlank(crmObj.Version__c)){
                if(string.valueof(crmObj.Integration_Type__c).contains(',')){  
                    listOfIntegration=crmObj.Integration_Type__c.split(',');
                    for(String s:listOfIntegration){
                        listOfIntegrationV1.add(s.trim());
                    }
                    
                    listOfIntegrationV1.sort();
                    crmWrapObj.mapofCRMNameToId.put(crmObj.Name,crmObj.Id);
                    crmWrapObj.mapofCRMIntgeration.put(crmObj.Name,listOfIntegrationV1);
                }
                else{
                    listOfIntegration.add(CrmObj.Integration_Type__c.trim());
                    listOfIntegration.sort();
                    crmWrapObj.mapofCRMNameToId.put(crmObj.Name,crmObj.Id);
                    crmWrapObj.mapofCRMIntgeration.put(crmObj.Name,listOfIntegration);
                }
            }
            
            else if(string.isBlank(crmObj.Integration_Type__c) && string.isNotBlank(crmObj.Version__c)){
                if(string.valueof(crmObj.Version__c).contains(',')){  
                    listOfVersion=crmObj.Version__c.split(',');
                    
                    for(String s1:listOfVersion){
                        listOfVersionV1.add(s1.trim());
                    }
                    listOfVersionV1.sort();
                    crmWrapObj.mapofCRMVersion.put(crmObj.Name,listOfVersionV1);
                }
                else{
                    listOfVersion.add(crmObj.Version__c.trim());
                    listOfVersion.sort();
                    crmWrapObj.mapofCRMVersion.put(crmObj.Name,listOfVersion);
                }
            }
            
            else{
                crmWrapObj.mapofCRMVersion.put(crmObj.Name,listOfVersion);
                crmWrapObj.mapofCRMIntgeration.put(crmObj.Name,listOfIntegration);
                crmWrapObj.mapofCRMNameToId.put(crmObj.Name,crmObj.Id);
            }          
        }
        
        return  crmWrapObj;
        
    }
    
    @AuraEnabled
    public static CommonWrapper validateBeforeSending(String oppId){
        
        CommonWrapper objWrapper = new CommonWrapper();
        if(String.isNotEmpty(oppId)){
            //BIRDEYE-91120 -Prevent Partner deals with less than 70% locations
            //BIRDEYE-100480 -SFDC:Automate a way to send payment link to clients
            List<Opportunity> oppobj = [SELECT Party__c,Account.Is_CPQ_Account__c, SAL_Verification_Status__c,Manual_Contract__c, Manual_Contract_Status__c, Name, Account.Id,Account_Update__c,Payment_Status__c,Account_Business_Type__c,Special_Terms__c,
                                        Prevent_Partner_Approval__c,Docusign_Status__c,Require_Approval__c,X10DLC_Texting_Type__c,
                                        Onboard_Status__c,Type,Recordtype.DeveloperName, Business_Contact__c,Contract_Approval_Status__c,
                                        Business_Contact__r.Email,Business_Type__c,Business_Contact__r.FirstName,Business_Contact__r.LastName, 
                                        Add_User_To_Dashboard__c, Contract_Signed_Date_Time__c,Free_Months_Included__c,Payment_Mode__c,
                                        Paid_Period_Start_Date__c,Contract_Type__c,Prioritized_Requirements__c, (Select Id, Title from CombinedAttachments where FileExtension = 'docx' AND (NOT Title LIKE '%SOW_%') AND (NOT Title LIKE 'Final%') order by createddate desc LIMIT 1), 
                                        LeadSource,Other_Documents__c,Lead_Campaign__c,Account.Birdeye_Entity__c,Upsell_Type__c,Reason_for_Non_Annual_Billing__c,Account.Partner_s_Clients_Locations__c,SMB_Self_Serve_Flow__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,Business_Contact__r.AccountId,AccountId,Web_Checkout_Contract_Generated__c,Pilot_Type__c,(Select id from OpportunityLineItems)  
                                        FROM Opportunity 
                                        WHERE Id =: oppId LIMIT 1];
            
            if(oppobj.size()>0){
                
                List<Account> accList= [SELECT Id,Account_Status__c,Is_CPQ_Account__c, Name,Phone, AccountNumber,customer_segment__c,Segment__c, BillingStreet, BillingCity, BillingState,Billing_Type__c,
                                        BillingPostalCode,BillingCountry,Business_Type__c,CRM_Detail__c, CRM_Detail__r.Name, Other_CRM__c,Desired_Outcome__c,Number_of_New_Customers_Month__c,Implementation_Plan__c,
                                        Integration_Type__c,Industry,Website,CRM_Version__c,Onboard_Scheduled_For__c,Birdeye_Entity__c,ABN_NZBN_VAT_Number__c,No_Texting_Registration__c,Partner_s_Clients_Locations__c,NumberOfEmployees FROM Account WHERE Id =: oppobj[0].Account.Id LIMIT 1];
                
                objWrapper.objAcc = accList[0];
                objWrapper.businessConFName=oppobj[0].Business_Contact__r.FirstName;
                objWrapper.businessConLName=oppobj[0].Business_Contact__r.LastName;
                
                objWrapper.objOpp = oppobj[0];
                
                
            }
        }
        System.debug(':: objWrapper :: '+objWrapper);
        
        Map<string,Peacock_Messages__c> mapCodes = Peacock_Messages__c.getAll();
        Map<String, String> mapStrToStr = new Map<String, String>();
        
        for(Peacock_Messages__c objCustom : mapCodes.values()){
            mapStrToStr.put(objCustom.Name, objCustom.Message__c);
        }
        
        objWrapper.missingOppId = mapStrToStr.get('OpportunityId');
        objWrapper.missingPlanName = mapStrToStr.get('Plan_Name__c');
        objWrapper.missingTempId = mapStrToStr.get('templateId');
        objWrapper.missingBusinessCon = mapStrToStr.get('Business_Contact__c');
        objWrapper.missingProductsDemoed = mapStrToStr.get('Prioritized_Requirements__c');
        objWrapper.missingOtherDocuments = mapStrToStr.get('OtherDocuments_ContractType');
        objWrapper.missingContractType = mapStrToStr.get('OtherDocuments_ContractType');
        
        //BIRD-84983
        String profileName=[Select Id,Name from Profile where Id=:userinfo.getProfileId()].Name;
        objWrapper.profileName = profileName;
        
        return objWrapper;
    }
    
    
    public class CRMWrapper{
        
        @AuraEnabled
        public Map<String,List<string>> mapofCRMIntgeration;
        @AuraEnabled
        public Map<String,string> mapofCRMNameToId;
        @AuraEnabled
        public Map<String,List<string>> mapofCRMVersion;
        
        public CRMWrapper(){
            this.mapofCRMIntgeration =new Map<String,List<string>>();
            this.mapofCRMVersion =new Map<String,List<string>>();
            this.mapofCRMNameToId =new Map<String,string>();
        }
    }
    @AuraEnabled
    public static String doUpsertObjects(sObject objectData){
        if(objectData != null)
            upsert objectData;
        return JSON.serialize(objectData);
    }
    
    @AuraEnabled
    public static String checkContractStatus(String oppId){
        String approvalStatus = '';
        try{
            if(String.isNotEmpty(oppId)){
                approvalStatus = [SELECT Contract_Approval_Status__c,Pilot_Type__c,SAL_Verification_Status__c FROM Opportunity WHERE Id =: oppId].Contract_Approval_Status__c ;
            }
            return approvalStatus;
        }
        catch(Exception ex){
            approvalStatus='';
        }
        return approvalStatus;
    }
    
    @AuraEnabled
    public static CommonWrapper checkAccountNumber(String oppId){
        
        CommonWrapper objWrapper = new CommonWrapper();
        if(String.isNotEmpty(oppId)){
            //BIRDEYE-91120 -Prevent Partner deals with less than 70% locations
            //BIRDEYE-100480 -SFDC:Automate a way to send payment link to clients
            List<Opportunity> oppobj = [SELECT Party__c,isClosed,SBQQ__PrimaryQuote__r.Show_individual_lines__c, SBQQ__PrimaryQuote__c,SAL_Verification_Status__c,Manual_Contract__c, Manual_Contract_Status__c,Sales_VP_SAL_Approval_Status__c,SQL_VP_Approval_Status__c, Demo_Call_Count__c,SQL_Exception_Approval_Status__c,Account.Id,ACV_USD__c ,Account_Update__c,Paid_Period_Start_Date__c,leadsource,Recordtype.name,
                                        Account_Segment__c,Renewal_Term_Approval__c,Payment_Status__c,Account_Business_Type__c,Special_Terms__c,X10DLC_Texting_Type__c,
                                        Prevent_Partner_Approval__c,Docusign_Status__c,Require_Approval__c,Onboard_Status__c,
                                        Type,Recordtype.developerName, Business_Contact__c,Business_Contact__r.accountId,Business_Contact__r.FirstName,
                                        Business_Contact__r.LastName,Contract_Approval_Status__c,Business_Contact__r.Email,Business_Type__c, 
                                        Add_User_To_Dashboard__c, Contract_Signed_Date_Time__c,Solution_Engineer__c,Customer_Segment__c,Setup_Fees__c,
                                        Annual_Revenue__c,Opportunity_Sales_Segment__c,Billing_Frequency__c,Plan_Name2__c,Industry__c,StageName,
                                        Free_Months_Included__c,Payment_Mode__c,Contract_Type__c,Levels_of_approval_Needed__c, Primary_Churn_Reason__c, Secondary_Churn_Reason__c,
                                        Prioritized_Requirements__c,Other_Documents__c,Lead_Campaign__c, Upsell_Type__c,Account.Birdeye_Entity__c,Reason_for_Non_Annual_Billing__c,Account.Partner_s_Clients_Locations__c,SMB_Self_Serve_Flow__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c,(Select id from OpportunityLineItems),(Select Id, DSR_Category__c from Deal_Supports__r where DSR_Category__c = 'Manual Contract - Rep Drafted' AND Sub_Category1__c = 'Pilot' LIMIT 1)  
                                        FROM Opportunity 
                                        WHERE Id =: oppId LIMIT 1];
            /*faisal - for changing select product to modify Preoduct*/
            if(oppobj[0].OpportunityLineItems.size()>0){  
                objWrapper.existingProductLineItem=true;
            }
            
            if(oppobj[0].Deal_Supports__r.size()>0){  
                objWrapper.hasPilotManualContract=true;
            }
            
            if(oppobj.size()>0){
                              
                List<Account> accList= [SELECT Id,Account_Status__c,Paid_Period_Start_Date__c, Name,Phone, AccountNumber,customer_segment__c,Segment__c, BillingStreet, BillingCity, BillingState,Billing_Type__c,
                                        BillingPostalCode,BillingCountry,Business_Type__c,CRM_Detail__c, CRM_Detail__r.Name, Other_CRM__c,Desired_Outcome__c,Number_of_New_Customers_Month__c,Implementation_Plan__c,
                                        Integration_Type__c,Industry,Website,CRM_Version__c,Birdeye_Entity__c,No_Texting_Registration__c,ABN_NZBN_VAT_Number__c,Partner_s_Clients_Locations__c,NumberOfEmployees FROM Account WHERE Id =: oppobj[0].Account.Id LIMIT 1];
                
          /*      List<ServiceContract> lstService=new List<ServiceContract>();
                if(oppobj[0].type=='Renewal' && oppobj[0].Recordtype.name!='Channel'){
                     lstService = [SELECT Id, Next_Quantity_Price__c, MRR__c,Payment_Mode__c,Payment_Term__c,Status FROM ServiceContract WHERE AccountId=:oppobj[0].Account.Id  order By LastModifiedDate Desc LIMIT 1];
                }
                else{
                    lstService = [SELECT Id, Next_Quantity_Price__c, MRR__c,Payment_Mode__c,Payment_Term__c,Status FROM ServiceContract WHERE AccountId=:oppobj[0].Account.Id AND Status ='Active'];
                }  */
                List<Reseller_Billing__c> listReseller = [SELECT Active__c FROM Reseller_Billing__c WHERE Account__c=:oppobj[0].Account.Id AND Active__c = True];
          //      Boolean activeContract;
          //      Boolean noContract;

         /*       Decimal nextQty = 0.00;
                Decimal scMRR = 0.00;  
                String paymentMode = '';
                String paymentTerm = ''; */
                
           /*    if(lstService.size()>0){
                    noContract=false;
                    if(lstService[0].Status=='Active'){
                        activeContract=true;
                    }
                    else{
                        activeContract=false;
                    }
                    
                    nextQty = lstService[0].Next_Quantity_Price__c == null?0.00:lstService[0].Next_Quantity_Price__c;
                    scMRR = lstService[0].MRR__c == null?0.00:lstService[0].MRR__c;
                    paymentMode = lstService[0].Payment_Mode__c == null?'':lstService[0].Payment_Mode__c;
                    paymentTerm = lstService[0].Payment_Term__c == null?'':lstService[0].Payment_Term__c;
                }else{
                    noContract=true;
                    activeContract=false;
                } */
                
          //      objWrapper.noContract=noContract;               
          //      objWrapper.activeContract=activeContract;
          //      objWrapper.serviceContractQty = nextQty;
          //      objWrapper.serviceContractMRR = scMRR;
          //      objWrapper.serviceContractPMode = paymentMode;
          //      objWrapper.serviceContractPTerm = paymentTerm;
                
                System.debug(':: listReseller :: '+listReseller);
                if(listReseller != null && listReseller.size() >0){
                    objWrapper.activeResellerBilling = listReseller[0].Active__c;
                }
                
                if(oppobj[0].X10DLC_Texting_Type__c=='Disable Texting'){
                    accList[0].No_Texting_Registration__c = 'No Texting';
                }
                if(oppobj[0].SBQQ__PrimaryQuote__r.Show_individual_lines__c==false){
                    objWrapper.purchasedQTY = getPurchaseLocationCount(oppobj[0].Id);
                }else{
                    objWrapper.purchasedQTY = 1;
                }
                
                
                objWrapper.objAcc = accList[0];
                objWrapper.objOpp = oppobj[0];
                objWrapper.ContactId=oppobj[0].Business_Contact__c;
                objWrapper.contactEmail=oppobj[0].Business_Contact__r.Email;
                objWrapper.businessContactAccount=oppobj[0].Business_Contact__r.AccountId;
                objWrapper.contractApprovalStatus=oppobj[0].Contract_Approval_Status__c;
                //objWrapper.objContract= UpsellSelectProdCtrlDetail.getExistingPlan(oppId);
                System.debug(':: objWrapper.objContract :: '+objWrapper.objContract);
                objWrapper.businessType=accList[0].Business_Type__c;
                //for tradeshow flow conga url
                objWrapper.businessConFName=oppobj[0].Business_Contact__r.FirstName;
                objWrapper.businessConLName=oppobj[0].Business_Contact__r.LastName;
                if(oppobj[0].Add_User_To_Dashboard__c){
                    objWrapper.adduser=true;
                }
            }
        }
        System.debug(':: objWrapper :: '+objWrapper);
        String profileName=[Select Id,Name from Profile where Id=:userinfo.getProfileId()].Name;
        system.debug(':: ProfileName :: '+profileName);
        objWrapper.profileName = profileName; 
        return objWrapper;
    }
    
	public static Decimal getPurchaseLocationCount(String oppId){
	
		String allAddons = System.Label.purchasedLocationAddons;
		List<String> addons = allAddons.split(',');
		Decimal maxNumber = 1;
		for(OpportunitylineItem opline : [SELECT ID,Product2.Name,Quantity FROM OPPORTUNITYLINEITEM WHERE Product2.Name=:addons AND OpportunityId =:oppId] ){
			if(opline.Quantity!=null &&  maxNumber < opline.Quantity){
				maxNumber = opline.Quantity;
			}
		}
		return maxNumber;
	}
				
				

     @AuraEnabled
    public static void syncOppAndQuote(String oppId){
        try{
            if(!string.isBlank(oppId) && Label.CPQ_OPP_SYNC=='true'){
                system.debug('<<----------->>'+oppId);
                LIST<OPPORTUNITY> listOpportunity = [SELECT ID,isClosed,Setup_Fees__c,Payment_Status__c,Type,Upsell_Type__c,Contract_Start_Date__c,Contract_End_Date__c,CPQ_Amount__c,
                                                     SBQQ__PrimaryQuote__r.SBQQ__StartDate__c, SBQQ__PrimaryQuote__r.SBQQ__EndDate__c,Docusign_Status__c,
                                                     SBQQ__PrimaryQuote__r.Total_Subscription_Fees__c,SBQQ__PrimaryQuote__c,
                                                     (SELECT ID,Product2Id,TotalPrice,Product2.Name,SBQQ__QuoteLine__c,SBQQ__QuoteLine__r.SBQQ__Quote__c,
                                                      SBQQ__QuoteLine__r.SBQQ__NetTotal__c,SBQQ__QuoteLine__r.SBQQ__ProrateMultiplier__c,Prorate_Multiplier__c
                                                      FROM OpportunityLineItems)
                                                     FROM OPPORTUNITY WHERE ID=:oppId and SBQQ__PrimaryQuote__c!=null];
                Boolean callSync = false;
                if(listOpportunity.size()>0 && (listOpportunity[0].Type=='Renewal' || listOpportunity[0].Type=='New Business') && listOpportunity[0].SBQQ__PrimaryQuote__c!=null
                   && listOpportunity[0].OpportunityLineItems.size()>0 && String.isBlank(listOpportunity[0].Payment_Status__c) 
                   && listOpportunity[0].isClosed==false && 
                   !(listOpportunity[0].Type=='Renewal' && listOpportunity[0].Upsell_Type__c=='AS IS' && listOpportunity[0].Setup_Fees__c==null))
                {
                       callSync = true;
                   
                }
				
                if(callSync==true){
                    SET<STRING> products= new SET<STRING>();
                    MAP<STRING,OpportunityLineItem> mapProdOPPLine= new MAP<STRING,OpportunityLineItem>();
					Boolean isCPQAmountMismatch = false;
                    Boolean isQuoteMismatch = false;
                    Boolean isQuoteDatesMismatch = false;
                    LIST<SBQQ__QuoteLine__c> listQuoteLine = [SELECT ID,SBQQ__StartDate__c,SBQQ__EndDate__c,SBQQ__NetTotal__c,SBQQ__Product__c FROM SBQQ__QuoteLine__c WHERE SBQQ__Quote__c=:listOpportunity[0].SBQQ__PrimaryQuote__c];
                    
                    if( listOpportunity[0].SBQQ__PrimaryQuote__r.Total_Subscription_Fees__c != listOpportunity[0].CPQ_Amount__c){
                        isCPQAmountMismatch=true;
                    }
                    
                    
                    if( listOpportunity[0].Docusign_Status__c=='Completed' && ( listOpportunity[0].SBQQ__PrimaryQuote__r.SBQQ__StartDate__c != listOpportunity[0].Contract_Start_Date__c || listOpportunity[0].SBQQ__PrimaryQuote__r.SBQQ__EndDate__c != listOpportunity[0].Contract_End_Date__c ) ){
                    	isQuoteDatesMismatch=true;
                    }
      				
                    
                    for(OpportunityLineItem oppLine : listOpportunity[0].OpportunityLineItems){
                        products.add(oppLine.Product2Id);
                        mapProdOPPLine.put(oppLine.Product2Id,oppLine);
						
						if(isCPQAmountMismatch==false && oppLine.SBQQ__QuoteLine__c!=null && oppLine.TotalPrice != oppLine.SBQQ__QuoteLine__r.SBQQ__NetTotal__c){
							isCPQAmountMismatch=true;
						}
						oppLine.Prorate_Multiplier__c = (oppLine.SBQQ__QuoteLine__c!=null && oppLine.SBQQ__QuoteLine__r.SBQQ__ProrateMultiplier__c!=null) ? oppLine.SBQQ__QuoteLine__r.SBQQ__ProrateMultiplier__c *1.0000001 : oppLine.Prorate_Multiplier__c;
						
                        if(oppLine.SBQQ__QuoteLine__c!=null && listOpportunity[0].SBQQ__PrimaryQuote__c != oppLine.SBQQ__QuoteLine__r.SBQQ__Quote__c && isQuoteMismatch==false){
                            isQuoteMismatch=true;
                        }
                    }
                    system.debug(oppId+'<<----------->>'+isCPQAmountMismatch);
                    
                    if(isCPQAmountMismatch==true){
                        listOpportunity[0].CPQ_Amount__c = listOpportunity[0].SBQQ__PrimaryQuote__r.Total_Subscription_Fees__c;
                        update listOpportunity;
						update listOpportunity[0].OpportunityLineItems;
                    }
                    if(isQuoteDatesMismatch==true){
                        SBQQ__Quote__c quote = new SBQQ__Quote__c(Id = listOpportunity[0].SBQQ__PrimaryQuote__c,
                                                                  SBQQ__StartDate__c=listOpportunity[0].Contract_Start_Date__c,
                                                                  SBQQ__EndDate__c=listOpportunity[0].Contract_End_Date__c);
                        for(SBQQ__QuoteLine__c QLI : listQuoteLine){
                            QLI.SBQQ__StartDate__c = listOpportunity[0].Contract_Start_Date__c;
                            QLI.SBQQ__EndDate__c = listOpportunity[0].Contract_End_Date__c;
                            
                        }
                        update quote;
                        update listQuoteLine;
                    }
                    
                }
                
                
            }
            
        }catch(Exception ex){ 
            system.debug('syncOppAndQuote------------------>>>'+ex.getMessage());
            Log.get().add(ex, 'FieldsetComponentController.syncOppAndQuote');
            
        }
    }
    
     
   
    
    /* Convert to MultiLocation Callout*/
    @AuraEnabled
    public static String convertToMultilocation(String accountNumber,String OppId){
        String ApiMessage;
        try{
            List<Opportunity> oppobj = [SELECT Party__c,SAL_Verification_Status__c,Payment_Status__c,Account_Business_Type__c,Onboard_Status__c,Account.Id,Business_Type__c,Account.Business_Type__c,Upsell_Type__c,Account.Birdeye_Entity__c,Reason_for_Non_Annual_Billing__c,Prioritized_Requirements__c,Special_Terms__c,Free_Months_Included__c,SMB_Self_Serve_Flow__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c FROM Opportunity WHERE Id =: oppId LIMIT 1];
            List<API_Config__c> listAPIConfig = [SELECT API_URL__c, Time_Out__c FROM API_Config__c WHERE Type__c = 'MultiLocationAPI'];
            System.debug(':: listMtd :: '+listAPIConfig);
            RestResponseWrapper objRestWrap = new RestResponseWrapper();
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            String endPointUrl = (listAPIConfig!=null && listAPIConfig.size() >0)?listAPIConfig[0].API_URL__c+accountNumber:'';
            /*System.debug(':: endPointUrl :: '+endPointUrl);
            request.setEndpoint(endPointUrl);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');
            System.debug(':: request :: '+request);*/
            
            request = UtilityClass.createRequest('POST', endPointUrl, accountNumber, null, null, null);
            
            HttpResponse response = http.send(request);
            System.debug(':: response body :: '+response.getStatusCode());
            // Parse the JSON response
            if (response.getStatusCode() == 200){
                Map<String, Object> mapResults = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                System.debug(':: mapResults :: '+mapResults);
                System.debug(':: mapResults businessId :: '+mapResults.get('businessId'));
                ApiMessage='Success';
                oppobj[0].Account.Business_Type__c='Multiple location';
                oppobj[0].Business_Type__c='Multiple location';
                update oppobj[0];
                update oppobj[0].Account;
                
            }else{
                ApiMessage='Error';
            }
            Log.get().publish('ApiMessage : '+ApiMessage +'\n'+'Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getbody(), 'FieldSetComponentController.convertToMultilocation', oppId);
        }
        catch(Exception ex){
            ApiMessage='Error';
            batchProcessUtil.sendErrorNotificationEmail ('FieldSetComponentController.convertToMultilocation', ex.getmessage());
            Log.get().publish(ex, 'FieldSetComponentController.convertToMultilocation'); 
        }
        
        return ApiMessage;
    }
    
    /*
* This method will return details of Opportunity and template which 
* will use to launch conga composer to generate doc fo DocuSign
* */
  @AuraEnabled
    public static OpportunityWraper getOpportunityDetails(String oppId,String callType){
        System.debug(':: oppId :: '+oppId);
        String congaTempId = '';
        Opportunity objOpp = new Opportunity();
   //     ServiceContract serviceObj=new ServiceContract();
        List<Account> accList=new List<Account>();
        OpportunityWraper objOppWrap = new OpportunityWraper();
        
        if(String.isNotEmpty(oppId)){
            
            try{
                //objOpp = [SELECT Id, Name, RecordTypeId,LeadSource,Upsell_Type__c,Renewal_Term_Approval__c,Require_Approval__c,Setup_Fees_Discount__c ,Docusign_Status__c,Account_Business_Type__c, Business_Contact__c,Business_Contact__r.accountId,Payment_Status__c,Onboard_Status__c, OwnerId, RecordType.Name, Type, Pre_Signed__c, Plan_Name__c, Contract_Approval_Status__c,Levels_of_approval_Needed__c, AccountId, Account.Industry, Account.Segment__c,Account.Integration_Type__c,Account.CRM__c,Prioritized_Requirements__c  FROM Opportunity WHERE Id =: oppId];
                objOpp = [SELECT Id,Party__c, Annual_Revenue__c, Account.Customer_Segment__c, Proposal_Sent__c, Vendor_of_Choice__c,NextStep, Follow_Up_Date__c, Verbal_Confirmation_on_Close_Date__c, (Select Id, Status__c from Deal_Supports__r where DSR_Category__c = 'Manual Contract - Rep Drafted' LIMIT 1),Tradeshow_flow__c,SAL_Verification_Status__c,Manual_Contract__c,SBQQ__PrimaryQuote__c,Manual_Contract_Status__c,Demo_Call_Count__c,SQL_Exception_Approval_Status__c,SQL_VP_Approval_Status__c,Sales_VP_SAL_Approval_Status__c,X10DLC_Texting_Type__c,Contract_Send_Date_Time__c,Account_Update__c,Doc_Call_Type__c,Account.Auto_Renew__c,Account.Current_Contract_End_Date__c,Contract_Start_Date__c,Auto_Renewal__c, Name,Upsell_Billing_Type__c,Account.BillingCountry, RecordTypeId,LeadSource,Lead_Campaign__c,Upsell_Type__c,Renewal_Term_Approval__c,Require_Approval__c,Docusign_Status__c,Account_Business_Type__c, Business_Contact__c,Business_Contact__r.accountId,Payment_Status__c,Onboard_Status__c, OwnerId, RecordType.Name, Type, Plan_Name__c, Contract_Approval_Status__c,Levels_of_approval_Needed__c, AccountId, Account.Industry, Account.Segment__c,Account.Integration_Type__c,Contract_Type__c,Prioritized_Requirements__c,Other_Documents__c,Account.Birdeye_Entity__c,Account.ABN_NZBN_VAT_Number__c,Reason_for_Non_Annual_Billing__c,Billing_Frequency__c,Opportunity_Sales_Segment__c,Account.Partner_s_Clients_Locations__c,Special_Terms__c,Free_Months_Included__c,SMB_Self_Serve_Flow__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c,Solution_Engineer_Note__c,Primary_Churn_Reason__c, Secondary_Churn_Reason__c,Solution_Engineer__c  FROM Opportunity WHERE Id =: oppId];

                //List<APXTConga4__Conga_Template__c> listCongaTemp = new List<APXTConga4__Conga_Template__c>();
                System.debug(':: objOpp . :: '+objOpp);
                
                if(objOpp != null){
                    
                    accList= [SELECT Id,Account_Status__c, Name,Phone, AccountNumber,Segment__c, BillingStreet, BillingCity, BillingState,Billing_Type__c,
                              BillingPostalCode,BillingCountry,Business_Type__c,CRM_Detail__c,Other_CRM__c,Desired_Outcome__c,Number_of_New_Customers_Month__c,Implementation_Plan__c,
                              Integration_Type__c,Industry,Website,CRM_Version__c,Birdeye_Entity__c,ABN_NZBN_VAT_Number__c,No_Texting_Registration__c,Partner_s_Clients_Locations__c,NumberOfEmployees FROM Account WHERE Id =: objOpp.Account.Id LIMIT 1];
                 /*    if(objOpp.type=='Renewal' && objOpp.Recordtype.name!='Channel'){
                        serviceObj = [SELECT Id, Next_Quantity_Price__c, MRR__c,Payment_Mode__c,Payment_Term__c,Status,Enddate FROM ServiceContract WHERE AccountId=:objOpp.Account.Id  order By Enddate Desc LIMIT 1];
                     } */
                   
                    if(callType=='generateProposal' || callType=='sendDocument'){
                        congaTempId = getTemplateId(objOpp,callType);
                        if(accList[0].BillingCountry !=null){
                            String datetimevalue = getcountrybasedTimecontract(accList[0].BillingCountry);
                            if(datetimevalue !=null ){
                                if(callType=='sendDocument'){
                                    objOpp.Contract_Send_Date_Time__c=datetimevalue;
                                    if(objOpp.SMB_Self_Serve_Flow__c != false)
                                    {
                                        objOpp.SMB_Self_Serve_Flow__c = false; 
                                    }
                                }
                                if(callType=='generateProposal' && objOpp.SMB_Self_Serve_Flow__c != true){
                                    //objOpp.Proposal_Send_Date_Time__c=datetimevalue;
                                }
                            }
                            //BIRD-84983
                            if(objOpp.Manual_Contract__c && callType == 'generateProposal'){
                                objOpp.Doc_Call_Type__c = '{{OPPORTUNITY_DOC_CALL_TYPE}}';
                            }
                            else{
                                objOpp.Doc_Call_Type__c = callType;
                            }
                            update objOpp;
                        /*    if(objOpp.Manual_Contract__c && objOpp.Deal_Supports__r.size() > 0 && objOpp.Deal_Supports__r[0].Status__c == 'Approved'){
                                Deal_Support__c dsr = new Deal_Support__c();
                                dsr.Id = objOpp.Deal_Supports__r[0].Id;
                                dsr.Status__c = 'Resolved';
                                update dsr;
                            } */
                            
                        }
                    }
                }
            }catch(Exception e){
            //    String logName = ExceptionHandler.logInsertORUpdateError('FieldSetComponentController', 'getOpportunityDetails', e.getLineNumber(), e.getMessage(), e.getTypeName());
            //    System.debug(':: logName :: '+logName);
                Log.get().publish(e, 'FieldSetComponentController.getOpportunityDetails');
            }
        }
        objOppWrap.objOpp = objOpp;
        objOppWrap.objAcc = accList[0];
        objOppWrap.templateId = congaTempId;
    //    objOppWrap.objServiceContract=serviceObj;
        if(objOpp.Account.Birdeye_Entity__c == 'Birdeye AU' && String.IsBlank(objOpp.Account.ABN_NZBN_VAT_Number__c)){
            objOppWrap.isValidationFailed = true;
            objOppWrap.message = label.ABNVatBlank;
        }
        
        System.debug(': objOppWrap :: '+objOppWrap);
        
        return objOppWrap;
    }
    
    public static String getcountrybasedTimecontract(String CountryMatch){
        
        
        String finalformated ='';
        Datetime dt = Datetime.now();
        
        if(CountryMatch == 'Australia'){
            
            String formattedDatetime = dt.format('MMM d, yyyy | h:mm:ss a z', 'Australia/Sydney');
            System.debug('formattedDatetime'+formattedDatetime);
            finalformated=formattedDatetime;
        }
        else if(CountryMatch =='New Zealand'){
            String formattedDatetime = dt.format('MMM d, yyyy | h:mm:ss a z', 'Pacific/Auckland');
            System.debug('formattedDatetime'+formattedDatetime);
            finalformated=formattedDatetime;
        }
        
        else if(CountryMatch =='United Kingdom'){
            
            String formattedDatetime = dt.format('MMM d, yyyy | h:mm:ss a z', 'Europe/London');
            System.debug('formattedDatetime'+formattedDatetime);
            finalformated=formattedDatetime;
        }
        
        else {
            
            String formattedDatetime = dt.format('MMM d, yyyy | h:mm:ss a z', 'America/Los_Angeles');
            System.debug('formattedDatetime'+formattedDatetime);
            finalformated=formattedDatetime;
            
        }
        return   finalformated;
    }
    /*This method will return details of Opportunity and Accounts before Payment is done*/
   
   @AuraEnabled
    public static OpportunityWraper getOppDetailsBeforePayment(String oppId){
        System.debug(':: oppId :: '+oppId);
        Opportunity objOpp = new Opportunity();
        List<Account> accList=new List<Account>();
        OpportunityWraper objOppWrap = new OpportunityWraper();
        
        if(String.isNotEmpty(oppId)){
            
            try{
                //objOpp = [SELECT Id,Party__c, Name, Upsell_Billing_Type__c,Contract_Start_Date__c,RecordTypeId,LeadSource,Upsell_Type__c,Renewal_Term_Approval__c,Require_Approval__c,Docusign_Status__c,Account_Business_Type__c, Business_Contact__c,Business_Contact__r.accountId,Payment_Status__c,Onboard_Status__c, OwnerId, RecordType.Name, Type, Plan_Name__c, Contract_Approval_Status__c,Levels_of_approval_Needed__c, AccountId, Account.Industry, Account.Segment__c,Account.Integration_Type__c,Account.CRM__c,Prioritized_Requirements__c  FROM Opportunity WHERE Id =: oppId];
                objOpp = [SELECT  Billing_Option_Type__c,Party__c,SAL_Verification_Status__c,Account_Update__c,Account.Auto_Renew__c,Account.Current_Contract_End_Date__c,Account.Id,Auto_Renewal__c,
                          Upsell_Billing_Type__c,Paid_Period_Start_Date__c,leadsource,Recordtype.name,Account_Segment__c,CloseDate,Contract_Start_Date__c,Renewal_Term_Approval__c,
                          Payment_Status__c,Account_Business_Type__c,Special_Terms__c,Prevent_Partner_Approval__c,Docusign_Status__c,Require_Approval__c,
                          Onboard_Status__c,Type,Recordtype.developerName, Business_Contact__c,Business_Contact__r.accountId,Business_Contact__r.FirstName,
                          Business_Contact__r.LastName,Contract_Approval_Status__c,Business_Contact__r.Email,Business_Type__c, Add_User_To_Dashboard__c,
                          Contract_Signed_Date_Time__c,Solution_Engineer__c,Annual_Revenue__c,Opportunity_Sales_Segment__c,Billing_Frequency__c,Plan_Name2__c,Industry__c,
                          StageName,Contract_Type__c,Prioritized_Requirements__c,Other_Documents__c,Lead_Campaign__c,Account.Birdeye_Entity__c,Upsell_Type__c,
                          Account.Partner_s_Clients_Locations__c,Free_Months_Included__c,SMB_Self_Serve_Flow__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,
                          Web_Checkout_Contract_Generated__c,Pilot_Type__c,Is_Agnostic__c,Minimum_Monthly_Spend__c,SBQQ__PrimaryQuote__c,
                          	(SELECT 
                             ID,Product2Id,TotalPrice,Product2.Name,SBQQ__QuoteLine__r.SBQQ__Quote__c,
                           	SBQQ__QuoteLine__r.SBQQ__NetTotal__c,SBQQ__QuoteLine__r.SBQQ__ProrateMultiplier__c
                          	FROM OpportunityLineItems)
                          FROM Opportunity 
                          WHERE Id =: oppId 
                          LIMIT 1];

                System.debug(':: objOpp . :: '+objOpp);
                
                if(objOpp != null){
                    
                    accList= [SELECT Id,Account_Status__c, Name,Phone, AccountNumber,Segment__c, BillingStreet, BillingCity, BillingState,Billing_Type__c,
                              BillingPostalCode,BillingCountry,Business_Type__c,CRM_Detail__c,Other_CRM__c,Desired_Outcome__c,Number_of_New_Customers_Month__c,Implementation_Plan__c,
                              Integration_Type__c,Industry,Website,CRM_Version__c,Paid_Period_Start_Date__c,Birdeye_Entity__c,Partner_s_Clients_Locations__c,NumberOfEmployees FROM Account WHERE Id =: objOpp.Account.Id LIMIT 1];
                    Boolean isQuoteMismatch = false;
                    for(OpportunityLineItem oppLine : objOpp.OpportunityLineItems){
                        if(objOpp.SBQQ__PrimaryQuote__c != oppLine.SBQQ__QuoteLine__r.SBQQ__Quote__c){
                            isQuoteMismatch=true;
                            break;
                        }
                        
                    }
                    if(isQuoteMismatch==true){
                        SBQQ__Quote__c quoteObj = new SBQQ__Quote__c(id=objOpp.SBQQ__PrimaryQuote__c,SBQQ__Primary__c=false);
                        update quoteObj;
                        objOppWrap.isPrimaryQuoteMismatch = true;
                    }
                
                }
            }catch(Exception e){
            //    String logName = ExceptionHandler.logInsertORUpdateError('FieldSetComponentController', 'getOppDetailsBeforePayment', e.getLineNumber(), e.getMessage(), e.getTypeName());
            //    System.debug(':: logName :: '+logName);
                Log.get().publish(e, 'FieldSetComponentController.getOppDetailsBeforePayment');
            }
        }
        objOppWrap.objOpp = objOpp;
        objOppWrap.objAcc = accList[0];
      
        
        System.debug(': objOppWrap :: '+objOppWrap);
        
        return objOppWrap;
    }  
    
    //BIRDEYE-106783
    /*This method will return if allowed to do payment based on recutly account subscription addons for direct existing business opp */
    @AuraEnabled
    public static boolean checkRecutlySubAddOnsBeforePayment(String oppId){
        System.debug('In checkRecutlySubAddOnsBeforePayment :: '+oppId);
        if(String.isNotEmpty(oppId)){
            try{
                Opportunity oppObj = new Opportunity();
                oppObj.Id = oppId;
                oppObj.Billing_Option_Type__c = '';
                oppObj.Location_Level_Billing_Data__c = '';
                update oppObj;
                List<Opportunity> objOpp = [SELECT Party__c,SAL_Verification_Status__c,AccountId, Name,Account.Birdeye_Entity__c,Upsell_Type__c,Reason_for_Non_Annual_Billing__c,Account.Partner_s_Clients_Locations__c,Prioritized_Requirements__c,Special_Terms__c,Free_Months_Included__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,SMB_Self_Serve_Flow__c,Pilot_Type__c,Is_Agnostic__c,Minimum_Monthly_Spend__c FROM Opportunity WHERE Id =: oppId AND Type =: 'Existing Business' AND Recordtype.Name!='Channel' LIMIT 1];
                System.debug(':: objOpp :: '+objOpp);
                if(objOpp != null && objOpp.size() == 0) return false;
                if(objOpp != null && objOpp.size() > 0){
                    List<recurly_v2__Recurly_Subscription__c> rSubList= [SELECT Id,recurly_v2__Account__r.Name,recurly_v2__Recurly_Account__r.Name, Name,recurly_v2__Subscription_Status__c,(SELECT Id,recurly_v2__Plan_Add_On__c,recurly_v2__Plan_Add_On__r.Name FROM recurly_v2__Subscription_Add_Ons__r) FROM recurly_v2__Recurly_Subscription__c WHERE recurly_v2__Account__c =: objOpp[0].AccountId and recurly_v2__Subscription_Status__c =: 'Active' LIMIT 1]; 
                    System.debug(':: rSubList :: '+rSubList);
                    if(rSubList != Null && rSubList.size() > 0){
                        for(recurly_v2__Subscription_Add_On__c subAddons : rSubList[0].recurly_v2__Subscription_Add_Ons__r){
                            if(subAddons.recurly_v2__Plan_Add_On__c != NULL && subAddons.recurly_v2__Plan_Add_On__r.Name.containsIgnoreCase('Tiered')){
                                System.debug(':: subAddons :: '+subAddons.recurly_v2__Plan_Add_On__r.Name);
                                return true;
                            }   
                        }
                    }
                }
            }catch(Exception e){
            //    String logName = ExceptionHandler.logInsertORUpdateError('FieldSetComponentController', 'checkRecutlySubAddOnsBeforePayment', e.getLineNumber(), e.getMessage(), e.getTypeName());
            //    System.debug(':: logName :: '+logName);
                Log.get().publish(e, 'FieldSetComponentController.checkRecutlySubAddOnsBeforePayment');
            }
        }
        return false;
    }
      @AuraEnabled
    public static String getTemplateId(Opportunity objOpp, String templateType){
         String templateId ='';
/*
        String templateId ='';
        String noSign='';
        String templateName='';
        if(templateType=='generateProposal'){
          //  noSign=' No Sign';
        }
        Boolean isUSACountry = false;
        if(objOpp.Account !=null){
            String cName = objOpp.Account.BillingCountry;
            if(cName==null || cName==''){
                isUSACountry = true;
            }else if(cName.equalsIgnoreCase('US') || cName.equalsIgnoreCase('USA') || cName.equalsIgnoreCase('United States') || cName.equalsIgnoreCase('United State')){
                isUSACountry = true;
            }
        }
        List<APXTConga4__Conga_Template__c> listCongaTemp = new List<APXTConga4__Conga_Template__c>();
        String opportunitySegment = Schema.SObjectType.Opportunity.getRecordTypeInfosById().get(objOpp.recordtypeid).getname();
        System.debug(':: opportunitySegment :: '+opportunitySegment);
        
        //BIRD-26473-Web Checkout Contract Generation
        if (ObjOpp.SMB_Self_Serve_Flow__c == true) {
            if (ObjOpp.Pilot_Type__c !=null && ObjOpp.Pilot_Type__c !='No Pilot' ){
                 // templateName = 'BE WC Pilot Contract'+noSign;
                if(String.isNotEmpty(objOpp.Account.Industry) && (objOpp.Account.Industry == 'Healthcare' || objOpp.Account.Industry == 'Dental')){
                if(isUSACountry){
                    templateName = 'BE WC Pilot Contract'+noSign;
                }else{
                    templateName = 'BE WC Pilot Contract Without BAA'+noSign;
                }  
            }else
            {
                templateName = 'BE WC Pilot Contract Without BAA'+noSign;
                //listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Is_Healthcare_Or_Dental__c = False AND Conga_Name__c =:templateName];
            }
                
                system.debug('templateName pilot');
                listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE  Conga_Name__c =:templateName];
           system.debug('templateName pilot'+listCongaTemp);
            }
           
            else if(String.isNotEmpty(objOpp.Account.Industry) && (objOpp.Account.Industry == 'Healthcare' || objOpp.Account.Industry == 'Dental'))
            {
                if(isUSACountry){
                    templateName = 'BE WC Contract With BAA'+noSign;
                }else{
                    templateName = 'BE WC Contract Without BAA'+noSign;
                }
                
                listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Is_Healthcare_Or_Dental__c =:isUSACountry AND Conga_Name__c =:templateName];
            }
            
            else
            {
                templateName = 'BE WC Contract Without BAA'+noSign;
                listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Is_Healthcare_Or_Dental__c = False AND Conga_Name__c =:templateName];
            }
            
        }

        //Upsell
                    
        else if(opportunitySegment == 'Channel' && objOpp.Type=='Existing Business' && (objOpp.Upsell_Type__c == 'Upsell Location' || objOpp.Upsell_Type__c == 'Upsell Product' || objOpp.Upsell_Type__c == 'Upsell Multiple')){
            system.debug('Existing00');
            templateName = 'BirdEye Reseller Upsell Contract'+noSign;
            listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Conga_Name__c =:templateName]; 
        }
        //Renewal
        else if(opportunitySegment == 'Channel'&& objOpp.Type == 'Renewal' &&(objOpp.Upsell_Type__c != 'New' && objOpp.Upsell_Type__c != 'Reactivation')){
            system.debug('Renewal00');
            templateName = 'BirdEye Reseller Renewal Contract'+noSign;
            listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Conga_Name__c =:templateName]; 
        }
        else if (opportunitySegment == 'Channel' && (objOpp.Type=='New Business' ) && (objOpp.Pilot_Type__c !='No Pilot' && objOpp.Pilot_Type__c!=null)){
            if(isUSACountry){
                templateName = 'BirdEye Reseller Pilot Contract'+noSign;
            }else{
                templateName = 'BirdEye Reseller Pilot Contract No BAA'+noSign;
            }
            listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Conga_Name__c =:templateName]; 
        }
        //New Busines
        else if(opportunitySegment == 'Channel' && (objOpp.Type=='New Business' )&& (objOpp.Upsell_Type__c == 'New' || objOpp.Upsell_Type__c == 'Reactivation')){
            system.debug('Newbusiness');
            
            if(isUSACountry){
                templateName = 'BirdEye Reseller Contract'+noSign;
            }else{
                templateName = 'BirdEye Reseller Contract No BAA'+noSign;
            }
            listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Conga_Name__c =:templateName]; 
        }
        //Direct
        else{
            
             if((objOpp.Upsell_Type__c == 'Upsell Location' || objOpp.Upsell_Type__c == 'Upsell Product' ||  objOpp.Upsell_Type__c == 'Plan Upgrade' || objOpp.Upsell_Type__c == 'Upsell Multiple')&& objOpp.Type=='Existing Business'){
                templateName = 'BE Upsell Contract'+noSign;
                listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Conga_Name__c = :templateName]; 
             }else if(objOpp.Upsell_Type__c == 'Product Swap' && objOpp.Type=='Existing Business'){
                 templateName = 'BirdEye Contract Product Swap'+noSign;
                 listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Conga_Name__c = :templateName];
             }
            //BIRD-53431
            else if((objOpp.Upsell_Type__c == 'Downsell Location' || objOpp.Upsell_Type__c == 'Downsell Product' || objOpp.Upsell_Type__c == 'Downsell Multiple') && objOpp.Type=='Existing Business'){
                 templateName = 'Birdeye Downsell Contract'+noSign;
                 listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Conga_Name__c = :templateName];
             }
            else if(String.isNotEmpty(objOpp.Account.Segment__c) && objOpp.Account.Segment__c == 'Channel'){
                if(isUSACountry){
                      if (ObjOpp.Pilot_Type__c !=null && ObjOpp.Pilot_Type__c !='No Pilot' ){
                 templateName = 'BE Contract Pilot With BAA'+noSign;
            }
                    else {
                    templateName = 'BE Contract With BAA'+noSign;
                    }
                }else{
                    if (ObjOpp.Pilot_Type__c !=null && ObjOpp.Pilot_Type__c !='No Pilot' ){
                templateName = 'BE Contract Pilot Without BAA'+noSign;
            }
                    else {
                    templateName = 'BE Contract Without BAA'+noSign;
                    }
                }
                
                listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Is_Healthcare_Or_Dental__c =:isUSACountry AND Conga_Name__c =:templateName]; 
            }else if(String.isNotEmpty(objOpp.Account.Industry) && (objOpp.Account.Industry == 'Healthcare' || objOpp.Account.Industry == 'Dental')&& (objOpp.Type=='Renewal' || objOpp.Type=='New Business'|| objOpp.Upsell_Type__c =='Reactivation')){
                if(isUSACountry){
                    if (ObjOpp.Pilot_Type__c !=null && ObjOpp.Pilot_Type__c !='No Pilot' ){
                   templateName = 'BE Contract Pilot With BAA'+noSign;
                    } else{
                    templateName = 'BE Contract With BAA'+noSign;
                    }
                }else{
                  if (ObjOpp.Pilot_Type__c !=null && ObjOpp.Pilot_Type__c !='No Pilot' ){
                 templateName = 'BE Contract Pilot Without BAA'+noSign;
            }
                    else {
                    templateName = 'BE Contract Without BAA'+noSign;
                    }
                }
                
                listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Is_Healthcare_Or_Dental__c =:isUSACountry AND Conga_Name__c =:templateName];
            }else if(objOpp.Type=='Renewal' || objOpp.Type=='New Business' || objOpp.Upsell_Type__c=='Reactivation'){
                 if (ObjOpp.Pilot_Type__c !=null && ObjOpp.Pilot_Type__c !='No Pilot' ){
                      templateName = 'BE Contract Pilot Without BAA'+noSign;
                 }
                else {
                templateName = 'BE Contract Without BAA'+noSign;
                }
                listCongaTemp = [SELECT Id FROM APXTConga4__Conga_Template__c WHERE Is_Healthcare_Or_Dental__c = False AND Conga_Name__c =:templateName];
            }  
        }
        System.debug(':: listCongaTemp :: '+listCongaTemp);
        if(listCongaTemp != null && listCongaTemp.size() > 0){
            templateId = listCongaTemp[0].Id;
        }
      */  
        return templateId;

    }

    @AuraEnabled
    public static void submitForApprovalNew(String oppId){
        
        
        Opportunity opp=[Select Party__c,id,SAL_Verification_Status__c,Recordtype.Name,type,Upsell_Type__c,Account.Birdeye_Entity__c,Reason_for_Non_Annual_Billing__c,Account.Partner_s_Clients_Locations__c,Prioritized_Requirements__c,SMB_Self_Serve_Flow__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c from Opportunity where Id=:oppId];
        try{
            Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
            req.setComments('Submitting Opportunity for Approval');
            req.setObjectId(oppId); 
            // Submit the approval request for the Opportunity
            Approval.ProcessResult result = Approval.process(req);
        }
        
       catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('ApprovalOpportunity.submitForApproval\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); 
           Log.get().publish(ex, 'FieldSetComponentController.submitForApprovalNew'); 
        }
        
    }
    
    @AuraEnabled
    public static void saveImplementationDetails(String clientName, String clientId, String intType, String selectedVersion, String selectedRecord, String website,String oppId ,string implementationPlan,Integer expectedCheckin,String crmOther,String desiredOutCome,String paymentSystem, String billingSystem, Account accountdata){
        try{
        System.debug(clientName+'clientName :: '+intType);
        System.debug('clientId :'+clientId);
        
        if(String.isNotBlank(oppId)){
            
            Opportunity tempOpp = [SELECT Party__c,AccountId,SAL_Verification_Status__c, Type, Opportunity_Sales_Segment__c,Billing_Frequency__c,Account.Birdeye_Entity__c,Pilot_Type__c FROM Opportunity WHERE Id =:oppId];
            String accountId = tempOpp.AccountId;
            
            Account objAcc = new Account();
            objAcc.Id = accountId;
            
            //objAcc.Implementation_advisor1__c = selectedRecord;
            objAcc.Website = website;
            objAcc.Number_of_New_Customers_Month__c=expectedCheckin;
            objAcc.Implementation_Plan__c=implementationPlan;
            //objAcc.CRM__c = clientName;
            objAcc.CRM_Detail__c = clientId;
            objAcc.Desired_Outcome__c = desiredOutCome;
            objAcc.Other_CRM__c=crmOther;
            if (paymentSystem != null && paymentSystem != '')
            {
              //objAcc.Payment_System_Acc__c = paymentSystem;  
            }
            
            if (billingSystem != null && billingSystem != '')
            {
              //objAcc.Billing_System_Acc__c = billingSystem;  
            }
            
            if(intType=='--None--'){
                objAcc.Integration_Type__c = '';
            }else{
                objAcc.Integration_Type__c = intType;
            }
            
            if(selectedVersion=='--None--'){
                objAcc.CRM_Version__c = '';
            }else{
                objAcc.CRM_Version__c = selectedVersion;
            }
            if(accountdata!=null){
               
                objAcc.ABN_NZBN_VAT_Number__c = accountdata.ABN_NZBN_VAT_Number__c;
                objAcc.No_Texting_Registration__c = accountdata.No_Texting_Registration__c;
            }
            
            //BIRD-54419
            objAcc.By_pass_validation__c = true;
            update objAcc;
            
            AccountTriggerHandler_New.isRunTesClass = false;
            Account acc = new Account();
            acc.Id = accountId;
            acc.By_pass_validation__c = false;
            update acc;
            AccountTriggerHandler_New.isRunTesClass = true;
            
            //BIRD-65822
            OpportunityTriggerHandler_New.forResetVRFlag = true;
            Opportunity opp = new Opportunity();
            opp.Id = oppId;
            opp.CRM_Detail__c = clientId;
            opp.CRM_Tool_Other__c = crmOther;
            update opp;
            OpportunityTriggerHandler_New.forResetVRFlag = false;
                          
        /*    if( tempOpp.type == 'New Business' && tempOpp.Opportunity_Sales_Segment__c == 'Small Business' && tempOpp.Account.Birdeye_Entity__c != 'Birdeye US' )
            {
                OppUtility.getApproverForLowQualityDeal(oppId, 'saveImplementationDetails',tempOpp.Billing_Frequency__c);
            } */               
        }

        }catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.updateApprovalsOnPartnerClientChange');
            throw new AuraHandledException(e.getMessage());
        }
        
        /*if(paymentSystem!=null && paymentSystem!='' && billingSystem!=null && billingSystem !=''){
            
            Opportunity opp=[SELECT id,Name,Payment_System__c,Billing_System__c FROM Opportunity WHERE Id =:oppId];
            opp.Payment_System__c=paymentSystem;
            opp.Billing_System__c=billingSystem;
            update opp;
        }*/
        

    }
    
    @AuraEnabled
    public static Boolean checkEditAccess(string optyId){
        system.debug('optyId-->'+optyId); 
        Boolean isEditAccess=false;
        if(String.isNotBlank(optyId)){
            isEditAccess=[SELECT RecordId, HasReadAccess, HasEditAccess, HasDeleteAccess FROM UserRecordAccess WHERE UserId=:UserInfo.getUserId() AND RecordId =: optyId].HasEditAccess;
        }
        return isEditAccess;
    }
 
    //Changes start here as part of BIRDEYE-72464 by Om Shankar//
    @AuraEnabled
    public static string RestoreAccountApi(string accountNumber){
        string returncode='';
    //    List<Exception_Log__c > lstMesseges= new List<Exception_Log__c >();
        if(String.isNotBlank(accountNumber)){
            string urlToCallouts;
            API_Config__c apiConfig = API_Config__c.getInstance('RestoreAPI');
            System.debug(':: apiConfig :: '+apiConfig );
            
            urlToCallouts = apiConfig!=null ?apiConfig.API_URL__c:'';
            urlToCallouts=urlToCallouts.replace('{account-number}',accountNumber);
            System.debug(':: endPointUrl :: '+urlToCallouts);
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            /*request.setEndpoint(urlToCallouts);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Accept', 'application/json');*/
            
            request = UtilityClass.createRequest('POST', urlToCallouts, accountNumber, null, null, null);
            
            HttpResponse response = http.send(request);
            System.debug('Response Body'+response.getBody());
            if(response.getStatusCode() == 200){
                //Log success message
                returncode=string.valueOf(200);
          //      lstMesseges.add(new Exception_Log__c(Class_Name__c='FieldSetComponentController',Type__c='Debug',Error_Description__c='REQUEST: '+request+'\n'+'RESPONSE: '+response,HTTP_Status_Code__c='200',User__c=userinfo.getUserId())); 
            }
            else{
                //Log Error  message 
          //      lstMesseges.add(new Exception_Log__c(Class_Name__c='FieldSetComponentController',Type__c='Debug',Error_Description__c='REQUEST: '+request+'\n'+'RESPONSE: '+response,HTTP_Status_Code__c=string.valueof(response.getStatusCode()),User__c=userinfo.getUserId()));
            }
            if(!AccountTriggerHandler_New.isCustomerToProspectBatch){
                Log.get().publish('Account Number : '+accountNumber +'\n'+'Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getbody(), 'FieldSetComponentController.RestoreAccountApi', accountNumber);
            }
            else{
                Log.get().add('Account Number : '+accountNumber +'\n'+'Request : '+request + '\n' +'Status code : '+response.getStatusCode()+'\n'+'Response body : '+response.getbody(), 'FieldSetComponentController.RestoreAccountApi', accountNumber);
            }
            
        }
    /*    if(lstMesseges!=null && !lstMesseges.isEmpty()){
            ExceptionHandler.InsertMessagesLog(lstMesseges);
        }  */
        return returncode;
    }
    
    //Changes end here as part of BIRDEYE-72464 by Om Shankar//
    /*
* @Description : Wrapper class contains the information about all the fields of a FieldSet
*/
    public class FieldSetMemberWrapperClass{
        
        @AuraEnabled
        public Boolean isDBRequired;
        @AuraEnabled
        public Boolean isRequired;
        @AuraEnabled
        public String fieldType;
        @AuraEnabled
        public String fieldLabel;
        @AuraEnabled
        public String fieldAPIName;
        @AuraEnabled
        public Opportunity oppFields;
        @AuraEnabled
        public List<Schema.PicklistEntry> pickListValues{get;set;}
        @AuraEnabled
        public List<String> listFieldNames;
    }
    
    public class RestResponseWrapper{
        
        @AuraEnabled
        public String retMessage;
        @AuraEnabled
        public String accNumber;
        
        public RestResponseWrapper(){
            this.retMessage = '';
            this.accNumber = '';
        }
    }
    
    public class CommonWrapper{
        
        @AuraEnabled
        public Account objAcc;
        @AuraEnabled
        public Contact objCon;
        @AuraEnabled
        public Opportunity objOpp;
        @AuraEnabled
        public ServiceContract objContract;
        @AuraEnabled
        public string contactEmail;
        @AuraEnabled
        public string businessType;
        @AuraEnabled
        public boolean adduser;
        @AuraEnabled
        public boolean existingProductLineItem;
        @AuraEnabled
        public Id ContactId;
        @AuraEnabled
        public string contractApprovalStatus;
   /*     @AuraEnabled
        public boolean activeContract;
        @AuraEnabled
        public boolean noContract; */
        @AuraEnabled
        public Id businessContactAccount;
   /*     @AuraEnabled
        public Decimal serviceContractQty;
        @AuraEnabled
        public Decimal serviceContractMRR;
        @AuraEnabled
        public String serviceContractPMode;
        @AuraEnabled
        public String serviceContractPTerm; */
        @AuraEnabled
        public String missingOppId;        
        @AuraEnabled
        public String missingPlanName;
        @AuraEnabled
        public String missingTempId;
        @AuraEnabled
        public String missingBusinessCon;
        @AuraEnabled
        public String profileName;
        @AuraEnabled
        public Boolean activeResellerBilling;
        @AuraEnabled
        public string businessConFName{get;set;}
        @AuraEnabled
        public string businessConLName{get;set;}
        @AuraEnabled
        public String missingProductsDemoed;
        @AuraEnabled
        public String missingOtherDocuments;
        @AuraEnabled
        public String missingContractType;
        @AuraEnabled
        public Boolean hasPilotManualContract;
        @AuraEnabled
        public DECIMAL purchasedQTY;
        
        public CommonWrapper(){
            this.objAcc = new Account();
            this.objCon = new Contact();
            this.objOpp = new Opportunity();
            this.objContract = new ServiceContract();
            this.adduser=false;
      //      this.activeContract=false;
            this.existingProductLineItem=false;
      /*      this.serviceContractQty = 0.00;
            this.serviceContractMRR = 0.00;
            this.serviceContractPMode = '';
            this.serviceContractPTerm = ''; */
            this.missingOppId = '';
            this.missingPlanName = '';
            this.missingTempId = '';
            this.missingBusinessCon = '';
            this.profileName = '';
            this.activeResellerBilling = false;
            this.missingProductsDemoed='';
            this.missingOtherDocuments='';
            this.missingContractType='';
            this.purchasedQTY=1;
        }
    }
    
    
    public class OpportunityWraper{
        @AuraEnabled public Opportunity objOpp;
        @AuraEnabled public String templateId;
        @AuraEnabled public Account objAcc;
   //     @AuraEnabled public ServiceContract objServiceContract;
        @AuraEnabled public Boolean isValidationFailed;
        @AuraEnabled public String message;
        @AuraEnabled public Boolean isPrimaryQuoteMismatch;
        
        public OpportunityWraper(){
            this.objOpp = new Opportunity();
            this.objAcc = new Account();
            this.templateId = '';
            this.isValidationFailed = false;
            this.isPrimaryQuoteMismatch = false;
        }
    }
    
    @AuraEnabled
    public static void reOpenOpportunity(String oppId, String prevStageName, Date closeDate){
        
        try{
            
            System.debug('closeDate'+closeDate);
            Opportunity opp = new Opportunity();
            opp.Id = oppId;
            opp.Loss_Disposition__c = '';
            opp.Loss_Reason__c= '';
            opp.Lost_Description__c = '';
      //      opp.Follow_Up_Date__c = null;
            opp.StageName = prevStageName;
            opp.CloseDate = closeDate;
            opp.Bypass_closedlost_flag__c = true;
            opp.OwnerId = UserInfo.getUserId();
            update opp;
            
            OpportunityTriggerHandler_New.forResetVRFlag = true;
            Opportunity opp1 = new Opportunity();
            opp1.Id = oppId;
            opp1.Bypass_closedlost_flag__c = false;
            update opp1;
            
            
        }
        catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.reOpenOpportunity');
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    
    @AuraEnabled
    public static void updateApprovalsOnPartnerClientChange(String oppId, Integer partnerClientLocation){
        
        try{
            
            Opportunity opp = [Select id, Party__c,SAL_Verification_Status__c,name,Account.Partner_s_Clients_Locations__c,Approval_Type__c,Contract_Approval_Status__c,Levels_of_approval_Needed__c,Type,Opportunity_Sales_Segment__c,Billed_Locations__c,Account.Birdeye_Entity__c,SMB_Self_Serve_Flow__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c from Opportunity where id=:oppId];
            
            String approvalType = 'Prevent Partner deals with less than 70% locations requires:COO';
            Integer length = approvalType.length();
            
            if(opp.Type == 'New Business' && opp.Opportunity_Sales_Segment__c=='Channel' && opp.Account.Birdeye_Entity__c=='Birdeye US'){
                
                //If Partner Approval was not needed before but is required now
                //If Partner Tier Approval is Required based on the Partner Client Location Current Value
                if (partnerClientLocation!=null && partnerClientLocation/opp.Billed_Locations__c<0.7 && opp.Billed_Locations__c>0){
                    if(opp.Approval_Type__c != null){
                        opp.Approval_Type__c = !opp.Approval_Type__c.contains('Prevent Partner deals with less than 70% locations requires:COO')?(opp.Approval_Type__c+'<br/>Prevent Partner deals with less than 70% locations requires:COO'):opp.Approval_Type__c;
                    }else{
                        opp.Approval_Type__c='Prevent Partner deals with less than 70% locations requires:COO';
                    }
                    if(opp.Levels_of_approval_Needed__c != null && opp.Levels_of_approval_Needed__c!=''){
                        opp.Levels_of_approval_Needed__c = !opp.Levels_of_approval_Needed__c.contains('COO')?opp.Levels_of_approval_Needed__c+'-COO':opp.Levels_of_approval_Needed__c;
                        if(opp.Levels_of_approval_Needed__c.contains('No Approval Required')){
                            opp.Levels_of_approval_Needed__c = opp.Levels_of_approval_Needed__c.replace('No Approval Required', '');
                        }
                    }else{
                        opp.Levels_of_approval_Needed__c = 'COO';
                    }
                    opp.Contract_Approval_Status__c=(opp.Contract_Approval_Status__c=='Approved')?'':opp.Contract_Approval_Status__c;
                    
                }
                else{
                    //If Approval have been started or has been rejected
                    if (opp.Contract_Approval_Status__c==null || opp.Contract_Approval_Status__c=='Rejected'){
                        if(opp.Levels_of_approval_Needed__c.contains('COO') && opp.Approval_Type__c.contains('Prevent Partner deals with less than 70% locations requires:COO')){
                            opp.Levels_of_approval_Needed__c = opp.Levels_of_approval_Needed__c.contains('-COO')? opp.Levels_of_approval_Needed__c.replace('-COO','') : opp.Levels_of_approval_Needed__c.replace('COO','');                                       
                        }
                        opp.Approval_Type__c = (opp.Approval_Type__c != null && opp.Approval_Type__c.contains('Prevent Partner deals with less than 70% locations requires:COO'))? opp.Approval_Type__c.replace('Prevent Partner deals with less than 70% locations requires:COO',''):opp.Approval_Type__c;
                        if(opp.Levels_of_approval_Needed__c == null || opp.Levels_of_approval_Needed__c == '-' || opp.Levels_of_approval_Needed__c == '' ){
                            opp.Levels_of_approval_Needed__c ='No Approval Required';
                            opp.Contract_Approval_Status__c ='Approved';
                        }
                        
                    }
                    //If Approval is in progress
                    //do nothing
                }
                update opp;
            }
        }
        catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.updateApprovalsOnPartnerClientChange');
            throw new AuraHandledException(e.getMessage());
        }
        
    }
    
    @auraEnabled
    public static Integer sendSbFlowInfo(Id oppId) { 
        try
        {
            Opportunity opp = [Select id,Party__c,name,Docusign_Status__c,SMB_WebFlow_Date_Time__c,Opportunity_Web_Checkout_Status__c,Prioritized_Requirements__c,Special_Terms__c,Free_Months_Included__c,SMB_Self_Serve_Flow__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c, Account.AccountNumber from Opportunity where id=:oppId] ;

            API_Config__c contractPageLink = API_Config__c.getInstance('ContractPageLink');    
            String url = contractPageLink.API_URL__c+oppId;
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            /*request.setEndpoint(url);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');*/
            
            request = UtilityClass.createRequest('POST', url, opp.Account.AccountNumber, null, null, null);
            HttpResponse res = http.send(request);
            system.debug(res.getBody());
            
            integer responseCode = res.getStatusCode();
            system.debug(responseCode);
            
            if (responseCode==202)
            {
                opp.Docusign_Status__c='Sent';
                opp.Opportunity_Web_Checkout_Status__c='Contract Sent';
                opp.SMB_WebFlow_Date_Time__c=system.now();
                opp.SMB_Self_Serve_Flow__c = true;
                update opp;
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : '+res, 'FieldSetComponentController.sendSbFlowInfo', oppId);
            }
            else
            {
                system.debug('HTTP Hit failed');
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : SMB Send Contract Hit Failed', 'FieldSetComponentController.sendSbFlowInfo', oppId);  
            }
            return responseCode;
        }
        
        catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.sendSbFlowInfo');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @auraEnabled
    public static void voidContract(Id oppId) {
        
        try
        {
            Opportunity oppty = [Select id,Party__c,name,Docusign_Status__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,Account.AccountNumber,Prioritized_Requirements__c,Payment_Status__c,Special_Terms__c,Free_Months_Included__c,SMB_Self_Serve_Flow__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c from Opportunity where id=:oppId];
            API_Config__c voidContract = API_Config__c.getInstance('VoidContract');
            if (oppty.Docusign_Status__c == 'Sent')
            {
                String url = voidContract.API_URL__c+oppty.Account.AccountNumber;
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                /*request.setEndpoint(url);
                request.setMethod('POST');
                request.setHeader('Content-Type', 'application/json');*/
                
                request = UtilityClass.createRequest('POST', url, oppty.Account.AccountNumber, null, null,null);
                
                HttpResponse res = http.send(request);
                integer responseCode = res.getStatusCode();
                
                oppty.Docusign_Status__c = 'Voided';
                oppty.Opportunity_Web_Checkout_Status__c = 'Contract Voided';
                oppty.SMB_WebFlow_Date_Time__c=null;
                oppty.Payment_Status__c=null;
                oppty.SMB_Self_Serve_Flow__c=false;
                
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : '+res, 'FieldSetComponentController.voidContract', oppId);

            }
            update oppty;  
        }
        
        catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.voidContract');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    

/*    @auraEnabled
    public static String manualContractForDocuSign(String opportunityId) {
        String manualURL='';
        try{
            Opportunity opp = [SELECT Id,Party__c,Business_Contact__c,Business_Contact__r.Name,Business_Contact__r.Email,Account.Name,OwnerId,Owner.Name,Owner.Email,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,SMB_Self_Serve_Flow__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c FROM OPPORTUNITY WHERE Id=:opportunityId LIMIT 1];
            if(opp!=null){
          //      LIST<dsfs__DocuSign_Envelope__c> manualEnvOld = new LIST<dsfs__DocuSign_Envelope__c>([SELECT id FROM dsfs__DocuSign_Envelope__c WHERE dsfs__Source_Object__c=:opp.Id LIMIT 1]);
          		LIST<dsfs__DocuSign_Envelope__c> manualEnvOld = new LIST<dsfs__DocuSign_Envelope__c>();
                manualEnvOld = [SELECT id FROM dsfs__DocuSign_Envelope__c WHERE dsfs__Source_Object__c=:opp.Id];
                if(manualEnvOld.size() > 0){
                    delete manualEnvOld;
				}
                dsfs__DocuSign_Envelope__c manualEnv= new dsfs__DocuSign_Envelope__c();
                //manualEnv.Id = (manualEnvOld.size()==0) ? null : manualEnvOld[0].Id;
                manualEnv.Id = null;
                manualEnv.dsfs__ChatterUpdatesEnabled__c = true;
                manualEnv.dsfs__Days_before_Envelope_is_Expired_Voided__c = 8;
                manualEnv.dsfs__DocumentID__c = 'Select Document ID';
                manualEnv.dsfs__DocuSign_Email_Message__c  = 'Thanks for your interest in BirdEye. Please review and electronically sign your contract.';
                manualEnv.dsfs__DocuSign_Email_Subject__c = 'Your BirdEye Contract for Signature';
                manualEnv.dsfs__Expire_Void_Envelope__c = true;
                manualEnv.dsfs__Source_Object__c = opportunityId;
                upsert manualEnv;
                LIST<dsfs__DocuSign_Envelope_Recipient__c> recpList= new LIST<dsfs__DocuSign_Envelope_Recipient__c>([SELECT Id FROM dsfs__DocuSign_Envelope_Recipient__c WHERE dsfs__DocuSign_EnvelopeID__c=:manualEnv.Id]);
                if(recpList.size()>0){
                    delete recpList;
                }
                addEnvRecp(opp,manualEnv.Id);
                addEnvDocument(opp,manualEnv.Id);
                manualURL = '/apex/DocuSign_EditEnvelope?SourceID='+opp.Id+'&DSEID='+manualEnv.Id;
            }
        }catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.manualContractForDocuSign');
            throw new AuraHandledException(e.getMessage());
        }
        return manualURL;
        
    } 
    
    public static void addEnvRecp(Opportunity opp, String envId) {
        
        List<sobject> signerUser = new List<sobject>();
        if(System.Label.ManualSign.startsWith('003')){
            signerUser = new LIST<Contact>([SELECT Id,Name,Email FROM Contact WHERE ID=:System.Label.ManualSign]);
        }
        else if(System.Label.ManualSign.startsWith('005')){
            signerUser = new LIST<USER>([SELECT Id,Name,Email FROM USER WHERE ID=:System.Label.ManualSign AND isActive=true]);
        }
   //     LIST<USER> signerUser = new LIST<USER>([SELECT Id,Name,Email FROM USER WHERE ID=:System.Label.ManualSign AND isActive=true]);
        LIST<dsfs__DocuSign_Envelope_Recipient__c> docuSignRecplist= new LIST<dsfs__DocuSign_Envelope_Recipient__c>(); 
    
        
        
        dsfs__DocuSign_Envelope_Recipient__c docuSignRecp1 = new dsfs__DocuSign_Envelope_Recipient__c();
        docuSignRecp1.dsfs__DocuSign_EnvelopeID__c = envId;
        docuSignRecp1.dsfs__DocuSign_Recipient_Role__c = 'Customer 1';
        docuSignRecp1.dsfs__DocuSign_Signature_Name__c = opp.Business_Contact__r.Name;
        docuSignRecp1.dsfs__DocuSign_Signer_Type__c ='Signer';
   //     docuSignRecp1.dsfs__DSER_UserID__c = opp.Business_Contact__r.Id;
        docuSignRecp1.dsfs__DSER_ContactID__c = opp.Business_Contact__c;
        docuSignRecp1.dsfs__Email_Body__c = 'I am sending you this request for your electronic signature, please review and electronically sign by following the link below.';
        docuSignRecp1.dsfs__Email_Subject__c = 'Documents for your DocuSign Signature';
        docuSignRecp1.dsfs__Recipient_Email__c = opp.Business_Contact__r.Email;
        docuSignRecp1.dsfs__RoleName__c = 'Signer 1';
        docuSignRecp1.dsfs__RoleValue__c = 1;
        docuSignRecp1.dsfs__Routing_Order__c = 1;
        docuSignRecp1.dsfs__Salesforce_Recipient_Type__c ='Contact';
        docuSignRecp1.dsfs__SignInPersonEmail__c = opp.Business_Contact__r.Email;
        
        dsfs__DocuSign_Envelope_Recipient__c docuSignRecp2 = new dsfs__DocuSign_Envelope_Recipient__c();
        docuSignRecp2.dsfs__DocuSign_EnvelopeID__c = envId;
        docuSignRecp2.dsfs__DocuSign_Recipient_Role__c = 'Customer 1';
        docuSignRecp2.dsfs__DocuSign_Signature_Name__c = opp.Owner.Name;
        docuSignRecp2.dsfs__DocuSign_Signer_Type__c ='CarbonCopy';
        docuSignRecp2.dsfs__DSER_UserID__c = opp.OwnerId;
        docuSignRecp2.dsfs__Email_Body__c = 'I am sending you this request for your electronic signature, please review and electronically sign by following the link below.';
        docuSignRecp2.dsfs__Email_Subject__c = 'Documents for your DocuSign Signature';
        docuSignRecp2.dsfs__Recipient_Email__c = opp.Owner.Email;
        docuSignRecp2.dsfs__RoleName__c = 'Carbon Copy';
        docuSignRecp2.dsfs__RoleValue__c = 0;
        docuSignRecp2.dsfs__Routing_Order__c = 3;
        docuSignRecp2.dsfs__Salesforce_Recipient_Type__c ='User';
        docuSignRecp2.dsfs__SignInPersonEmail__c = opp.Owner.Email;
        
        docuSignRecplist.add(docuSignRecp1);
        docuSignRecplist.add(docuSignRecp2);
        
        insert docuSignRecplist;
    }
    
    public static void addEnvDocument(Opportunity opp, String envId) {
        
        List<dsfs__DocuSign_Envelope_Document__c> docEnvDocs = new List<dsfs__DocuSign_Envelope_Document__c>();
        docEnvDocs = [Select Id, dsfs__DocuSign_EnvelopeID__c from dsfs__DocuSign_Envelope_Document__c where dsfs__DocuSign_EnvelopeID__c =: envId];
        List<Attachment> existingAttach = new List<Attachment>();
        existingAttach = [Select Id, ParentId from Attachment where ParentId =: envId];
        if(docEnvDocs.size() > 0){
            delete docEnvDocs;
        }
        if(existingAttach.size() > 0){
            delete existingAttach;
        }
        
  //      List<Deal_Support__c> dS = new List<Deal_Support__c>(); 
        List<Opportunity> dS = new List<Opportunity>(); 
        List<String> attachmentIds = new List<String>();
        List<Attachment> attachments = new List<Attachment>();
        List<dsfs__DocuSign_Envelope_Document__c> docuSignEnvDoclist= new LIST<dsfs__DocuSign_Envelope_Document__c>();
  
        dS = [SELECT Id, (Select Id, Title from CombinedAttachments where FileExtension = 'docx' order by createddate desc LIMIT 1) FROM OPPORTUNITY WHERE Id=:opp.Id LIMIT 1];
    //    dS = [SELECT Id, Name, (Select Id, Title from CombinedAttachments order by createddate desc), Opportunity__c, Status__c , DSR_Category__c FROM Deal_Support__c where Opportunity__c=:opp.Id AND Sub_Category2__c = 'Manual Contract (Revenue Accounting Queue)' AND Status__c = 'Resolved' order by createddate desc LIMIT 1];
        
        if(dS.size() > 0 && ds[0].CombinedAttachments.size() > 0){
            
            for(CombinedAttachment att : ds[0].CombinedAttachments){
                attachmentIds.add(att.Id);
            }
            List<ContentVersion> contents= [Select Id, Title, VersionData FROM ContentVersion WHERE ContentDocumentId In : attachmentIds AND IsLatest = true ];
            for(ContentVersion con : contents){
                Attachment newFile = new Attachment(Name = con.Title, body = con.VersionData, ParentId = envId);
                attachments.add(newFile);
            }
            if(attachments.size() > 0){
                insert attachments;
                for(Attachment att : attachments){
                    dsfs__DocuSign_Envelope_Document__c docuSignEnvDoc1 = new dsfs__DocuSign_Envelope_Document__c();
                    docuSignEnvDoc1.dsfs__DocuSign_EnvelopeID__c = envId;
                    docuSignEnvDoc1.dsfs__Attachment_ID__c = att.Id;
                    docuSignEnvDoc1.dsfs__External_Document_Id__c = att.Id;
                    if(att.Name.length() > 70){
                        docuSignEnvDoc1.dsfs__Attachment_Name__c = att.Name.substring(0,70);
                        docuSignEnvDoc1.dsfs__Document_Name__c = att.Name.substring(0,70);
                        
                    }
                    else{
                        docuSignEnvDoc1.dsfs__Attachment_Name__c = att.Name;
                        docuSignEnvDoc1.dsfs__Document_Name__c = att.Name;
                        
                    }
                    docuSignEnvDoc1.dsfs__Attachment_Name__c = docuSignEnvDoc1.dsfs__Attachment_Name__c+'.docx';
                    docuSignEnvDoc1.dsfs__Document_Name__c = docuSignEnvDoc1.dsfs__Document_Name__c+'.docx';
                    docuSignEnvDoclist.add(docuSignEnvDoc1);
                            
                }
            }
            
        }
        
        if(docuSignEnvDoclist.size() > 0){
            insert docuSignEnvDoclist;
        }
        
    } */
    
    @auraEnabled
    public static Integer sendSbFlowInfoCpq(Id quoteId) { 
        try
        {
            SBQQ__Quote__c quoteRec = [Select id,SBQQ__Opportunity2__c,SBQQ__Account__r.AccountNumber from SBQQ__Quote__c where id=:quoteId];
            Id oppId = quoteRec.SBQQ__Opportunity2__c;
            API_Config__c contractPageLink = API_Config__c.getInstance('ContractPageLink');    
            String url = contractPageLink.API_URL__c+oppId;
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            /*request.setEndpoint(url);
            request.setMethod('POST');
            request.setHeader('Content-Type', 'application/json');*/
            
            request = UtilityClass.createRequest('POST', url, quoteRec.SBQQ__Account__r.AccountNumber, null, null, null);
            HttpResponse res = http.send(request);
            system.debug(res.getBody());
            
            integer responseCode = res.getStatusCode();
            system.debug(responseCode);
            
            if (responseCode==202)
            {
               Opportunity opp = [Select id,Party__c,SAL_Verification_Status__c,name,Docusign_Status__c,SMB_WebFlow_Date_Time__c,Opportunity_Web_Checkout_Status__c,Prioritized_Requirements__c,Special_Terms__c,Free_Months_Included__c,SMB_Self_Serve_Flow__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c from Opportunity where id=:oppId] ;
                opp.Docusign_Status__c='Sent';
                opp.Opportunity_Web_Checkout_Status__c='Contract Sent';
                opp.SMB_WebFlow_Date_Time__c=system.now();
                opp.SMB_Self_Serve_Flow__c = true;
                update opp;
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : '+res, 'FieldSetComponentController.sendSbFlowInfo', oppId);
            }
            else
            {
                system.debug('HTTP Hit failed');
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : SMB Send Contract Hit Failed', 'FieldSetComponentController.sendSbFlowInfo', oppId);  
            }
            return responseCode;
        }
        
        catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.sendSbFlowInfo');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    
    @AuraEnabled
    public static Map<String, Object> sendProposalforcpq(Id quoteId) { 
        try
        {
            system.debug('quoteId00'+quoteId);
         // Retrieve Quote and Opportunity field values
        SBQQ__Quote__c quote = [SELECT Id ,Upsell_Type__c,Extend_Pilot_Mannual__c,Extend_Opt_Out__c, Opt_Out_Period__c, SBQQ__Primary__c,(Select Id, Title from CombinedAttachments where FileExtension = 'docx' AND (NOT Title LIKE '%SOW_%') AND (NOT Title LIKE 'Final%') order by createddate desc LIMIT 1), Name,Pilot__c,Proposal_Send_Date_Time__c,Doc_Call_Type__c,SBQQ__Account__r.BillingCountry,SBQQ__Opportunity2__c,Culture_Formula__c,Channel_deal_type__c,SBQQ__Type__c,ApprovalStatus__c,SBQQ__PrimaryContact__c,SBQQ__StartDate__c ,Renewal_Start_Date__c ,Amendment_Start_Date__c,Auto_renewal__c,SBQQ__Account__r.Current_Contract_End_Date__c  FROM SBQQ__Quote__c WHERE Id = :quoteId LIMIT 1];
        Opportunity opp = [SELECT Id,(Select Id, DSR_Category__c,Status__c from Deal_Supports__r where DSR_Category__c IN ('Statement of Work (SOW) Assistance') ), RecordType.Name,Party__c, SOW_Required__c, Manual_Contract__c, Manual_Contract_Status__c, Name,Account_Segment__c,Opportunity_Sales_Segment__c,Account.CPQ_Implementation_Details_Stored__c,stagename,Prioritized_Requirements__c,Reason_for_Non_Annual_Billing__c,Business_Contact__c,NextStep,Follow_Up_Date__c,Demo_Held__c,Pricing_Confirmed__c, Legal_Status__c,Contract_Type__c,Other_Documents__c,Vendor_of_Choice__c,Verbal_Confirmation_on_Close_Date__c,Pilot_Type__c FROM Opportunity WHERE Id = :quote.SBQQ__Opportunity2__c LIMIT 1];
        
          
        // Construct a map to hold the details
        Map<String, Object> detailsMap = new Map<String, Object>();
        detailsMap.put('SBQQ__Quote__c', quote);
        detailsMap.put('Opportunity', opp);
        
            if(opp.Deal_Supports__r.size() > 0){
                for(Deal_Support__c dsr : opp.Deal_Supports__r){
                    if(dsr.DSR_Category__c == 'Statement of Work (SOW) Assistance' && dsr.Status__c != 'Resolved'){
                        detailsMap.put('SOWStatus', dsr.Status__c);
                    }
                    
                }
            }
            else{
                detailsMap.put('SOWStatus', 'No DSR found');
            }
            
         
        //BIRD-104629    
   /*     if(opp.SOW_Required__c){
            List<ContentDocumentLink> sowDoc = new List<ContentDocumentLink>();
            sowDoc = [SELECT ContentDocument.id, ContentDocument.Title FROM ContentDocumentLink WHERE LinkedEntityId =:quoteId AND ContentDocument.FileExtension = 'docx' AND ContentDocument.Title like 'SOW_%' order by SystemModstamp desc LIMIT 1];    
            if(sowDoc.size() > 0){
                detailsMap.put('sowID', sowDoc[0].ContentDocument.id);
            }
        }  */
   //     if(opp.SOW_Required__c){
            List<ContentDocumentLink> documents = new List<ContentDocumentLink>();
            documents = [SELECT ContentDocument.id, ContentDocument.Title FROM ContentDocumentLink WHERE LinkedEntityId =:quoteId AND ContentDocument.FileExtension = 'docx' order by SystemModstamp asc];    
            
            if(documents.size() > 0){
                for(ContentDocumentLink doc : documents){
                    if(doc.ContentDocument.Title.contains('SOW_')){
                        detailsMap.put('sowID', doc.ContentDocument.id);
                    }
                    else if(!doc.ContentDocument.Title.startswith('Final')){
                        detailsMap.put('manualContractID', doc.ContentDocument.id);
                    }
                }
                
            }
   //     }
        String datetimevalue = getcountrybasedTimecontract(quote.SBQQ__Account__r.BillingCountry);
        if (datetimevalue !=null){
        quote.Proposal_Send_Date_Time__c =datetimevalue;
        }
        //BIRD-84983    
        String profileName=[Select Id,Name from Profile where Id=:userinfo.getProfileId()].Name;
        detailsMap.put('profileName', profileName);
        if(opp.Manual_Contract__c){
        	quote.Manual_contract_doc_call_type__c = '{{SBQQ__QUOTE_MANUAL_CONTRACT_DOC_CALL_TYPE}}';  
        }
        else{
        	quote.Manual_contract_doc_call_type__c = null;
       	}
        quote.Doc_Call_Type__c ='generateProposal'; 
        if (quote !=null ){
        update quote;
        }
        return detailsMap;
                    }
        
        catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.sendProposalforcpq');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @auraEnabled
    public static string submitForSALVPApproval(String oppId) {
        String message = 'Success';
        try{
            message = SAL_VPApprovalController.getOpportunityData(oppId);
            if(message=='Success'){
                message = SAL_VPApprovalController.sendEmailForSALVPApproval(oppId);
            }
            
        }catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.submitForSALVPApproval');
            message = e.getMessage();
            //throw new AuraHandledException(e.getMessage());
            
        }
        return message;
    }
    
    @auraEnabled
    public static Opportunity SALOpportunityData(String oppId) {
        OPPORTUNITY opp = new OPPORTUNITY();
        try{
            opp= [SELECT ID,Type,Party__c,Opportunity_Sales_Segment__c,Challenges__c,Personal_Priority__c,Benefit_Attempts_to_fix__c,Economic_Impact__c,ROI_Budget__c,Intent_Timing__c,Decision_Process__c,Decision_Criteria__c FROM OPPORTUNITY WHERE ID=:oppId LIMIT 1];
            
        }catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.SALOpportunityData');
            throw new AuraHandledException(e.getMessage());
            
        }
          return opp;
    }
    
    @auraEnabled
    public static boolean getValidUserForApproval(String oppId){
        boolean userValid = false;
        try{
            userValid = SAL_VPApprovalController.getValidUserForApproval(oppId);
        }catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.getValidUserForApproval');
            throw new AuraHandledException(e.getMessage());            
        }
            
       return userValid;
    }
    
    @auraEnabled
    public static String sendForDemoSQLApprovalValidation(String oppId){
        String message='';
        try{
        LIST<OPPORTUNITY> listOPP = new LIST<OPPORTUNITY>([SELECT Id,Party__c, HasOpportunityLineItem,Account.AccountNumber,Primary_Competitor__c, Type, Incumbent_Vendor__c, NextStep, Follow_Up_Date__c,Opportunity_Sales_Segment__c,Account.Birdeye_Entity__c,Account.Partner_s_Clients_Locations__c,Account.NumberOfEmployees FROM OPPORTUNITY WHERE ID=:oppId]);        
        
        if(listOPP.size()>0){
            
            if(String.isblank(listOPP[0].Account.AccountNumber)){
                message = 'Please create business before submitting for approval';
            }else if(listOPP[0].HasOpportunityLineItem==false){
                message = 'Please Select/Modify Plan before moving ahead.';
            }else if(String.isBlank(listOPP[0].Primary_Competitor__c) || String.isBlank(listOPP[0].Type) || String.isBlank(listOPP[0].Incumbent_Vendor__c) || String.isBlank(listOPP[0].NextStep) || listOPP[0].Follow_Up_Date__c==null){
                message = 'Please fill the Key fields on Discovery stage';
            }else if(listOPP[0].Opportunity_Sales_Segment__c=='Channel' && listOPP[0].Account.NumberOfEmployees==null){
                message = 'Please fill the No of Emaployees on Account.';
            }else if(listOPP[0].Type=='New Business' && listOPP[0].Opportunity_Sales_Segment__c=='Channel' && listOPP[0].Account.Birdeye_Entity__c=='Birdeye US' && listOPP[0].Account.Partner_s_Clients_Locations__c==null){
                message = 'Please fill the No of Partner’s Locations Under Management.';
            }
        
        }
        
        }catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.sendForDemoSQLApprovalValidation');     
            message = e.getMessage();
        }
        return message;
    }
    
    @auraEnabled
    public static boolean sendForDemoSQLApproval(String oppId){
        boolean userValid = false;
        try{
            LIST<OPPORTUNITY> listOPP = new LIST<OPPORTUNITY>([SELECT Id, Name,Party__c,StageName,Account.Birdeye_Entity__c,Opportunity_Sales_Segment__c, Type, LastmodifiedBy.Name,Sales_VP_SAL_Approval_Status__c,SQL_VP_Approval_Status__c,Account_Name__c, SAL_VP_Approval_Response__c, OwnerId,Owner.Email,Owner.Name  FROM OPPORTUNITY WHERE ID=:oppId]);        
            Name_With_Labels__mdt mcs = [Select Id, DeveloperName, Value__c, ProductLabel__c, Json_Data__c from Name_With_Labels__mdt where DeveloperName ='SAL_VP_APPROVAL_EMAIL' LIMIT 1];
            LIST<SAL_VPApprovalController.EmailWrap> lsitEmailWrap = (LIST<SAL_VPApprovalController.EmailWrap>) System.JSON.deserialize(mcs.Json_Data__c, LIST<SAL_VPApprovalController.EmailWrap>.class);
            String subject = 'SQL Approval Request';
            String[] toEmails = new String[]{};
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            String toName = '';
            for(SAL_VPApprovalController.EmailWrap eWrap : lsitEmailWrap){
                if(eWrap.keyLabel == listOPP[0].Account.Birdeye_Entity__c+'-'+listOPP[0].Opportunity_Sales_Segment__c){
                   toEmails.add(eWrap.email);
                   toName += eWrap.name;
                   
                }
            }
            /*toEmails = Label.EmailForDemoApproval.split(',');
            LIST<USER> users = new LIST<USER>([SELECT Id,Name FROM USER WHERE Email=:toEmails]);
            String toName = '';
            for(USER u : users){
                if(toName!=''){                
                    toName += '/';                
                }
                toName += u.Name;
            }*/
            mail.setToAddresses(toEmails);
            mail.setSubject(subject);
            String messageBody = '<html><body>';
            messageBody+='Hi '+toName+',<br/><br/>';
            messageBody+='The following single-threaded Opportunity has been submitted for your SQL exception approval.<br/><br/>';            
            messageBody+='Click on the Opportunity <a href="'+URL.getOrgDomainURL().toExternalForm()+'/'+oppId+'">'+listOPP[0].Name+'</a> to approve/reject.<br/><br/>';
            messageBody+= 'Regards,<br/>';
            messageBody+= listOPP[0].Owner.Name;
            messageBody += '</html></body>';
            
            mail.setHtmlBody(messageBody); 
            
            allmsg.add(mail);
            Messaging.sendEmail(allmsg);
            
            Opportunity opp = new Opportunity();
            opp.Id = oppId;
            opp.SQL_Exception_Approval_Status__c = 'In Progress';
            update opp;
        }catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.getValidUserForApproval');
            throw new AuraHandledException(e.getMessage());            
        }
            
       return userValid;
    }
    
    public static void sendSQLApprovalRejectApprove(SET<Id> oppId){
        boolean userValid = false;
        try{
            LIST<OPPORTUNITY> listOPP = new LIST<OPPORTUNITY>([SELECT Id,StageName,Owner.Manager.Email,SQL_Exception_Approval_Status__c , Name,Party__c, Type, LastmodifiedBy.Name,SQL_VP_Approval_Status__c,Sales_VP_SAL_Approval_Status__c,Account_Name__c, SAL_VP_Approval_Response__c, OwnerId,Owner.Email,Owner.Name  FROM OPPORTUNITY WHERE ID=:oppId]);        
            
            List<Messaging.SingleEmailMessage> allmsg = new List<Messaging.SingleEmailMessage>();
            for(OPPORTUNITY oppVal : listOPP ){
                String status = '';
                String[] toEmails = new String[]{};
                String[] ccEmails= new String[]{};
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                String subject = 'SQL Approval Request Status-';
                subject+=oppVal.SQL_Exception_Approval_Status__c;  
                status=oppVal.SQL_Exception_Approval_Status__c;
                
                toEmails.add(oppVal.Owner.Email);
                mail.setToAddresses(toEmails);
		if(oppVal.SQL_Exception_Approval_Status__c=='Rejected'){
                if(oppVal.Party__c=='BDR'){
                    ccEmails= Label.CC_BDR_USER.split(',');
                }
		}
                
                if(status =='Rejected' && oppVal.Owner.Manager.Email!=null){
                    ccEmails.add(oppVal.Owner.Manager.Email);
                }
                if(ccEmails.size()>0){
                     mail.setCcAddresses(ccEmails);
                }
                mail.setSubject(subject);
                String messageBody = '<html><body>';
                messageBody+='Hi '+oppVal.Owner.Name+',<br/><br/>';
                messageBody+='The following single-threaded Opportunity has been '+status+'<br/><br/>';            
                messageBody+='Click on the Opportunity <a href="'+URL.getOrgDomainURL().toExternalForm()+'/'+oppVal.Id+'">'+oppVal.Name+'</a> to review the details.<br/><br/>';
                messageBody+= 'Regards,<br/>';
                messageBody+= oppVal.LastmodifiedBy.Name;
                messageBody += '</html></body>';
                
                mail.setHtmlBody(messageBody); 
                
                allmsg.add(mail);
            
            }
            
            Messaging.sendEmail(allmsg);

        }catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.sendSQLApprovalRejectApprove');
          
        }

    }
    
    @auraEnabled
    public static void voidCpqWebCheckoutContract(Id quoteId) { 
        try
        {
            Id oppId = [Select id,SBQQ__Opportunity2__c from SBQQ__Quote__c where id=:quoteId].SBQQ__Opportunity2__c;
            Opportunity oppty = [Select id,Party__c,name,Docusign_Status__c,Opportunity_Web_Checkout_Status__c,SMB_WebFlow_Date_Time__c,Account.AccountNumber,Prioritized_Requirements__c,Payment_Status__c,Special_Terms__c,Free_Months_Included__c,SMB_Self_Serve_Flow__c,Web_Checkout_Contract_Generated__c,Pilot_Type__c from Opportunity where id=:oppId];
            API_Config__c voidContract = API_Config__c.getInstance('VoidContract');
            if (oppty.Docusign_Status__c == 'Sent')
            {
                String url = voidContract.API_URL__c+oppty.Account.AccountNumber;
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                /*request.setEndpoint(url);
                request.setMethod('POST');
                request.setHeader('Content-Type', 'application/json');*/
                
                request = UtilityClass.createRequest('POST', url, oppty.Account.AccountNumber, null, null, null);
                HttpResponse res = http.send(request);
                integer responseCode = res.getStatusCode();
                
                oppty.Docusign_Status__c = 'Voided';
                oppty.Opportunity_Web_Checkout_Status__c = 'Contract Voided';
                oppty.SMB_WebFlow_Date_Time__c=null;
                oppty.Payment_Status__c=null;
                oppty.SMB_Self_Serve_Flow__c=false;
                
                Log.get().add('Status code : '+responseCode+'\n'+'Response body : '+res, 'FieldSetComponentController.voidCpqWebCheckoutContract', oppId);
            }
            update oppty;
        }
        
        catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.voidCpqWebCheckoutContract');
            throw new AuraHandledException(e.getMessage()); 
        }
    }

@AuraEnabled
    public static Map<String, Object> generateSOWforcpq(Id quoteId) { 
        try
        {
            system.debug('quoteId00'+quoteId);
            //Retrieve Quote and Opportunity field values
            SBQQ__Quote__c quote = [SELECT Id ,(Select Id, Title from CombinedAttachments where FileExtension = 'docx' order by createddate desc LIMIT 1), Name,Pilot__c,Proposal_Send_Date_Time__c,Doc_Call_Type__c,SBQQ__Account__r.BillingCountry,SBQQ__Opportunity2__c,Culture_Formula__c,Channel_deal_type__c,SBQQ__Type__c,ApprovalStatus__c,SBQQ__PrimaryContact__c,SBQQ__Account__r.Name,Start_Date_MM_DD_YYYY__c FROM SBQQ__Quote__c WHERE Id = :quoteId LIMIT 1];
            Opportunity opp = [SELECT Id,Party__c, Manual_Contract__c, Manual_Contract_Status__c, Name,Account_Segment__c,Opportunity_Sales_Segment__c,Account.CPQ_Implementation_Details_Stored__c,stagename,Prioritized_Requirements__c,Reason_for_Non_Annual_Billing__c,Business_Contact__c,NextStep,Follow_Up_Date__c,Demo_Held__c,Pricing_Confirmed__c, Legal_Status__c,Contract_Type__c,Other_Documents__c,Vendor_of_Choice__c,Verbal_Confirmation_on_Close_Date__c,Pilot_Type__c FROM Opportunity WHERE Id = :quote.SBQQ__Opportunity2__c LIMIT 1];
            
            
            List<User> loggedInUser=[Select Id,Userrole.Name, Profile.Name from User where Id=:userinfo.getUserId()];
            
            //Construct a map to hold the details
            Map<String, Object> detailsMap = new Map<String, Object>();
            detailsMap.put('SBQQ__Quote__c', quote);
            detailsMap.put('Opportunity', opp);
            if(loggedInUser[0].Userrole.Name != null){
                detailsMap.put('userrole', loggedInUser[0].Userrole.Name);
            }
            if(loggedInUser[0].Profile.Name != null){
                 detailsMap.put('profileName', loggedInUser[0].Profile.Name);
            }
            return detailsMap;
         }
        catch(exception e){
            Log.get().publish(e, 'FieldSetComponentController.generateSOWforcpq');
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<Map<String, String>> getSelectedChurnReasons(Id oppId) {
        Opportunity opp = [SELECT Churn_Reason__c FROM Opportunity WHERE Id = :oppId LIMIT 1];
        List<Map<String, String>> selectedOptions = new List<Map<String, String>>();
        if (String.isNotBlank(opp.Churn_Reason__c)) {
            List<String> selectedValues = opp.Churn_Reason__c.split(';');
            for (String val : selectedValues) {
                selectedOptions.add(new Map<String, String>{'label' => val,'value' => val});
            }
        }
        return selectedOptions;
    }
    @AuraEnabled
    public static string getPrimaryChurnReasons(Id oppId) {
        Opportunity opp = [SELECT Primary_Churn_Reason__c FROM Opportunity WHERE Id = :oppId LIMIT 1];
        String primaryChurnReason = opp.Primary_Churn_Reason__c;
        return primaryChurnReason;
    }
}