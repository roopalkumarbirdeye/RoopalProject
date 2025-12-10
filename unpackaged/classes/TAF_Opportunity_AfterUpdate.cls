public class TAF_Opportunity_AfterUpdate implements TriggerAction.AfterUpdate {
    
    public static boolean isOpportunityTriggerBypass = false;
    public static boolean isbatchRun = false;
    
    public void AfterUpdate(List<Opportunity> newList, List<Opportunity> oldList){
        Id ChannelRecordTypeId = Schema.SObjectType.Opportunity.getRecordTypeInfosByName().get('Channel').getRecordTypeId();
        Set<Id> accIds = new Set<Id>();
        Set<Id> oppIds = new Set<Id>();
        Set<Id> accupsellIds = new Set<Id>();
        Set<Id> accIdSet = new Set<Id>();
        Set<Id> closedSurveyIds=new Set<Id>();
        Set<Id> accIdSetClosedWon = new Set<Id>();
        Set<Id> closedWonSurveyIds=new Set<Id>();
        Set<Id> setaccIds = new Set<Id>();
        Set<Id> setOfOpp=new Set<Id>();
        Set<Id> setOfOpp2=new Set<Id>();
        Set<Id> setCPQOppProdFeature = new Set<Id>();
        
        List<Opportunity> oppList = new List<Opportunity>();
        
        Map<Id,Opportunity> oldMap = new Map<Id,Opportunity>(oldList);
        Map<Id,Opportunity> newMap = new Map<Id,Opportunity>(newList);
        Map<Id,Id> mapOfAccIdOppId=new Map<Id,Id>();
        Map<Id,Id> mapAccountIdToOppId=new Map<Id,Id>();
        map<Id,id> mapOpptyToPlan=new Map<Id,Id>();
        map<id,Opportunity> mapOppAccount= new Map<id,Opportunity>();
        if(TAF_Opportunity_AfterUpdate.isOpportunityTriggerBypass == false){
            try{
                for(Opportunity opp: newList){
                    if (TriggerBase.idToNumberOfTimesSeenAfterUpdate.get(opp.Id) == 1 ){
                        oppList.add(opp);
                    /*    if( !opp.Is_CPQ_Opp__c && ((oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && oldMap.get(opp.Id).Payment_Status__c!='Paid' && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c!='Contract End Date' && opp.Upsell_Billing_Type__c!='Next Billing Date')||(oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Existing Business' && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Next Billing Date') || (oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Renewal' && opp.Payment_Status__c=='Paid' && (opp.Upsell_Billing_Type__c=='Contract End Date' || opp.Upsell_Billing_Type__c=='Next Billing Date')) || (oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && opp.type=='Renewal' && opp.RecordtypeId<>ChannelRecordTypeId && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Contract End Date' && opp.Contract_Start_date__c<System.today()))){        
                            setOfOpp.add(opp.Id);
                        } */
                        /*if( opp.Is_CPQ_Opp__c && ((oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && oldMap.get(opp.Id).Payment_Status__c!='Paid' && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c!='Contract End Date' && opp.Upsell_Billing_Type__c!='Next Billing Date')||(oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Existing Business' && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Next Billing Date') || (oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Renewal' && opp.Payment_Status__c=='Paid' && (opp.Upsell_Billing_Type__c=='Contract End Date' || opp.Upsell_Billing_Type__c=='Next Billing Date')) || (oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && opp.type=='Renewal' && opp.RecordtypeId<>ChannelRecordTypeId && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Contract End Date' && opp.Contract_Start_date__c<System.today()))){        
                            setCPQOppProdFeature.add(opp.Id);
                        }*/
                        
                        if((opp.Type!=null && (opp.type=='New Business' || opp.Upsell_Type__c=='Reactivation' || opp.Type=='Renewal')) &&  opp.isWon!=oldmap.get(opp.id).isWon && opp.isWon ){
                            setOfOpp2.add(opp.Id);
                        }
                        // added by om shankar for updating  opportunity CRM_Tool__c and CRM_Tool_Other__c to related account
                        if ((oldMap.get(opp.Id).IsWon != opp.IsWon && opp.IsWon) || oldMap.get(opp.Id).CRM_Detail__c != opp.CRM_Detail__c || oldMap.get(opp.Id).CRM_Tool_Other__c != opp.CRM_Tool_Other__c || oldMap.get(opp.Id).Primary_Competitor__c != opp.Primary_Competitor__c) {
                            mapOppAccount.put(opp.accountid, opp);
                        }
                        if(!closedSurveyIds.contains(opp.id) && opp.accountid<>null && oldmap.get(opp.id).stagename!='Qualify' && oldmap.get(opp.id).stagename!='Discovery' && opp.type=='New Business' && opp.stagename!=oldmap.get(opp.id).stagename && opp.stagename=='Closed Lost'){
                            accIdSet.add(opp.accountid);
                            mapOfAccIdOppId.put(opp.accountid,opp.Id);
                            closedSurveyIds.add(opp.id);
                        }
                        System.debug('Closed_Won_Survey__mdt.getInstance(IsEnabled).Value__c :: '+Closed_Won_Survey__mdt.getInstance('IsEnabled').Value__c);
                        if( (Test.isRunningTest()) || (Closed_Won_Survey__mdt.getInstance('IsEnabled')!=null && Closed_Won_Survey__mdt.getInstance('IsEnabled').Value__c=='True')){
                            if(!closedWonSurveyIds.contains(opp.id) && opp.accountid<>null &&  opp.type=='New Business' && opp.stagename!=oldmap.get(opp.id).stagename && opp.isWon){
                                System.debug('In Closed Won Survey');
                                accIdSetClosedWon.add(opp.accountid);
                                mapAccountIdToOppId.put(opp.accountid,opp.id); 
                                closedWonSurveyIds.add(opp.id);
                            }
                        } 
                        //method to Upsert Contract and Contractline items
                        
                        /*if((opp.type=='New Business' || opp.Upsell_Type__c=='Reactivation' || Opp.Type=='Existing Business' || opp.type=='Renewal') && opp.accountid<>null && oldmap.get(opp.id).stagename=='Finalize' && opp.isWon!=oldmap.get(opp.id).isWon && opp.isWon && !opp.Is_CPQ_Opp__c){
                            setaccIds.add(opp.accountid);
                            mapOpptyToPlan.put(opp.id,opp.Plan_Name__c);
                        }*/
                        if((opp.type=='New Business' || opp.Upsell_Type__c=='Reactivation'  || opp.type=='Renewal' ) && opp.recordtypeId==ChannelRecordTypeId && opp.accountid<>null && opp.isWon!=oldmap.get(opp.id).isWon && opp.isWon){
                            accIds.add(opp.AccountId);
                            oppIds.add(opp.Id);
                        }else if(Opp.Type=='Existing Business' && opp.recordtypeId==ChannelRecordTypeId && opp.accountid<>null && opp.isWon!=oldmap.get(opp.id).isWon && opp.isWon){
                            accupsellIds.add(opp.AccountId);
                            oppIds.add(opp.Id);             
                        }
                    }
                    
                    //BIRD-84578
                    /*if( !opp.Is_CPQ_Opp__c && ((oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && oldMap.get(opp.Id).Payment_Status__c!='Paid' && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c!='Contract End Date' && opp.Upsell_Billing_Type__c!='Next Billing Date')||(oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Existing Business' && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Next Billing Date') || (oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Renewal' && opp.Payment_Status__c=='Paid' && (opp.Upsell_Billing_Type__c=='Contract End Date' || opp.Upsell_Billing_Type__c=='Next Billing Date')) || (oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && opp.type=='Renewal' && opp.RecordtypeId<>ChannelRecordTypeId && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Contract End Date' && opp.Contract_Start_date__c<System.today()))){        
                        setOfOpp.add(opp.Id);
                    }*/
                           
    if(((oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c  && ( ( oldMap.get(opp.Id).Payment_Status__c!='Paid' && opp.Payment_Status__c=='Paid' ) || ( oldMap.get(opp.Id).Payment_Status__c!='Paid Pilot' && opp.Payment_Status__c=='Paid Pilot' ) ) && opp.Upsell_Billing_Type__c!='Contract End Date' && opp.Upsell_Billing_Type__c!='Next Billing Date')||(oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Existing Business' && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Next Billing Date') || (oldMap.get(opp.Id).FutureRenewal__c!=opp.FutureRenewal__c && opp.FutureRenewal__c && opp.type=='Renewal' && opp.Payment_Status__c=='Paid' && (opp.Upsell_Billing_Type__c=='Contract End Date' || opp.Upsell_Billing_Type__c=='Next Billing Date')) || (oldMap.get(opp.Id).Payment_Status__c!=opp.Payment_Status__c && opp.type=='Renewal' && opp.RecordtypeId<>ChannelRecordTypeId && opp.Payment_Status__c=='Paid' && opp.Upsell_Billing_Type__c=='Contract End Date' && opp.Contract_Start_date__c<System.today()))){        
                                   
				  setCPQOppProdFeature.add(opp.Id);
                    }
                }
                OpportunityTriggerHandler_New.afterUpdateLeadOnClosedLostOppty(newList, oldMap);
                OpportunityTriggerHandler_New.Updatedocusigncontractdate2(newList,oldMap);
                //BIRD-23543
                OpportunityTriggerHandler_New.updateOppInsight(newList, oldMap);
                OpportunityTriggerHandler_New.SelfAmendCloseWon(newList,oldMap);
                OpportunityTriggerHandler_New.updateNextQtyPriceCpq(newList,oldMap);
                OpportunityTriggerHandler_New.handleWebCheckoutStatusUpdate(newList,oldMap);
                OpportunityTriggerHandler_New.updateResellerBillingRecordsCPQ(newList,oldMap);
               OpportunityTriggerHandler_New.processPaidOpportunitiesJSON(newList,oldMap);
                //  OpportunityTriggerHandler_New.updateAccount4mOppoAfter(mapOppAccount, oldMap);
                if(!oppList.isEmpty()){
                    if(mapOppAccount.size() > 0)
                        OpportunityTriggerHandler_New.updateAccount4mOppoAfter(mapOppAccount, oldMap);
                    OpportunityTriggerHandler_New.afterUpdateAcc4mOpp(newList , oldMap);
                    OpportunityTriggerHandler_New.updateEngagementStatus(newList, oldMap);
                    if(accIds.size() > 0 || accupsellIds.size() > 0){
                        OpportunityTriggerHandler_New.updateResellerBilling(accIds, accupsellIds, oppIds);
                    }
                    if(accIdSet.size() > 0)
                        OpportunityTriggerHandler_New.sendclosedLostSurvey(accIdSet,mapOfAccIdOppId);
                    /*if(!mapOpptyToPlan.isempty()){
                        OpportunityTriggerHandler_New.UpsertContract(setaccIds,mapOpptyToPlan);
                    }*/
                    
                    /*if(setCPQOppProdFeature.size()>0){
                        CPQ_FeatureCalloutClass.updateFeatureCalloutCPQ(setCPQOppProdFeature);
                    }*/
                    
                    //Description: update original contract fields on Accounts
                    if(!setOfOpp2.isEmpty() && !System.isBatch()){
                        BillingParameterClass.updateParameters(setOfOpp2);
                    }
                    OpportunityTriggerHandler_New.updateAccountOwner(newList , oldMap);
                    if(Label.Quota_Credit_Record_Creation_Enabled=='true' && !System.isBatch()){
                        Helper_QuotaCredit.CreateQuotaCreditRecords(newList,oldMap);
                    }
                    System.debug('In Closed Won Survey :: '+accIdSetClosedWon);
                    if(accIdSetClosedWon.size() > 0)
                        OpportunityTriggerHandler_New.SendclosedWonSurvey(accIdSetClosedWon,mapAccountIdToOppId);
                    OpportunityTriggerHandler_New.updatePaidPeriodDateOnAccount(newList, oldList);
                    OpportunityTriggerHandler_New.updateBAAOnCompleteStatus(newList, oldMap);
                    OpportunityTriggerHandler_New.assignAccountToSDR(newList, oldMap);
                    OpportunityTriggerHandler_New.createQualificationForm(newList, oldMap);
                    OpportunityTriggerHandler_New.onNewBusinessOppUpdateAccCustomerType(newList, oldMap);
                    OpportunityTriggerHandler_New.updateQuoteStageForWebOpps(newMap,oldMap);
                    OpportunityTriggerHandler_New.updateSQLDataOnSQLApproval(newList,oldMap);
                    OpportunityTriggerHandler_New.updateCpqFlagOnAccount(newList,oldMap);
                    //OpportunityTriggerHandler_New.createNewOpportunity(newList,oldMap);
                    OpportunityTriggerHandler_New.oppDocsignCompleteDateUpdate(newList,oldMap);
                    OpportunityTriggerHandler_New.updateCpqFlagOwnerChange2(newList,oldMap,'afterUpdate');
                    //OpportunityTriggerHandler_New.managerJudgementWarningMessage(newList,oldMap);
                    
                    //OpportunityTriggerHandler_New.createTechStacks(newList, oldMap);
                    //OpportunityTriggerHandler_New.createPilotRecord(newList, oldMap);
                    //OpportunityTriggerHandler_New.updatePilotOpportunity(newList, oldMap);
                    //BIRD-22326
                    //OpportunityTriggerHandler_New.updateSCPlanName(newList, oldMap);
                    OpportunityTriggerHandler_New.updateQualifyData(newList, oldMap, false);
                    
                }
                //84578
                /*if(setOfOpp.size()>0 && TAF_Opportunity_AfterUpdate.isbatchRun == false){
                    FeatureCalloutClass.updateFeatureCallout(setOfOpp);
                }*/
                if(setCPQOppProdFeature.size()>0 && TAF_Opportunity_AfterUpdate.isbatchRun == false){
                    CPQ_FeatureCalloutClass.updateFeatureCalloutCPQ(setCPQOppProdFeature);
                }
                if(!System.isBatch()){
                    OpportunityTriggerHandler_New.billingSetupCallout(newList, oldMap);
                }
            //    OpportunityTriggerHandler_New.updateDSRStatus(newList, oldMap);
           //     OpportunityTriggerHandler_New.updateQuoteSOWCustomWork(newList, oldMap);
                OpportunityTriggerHandler_New.updateManualContractDSR(newList, oldMap);
                OpportunityTriggerHandler_New.closeLostRenewalOpp(newList, oldMap);
               
                if(Test.isRunningTest() || (UserInfo.getUserId() == System.Label.MarketingUser && System.Label.runDocusignStatusMethod == 'true')){
                   OpportunityTriggerHandler_New.docusignStatusChange(newList, oldMap); 
                }
                
            }catch(exception e){
                batchProcessUtil.sendErrorNotificationEmail ('TAF_Opportunity_AfterUpdate\n',e.getmessage()+'\n'+e.getStackTraceString() );
            }
        }
    }
}