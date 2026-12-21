public class AppointmentTriggerHandler_For_MR_Records {

      /*if(Trigger.isAfter && Trigger.isInsert){ 
        AppointmentTriggerHandler_For_MR_Records.afterInsert(Trigger.new); knjn
    } if(Trigger.isAfter && Trigger.isUpdate){ 
        AppointmentTriggerHandler_For_MR_Records.afterUpdate(Trigger.new, Trigger.oldMap ); 
    }*/ 
/*public static void createMedicalRecords(List<Appointment__c> newList,Map<Id, Appointment__c> oldMap) {

        List<Medical_Record__c> mrList = new List<Medical_Record__c>();
        Set<Id> appointmentIds = new Set<Id>();

        for (Appointment__c app : newList) {

            Boolean shouldCreate = false;

            if (oldMap == null) {

                if (app.Appointment_Status__c == 'Scheduled' ||
                    app.Appointment_Status__c == 'Confirmed') {

                    shouldCreate = true;
                }

            } else {

                Appointment__c oldRec = oldMap.get(app.Id);

                if ((app.Appointment_Status__c == 'Scheduled' ||
                     app.Appointment_Status__c == 'Confirmed') &&
                     oldRec.Appointment_Status__c != app.Appointment_Status__c) {

                    shouldCreate = true;
                }
            }

            if (shouldCreate) {
                appointmentIds.add(app.Id);
            }
        }

        if (appointmentIds.isEmpty()) {
            return;
        }

        Map<Id, Medical_Record__c> existingMap =new Map<Id, Medical_Record__c>();

        for (Medical_Record__c mr : [
            SELECT Id, Appointments__c
            FROM Medical_Record__c
            WHERE Appointments__c IN :appointmentIds
        ]) {
            existingMap.put(mr.Appointments__c, mr);
        }

        for (Appointment__c app : newList) {

            if (appointmentIds.contains(app.Id) &&
                !existingMap.containsKey(app.Id)) {

                Medical_Record__c mr = new Medical_Record__c();

                mr.Appointments__c    = app.Id;
                mr.Patients__c        = app.Patient__c;
                mr.Dermatologist__c   = app.Dermatologist__c;
                mr.Status__c          = 'New';
                mr.Appointment_Date__c = app.Appointment_Date__c;

                mrList.add(mr);
            }
        }

        if (!mrList.isEmpty()) {
            insert mrList;
        }
    }*/
}