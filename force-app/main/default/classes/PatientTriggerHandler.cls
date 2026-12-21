public class PatientTriggerHandler {
    
    public static void backupDeletedPatients(List<Patient__c> deletedPatients) {
        List<Deleted_Profile__c> backupsToInsert = new List<Deleted_Profile__c>();

        for (Patient__c pat : deletedPatients) {
            Deleted_Profile__c backup = new Deleted_Profile__c();
            
            backup.Original_Patient_ID__c = pat.Name; 
            backup.First_Name__c          = pat.First_Name__c;
            backup.Last_Name__c           = pat.Last_Name__c;
            backup.Username__c            = pat.Username__c;
            backup.Email__c               = pat.Email__c;
            backup.Phone__c               = pat.Phone__c;
            backup.Gender__c              = pat.Gender__c;
            backup.Date_of_Birth__c       = pat.Date_of_Birth__c;
            backup.Age__c                 = pat.Age__c;
            backup.Blood_Group__c         = pat.Blood_Group__c;
            backup.Emergency_Contact__c   = pat.Emergency_Contact__c;
            backup.Address__c             = pat.Address__c;
            //backup.City__c                = pat.City__c;

            backupsToInsert.add(backup);
        }

        if (!backupsToInsert.isEmpty()) {
            insert backupsToInsert;
        }
    }
}