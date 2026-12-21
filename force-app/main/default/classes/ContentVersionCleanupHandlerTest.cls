@isTest
private class ContentVersionCleanupHandlerTest {

    private static ContentVersion createContentVersion(String title, Date createdOn) {
        ContentVersion cv = new ContentVersion(
            Title           = title,
            PathOnClient    = title + '.txt',
            VersionData     = Blob.valueOf('Test file content for ' + title),
            IsMajorVersion  = true
        );
        insert cv;

        Test.setCreatedDate(cv.Id, DateTime.newInstance(
            createdOn.year(), createdOn.month(), createdOn.day(), 0, 0, 0
        ));

        return cv;
    }

    @isTest
    static void testOldFilesAreDeleted() {

        Date oldDate = Date.today().addDays(-15);
        ContentVersion cv1 = createContentVersion('OldFile1', oldDate);
        ContentVersion cv2 = createContentVersion('OldFile2', oldDate);
        ContentVersion cv3 = createContentVersion('OldFile3', oldDate);

        List<ContentVersion> inserted = [
            SELECT ContentDocumentId FROM ContentVersion
            WHERE Id IN (:cv1.Id, :cv2.Id, :cv3.Id)
        ];
        Set<Id> docIds = new Set<Id>();
        for (ContentVersion cv : inserted) {
            docIds.add(cv.ContentDocumentId);
        }

        Test.startTest();
        ContentVersionCleanupHandler.execute();
        Test.stopTest();

        List<ContentDocument> remaining = [
            SELECT Id FROM ContentDocument WHERE Id IN :docIds
        ];
        System.assertEquals(0, remaining.size(),
            'All old ContentDocuments should have been deleted');
    }

    @isTest
    static void testNewFilesArePreserved() {

        ContentVersion cv = new ContentVersion(
            Title        = 'NewFile',
            PathOnClient = 'NewFile.txt',
            VersionData  = Blob.valueOf('Fresh content'),
            IsMajorVersion = true
        );
        insert cv;

        ContentVersion inserted = [
            SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id
        ];

        Test.startTest();
        ContentVersionCleanupHandler.execute();
        Test.stopTest();

        List<ContentDocument> remaining = [
            SELECT Id FROM ContentDocument
            WHERE Id = :inserted.ContentDocumentId
        ];
        System.assertEquals(1, remaining.size(),
            'New ContentDocument should NOT have been deleted');
    }

    @isTest
    static void testEmptyRunNoError() {
        Test.startTest();
        try {
            ContentVersionCleanupHandler.execute();
            System.assert(true, 'Handler ran without exception on empty org');
        } catch (Exception e) {
            System.assert(false, 'Handler threw an exception on empty run: ' + e.getMessage());
        }
        Test.stopTest();
    }

    @isTest
    static void testSchedulerRegistersAndFires() {

        Date oldDate = Date.today().addDays(-11);
        createContentVersion('ScheduledOldFile', oldDate);

        Test.startTest();
        String jobId = ContentVersionCleanupScheduler.scheduleDaily();
        Test.stopTest();

        List<CronTrigger> jobs = [
            SELECT Id, CronJobDetail.Name, State
            FROM CronTrigger
            WHERE CronJobDetail.Name = :ContentVersionCleanupScheduler.JOB_NAME
        ];
        System.assertEquals(1, jobs.size(), 'Exactly one scheduled job should exist');
        System.assertNotEquals(null, jobId, 'Job ID should be returned');
    }

    @isTest
    static void testUnschedule() {
        Test.startTest();
        ContentVersionCleanupScheduler.scheduleDaily();
        ContentVersionCleanupScheduler.unschedule();
        Test.stopTest();

        List<CronTrigger> jobs = [
            SELECT Id FROM CronTrigger
            WHERE CronJobDetail.Name = :ContentVersionCleanupScheduler.JOB_NAME
        ];
        System.assertEquals(0, jobs.size(), 'Job should have been unscheduled');
    }

    @isTest
    static void testIsScheduled() {
        Test.startTest();
        System.assertEquals(false, ContentVersionCleanupScheduler.isScheduled(),
            'Should not be scheduled initially');
        ContentVersionCleanupScheduler.scheduleDaily();
        System.assertEquals(true, ContentVersionCleanupScheduler.isScheduled(),
            'Should be scheduled after scheduleDaily()');
        Test.stopTest();
    }

    @isTest
    static void testNoDuplicateJobs() {
        Test.startTest();
        ContentVersionCleanupScheduler.scheduleDaily();
        ContentVersionCleanupScheduler.scheduleDaily();
        Test.stopTest();

        List<CronTrigger> jobs = [
            SELECT Id FROM CronTrigger
            WHERE CronJobDetail.Name = :ContentVersionCleanupScheduler.JOB_NAME
        ];
        System.assertEquals(1, jobs.size(),
            'scheduleDaily() called twice should still result in exactly one job');
    }
}