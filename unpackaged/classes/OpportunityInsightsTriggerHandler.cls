/**
* @description       : 
* @author            : Yash
* @group             : BizApps
* @last modified on  : 08-01-2023
* @last modified by  : Yash
**/
public class OpportunityInsightsTriggerHandler {
    
    public static boolean toStopOpportunityInsightsTrigger = false;
    
    public static void updateOpportunityInsightName(List<Opportunity_Insights__c> triggerNew, Map<Id,Opportunity_Insights__c> oldMap){
        For(Opportunity_Insights__c eachOpIn : triggerNew){
            if(oldMap == null || (oldMap != null && (eachOpIn.Name != oldMap.get(eachOpIn.Id).Name))){
                eachOpIn.Name = 'Qualification Form - '+eachOpIn.Opportunity_Account_Name__c;
                if(eachOpIn.Name.length()>80){
                    eachOpIn.Name = eachOpIn.Name.left(77)+'...';
                }
            }
            //BIRD-23543
            if(eachOpIn.Decison_Makers__c == null && eachOpIn.Meeting_Set_with_Contact__c != null && (oldMap == null || (eachOpIn.Meeting_Set_with_Contact__c != oldMap.get(eachOpIn.id).Meeting_Set_with_Contact__c))){
                eachOpIn.Decison_Makers__c = eachOpIn.Business_Contact_name__c;
            }
        }        
    }
    
    public static void updateDefaultValues(List<Opportunity_Insights__c> triggerNew){
        Set<Id> oppIdSet = new Set<Id>();
        For(Opportunity_Insights__c eachOpIn : triggerNew){
            oppIdSet.add(eachOpIn.Opportunity__c);
        }
        if(oppIdSet.size() > 0){
            Map<Id,Opportunity> oppMap = new Map<Id,Opportunity>([Select Id, Account.Website, Account.Google_URL__c, Account.Number_of_New_Customers_Month__c,Business_Contact__r.Title, Business_Contact__r.Role__c From Opportunity Where Id IN: oppIdSet]);
            For(Opportunity_Insights__c eachOpIn : triggerNew){
                if(oppMap.get(eachOpIn.Opportunity__c) != null){
                    if(oppMap.get(eachOpIn.Opportunity__c).Account.Website != null){
                        //eachOpIn.Website__c = true;
                        eachOpIn.Website_URL__c = oppMap.get(eachOpIn.Opportunity__c).Account.Website;
                    }
                    if(oppMap.get(eachOpIn.Opportunity__c).Account.Google_URL__c != null){
                        //eachOpIn.Google_Business_Profile__c = true;
                        eachOpIn.Google_Business_Profile_URL__c = oppMap.get(eachOpIn.Opportunity__c).Account.Google_URL__c;
                    }
                    if(oppMap.get(eachOpIn.Opportunity__c).Account.Number_of_New_Customers_Month__c != null)
                        eachOpIn.Number_of_customers_per_month__c = oppMap.get(eachOpIn.Opportunity__c).Account.Number_of_New_Customers_Month__c;
                    if(oppMap.get(eachOpIn.Opportunity__c).Business_Contact__r.Title != null)
                        eachOpIn.Title__c = oppMap.get(eachOpIn.Opportunity__c).Business_Contact__r.Title;
                    if(oppMap.get(eachOpIn.Opportunity__c).Business_Contact__r.Role__c != null)
                        eachOpIn.Role__c = oppMap.get(eachOpIn.Opportunity__c).Business_Contact__r.Role__c;
                    
                }
            }
        }
    }
    
    public static void updateQualficationField(List<Opportunity_Insights__c> triggerNew, Map<Id,Opportunity_Insights__c> oldMap){
        Schema.SObjectType sObj = Schema.getGlobalDescribe().get('Opportunity_Insights__c');
        for(Opportunity_Insights__c eachOpIn : triggerNew){
            double count = 0.00;
            for(Schema.FieldSetMember fieldMember : sObj.getDescribe().fieldSets.getMap().get('Qualification').getFields()){
                String field = fieldMember.getFieldPath();
                if(eachOpIn.get(field) != null){
                    count++;
                }
            }
            eachOpIn.Qualification__c = ((count)/(sObj.getDescribe().fieldSets.getMap().get('Qualification').getFields().Size()))*100;
        }
    }
    
    public static void updateOpportunity(List<Opportunity_Insights__c> triggerNew){
        List<Opportunity> oppList = new List<Opportunity>();
        For(Opportunity_Insights__c eachOpIn : triggerNew){
            Opportunity oppRec = new Opportunity(Id = eachOpIn.Opportunity__c);
            oppRec.Opportunity_Insights__c = eachOpIn.Id;
            oppList.add(oppRec);
        }
        if(oppList.size() > 0){
            update oppList;
        }
    }
    
