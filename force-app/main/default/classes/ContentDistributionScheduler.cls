public class ContentDistributionScheduler implements Schedulable {
    public void execute(SchedulableContext sc) {
        System.enqueueJob(new ContentDistributionQueueable());
    }
}