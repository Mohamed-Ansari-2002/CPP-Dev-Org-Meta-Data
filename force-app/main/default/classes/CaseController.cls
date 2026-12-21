/**
* @File Name : CaseController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : December 14, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 14, 2025 |   | Initial Version
**/

public class CaseController {

	@AuraEnabled(cacheable = true)
	public static List<Case> getAllCases(){
		return [SELECT CaseNumber, Status, Priority
				FROM Case];
	}

	@AuraEnabled(cacheable = true)
	public static List<Case> getNewCases(){
		return [SELECT CaseNumber, Status, Priority
				FROM Case
				WHERE Status = 'New'];
	}

	@AuraEnabled(cacheable = true)
	public static List<Case> getClosedCases(){
		return [SELECT CaseNumber, Status, Priority
				FROM Case
				WHERE Status = 'Closed'];
	}

	@AuraEnabled(cacheable = true)
	public static List<Case> getCasesByAccountId(String accountId){
		return [SELECT CaseNumber, Status, Priority 
				FROM Case WHERE AccountId = :accountId 
				WITH SECURITY_ENFORCED];
	}
}