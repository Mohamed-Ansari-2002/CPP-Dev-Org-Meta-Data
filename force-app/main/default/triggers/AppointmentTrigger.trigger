trigger AppointmentTrigger on Appointment__c (
    after insert,
    after update
) {

 //Appointment once Scheduled by Receptionist ,it will Trigger it and will send Email to Patient
    if (Trigger.isAfter && Trigger.isInsert) {

        AppointmentTriggerHandler.sendScheduledEmails(
            Trigger.new,
            new Map<Id, Appointment__c>()
        );
    }

    if (Trigger.isAfter && Trigger.isUpdate) {

        AppointmentTriggerHandler.sendScheduledEmails(
            Trigger.new,
            Trigger.oldMap
        );
    }
}