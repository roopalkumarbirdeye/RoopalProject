global class Batch_CreateDebookQuotaCredit implements Database.Batchable<sObject>, Database.Stateful {
    
    public String query{get;set;}
    public String actionType {get;set;}

    
    
    public Batch_CreateDebookQuotaCredit(String actionfor){
        if(actionfor=='Account'){
        	query = 'SELECT Id,Current_Contract_Start_Date__c,Onboard_Status__c,Total_Past_Due__c FROM account WHERE Segment__c in (\'Small Business\',\'Mid Market\') AND  Current_Contract_Start_Date__c!=null AND ((Current_Contract_Start_Date__c !=LAST_N_DAYS:14 AND Current_Contract_Start_Date__c=LAST_N_DAYS:17 AND Onboard_Status__c not in (\'Started\',\'In progress\',\'Implemented\',\'\')) OR ( Current_Contract_Start_Date__c = LAST_N_DAYS:90 AND Onboard_Status__c in (\'Could not Onboard\',\'Upsell - OB Failed\')) OR (( Current_Contract_Start_Date__c!=LAST_N_DAYS:90 AND Current_Contract_Start_Date__c =LAST_N_DAYS:93 AND Total_Past_Due__c>0)))  order by Current_Contract_Start_Date__c asc';
        	actionType = actionfor;
        }else if(actionfor=='Opportunity'){
        	query = 'SELECT Id,AccountId,Contract_Start_Date__c,Account.Onboard_Status__c,Account.Total_Past_Due__c FROM OPPORTUNITY WHERE Type=\'Existing Business\' AND isWon=true AND Account.Segment__c in (\'Small Business\',\'Mid Market\') AND  Contract_Start_Date__c!=null AND (( Contract_Start_Date__c = LAST_N_DAYS:90 AND Account.Onboard_Status__c in (\'Upsell - OB Failed\')) OR (( Contract_Start_Date__c!=LAST_N_DAYS:90 AND Contract_Start_Date__c=LAST_N_DAYS:93 AND Account.Total_Past_Due__c>0))) order by Contract_Start_Date__c asc';
			actionType = actionfor;
        }
        
    }
	
	
    global Database.QueryLocator start(Database.BatchableContext BC) {
        
        try
        {
            return Database.getQueryLocator( query ); 
        }
        catch(Exception e)
        {
            batchProcessUtil.sendErrorNotificationEmail ('Batch_CreateDebookQuotaCredit', 'Exception is :'+e.getMessage()+'-'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_CreateDebookQuotaCredit.start');
            return null;
        } 
    }

    global void execute(Database.BatchableContext BC, List<SObject> scope){
		try{
			SET<Id> accIds = new SET<Id>();
            SET<Id> oppIds = new SET<Id>();
            SET<String> oppType = new SET<STRING>();
            String qcType= 'New';
            if(actionType=='Account'){
                for (SObject sObj : scope) {
                	Account acc = (Account) sObj; 
                    if(NewOnboardForDebook(acc)){
                        accIds.add(acc.Id);
                    }
                }
                oppType.add('New Business');
                oppType.add('Reactivation');
                qcType='New';
            }
            if(actionType=='Opportunity'){
                for (SObject sObj : scope) {
                    Opportunity opp = (Opportunity) sObj; 
                    if(ExistingOnboardForDebook(opp)){
                        //accIds.add(opp.AccountId);
                        oppIds.add(opp.Id);
                    }
                }
                oppType.add('Existing Business');
                qcType='Upsell';
            }
			
			if(accIds.size()>0 || oppIds.size()>0){
				MAP<Id,Quota_Credit__c> mapQuotaCredit = new MAP<Id,Quota_Credit__c>([SELECT Id,Name,OwnerId,Quota_Credit__c FROM Quota_Credit__c
                                                                                      WHERE Opportunity__c!=null AND Account__c!=null AND 
                                                                                      (Account__c=:accIds OR Opportunity__c=:oppIds) AND 
                                                                                      Opportunity__r.Type=:oppType AND 
                                                                                      Type__c=:qcType AND Quota_Credit__c>0 AND 
                                                                                      Debook_Action__c!='Onboard Debook From']);
				
				if(mapQuotaCredit.keySet().size()>0){
					debookQC(mapQuotaCredit);
				}
			
			}
		}catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_CreateDebookQuotaCredit', 'Exception is :'+e.getMessage()+'-'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_CreateDebookQuotaCredit.execute');

        }
    }
	
	public static Boolean NewOnboardForDebook(Account acc){
		Boolean isValid = false;
		Integer numberOfDays = acc.Current_Contract_Start_Date__c.daysBetween(date.today());
		if(numberOfDays>14 && numberOfDays<18 && !(acc.Onboard_Status__c=='Started' || acc.Onboard_Status__c=='In progress' || acc.Onboard_Status__c=='Implemented' || acc.Onboard_Status__c=='')){
			isValid=true;
		}else if(numberOfDays<=90 && acc.Onboard_Status__c=='Could not Onboard'){
			isValid=true;
		} else if(numberOfDays>90 && acc.Total_Past_Due__c>0){
			isValid=true;
		}
		
		return isValid;
	}
	
	public static Boolean ExistingOnboardForDebook(Opportunity opp){
		Boolean isValid = false;
		Integer numberOfDays = opp.Contract_Start_Date__c.daysBetween(date.today());
		if(numberOfDays<=90 && opp.Account.Onboard_Status__c=='Upsell - OB Failed'){
			isValid=true;
		} else if(numberOfDays>90 && opp.Account.Total_Past_Due__c>0){
			isValid=true;
		}
		return isValid;
	}

	

    public static void debookQC(MAP<Id,Quota_Credit__c> mapQuotaCredit){
		try{
			List<Quota_Credit__c> recordsToUpsert = new List<Quota_Credit__c>();
			String fieldSelect = '';                
			Schema.DescribeSObjectResult objectDescribe  = Quota_Credit__c.SObjectType.getDescribe();
			Map<String, Schema.SObjectField> fieldMap = objectDescribe.fields.getMap();
			for( String fieldName : fieldMap.keySet() ) {
				Schema.SObjectField field = fieldMap.get( fieldName );
				Schema.DescribeFieldResult fieldDescribe = field.getDescribe();
				fieldSelect += ','+fieldDescribe.getName();
			}
			fieldSelect = fieldSelect.substring(1, fieldSelect.length());
            String idsVal = '';
            for( Id ids : mapQuotaCredit.keySet()) {                
                idsVal += ',\''+ids+'\'';
            }
            idsVal = idsVal+')';
            idsVal = idsVal.substring(1, idsVal.length());
            idsVal = '('+idsVal;
			List<Quota_Credit__c> listQC = Database.query('SELECT '+fieldSelect+' FROM Quota_Credit__c WHERE Debook_Action__c!=\'Onboard Debook From\' AND Quota_Credit__c>0 AND Id in '+idsVal );
			if(listQC!=null && listQC.size()>0){
				for(Quota_Credit__c qcRec : listQC){
					Quota_Credit__c qcClone = new Quota_Credit__c();
					qcClone = qcRec.clone(true, true);            
					qcClone.Original_QC_Record__c = qcRec.Id;
					qcClone.Quota_Credit__c = -qcRec.Quota_Credit__c;
                    qcClone.Type__c = 'Downsell';
                    qcClone.Quota_Credit_Date__c = date.today();
					qcClone.Id = null;
                    qcClone.Debook_Action__c = 'Onboard Debook';
                    qcRec.Debook_Action__c = 'Onboard Debook From';
					recordsToUpsert.add(qcClone);
                    recordsToUpsert.add(qcRec);
				}
                upsert recordsToUpsert;
			}
        }catch(Exception e){
            batchProcessUtil.sendErrorNotificationEmail ('Batch_CreateDebookQuotaCredit', 'Exception is :'+e.getMessage()+'-'+e.getStackTraceString());
            Log.get().publish(e, 'Batch_CreateDebookQuotaCredit.debookQC');
          
        }
    }    

	global void finish(Database.BatchableContext BC) {
    
	}
}