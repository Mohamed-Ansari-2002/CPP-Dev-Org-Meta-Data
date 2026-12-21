/**
* @File Name : CaseStudyController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : December 11, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 11, 2025 |   | Initial Version
**/

public with sharing class CaseStudyController {
	@AuraEnabled(cacheable = true)
	public static List<Account> getAccounts(){
		return [SELECT Name
				FROM Account
				WITH SECURITY_ENFORCED];
	}

	@AuraEnabled(cacheable = true)
	public static List<Contact> getContacts(String accId){
		String query;

		if(accId == ''){
			query = 'SELECT FirstName, LastName, Email, Phone FROM Contact WITH SECURITY_ENFORCED';
		}else{
			query = 'SELECT FirstName, LastName, Email, Phone FROM Contact WHERE AccountId = :accId WITH SECURITY_ENFORCED';
		}

		return Database.query(query);
	}
}