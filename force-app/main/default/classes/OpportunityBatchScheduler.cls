public class OpportunityBatchScheduler implements Schedulable{

    //OpportunityBatchSchedulable
    public void execute(SchedulableContext context){
        OpportunityBatchSchedulable batchJob = new OpportunityBatchSchedulable();
        Database.executeBatch(batchJob, 2);
    }
}