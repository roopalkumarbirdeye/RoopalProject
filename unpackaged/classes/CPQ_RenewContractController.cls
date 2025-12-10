/**
* @File Name : CPQ_RenewContractController.cls
* @Description :
* @Author : Suresh Naralasetti
* @Last Modified By :
* @Last Modified On : February 24, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | February 24, 2025 | Suresh Naralasetti  | Initial Version
**/

public class CPQ_RenewContractController {

	@AuraEnabled
	public static String startRenewal(Id contractId) {
		String renewStatus = null;
		try {
			if(contractId != null){
				//Id accId = [SELECT ID,AccountId FROM Contract WHERE Id =:contractId LIMIT 1].AccountId;
				Contract con = [SELECT ID,AccountId,SBQQ__RenewalForecast__c,SBQQ__RenewalQuoted__c,SBQQ__RenewalOpportunity__c FROM Contract WHERE Id =:contractId LIMIT 1];
				List<Opportunity> renewalOppListAtContract = [SELECT ID FROM Opportunity WHERE SBQQ__RenewedContract__c =:contractId AND Type ='Renewal' AND StageName != 'Closed Lost' AND StageName != 'Dead'];
				List<Opportunity> renewalOppListAtAccount = [SELECT ID FROM Opportunity WHERE  AccountId =:con.AccountId AND Type ='Renewal' AND StageName != 'Closed Lost' AND StageName != 'Dead' AND StageName != 'Closed Won'];
				if(renewalOppListAtContract .size() > 0 || renewalOppListAtAccount.size() >0){
					renewStatus = 'Completed';
				}else if(con.SBQQ__RenewalForecast__c == true || con.SBQQ__RenewalQuoted__c == true || con.SBQQ__RenewalOpportunity__c != null){
					Contract renewContract = new Contract();
					renewContract.Id = contractId;
					renewContract.SBQQ__RenewalForecast__c = false;
					renewContract.SBQQ__RenewalQuoted__c = false;
					renewContract.SBQQ__RenewalOpportunity__c = null;
					renewContract.Renewal_Delink__c = true;
					update renewContract;
					renewStatus = 'Renewal Delink';
				}else{
					Contract renewContract = new Contract();
					renewContract.Id = contractId; renewContract.SBQQ__RenewalForecast__c = true; renewContract.SBQQ__RenewalQuoted__c = true; renewContract.Renewal_Delink__c = false;
					update renewContract;
					renewStatus = 'In Progress';
				}
			}
		}catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'CPQ_RenewContractController > startRenewal: An error ocurred when trying to start the Renewal process.');
            system.debug('exc'+e.getMessage());
            throw new AuraHandledException(e.getMessage());
        }
	return renewStatus;

	}

	/*@AuraEnabled
	public static String getRenewalContractInfo(Id contractId) {
		try {
            Contract renewalcontract = [SELECT Id,SBQQ__RenewalForecast__c,SBQQ__RenewalQuoted__c,SBQQ__RenewalOpportunity__c, SBQQ__RenewalOpportunity__r.StageName FROM Contract WHERE Id = :contractId];
            return renewalcontract.SBQQ__RenewalOpportunity__c;
        } catch (Exception e) {
            System.debug(LoggingLevel.ERROR, 'CPQ_RenewContractController > getRenewalContractInfol: An error ocurred when trying to get the Renewal Quote.');
            System.debug(LoggingLevel.ERROR, 'CPQ_RenewContractController > getRenewalContractInfo: Error message: ' + e.getMessage());
            System.debug(LoggingLevel.ERROR, 'CPQ_RenewContractController > getRenewalContractInfo: Error stack trace: ' + e.getStackTraceString());
            throw new AuraHandledException(e.getMessage());
        }
	}*/
}