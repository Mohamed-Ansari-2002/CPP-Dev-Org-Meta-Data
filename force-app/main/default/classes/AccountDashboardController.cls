public with sharing class AccountDashboardController {

    @AuraEnabled(cacheable=true)
    public static List<Account> getAccounts(){
        return [SELECT Id, Name, AnnualRevenue, Rating, Industry FROM Account LIMIT 30];
    }
}