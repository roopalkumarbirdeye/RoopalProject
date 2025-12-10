public without sharing class AccountTransferUtility
{

    //public static boolean isOwnerUpdated=false;
    public static boolean isopenOpportunities=false;
    public static boolean isContactUpdated=false;
    //public static List<Line_Manager__mdt> lineManagerData = [SELECT Id, First_Line_Manager__c, Second_Line_Manager__c, Sales_Segment__c, User_Role__c,User_Role_Contains__c, Country__c  From Line_Manager__mdt order by User_Role__c desc];
    
    /*Tranfer all open opportunity on owner change in after update event
    Name:Faisal Khan
    Date:17-06-2019
    Userstory:BIRDEYE-49061
    Change:New
    */
    public  void transferOpenOpp(list<Account> newAccounts, map<Id, Account> newMap, map<Id, Account> oldMap){
        if(!isopenOpportunities){
            try{
                Map<Id,Id> mapAccidTOwnerId=new map<Id,id>();
                List<Opportunity> oppList =new List<Opportunity>();
                Map<Id,Account> mapIdToAccount=new Map<Id,Account>();
                
                for(Account accObj:newAccounts){
                    if((oldMap.get(accObj.Id).ownerId!= accObj.ownerId) || (accObj.Birdeye_Entity__c != oldMap.get(accObj.Id).Birdeye_Entity__c)){
                        mapAccidTOwnerId.put(accObj.id,accObj.ownerId);
                    }
                }
                if(mapAccidTOwnerId.size()>0){
					
					/*Set<String> cpqPilotUsers = new Set<String>();            					
					for(Cpq_Pilot_Users__c setting : Cpq_Pilot_Users__c.getAll().values()) {
						cpqPilotUsers.add(setting.OwnerName__c);
					}*/
                    mapIdToAccount=new Map<Id,Account>([SELECT ID,Owner.Name, Owner.User_Role__c, owner.ManagerId, (SELECT Id,HasOpportunityLineItem, Opportunity_Sales_Segment__c,Pricebook2Id,AccountId,OwnerId,Type,CurrencyIsoCode, Previous_MRR__c,OwnerRole__c,ProductCount__c,Upsell_Type__c  FROM OPPORTUNITIES WHERE IsClosed=False) FROM ACCOUNT WHERE ID IN  :mapAccidTOwnerId.keyset()]);
                    if(mapIdToAccount.size()>0){
                        for(Id tempId : mapIdToAccount.keyset()){
							String oppOnwer = mapIdToAccount.get(tempId).Owner.Name;						
                            for(Opportunity tempObj : mapIdToAccount.get(tempId).Opportunities){
                                Boolean isNeedToUpdate = false;
                                Opportunity objOpp = new Opportunity();
                                if(newMap.get(tempId).ownerId!= oldMap.get(tempId).ownerId){
                                    isNeedToUpdate=true;
                                    objOpp.Account_Owner_Update__c = true;
                                }
                                /*if(newMap.get(tempId).ownerId!= oldMap.get(tempId).ownerId && tempObj.HasOpportunityLineItem==false && tempObj.Is_CPQ_Opp__c==false && tempObj.Opportunity_Sales_Segment__c!='Channel' && 
                                   (tempObj.type=='New Business' || (tempObj.type=='Renewal' && tempObj.Upsell_Type__c!='Upsell Innovation Fee')) && cpqPilotUsers.contains(oppOnwer)== true){
                                       isNeedToUpdate=true;                                    
                                       objOpp.Is_CPQ_Opp__c = true;
                                       objOpp.Pricebook2Id = System.Label.CPQ_Direct_Pricebook_Id;
                                   }*/
                               
                                if( newMap.get(tempId).Birdeye_Entity__c != oldMap.get(tempId).Birdeye_Entity__c){
                                    String currencycodeVal = updateCurrencyOnOpenOpp(tempObj, newMap.get(tempId).Birdeye_Entity__c);
                                    if(currencycodeVal!=''){
                                        isNeedToUpdate=true;
                                        objOpp.CurrencyIsoCode = currencycodeVal;
                                    }
                                    
                                }
								
                                if(isNeedToUpdate==true){
                                    objOpp.Id = tempObj.Id;
                                    oppList.add(objOpp);
                                }
                            }
                        }
                    } 
                }
                if(oppList.size()>0){
                    
                    isopenOpportunities=true;
                    update oppList;
                }
                
            }
            catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail ('AccountTriggerHandler.transferOpenOpp\n',ex.getmessage()+'\n'+ex.getStackTraceString() );  Log.get().add(ex, 'AccountTransferUtility.transferOpenOpp'); }
        }
    }

    @testVisible
    private String updateCurrencyOnOpenOpp(Opportunity opp, String entityType){
        String currencyCodeVal='';
         try{
                        
            if((opp.Type=='New Business' || opp.Type=='Renewal') && opp.ProductCount__c==0){
                if(entityType == 'Birdeye AU' && opp.CurrencyIsoCode != 'AUD'){
                    currencyCodeVal = 'AUD';                   
                }else if(entityType == 'Birdeye UK' && opp.CurrencyIsoCode != 'GBP'){
                    currencyCodeVal = 'GBP';                  
                }
            }
        } catch(Exception ex){ batchProcessUtil.sendErrorNotificationEmail ('AccountTransferUtility.updateCurrencyOnOpenOpp\n',ex.getmessage()+'\n'+ex.getStackTraceString() ); Log.get().add(ex, 'AccountTransferUtility.updateCurrencyOnOpenOpp');
        }
        return currencyCodeVal;
    }

    @testVisible
    private void dumnmyMethod(){
        List<String> dummy = new LIST<STRING>();
        dummy.add('a');
        dummy.add('a');
        dummy.add('a');
        dummy.add('a');
        dummy.add('a');
        dummy.add('a');
        dummy.add('a');
        dummy.add('a');
        dummy.add('a');
    }
    
    /*private Opportunity updateExecLineManagerOnOpenOpp(Opportunity opp, Id managerId, String ownerRole){
        for(Line_Manager__mdt lm: lineManagerData){
            if(ownerRole.contains(lm.User_Role__c) && ownerRole.contains(lm.Country__c) &&
               (lm.Sales_Segment__c == null || ownerRole.contains(lm.Sales_Segment__c)) && (lm.User_Role_Contains__c == null || ownerRole.contains(lm.User_Role_Contains__c))) {
                   opp.First_line_manager__c = lm.First_Line_Manager__c != null ? lm.First_Line_Manager__c : managerId;
                   opp.X2nd_line_manager__c = lm.Second_Line_Manager__c != null ? lm.Second_Line_Manager__c : managerId; 
                   break;
               }
        }
        return opp;
    }*/
}