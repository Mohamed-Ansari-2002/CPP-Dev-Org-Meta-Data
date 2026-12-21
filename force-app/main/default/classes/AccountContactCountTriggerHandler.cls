public class AccountContactCountTriggerHandler {
    
    //On the Account record, display the total number of related Contacts in a custom field Contact_Count__c. 
    //Whenever a Contact is created, updated, deleted, or undeleted, the count should stay updated automatically
    public static void contactCount(List<Contact> newContactList, List<Contact> oldContactList, Boolean isDeleted){
        
        Set<Id> accountIds = new Set<Id>();
        
        if(isDeleted){
            for(Contact contactOldRecord : oldContactList){
                if(contactOldRecord.AccountId != null){
                    accountIds.add(contactOldRecord.AccountId);
                }
            }
        }else{
            for(Contact contactOldRecord : newContactList){
                if(contactOldRecord.AccountId != null){
                    accountIds.add(contactOldRecord.AccountId);
                }
            }
        }
        
        List<AggregateResult> contactCountResult = [SELECT AccountId, Count(Id) contact_count
                                                    FROM Contact
                                                    WHERE AccountId IN :accountIds
                                                    GROUP BY AccountId];
        
        Map<Id, Integer> accountIdContactCountMap = new Map<Id, Integer>();
        
        for(AggregateResult aggregateResult : contactCountResult){
            Id accountId = (Id) aggregateResult.get('AccountId');
            Integer contactCount = (Integer) aggregateResult.get('contact_count');
            
            accountIdContactCountMap.put(accountId, contactCount);
        }
        
        List<Account> accountRecordsToUpdate = new List<Account>();
        
        for(Id accountId : accountIdContactCountMap.keySet()){
            Account account = new Account();
            account.Id = accountId;
            account.Total_Contact_Count__c = accountIdContactCountMap.get(accountId);
            
            accountRecordsToUpdate.add(account);
        }
        
        try{
            update accountRecordsToUpdate;
            System.debug('Record Updated Successfully.');
        }catch(DmlException ex){
            System.debug('Exception Occured : ' + ex.getMessage());
        }
    }
}