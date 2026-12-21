/**
* @File Name : LeadController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : December 15, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 15, 2025 |   | Initial Version
**/

public class LeadController {
	@AuraEnabled(cacheable = true)
	public static List<Lead> getAllLeads(){
		return [SELECT Name, Company, Status, LeadSource, CreatedDate
				FROM Lead
				ORDER BY CreatedDate DESC];
	}
}