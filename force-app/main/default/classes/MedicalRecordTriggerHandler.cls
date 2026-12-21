public class MedicalRecordTriggerHandler {

    public static void handleAfterInsert(List<Medical_Record__c> newRecords) {

        List<String> qualifyingIds = new List<String>();

        for (Medical_Record__c mr : newRecords) {

            if (mr.Patient__c == null) {
                System.debug('[FHIR Trigger] Skipping ' + mr.Id + ' — Patient__c is null');
                continue;
            }
            if (mr.Dermatologist__c == null) {
                System.debug('[FHIR Trigger] Skipping ' + mr.Id + ' — Dermatologist__c is null');
                continue;
            }
            if (mr.Prescription__c == null) {
                System.debug('[FHIR Trigger] Skipping ' + mr.Id + ' — Prescription__c is null');
                continue;
            }

            qualifyingIds.add(mr.Id);
            System.debug('[FHIR Trigger] Qualifying record: ' + mr.Id);
        }

        for (String recordId : qualifyingIds) {
            CarePointFHIRService.pushToFHIRAsync(recordId);
        }

        System.debug('[FHIR Trigger] Total qualifying records: ' + qualifyingIds.size());
    }
}