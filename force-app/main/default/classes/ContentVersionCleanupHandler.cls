public with sharing class ContentVersionCleanupHandler {

    private static final Integer DAYS_OLD = 10;
    public static void execute() {

        DateTime cutoffDate = DateTime.now().addDays(-DAYS_OLD);

        // Query latest ContentVersions older than 10 days
        // IsLatest = true ensures one CV per ContentDocument
        List<ContentVersion> oldVersions = [
            SELECT Id, ContentDocumentId, Title, CreatedDate
            FROM ContentVersion
            WHERE CreatedDate < :cutoffDate
            AND IsLatest = true
            WITH SYSTEM_MODE
            LIMIT 200
        ];

        if (oldVersions.isEmpty()) {
            System.debug(LoggingLevel.INFO,
                '[ContentVersionCleanup] No old ContentVersion records found. Cutoff: ' + cutoffDate);
            return;
        }

        // Collect unique ContentDocument IDs
        Set<Id> contentDocIds = new Set<Id>();
        for (ContentVersion cv : oldVersions) {
            contentDocIds.add(cv.ContentDocumentId);
        }

        System.debug(LoggingLevel.INFO,
            '[ContentVersionCleanup] Found ' + contentDocIds.size() +
            ' ContentDocument(s) to delete. Cutoff: ' + cutoffDate);

        List<ContentDocument> docsToDelete = new List<ContentDocument>();
        for (Id docId : contentDocIds) {
            docsToDelete.add(new ContentDocument(Id = docId));
        }

        // Delete ContentDocuments — cascades to ContentVersion + physical file
        try {
            delete docsToDelete;
            System.debug(LoggingLevel.INFO,
                '[ContentVersionCleanup] Successfully deleted ' +
                docsToDelete.size() + ' ContentDocument(s).');
        } catch (DmlException e) {
            System.debug(LoggingLevel.ERROR,
                '[ContentVersionCleanup] DML Error: ' + e.getMessage());
            throw e;
        }
    }
}