trigger MedicalRecordTrigger on Medical_Record__c (after insert, after update) {
    
    if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)){
        MedicalRecordTriggerHandler.handleAfterInsert(Trigger.new);
    }
}