    public static void updateOpportunityAndAccountValues(List<Opportunity_Insights__c> triggerNew, Map<Id,Opportunity_Insights__c> oldMap){
        try{
            //Map<Id, Opportunity_Insights__c> oppIdToInsightMap = new Map<Id, Opportunity_Insights__c>();
            List<Opportunity> oppList = new List<Opportunity>();
            List<Account> accList = new List<Account>();
            List<Contact> conList = new List<Contact>();
            For(Opportunity_Insights__c OppIns : triggerNew){
                if( OppIns.Locations__c !=  oldMap.get(OppIns.Id).Locations__c ||  OppIns.Revenue__c !=  oldMap.get(OppIns.Id).Revenue__c || OppIns.Website_URL__c !=  oldMap.get(OppIns.Id).Website_URL__c 
                   || OppIns.Google_Business_Profile_URL__c !=  oldMap.get(OppIns.Id).Google_Business_Profile_URL__c || OppIns.Locations_Under_Management__c !=  oldMap.get(OppIns.Id).Locations_Under_Management__c){
                    //oppIdToInsightMap.put(OppIns.Opportunity__c, OppIns);
                    Account accRec = new Account(Id = OppIns.Opportunity_Account_Id__c);
                    If(OppIns.Locations__c != null  || (OppIns.Locations__c ==  null && oldMap.get(OppIns.Id).Locations__c != null))
                        accRec.Actual_Locations__c = OppIns.Locations__c;
                    if(OppIns.Website_URL__c !=  null || (OppIns.Website_URL__c ==  null && oldMap.get(OppIns.Id).Website_URL__c != null))
                        accRec.Website = OppIns.Website_URL__c;
                    if(OppIns.Google_Business_Profile_URL__c !=  null || (OppIns.Google_Business_Profile_URL__c ==  null && oldMap.get(OppIns.Id).Google_Business_Profile_URL__c != null))
                        accRec.Google_URL__c = OppIns.Google_Business_Profile_URL__c;
                    if(OppIns.Revenue__c !=  null || (OppIns.Revenue__c ==  null && oldMap.get(OppIns.Id).Revenue__c != null))
                        accRec.AnnualRevenue = OppIns.Revenue__c;
                    if(OppIns.Locations_Under_Management__c !=  null || (OppIns.Locations_Under_Management__c ==  null && oldMap.get(OppIns.Id).Locations_Under_Management__c != null))
                        accRec.Partner_s_Clients_Locations__c = OppIns.Locations_Under_Management__c;
                    accList.add(accRec);
                }
                
                if(OppIns.Benefit__c !=  oldMap.get(OppIns.Id).Benefit__c || OppIns.Describe_Pain_Points__c !=  oldMap.get(OppIns.Id).Describe_Pain_Points__c
                  || OppIns.Primary_Competitor__c !=  oldMap.get(OppIns.Id).Primary_Competitor__c || OppIns.CRM_Tool__c !=  oldMap.get(OppIns.Id).CRM_Tool__c 
                  || OppIns.CRM_Tool_Other__c!=  oldMap.get(OppIns.Id).CRM_Tool_Other__c ){
                       System.debug('In Opp Update Condition.');
                       Opportunity oppRec = new Opportunity(Id = OppIns.Opportunity__c);
                       If(OppIns.Benefit__c !=  oldMap.get(OppIns.Id).Benefit__c || OppIns.Describe_Pain_Points__c !=  oldMap.get(OppIns.Id).Describe_Pain_Points__c){
                           oppRec.Challenges__c = (OppIns.Benefit__c != null && OppIns.Describe_Pain_Points__c != null) ?OppIns.Benefit__c +' - '+OppIns.Describe_Pain_Points__c : (OppIns.Benefit__c != null ? OppIns.Benefit__c : (OppIns.Describe_Pain_Points__c != null ? OppIns.Describe_Pain_Points__c : ''));
                       }
                       //If(OppIns.Benefit__c != null || OppIns.Describe_Pain_Points__c != null){}
                       if(OppIns.Primary_Competitor__c !=  oldMap.get(OppIns.Id).Primary_Competitor__c && (OppIns.Primary_Competitor__c !=  null || (OppIns.Primary_Competitor__c ==  null && oldMap.get(OppIns.Id).Primary_Competitor__c != null))){
                           oppRec.Primary_Competitor__c = OppIns.Primary_Competitor__c;
                       }
                       if( OppIns.CRM_Tool__c !=  oldMap.get(OppIns.Id).CRM_Tool__c && (OppIns.CRM_Tool__c != null || (OppIns.CRM_Tool__c ==  null && oldMap.get(OppIns.Id).CRM_Tool__c != null)) ){
                           oppRec.CRM_Detail__c = OppIns.CRM_Tool__c;
                       }
                      	//BIRD-65822
                       if( OppIns.CRM_Tool_Other__c !=  oldMap.get(OppIns.Id).CRM_Tool_Other__c && (OppIns.CRM_Tool_Other__c != null || (OppIns.CRM_Tool_Other__c ==  null && oldMap.get(OppIns.Id).CRM_Tool_Other__c != null)) ){
                           oppRec.CRM_Tool_Other__c = OppIns.CRM_Tool_Other__c;
                       }
                       
                       oppList.add(oppRec);
                   }
                if(OppIns.Title__c !=  oldMap.get(OppIns.Id).Title__c || OppIns.Role__c !=  oldMap.get(OppIns.Id).Role__c ){
                    Contact conRec = new Contact(Id = OppIns.Meeting_Set_with_Contact__c);
                    if(OppIns.Title__c !=  oldMap.get(OppIns.Id).Title__c && (OppIns.Title__c !=  null || (OppIns.Title__c ==  null && oldMap.get(OppIns.Id).Title__c != null))){
                        conRec.Title = OppIns.Title__c;
                    }
                    if(OppIns.Role__c !=  oldMap.get(OppIns.Id).Role__c && (OppIns.Role__c !=  null || (OppIns.Role__c ==  null && oldMap.get(OppIns.Id).Role__c != null))){
                        conRec.Role__c = OppIns.Role__c;
                    }
                    conList.add(conRec);
                }
            }
            if(accList.size() > 0){
                update accList;
            }
            if(conList.size() > 0){
                update conList;
            }
            if(oppList.size() > 0){
                update oppList;
            }
        }
        catch(Exception ex){
            batchProcessUtil.sendErrorNotificationEmail ('OpportunityInsightsTriggerHandler.updateOpportunityAndAccountValues\n',ex.getmessage()+'\n'+ex.getStackTraceString() );
            Log.get().add(ex, 'OpportunityInsightsTriggerHandler.updateOpportunityAndAccountValues');
        }
    }
    
