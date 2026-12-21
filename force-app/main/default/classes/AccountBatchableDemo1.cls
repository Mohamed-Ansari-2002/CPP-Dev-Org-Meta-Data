public class AccountBatchableDemo1 implements Database.Batchable<sObject>, Database.Stateful{

    Integer counter = 0;
    
    public Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator('SELECT Id FROM Account WHERE Name LIKE \'Account%\'');
    }
    
    public void execute(Database.BatchableContext bc, List<Account> accList){
        for(Account acc : accList){
            acc.Type = 'Prospect';
            counter++;
        }
        try{
            update accList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('Number of records processed : ' + counter);
        
        OpportunityBatchableDemo1 demo1 = new OpportunityBatchableDemo1();
        Database.executeBatch(demo1);
        System.enqueueJob(new AccountQueueableDemo1());
    }
}