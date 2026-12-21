public class ScheduleJob {
    
    public static void scheduleJob(){
        //CRON expression
        String cronExp = '0 30 9 * * ?';
        
        //AccountScheduler:
        //System.schedule('Account Update Job', cronExp, new AccountScheduler());
        
        //OpportunityBatchScheduler
        //System.schedule('Opportunity Batch Job', cronExp, new OpportunityBatchScheduler());
        
        //BatchableAccountInsertSchedule
        System.schedule('Batchable Account Insert Schedule', cronExp, new BatchableAccountInsertSchedule());
    }
}