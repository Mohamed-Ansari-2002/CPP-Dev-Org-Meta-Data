public class BatchableJobIdTracking implements Database.Batchable<sObject>{
    
    public Database.QueryLocator start(Database.BatchableContext context) {
        return Database.getQueryLocator('SELECT Id, Name FROM Account');
    }
    
    public void execute(Database.BatchableContext context, List<Account> accountRecords) {
        System.debug('Processing ' + accountRecords.size() + ' accounts');
    }
    
    public void finish(Database.BatchableContext context) {
        Id jobId = context.getJobId();
        AsyncApexJob job = [SELECT Id, Status, JobItemsProcessed, TotalJobItems, NumberOfErrors 
                            FROM AsyncApexJob WHERE Id = :jobId];
        System.debug('Batch Job Status: ' + job.Status);
        System.debug('Processed: ' + job.JobItemsProcessed + '/' + job.TotalJobItems);
        System.debug('Errors: ' + job.NumberOfErrors);
    }
}