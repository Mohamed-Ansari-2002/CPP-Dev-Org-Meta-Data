trigger ContentDocumentLinkTrigger on ContentDocumentLink (after insert) {
    List<Id> cdlIdsToProcess = new List<Id>();
    
    // Get the dynamic prefix for the Patient object (e.g., 'a01')
    String patientPrefix = Patient__c.SObjectType.getDescribe().getKeyPrefix();

    for (ContentDocumentLink cdl : Trigger.new) {
        // Check if this file is being linked to a Patient record
        if (cdl.LinkedEntityId != null && String.valueOf(cdl.LinkedEntityId).startsWith(patientPrefix)) {
            System.debug('ContentDocumentLink Id: ' + cdl.Id);
            cdlIdsToProcess.add(cdl.Id);
        }
    }

    if (!cdlIdsToProcess.isEmpty()) {
        ContentVersionCallout.analyzeImages(cdlIdsToProcess);
    }
}