public class ContentDistributionQueueable implements Queueable {

    public void execute(QueueableContext ctx) {
        generateMissingDistributions();
    }

    public static void generateMissingDistributions() {
        Set<Id> allCvIds = new Set<Id>();
        for (Image_Analysis__c ia : [
            SELECT ContentVersion_ID__c
            FROM Image_Analysis__c
            WHERE ContentVersion_ID__c != null
        ]) {
            String cvIdStr = String.valueOf(ia.ContentVersion_ID__c);
            if (cvIdStr.length() == 18) {
                try {
                    allCvIds.add((Id)cvIdStr);
                } catch (Exception e) {
                    System.debug('Skipping invalid CV ID: ' + cvIdStr);
                }
            }
        }

        if (allCvIds.isEmpty()) return;

        Set<Id> existingCvIds = new Set<Id>();
        for (ContentVersion cv : [
            SELECT Id FROM ContentVersion
            WHERE Id IN :allCvIds AND IsLatest = true
        ]) {
            existingCvIds.add(cv.Id);
        }

        if (existingCvIds.isEmpty()) return;

        Set<Id> hasCd = new Set<Id>();
        for (ContentDistribution cd : [
            SELECT ContentVersionId FROM ContentDistribution
            WHERE ContentVersionId IN :existingCvIds
        ]) {
            hasCd.add(cd.ContentVersionId);
        }

        List<ContentDistribution> toInsert = new List<ContentDistribution>();
        for (Id cvId : existingCvIds) {
            if (!hasCd.contains(cvId)) {
                toInsert.add(new ContentDistribution(
                    Name                          = 'CarePoint-' + cvId,
                    ContentVersionId              = cvId,
                    PreferencesAllowViewInBrowser = true,
                    PreferencesLinkLatestVersion  = false,
                    PreferencesNotifyOnVisit      = false,
                    PreferencesPasswordRequired   = false,
                    PreferencesExpires            = false
                ));
            }
        }

        if (!toInsert.isEmpty()) {
            Database.insert(toInsert, false);
            System.debug('CDs generated: ' + toInsert.size());
        }
    }
}