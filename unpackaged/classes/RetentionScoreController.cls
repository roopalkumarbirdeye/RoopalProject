public class RetentionScoreController {

     @AuraEnabled
    public static String getRetentionScoreData(String recId,String objectName){
        try{
            if(objectName=='Lead'){
                LIST<Lead> listLead = new LIST<Lead>([SELECT Id,Retention_Score_Data__c FROM LEAD WHERE ID=:recId]);
                if(listLead.size()>0 && String.isNotBlank(listLead[0].Retention_Score_Data__c)){
                    return listLead[0].Retention_Score_Data__c;
                }
            }
            if(objectName=='Account'){
                LIST<Account> listAccount = new LIST<Account>([SELECT Id,Retention_Score_Data__c FROM Account WHERE ID=:recId]);
                if(listAccount.size()>0 && String.isNotBlank(listAccount[0].Retention_Score_Data__c)){
                    return listAccount[0].Retention_Score_Data__c;
                }
            }
            if(objectName=='Opportunity'){
                LIST<Opportunity> listOpp = new LIST<Opportunity>([SELECT Id,Retention_Score_Data__c FROM Opportunity WHERE ID=:recId]);
                if(listOpp.size()>0 && String.isNotBlank(listOpp[0].Retention_Score_Data__c)){
                    return listOpp[0].Retention_Score_Data__c;
                }
            }
         }catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail('RetentionScoreController.getRetentionScoreData\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'RetentionScoreController.getRetentionScoreData'); }
        return '';
    }

     @AuraEnabled
    public static String getIndustryReviewThreshold(String recId,String objectName){
        try{
            String industryName;
            Decimal googleReviewCount;
            String birdeyeEntity;
            Date createdDateOpp;
            String subIndustryName;
            String auSubIndustry = System.Label.AU_SB_Annual_Only_Billing;
            Date nonAuLaunch = Date.newInstance(2025, 08, 04);
            Date auLaunch = Date.newInstance(2025, 09, 01);
            String returnString;

            
            if(objectName=='Opportunity'){
                LIST<Opportunity> listOpp = new LIST<Opportunity>([SELECT Id,Account.Industry,Account.Birdeye_Entity__c,Opportunity_Insights__r.Existing_reviews__c,CreatedDate,Opportunity.Industry__c,Opportunity.Sub_Industry1__r.Name FROM Opportunity WHERE ID=:recId]);
                if(listOpp.size()>0){
                    industryName = listOpp[0].Account.Industry;
                    googleReviewCount = listOpp[0].Opportunity_Insights__r.Existing_reviews__c!=null?listOpp[0].Opportunity_Insights__r.Existing_reviews__c:0;
                    birdeyeEntity = listOpp[0].Account.Birdeye_Entity__c;
                    createdDateOpp = listOpp[0].CreatedDate.date();
                    subIndustryName = listOpp[0].Sub_Industry1__r.Name;
                    
                }
                
                if(birdeyeEntity!='Birdeye AU' && createdDateOpp>=nonAuLaunch && (((industryName=='Contrtactors' || industryName=='Real Estate') && googleReviewCount <= 10) || ((industryName=='Home Services' || industryName=='Consumer Services') && googleReviewCount <= 20) || ((industryName=='Automotive' || industryName=='Retail') && googleReviewCount <= 5) || (industryName=='Finance' && googleReviewCount <= 1) || (industryName!='Contrtactors' && industryName!='Real Estate' && industryName!='Home Services' && industryName!='Consumer Services' && industryName!='Automotive' && industryName!='Retail' && industryName!='Finance' && industryName!='Healthcare' && industryName!='Dental' &&  industryName!='Legal' && googleReviewCount <= 5))){
                    returnString = 'ustrue';
                    return returnString;
                }

				if(birdeyeEntity=='Birdeye AU' && createdDateOpp>=auLaunch && ((!(auSubIndustry.contains(subIndustryName))) || (subIndustryName=='Other'))){
                    returnString = 'autrue';
                    return returnString;
                }
            }
        }catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail('RetentionScoreController.getIndustryReviewThreshold\n', ex.getmessage() + '\n' + ex.getStackTraceString());Log.get().add(ex, 'RetentionScoreController.getIndustryReviewThreshold'); }
        return null;
    }
   
}