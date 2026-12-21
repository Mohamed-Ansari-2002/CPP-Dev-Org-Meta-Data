public class AccountCasePriorityTriggerHandler {

    //On Account, store the number of High Priority Cases in a field High_Priority_Case_Count__c.
    public static void countCasePriorityHigh(List<Case> newCaseList, List<Case> oldCaseList, Boolean isDeleted){
        
        Set<Id> accountIds = new Set<Id>();
        
        if(isDeleted){
            for(Case oldCaseRecord : oldCaseList){
                if(oldCaseRecord.AccountId != null){
                    accountIds.add(oldCaseRecord.AccountId);
                }
            }
        }else{
            for(Case newCaseRecord : newCaseList){
                if(newCaseRecord.AccountId != null){
                    accountIds.add(newCaseRecord.AccountId);
                }
            }
        }
        
        List<AggregateResult> totalCountOfHighPriorityCases = [SELECT AccountId, Count(Id) case_count
                                                               FROM Case
                                                               WHERE Priority = 'High' AND Status != 'Closed' AND AccountId IN :accountIds
                                                               GROUP BY AccountId];
        
        Map<Id, Integer> accountIdCaseCountMap = new Map<Id, Integer>();
        
        for(AggregateResult aggregateResult : totalCountOfHighPriorityCases){
            accountIdCaseCountMap.put(
                (Id) aggregateResult.get('AccountId'),
                (Integer) aggregateResult.get('case_count')
            );
        }
        
        System.debug(accountIdCaseCountMap);//Debug
        
        List<Account> accountListToUpdate = new List<Account>();
        
        for(Id accountId : accountIdCaseCountMap.keySet()){
            Account account = new Account();
            account.Id = accountId;
            account.High_Priority_Case_Count__c = accountIdCaseCountMap.containsKey(accountId) ? accountIdCaseCountMap.get(accountId) : 0;
            //For Delete not working...........
            accountListToUpdate.add(account);
        }
        
        try{
            update accountListToUpdate;
            System.debug('Record Updated!!!');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
}