    /*public static void updateLowQualityDealOnOpp(List<Opportunity_Insights__c> triggerNew, Map<Id,Opportunity_Insights__c> oldMap){
        List<Opportunity> oppList = new List<Opportunity>();
        Map<Id, Id> oppInsightToOppIdMap  = new MAP<Id, Id>();
        Map<Id, Opportunity_Insights__c> oppInsMap = new Map<Id, Opportunity_Insights__c>();
        For(Opportunity_Insights__c OppIns : triggerNew){
            if( OppIns.Website_URL__c !=  oldMap.get(OppIns.Id).Website_URL__c ||  OppIns.Google_Business_Profile_URL__c !=  oldMap.get(OppIns.Id).Google_Business_Profile_URL__c || OppIns.Number_of_customers_per_month__c !=  oldMap.get(OppIns.Id).Number_of_customers_per_month__c 
               || OppIns.Existing_reviews__c !=  oldMap.get(OppIns.Id).Existing_reviews__c || OppIns.CRM_Tool__c !=  oldMap.get(OppIns.Id).CRM_Tool__c){
                   oppInsightToOppIdMap.put(OppIns.Id, OppIns.Opportunity__c);
                   oppInsMap.put(OppIns.Opportunity__c, OppIns);
               }
        }
        if(oppInsightToOppIdMap.size() > 0){
            for(Opportunity opp: [Select id, Low_Quality_Deals__c,Opportunity_Sales_Segment__c,Type, Account.Birdeye_Entity__c, Created_from_Lead__c From Opportunity Where Id In: oppInsightToOppIdMap.values() and IsClosed = false]){
                if(opp.Opportunity_Sales_Segment__c=='Small Business'&& opp.Type=='New Business' && opp.Account.Birdeye_Entity__c=='Birdeye US'){
                    Opportunity oppRec = new Opportunity(Id = opp.Id);
                    if(oppInsMap.get(opp.Id).CRM_Name__c == null || oppInsMap.get(opp.Id).Number_of_customers_per_month__c == null || oppInsMap.get(opp.Id).Existing_reviews__c == null){
                        oppRec.Low_Quality_Deals__c = false;
                    }else{
                        if(oppInsMap.get(opp.Id).CRM_Name__c != null && System.Label.Low_Quality_Deal_CRM.contains(oppInsMap.get(opp.Id).CRM_Name__c)){
                            if(oppInsMap.get(opp.Id).Website_URL__c != null &&  oppInsMap.get(opp.Id).Google_Business_Profile_URL__c != null && oppInsMap.get(opp.Id).Number_of_customers_per_month__c >= 20 && oppInsMap.get(opp.Id).Existing_reviews__c > 0){
                                oppRec.Low_Quality_Deals__c = false;
                            }
                            else if(!oppRec.Low_Quality_Deals__c){
                                oppRec.Low_Quality_Deals__c = true;
                            }
                        }
                        else{
                            oppRec.Low_Quality_Deals__c = false;
                        }
                    }                  
                    oppList.add(oppRec);
                }
            }
            if(oppList.size() > 0){
                update oppList;
            }
        }
    }*/
}