public class ContentVersionCleanupScheduler implements Schedulable {

    public static final String JOB_NAME = 'ContentVersion Daily Cleanup';

    // Cron: every day at 12:00 AM (midnight)
    public static final String CRON_MIDNIGHT = '0 0 0 * * ?';

    public void execute(SchedulableContext sc) {
        System.debug(LoggingLevel.INFO,
            '[ContentVersionCleanupScheduler] Job triggered at: ' + DateTime.now());
        ContentVersionCleanupHandler.execute();
    }

    public static String scheduleDaily() {
        unschedule();

        String jobId = System.schedule(
            JOB_NAME,
            CRON_MIDNIGHT,
            new ContentVersionCleanupScheduler()
        );

        System.debug(LoggingLevel.INFO,
            '[ContentVersionCleanupScheduler] Scheduled successfully. Job ID: ' + jobId);

        return jobId;
    }

    public static void unschedule() {
        List<CronTrigger> existingJobs = [
            SELECT Id, CronJobDetail.Name
            FROM CronTrigger
            WHERE CronJobDetail.Name = :JOB_NAME
            LIMIT 1
        ];
        if (!existingJobs.isEmpty()) {
            System.abortJob(existingJobs[0].Id);
            System.debug(LoggingLevel.INFO,
                '[ContentVersionCleanupScheduler] Existing job aborted: ' + existingJobs[0].Id);
        }
    }

    public static Boolean isScheduled() {
        return ![
            SELECT Id FROM CronTrigger
            WHERE CronJobDetail.Name = :JOB_NAME
        ].isEmpty();
    }
}