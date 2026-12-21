/**
* @File Name : OpportunityController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : December 8, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 8, 2025 |   | Initial Version
**/

public with sharing class OpportunityController {
	@AuraEnabled(cacheable = true)
	public static List<Opportunity> getAllOpportunities(){
		return [SELECT Name, StageName, CloseDate, Amount
				FROM Opportunity
				WITH SECURITY_ENFORCED];
	}

	@AuraEnabled(cacheable = true)
	public static List<Opportunity> getTopTenOpportunities(){
		return [SELECT Name, StageName, CloseDate, Amount
				FROM Opportunity
				ORDER By Amount DESC NULLS LAST
				LIMIT 10];
	}

	@AuraEnabled(cacheable = true)
	public static List<Opportunity> getWonOpportunities(){
		return [SELECT Name, StageName, CloseDate, Amount
				FROM Opportunity
				WHERE StageName = 'Closed Won'
				WITH SECURITY_ENFORCED];
	}

	@AuraEnabled(cacheable = true)
	public static List<Opportunity> getLostOpportunities(){
		return [SELECT Name, StageName, CloseDate, Amount
				FROM Opportunity
				WHERE StageName = 'Closed Lost'
				WITH SECURITY_ENFORCED];
	}
}