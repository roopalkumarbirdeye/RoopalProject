public class AccountScoreClass {
    
    @AuraEnabled
    public static String accountScore(String accId){
        LIST<wrapMainSection>  listwrapMainSection= new LIST<wrapMainSection>();
        try{
            
            SET<STRING> setProducts = new SET<STRING>();
            LIST<ACCOUNT> listAcc = new LIST<ACCOUNT>([SELECT ID,Account_Score__c,Activity_Score__c, Contract_Score__c, ROI_Score__c, Setup_Score__c, Support_Score__c,Onboarding_Detail__c,Auto_Renew__c,Billing_Frequency__c,Months_On_Platform__c,Total_Past_Due__c FROM Account WHERE Id=:accId limit 1]);
            LIST<Onboarding_Detail__c> listOB = new LIST<Onboarding_Detail__c>(
                [SELECT ID,CRMIntegrated__c,Reviews_Responded_Last_30_Days__c,Facebook_Integrated__c,Google_Integrated__c,Auto_Social_Post_30_Days__c,Presence_Fixed__c,
                 Review_Widget_Installed_Website__c,Webchat_Installed_Website__c,Mass_Texting_Enabled__c,Chargeback_Case_Created__c,
                 Reviews_Total_30_days__c,Referral_Lead_30_Days__c,Referrals_shared__c,Reviews_Social_Post_30_Days__c,Survey_Response_Last_30_Days__c,
                 Review_Request_30_Days__c,Manual_Social_Post_30_Days__c,Messages_Replied__c,Referral_Request_30_Days__c,Survey_Request_30_Days__c,
                 Support_Cases_180_Days__c,Active_Visitor_Count__c,Mobile_Visit_Time_30_Days__c,Web_Visit_Time_30_Days__c FROM Onboarding_Detail__c WHERE Id=:listAcc[0].Onboarding_Detail__c limit 1]);
            
            for(Product_Detail__c pd : [Select Name,Product_Name__c from Product_Detail__c where Account__c =:accId AND Purchased__c=true]){
                setProducts.add(pd.Product_Name__c);
            }
            
            if(listOB.size()>0){
                listwrapMainSection.add(setupScore(listAcc[0],listOB[0],setProducts));
                listwrapMainSection.add(contractScore(listAcc[0],listOB[0],setProducts));
                listwrapMainSection.add(ROIScore(listAcc[0],listOB[0],setProducts));
                listwrapMainSection.add(activityScore(listAcc[0],listOB[0],setProducts));
                listwrapMainSection.add(supportScore(listAcc[0],listOB[0],setProducts));
            }
            Integer acctotal = 0;
            for( wrapMainSection wrapMain : listwrapMainSection){

                if(wrapMain.sectionName !='Contract Score' && wrapMain.sectionName !='Support Score'){
                    acctotal +=wrapMain.mainSectionscore;
                }
                if(wrapMain.sectionName=='Setup Score'){
                    listAcc[0].Setup_Score__c=wrapMain.mainSectionscore;
                }
                if(wrapMain.sectionName=='Contract Score'){
                    listAcc[0].Contract_Score__c=wrapMain.mainSectionscore;
                }
                if(wrapMain.sectionName=='ROI Score'){
                    listAcc[0].ROI_Score__c=wrapMain.mainSectionscore;
                }
                if(wrapMain.sectionName=='Activity Score'){
                    listAcc[0].Activity_Score__c=wrapMain.mainSectionscore;
                }
                if(wrapMain.sectionName=='Support Score'){
                    listAcc[0].Support_Score__c=wrapMain.mainSectionscore;
                }
            }
            if(listAcc[0].Contract_Score__c==null || listAcc[0].Contract_Score__c<60){
                acctotal=0;
            }
            
            listAcc[0].Account_Score__c=acctotal/3;
            
            TAF_Account_AfterUpdate.isAccountTriggerBypass=true;
            TAF_Account_BeforeUpdate.isAccountTriggerBypass=true;
            update listAcc;
            return json.serialize(listwrapMainSection);
        }catch(Exception e){
            system.debug('e.getmessage----->>>>'+e.getmessage());
            Log.get().add(e, 'AccountScoreClass.accountScore');
        }
        return json.serialize(listwrapMainSection);
    }
    
    
    public static void accountScoreUpdateByTrigger(SET<ID> AccIds){
        try{
            MAP<Id,SET<STRING>> mapAccProdDetail = new MAP<Id,SET<STRING>>();
            LIST<ACCOUNT> listAcc = [SELECT ID,Account_Score__c,Activity_Score__c, Contract_Score__c, ROI_Score__c, Setup_Score__c, Support_Score__c,Onboarding_Detail__c,Auto_Renew__c,Billing_Frequency__c,Months_On_Platform__c,Total_Past_Due__c,
                                     Onboarding_Detail__r.ID,Onboarding_Detail__r.CRMIntegrated__c,Onboarding_Detail__r.Reviews_Responded_Last_30_Days__c,Onboarding_Detail__r.Facebook_Integrated__c,
                                     Onboarding_Detail__r.Google_Integrated__c,Onboarding_Detail__r.Auto_Social_Post_30_Days__c,Onboarding_Detail__r.Presence_Fixed__c,
                                     Onboarding_Detail__r.Review_Widget_Installed_Website__c,Onboarding_Detail__r.Webchat_Installed_Website__c,Onboarding_Detail__r.Mass_Texting_Enabled__c,
                                     Onboarding_Detail__r.Chargeback_Case_Created__c,Onboarding_Detail__r.Reviews_Total_30_days__c,Onboarding_Detail__r.Referral_Lead_30_Days__c,
                                     Onboarding_Detail__r.Referrals_shared__c,Onboarding_Detail__r.Reviews_Social_Post_30_Days__c,Onboarding_Detail__r.Survey_Response_Last_30_Days__c,
                                     Onboarding_Detail__r.Review_Request_30_Days__c,Onboarding_Detail__r.Manual_Social_Post_30_Days__c,Onboarding_Detail__r.Messages_Replied__c,
                                     Onboarding_Detail__r.Referral_Request_30_Days__c,Onboarding_Detail__r.Survey_Request_30_Days__c,Onboarding_Detail__r.Support_Cases_180_Days__c,
                                     Onboarding_Detail__r.Active_Visitor_Count__c,Onboarding_Detail__r.Mobile_Visit_Time_30_Days__c,Onboarding_Detail__r.Web_Visit_Time_30_Days__c
                                     FROM Account WHERE Id=:AccIds AND Customer_Segment__c='Small Business' and Quantity__c=1];

            if(listAcc.size()>0){
                
                for(Product_Detail__c pd : [Select Name,Product_Name__c,Account__c from Product_Detail__c where Account__c!=Null and Account__c =:AccIds AND Purchased__c=true AND Account__r.Customer_Segment__c='Small Business' AND Account__r.Quantity__c=1]){
                    
                    if(mapAccProdDetail.containsKey(pd.Account__c)){
                        mapAccProdDetail.get(pd.Account__c).add(pd.Product_Name__c);
                    }else{
                        mapAccProdDetail.put(pd.Account__c,new Set<String>{pd.Product_Name__c});
                    }
                }
                
                for(ACCOUNT acc : listAcc){
                    LIST<wrapMainSection>  listwrapMainSection= new LIST<wrapMainSection>();
                    SET<STRING> setProducts = new SET<STRING>();
                    if(mapAccProdDetail.containsKey(acc.Id)){
                        setProducts = mapAccProdDetail.get(acc.Id);
                    }else{
                        setProducts.add('All');
                    }

                    Onboarding_Detail__c ob = (acc.Onboarding_Detail__c==null) ? null : acc.Onboarding_Detail__r;
                    if(ob!=null){
                        listwrapMainSection.add(setupScore(acc,ob,setProducts));
                        listwrapMainSection.add(contractScore(acc,ob,setProducts));
                        listwrapMainSection.add(ROIScore(acc,ob,setProducts));
                        listwrapMainSection.add(activityScore(acc,ob,setProducts));
                        listwrapMainSection.add(supportScore(acc,ob,setProducts));
                        Integer acctotal = 0;
                        for( wrapMainSection wrapMain : listwrapMainSection){
                            
                            if(wrapMain.sectionName !='Contract Score' && wrapMain.sectionName !='Support Score'){
                                acctotal +=wrapMain.mainSectionscore;
                            }
                            if(wrapMain.sectionName=='Setup Score'){
                                acc.Setup_Score__c=wrapMain.mainSectionscore;
                            }
                            if(wrapMain.sectionName=='Contract Score'){
                                acc.Contract_Score__c=wrapMain.mainSectionscore;
                            }
                            if(wrapMain.sectionName=='ROI Score'){
                                acc.ROI_Score__c=wrapMain.mainSectionscore;
                            }
                            if(wrapMain.sectionName=='Activity Score'){
                                acc.Activity_Score__c=wrapMain.mainSectionscore;
                            }
                            if(wrapMain.sectionName=='Support Score'){
                                acc.Support_Score__c=wrapMain.mainSectionscore;
                            }
                        }
                        if(acc.Contract_Score__c==null || acc.Contract_Score__c<60){
                            acctotal=0;
                        }
                        acc.Account_Score__c=acctotal/3;
                        
                        
                    }
                    
                }
                TAF_Account_AfterUpdate.isAccountTriggerBypass=true;
            	TAF_Account_BeforeUpdate.isAccountTriggerBypass=true;
                update listAcc;
            }
            
            
        }catch(Exception e){
            system.debug(e.getStackTraceString()+'e.getmessage----->>>>'+e.getmessage());
            Log.get().add(e, 'AccountScoreClass.accountScoreUpdateByTrigger');
        }
    }
    
    public static String accountScoreDetails(LIST<wrapMainSection>  listwrapMainSection,Integer accountScore){
        String dataStr = '<ul>';
        dataStr += '<li>Account Score:'+accountScore+'%</li>';
        for( wrapMainSection wrapMain : listwrapMainSection){
            dataStr += '<li>'+wrapMain.sectionName+':'+wrapMain.mainSectionscore+'%</li>';
        }
        dataStr += '<ul>';
        return dataStr;
    }
    
    public static WrapMainSection setupScore(Account acc, Onboarding_Detail__c ob, SET<STRING> setProducts){
        Integer sumofScore=0;
        Integer totalofScore=0;
        String colorCode = 'Green';
        String redcolorCode = 'Red';
        String yellowcolorCode = 'Yellow';
        LIST<wrapScoreSection> listSetupScore = new LIST<wrapScoreSection>();
        //CRM integrated
        if(setProducts.contains('Reviews AI') || setProducts.contains('Surveys AI') || setProducts.contains('Referrals')){
            if(ob.CRMIntegrated__c =='Yes'){
                listSetupScore.add(new wrapScoreSection('CRM integrated',colorCode, 20,'Yes'));
                sumofScore+=20;
                totalofScore+=20;
            }else if(ob.CRMIntegrated__c =='No' || String.isblank(ob.CRMIntegrated__c)){
                totalofScore+=20;
                listSetupScore.add(new wrapScoreSection('CRM integrated',redcolorCode, 0,'No'));
            }
        }
        
        //Facebook Integrated
        if(ob.Facebook_Integrated__c=='Yes'){
            listSetupScore.add(new wrapScoreSection('Facebook Integrated',colorCode, 10,'Yes'));
            sumofScore+=10;
            totalofScore+=10;
        }else if(ob.Facebook_Integrated__c =='No' || String.isblank(ob.Facebook_Integrated__c)){
            listSetupScore.add(new wrapScoreSection('Facebook integrated',redcolorCode, 0,'No'));
            totalofScore+=10;
        }
        
        //Google Integrated
        if(ob.Google_Integrated__c=='Yes'){
            listSetupScore.add(new wrapScoreSection('Google Integrated',colorCode, 15,'Yes'));
            sumofScore+=15;
            totalofScore+=15;
        }else if(ob.Google_Integrated__c=='No' || String.isblank(ob.Google_Integrated__c) ){
            listSetupScore.add(new wrapScoreSection('Google Integrated',redcolorCode, 0,'No'));
            totalofScore+=15;
        }
        
       
        //1+ Social Posts
        if(setProducts.contains('Social AI')){
            if(ob.Auto_Social_Post_30_Days__c>0){
                listSetupScore.add(new wrapScoreSection('1+ Social Posts',colorCode, 10,'Yes'));
                sumofScore+=10;
                totalofScore+=10;
            }else {
                listSetupScore.add(new wrapScoreSection('1+ Social Posts',redcolorCode, 0,'No'));
            	totalofScore+=10;
            }
        }
        /*else if(String.isBlank(ob.Auto_Social_Post_30_Days__c)){
            listSetupScore.add(new wrapScoreSection('1+ Social Posts',yellowcolorCode, null));
        }*/
        //Listings Fixed
        if(setProducts.contains('Listings AI')){
            if(ob.Presence_Fixed__c=='Yes'){
                listSetupScore.add(new wrapScoreSection('Listings Fixed',colorCode, 5,'Yes'));
                totalofScore+=5;
                sumofScore+=5;
            }else if(ob.Presence_Fixed__c=='No' || String.isblank(ob.Presence_Fixed__c)){
                listSetupScore.add(new wrapScoreSection('Listings Fixed',redcolorCode,0,'No'));
                totalofScore+=5;
            }
        }
        //Review Widget Installed
        if(setProducts.contains('Reviews AI') || setProducts.contains('Reviews Core AI')){
            if(ob.Review_Widget_Installed_Website__c=='Yes'){
                listSetupScore.add(new wrapScoreSection('Review Widget Installed',colorCode, 10,'Yes'));
                totalofScore+=10;
                sumofScore+=10;
            }else if(ob.Review_Widget_Installed_Website__c=='No' || String.isblank(ob.Review_Widget_Installed_Website__c)){
                listSetupScore.add(new wrapScoreSection('Review Widget Installed',redcolorCode,0,'No'));
                totalofScore+=10;
            }
        }
       
        if(setProducts.contains('Chatbot AI')){
            //Webchat Installed
            if(ob.Webchat_Installed_Website__c=='Yes'){
                listSetupScore.add(new wrapScoreSection('Webchat Installed',colorCode, 15,'Yes'));
                totalofScore+=15;
                sumofScore+=15;
            }else if(ob.Webchat_Installed_Website__c=='No' || String.isblank(ob.Webchat_Installed_Website__c)){
                listSetupScore.add(new wrapScoreSection('Webchat Installed',redcolorCode,0,'No'));
                totalofScore+=15;
            }
        }
        
        
        if(setProducts.contains('Mass Texting')){
            //Mass Texting Enabled
            if(ob.Mass_Texting_Enabled__c=='Yes'){
                listSetupScore.add(new wrapScoreSection('Mass Texting Enabled',colorCode, 5,'Yes'));
                sumofScore+=5;
                totalofScore+=5;
            }else if(ob.Mass_Texting_Enabled__c=='No' || String.isblank(ob.Mass_Texting_Enabled__c)){
                listSetupScore.add(new wrapScoreSection('Mass Texting Enabled',redcolorCode,0,'No'));
                totalofScore+=5;
            }
        }
        
        listSetupScore.sort();
		WrapMainSection wrapMSection = new WrapMainSection();
        wrapMSection.subSection = listSetupScore; 
        wrapMSection.helpText = getHelpText(listSetupScore);
        wrapMSection.mainSectionscore = (totalofScore==0) ? 0 : (sumofScore*100)/totalofScore;
        wrapMSection.sectionName ='Setup Score';
        return wrapMSection;
    }
    
    public static WrapMainSection contractScore(Account acc, Onboarding_Detail__c ob, SET<STRING> setProducts){
        String colorCode = 'Green';
        String redcolorCode = 'Red';
        String yellowcolorCode = 'Yellow';
        Integer sumofScore=0;
        Integer totalofScore=0;
        LIST<wrapScoreSection> listContractScore = new LIST<wrapScoreSection>();
        
        //Auto-renew enabled
        if(acc.Auto_Renew__c==true){
            listContractScore.add(new wrapScoreSection('Auto-renew enabled',colorCode, 30,'Yes'));
            sumofScore+=30;
            totalofScore+=30;
        }else{
            listContractScore.add(new wrapScoreSection('Auto-renew enabled',redcolorCode, 0,'No'));
            totalofScore+=30;
        }
        //Annual billing frequency
        if(acc.Billing_Frequency__c=='Annual'){
            listContractScore.add(new wrapScoreSection('Annual billing frequency',colorCode, 20,'Annual'));
            sumofScore+=20;
            totalofScore+=20;
        }else{
            listContractScore.add(new wrapScoreSection('Annual billing frequency',redcolorCode, 0,'Other'));
            totalofScore+=20;
        }
        //Chargeback cases
        if(ob.Chargeback_Case_Created__c=='Yes'){
            listContractScore.add(new wrapScoreSection('Chargeback cases',redcolorCode, 0,'Yes'));
            totalofScore+=10;
        }else if(ob.Chargeback_Case_Created__c=='No' || String.isblank(ob.Chargeback_Case_Created__c)){
            listContractScore.add(new wrapScoreSection('Chargeback cases',colorCode, 10,'No'));
            sumofScore+=10;
            totalofScore+=10;
        }
        
        //>13 Month Tenure
        if(acc.Months_On_Platform__c>=13){
            listContractScore.add(new wrapScoreSection('>13 month tenure',colorCode, 10, acc.Months_On_Platform__c+' months'));
            sumofScore+=10;
            totalofScore+=10;
        }else{
            Decimal monthsVal = (acc.Months_On_Platform__c==null) ? 0 : acc.Months_On_Platform__c;
            String displayVal = (monthsVal==1 || monthsVal==0) ? Integer.valueOf(monthsVal)+' month' : Integer.valueOf(monthsVal)+' months';
            listContractScore.add(new wrapScoreSection('>13 month tenure',redcolorCode, 0, displayVal));
            totalofScore+=10;
        }
        //Day Past Due is above 1 or 31 or 61
        if(acc.Total_Past_Due__c!=null){
            if(acc.Total_Past_Due__c==0){
                listContractScore.add(new wrapScoreSection('Day Past Due is above 1 or 31 or 61',colorCode, 30,'0'));
                sumofScore+=30;
                totalofScore+=30;
            }else if(acc.Total_Past_Due__c>0 && acc.Total_Past_Due__c<=30){
                listContractScore.add(new wrapScoreSection('Day Past Due is above 1 or 31 or 61',yellowcolorCode, 20,'1 - 30'));
                sumofScore+=20;
                totalofScore+=30;
            }else if(acc.Total_Past_Due__c>30 && acc.Total_Past_Due__c<=60){
                listContractScore.add(new wrapScoreSection('Day Past Due is above 1 or 31 or 61',yellowcolorCode, 10,'31-60'));
                sumofScore+=10;
                totalofScore+=30;
            }else if(acc.Total_Past_Due__c>60){
                listContractScore.add(new wrapScoreSection('Day Past Due is above 1 or 31 or 61',redcolorCode, 0,'60+'));
                totalofScore+=30;
            }
            
        }
        listContractScore.sort();
        WrapMainSection wrapMSection = new WrapMainSection();
        wrapMSection.subSection = listContractScore;
        wrapMSection.helpText = getHelpText(listContractScore);
        wrapMSection.mainSectionscore = (totalofScore==0) ? 0 : (sumofScore*100)/totalofScore;
        wrapMSection.sectionName ='Contract Score';
        return wrapMSection;
        
    }
    
    public static WrapMainSection ROIScore(Account acc, Onboarding_Detail__c ob , SET<STRING> setProducts){
        Integer sumofScore=0;
        Integer totalofScore=0;
        String colorCode = 'Green';
        String redcolorCode = 'Red';
        String yellowcolorCode = 'Yellow';
        LIST<wrapScoreSection> listROIScore = new LIST<wrapScoreSection>();
        //Review volume is above 0 or 10
        if(ob.Reviews_Total_30_days__c!=null){
            if(ob.Reviews_Total_30_days__c==0){
                listROIScore.add(new wrapScoreSection('Review volume is above 0 or 10',redcolorCode, 0,'0'));
                totalofScore+=50;
            }else if(ob.Reviews_Total_30_days__c>0 && ob.Reviews_Total_30_days__c<=10){
                listROIScore.add(new wrapScoreSection('Review volume is above 0 or 10',yellowcolorCode, 40,'1-10'));
                sumofScore+=40;
                totalofScore+=50;
            }else if(ob.Reviews_Total_30_days__c>10){
                listROIScore.add(new wrapScoreSection('Review volume is above 0 or 10',colorCode, 50,'>=11'));
                sumofScore+=50;
                totalofScore+=50;
            }
        }
        
        if(setProducts.contains('Referrals')){
            //Referrals leads above 1 
            if(ob.Referral_Lead_30_Days__c!=null && ob.Referral_Lead_30_Days__c>0){
                listROIScore.add(new wrapScoreSection('Referrals leads above 1',colorCode, 10,'>=1'));
                sumofScore+=10;
                totalofScore+=10;
            }else{
                listROIScore.add(new wrapScoreSection('Referrals leads above 1',redcolorCode, 0,'0'));
                totalofScore+=10;
            }
        
            //Referrals shares above 1             
            if(ob.Referrals_shared__c!=null && ob.Referrals_shared__c>0){
                listROIScore.add(new wrapScoreSection('Referrals shares above 1',colorCode, 10,'>=1'));
                sumofScore+=10;
                totalofScore+=10;
            }else{
                listROIScore.add(new wrapScoreSection('Referrals shares above 1',redcolorCode, 0,'0'));
                totalofScore+=10;
            }
        }
        if(setProducts.contains('Social AI')){
            //Reviews Auto Posts above 1
            if( ob.Reviews_Social_Post_30_Days__c!=null && ob.Reviews_Social_Post_30_Days__c>0){
                listROIScore.add(new wrapScoreSection('Reviews Auto Posts above 1',colorCode, 15,'>=1'));
                sumofScore+=15;
                totalofScore+=15;
            }else {
                listROIScore.add(new wrapScoreSection('Reviews Auto Posts above 1',redcolorCode, 0,'0'));
                totalofScore+=15;
            }
        }
        
        if(setProducts.contains('Surveys AI')){
            //Survey responses above 1        
            if(ob.Survey_Response_Last_30_Days__c!=null && ob.Survey_Response_Last_30_Days__c>0){
                listROIScore.add(new wrapScoreSection('Survey responses above 1',colorCode, 15,'>=1'));
                sumofScore+=15;
                totalofScore+=15;
            }else{
                listROIScore.add(new wrapScoreSection('Survey responses above 1',redcolorCode, 0,'0'));
                totalofScore+=15;
            }
        }
        listROIScore.sort();
        WrapMainSection wrapMSection = new WrapMainSection();
        wrapMSection.subSection = listROIScore;
        wrapMSection.helpText = getHelpText(listROIScore);
        wrapMSection.mainSectionscore = (totalofScore==0) ? 0 : (sumofScore*100)/totalofScore;
        wrapMSection.sectionName ='ROI Score';
        return wrapMSection;
    }
    
    public static WrapMainSection activityScore(Account acc, Onboarding_Detail__c ob, SET<STRING> setProducts){
        Integer sumofScore=0;
        Integer totalofScore=0;
         String helptextVal = '';
		String colorCode = 'Green';
        String redcolorCode = 'Red';
        String yellowcolorCode = 'Yellow';
        LIST<wrapScoreSection> listActivityScore = new LIST<wrapScoreSection>();
        //Platform Usage 
        //Active_Visitor_Count__c,Mobile_Visit_Time_30_Days__c,Web_Visit_Time_30_Days__c
        ob.Active_Visitor_Count__c = (ob.Active_Visitor_Count__c==null) ? 0 : ob.Active_Visitor_Count__c;
        ob.Mobile_Visit_Time_30_Days__c = (ob.Mobile_Visit_Time_30_Days__c==null) ? 0 : ob.Mobile_Visit_Time_30_Days__c;
        ob.Web_Visit_Time_30_Days__c = (ob.Web_Visit_Time_30_Days__c==null) ? 0 : ob.Web_Visit_Time_30_Days__c;
        if(ob.CRMIntegrated__c =='Yes'){
            if((ob.Active_Visitor_Count__c+ob.Mobile_Visit_Time_30_Days__c+ob.Web_Visit_Time_30_Days__c)>0){
                listActivityScore.add(new wrapScoreSection('Platform Usage',colorCode, 10,'Yes'));
                totalofScore+=10;
             	sumofScore+=10;                
            }else{
                listActivityScore.add(new wrapScoreSection('Platform Usage',redcolorCode, 0,'No'));
                totalofScore+=10;
            }
             
        }else if(ob.CRMIntegrated__c =='No'){
             if((ob.Active_Visitor_Count__c+ob.Mobile_Visit_Time_30_Days__c+ob.Web_Visit_Time_30_Days__c)>0){
                listActivityScore.add(new wrapScoreSection('Platform Usage',redcolorCode, 0,'Yes'));
                 totalofScore+=30;
            }else{
                listActivityScore.add(new wrapScoreSection('Platform Usage',colorCode, 30,'No'));
                sumofScore+=30;
                totalofScore+=30;
            }
            	
        }
        if(setProducts.contains('Reviews AI') || setProducts.contains('Reviews Core AI')){
            //Responding to reviews
            if(ob.Reviews_Responded_Last_30_Days__c!=null && ob.Reviews_Responded_Last_30_Days__c>0){
                listActivityScore.add(new wrapScoreSection('Responding to reviews',colorCode, 15,'>=1'));
                sumofScore+=15;
                totalofScore+=15;
            }else{
                listActivityScore.add(new wrapScoreSection('Responding to reviews',redcolorCode, 0,'0'));
                totalofScore+=15;
            }
        }
        
        if(setProducts.contains('Reviews AI')){
            //Sending review requests
            if(ob.Review_Request_30_Days__c!=null && ob.Review_Request_30_Days__c>0){
                listActivityScore.add(new wrapScoreSection('Sending review requests',colorCode, 15,'>=1'));
                sumofScore+=15;
                totalofScore+=15;
            }else{
                listActivityScore.add(new wrapScoreSection('Sending review requests',redcolorCode, 0,'0'));
                totalofScore+=15;
            }
        }

        if(setProducts.contains('Social AI')){  
           
            //Posting on Social Media
            if(ob.Manual_Social_Post_30_Days__c!=null && ob.Manual_Social_Post_30_Days__c>0){
                listActivityScore.add(new wrapScoreSection('Posting on Social Media',colorCode, 5,'>=1'));
                sumofScore+=5;
                totalofScore+=5;
            }else{
                listActivityScore.add(new wrapScoreSection('Posting on Social Media',redcolorCode, 0,'0'));
                totalofScore+=5;
            }
        }
        
        if(setProducts.contains('Chatbot AI')){  
        	//Messages sent is above 0 or 10
            if(ob.Messages_Replied__c!=null && ob.Messages_Replied__c>0){
                listActivityScore.add(new wrapScoreSection('Messages sent is above 0 or 10',colorCode, 10,'Yes'));
                sumofScore+=10;
                totalofScore+=10;
            }else{
                listActivityScore.add(new wrapScoreSection('Messages sent is above 0 or 10',redcolorCode, 0,'No'));
                totalofScore+=10;
            }
        }
        
        if(setProducts.contains('Referrals')){  
            //Sending referral requests
            if(ob.Referral_Request_30_Days__c!=null && ob.Referral_Request_30_Days__c>0){
                listActivityScore.add(new wrapScoreSection('Sending referral requests',colorCode, 5,'>=1'));
                sumofScore+=5;
                totalofScore+=5;
            }else{
                listActivityScore.add(new wrapScoreSection('Sending referral requests',redcolorCode, 0,'0'));
                totalofScore+=5;
            }
        }
        
        if(setProducts.contains('Surveys AI')){  
            //Sending survey requests
            if(ob.Survey_Request_30_Days__c!=null && ob.Survey_Request_30_Days__c>0){
                listActivityScore.add(new wrapScoreSection('Sending survey requests',colorCode, 5,'>=1'));
                sumofScore+=5;
                totalofScore+=5;
            }else{
                listActivityScore.add(new wrapScoreSection('Sending survey requests',redcolorCode, 0,'0'));
                totalofScore+=5;
            }
        }
        listActivityScore.sort();
        WrapMainSection wrapMSection = new WrapMainSection();
        wrapMSection.subSection = listActivityScore;
        wrapMSection.helpText = getHelpText(listActivityScore);
        wrapMSection.mainSectionscore = (totalofScore==0) ? 0 : (sumofScore*100)/totalofScore;
        wrapMSection.sectionName ='Activity Score';
        return wrapMSection;
    }
    
    public static WrapMainSection supportScore(Account acc, Onboarding_Detail__c ob,SET<STRING> setProducts){
        //Support Cases
        String colorCode = 'Green';
        String redcolorCode = 'Red';
        String yellowcolorCode = 'Yellow';        
        Integer sumofScore=0;
        Integer totalofScore=0;
        LIST<wrapScoreSection> listSupportScore = new LIST<wrapScoreSection>();
        if(ob.Support_Cases_180_Days__c!=null){
            if(ob.Support_Cases_180_Days__c==0){
                listSupportScore.add(new wrapScoreSection('Support cases last 6 months',colorCode, 100,'0'));
                sumofScore+=100;
                totalofScore+=100;
            }else if(ob.Support_Cases_180_Days__c>0 && ob.Support_Cases_180_Days__c<=3){
                listSupportScore.add(new wrapScoreSection('Support cases last 6 months',yellowcolorCode, 60,'1-3'));
                sumofScore+=60;
                totalofScore+=100;
            }else if(ob.Support_Cases_180_Days__c>3){
                listSupportScore.add(new wrapScoreSection('Support cases last 6 months',redcolorCode, 0,'>=4'));
                totalofScore+=100;
            }
        }
        WrapMainSection wrapMSection = new WrapMainSection();
        wrapMSection.subSection = listSupportScore;
        wrapMSection.helpText = getHelpText(listSupportScore);
        wrapMSection.mainSectionscore = (totalofScore==0) ? 0 : (sumofScore*100)/totalofScore;
        wrapMSection.sectionName ='Support Score';
        return wrapMSection;
    }
    
    public static String getHelpText(List<wrapScoreSection> wrapSection){
        String helptextVal = '';
        for( wrapScoreSection wrapSec : wrapSection){
            if(wrapSec.scoreValue!=null && wrapSec.scoreValue>0){
                helptextVal += wrapSec.scoreLabel+' : '+wrapSec.scoreValue+', ';
            }
        }
        if(helptextVal!=''){
            helptextVal= helptextVal.subString(0,helptextVal.length()-2);
        }
        return helptextVal;
    }
    
    
    public class wrapMainSection{
        @auraEnabled
        public LIST<wrapScoreSection> subSection {get; set;}
        @auraEnabled
        public Integer mainSectionscore {get; set;}
        @auraEnabled
        public String sectionName {get; set;}
        @auraEnabled
        public String helpText {get; set;}
        
    }
    
    public class wrapScoreSection implements Comparable{
        
        @auraEnabled
        public String colorCode {get; set;}
        @auraEnabled
        public String scoreLabel {get; set;}
        @auraEnabled
        public Integer scoreValue {get; set;}
        @auraEnabled
        public String scoreText {get; set;}
        
      
        public wrapScoreSection(String label, String color, Integer score,String scoreText){
            this.scoreLabel = label;           
            this.colorCode = color;
            this.scoreValue = score;
            this.scoreText = scoreText;           
        }
        
        public Integer compareTo(Object objToCompare) {
			return Integer.valueOf(((wrapScoreSection)objToCompare).scoreValue-scoreValue);


    	}
    }
	
	public static void dumnny(){
        
        List<String> str = new List<STRING>();
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        str.add('A');
        
    }
}