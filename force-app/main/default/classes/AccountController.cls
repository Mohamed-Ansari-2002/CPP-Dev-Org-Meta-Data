/**
* @File Name : AccountController.cls
* @Description :
* @Author :
* @Last Modified By :
* @Last Modified On : December 9, 2025
* @Modification Log :
*==============================================================================
* Ver | Date | Author | Modification
*==============================================================================
* 1.0 | December 9, 2025 |   | Initial Version
**/

public class AccountController {
	@AuraEnabled(cacheable = true)
	public static List<Account> getAccounts(){
		return [SELECT Name, Type, AnnualRevenue, Rating
				FROM Account];
	}

	@AuraEnabled
	public static void deleteAccount(String sid){
		Account account = new Account(Id = sid);

		try{
			delete account;
		}catch(DmlException ex){
			throw new AuraHandledException(ex.getMessage());
		}
	}
}