public class OpportunityClosedWonCountTriggerHandler {
    
    //Trigger - When the opportunity is closed won count overall Closed Won and store it in an parent related account.
    public static void countOfClosedWonPerAccount(List<Opportunity> newOpportunityList, Map<Id, Opportunity> oldMap){
        
        Set<Id> accountIds = new Set<Id>();
        
        for(Opportunity opportunityRecord : newOpportunityList){
            Opportunity existingRecord = oldMap.get(opportunityRecord.Id);
            if(opportunityRecord.StageName == 'Closed Won' && existingRecord.StageName != 'Closed Won'){
                accountIds.add(opportunityRecord.AccountId);
            }
        }
        
        if(accountIds.isEmpty()){
            return;
        }
        
        //Aggregate query to get count of Closed Won Opps per Account
        List<AggregateResult> allClosedWonRecords = [SELECT AccountId, Count(Id) total_Count
                                                     FROM Opportunity
                                                     WHERE StageName = 'Closed Won' AND AccountId IN :accountIds
                                                     GROUP BY AccountId];
         
        Map<Id, Integer> closedWonCountMap = new Map<Id, Integer>();
        
        for(AggregateResult aggregateResult : allClosedWonRecords){
            closedWonCountMap.put((Id)aggregateResult.get('AccountId'), (Integer)aggregateResult.get('total_Count'));
        }
        
        //Update accounts with the Closed Won count
        List<Account> accountListToUpdate = new List<Account>();
        
        for(Id accountId : closedWonCountMap.keySet()){
            Account account = new Account();
            account.Id = accountId;
            account.Closed_Won_Count__c = closedWonCountMap.get(accountId);
            accountListToUpdate.add(account);
        }
        
        try{
            update accountListToUpdate;
        }catch(DmlException ex){
            System.debug('Exception Occured : ' + ex.getMessage());
        }
        
    }
}