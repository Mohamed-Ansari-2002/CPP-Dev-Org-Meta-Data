trigger PatientTrigger on Patient__c (before delete) {

    if (Trigger.isBefore && Trigger.isDelete) {
        PatientTriggerHandler.backupDeletedPatients(Trigger.old);
    }
}