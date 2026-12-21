public without sharing class ExpCloudCareProviderController {

    @AuraEnabled(cacheable=true)
    public static User getLoggedInUser() {
        return [
            SELECT Id, Name, Username, Email__c, Phone__c
            FROM User
            WHERE Id = :UserInfo.getUserId()
            LIMIT 1
        ];
    }

    @AuraEnabled(cacheable=true)
    public static Dermatologist__c getDermatologistStatus(Id dermatologistId) {
        try {
            if (dermatologistId == null) {
            throw new AuraHandledException('A dermatologistId is required.');
        }
            return [
                SELECT Id, Name, Availability_Status__c
                FROM Dermatologist__c
                WHERE Id = :dermatologistId
                LIMIT 1
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getAppointments() {
        try {
            Id loggedInUserId = UserInfo.getUserId();

            List<Dermatologist__c> docs = [
                SELECT Id
                FROM Dermatologist__c
                WHERE User__c = :loggedInUserId
                LIMIT 1
            ];

            if (docs.isEmpty()) {
                return new List<Appointment__c>();
            }

            Id doctorId = docs[0].Id;

            return [
                SELECT Id, Name, Appointment_Date__c, Appointment_Status__c, Patient__c, Patient__r.Name, Dermatologist__c, Dermatologist__r.Availability_Status__c
                FROM Appointment__c
                WHERE Dermatologist__c = :doctorId
                AND Appointment_Status__c ='Patient Visited'
                ORDER BY Appointment_Date__c ASC
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getCompletedAppointments() {
        try {
            Id loggedInUserId = UserInfo.getUserId();

            List<Dermatologist__c> docs = [
                SELECT Id
                FROM Dermatologist__c
                WHERE User__c = :loggedInUserId
                LIMIT 1
            ];

            if (docs.isEmpty()) {
                return new List<Appointment__c>();
            }

            Id doctorId = docs[0].Id;

            return [
                SELECT Id, Name, Appointment_Date__c, Appointment_Time__c, Appointment_Status__c, Patient__c, Patient__r.Name
                FROM Appointment__c
                WHERE Dermatologist__c = :doctorId
                AND Appointment_Status__c = 'Doctor Diagnosis Completed'
                ORDER BY Appointment_Date__c DESC
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Id savePrescription(Id patientId, Id appointmentId, String medicineRows) {
        try {
            List<Object> medicineList = (List<Object>) JSON.deserializeUntyped(medicineRows);
            
            Appointment__c app = [SELECT Id, Dermatologist__c FROM Appointment__c WHERE Id = :appointmentId LIMIT 1];
            
            Prescription__c pre = new Prescription__c();
            pre.Patient__c = patientId;
            pre.Related_Appointment__c = appointmentId;
            pre.Prescribing_Doctor__c = app.Dermatologist__c;
            pre.Prescription_Date_and_Time__c = System.now();
            insert pre;
            
            List<Medication__c> medicationList = new List<Medication__c>();
            
            for (Object obj : medicineList) {
                Map<String, Object> med = (Map<String, Object>) obj;
                
                Medication__c medication = new Medication__c();
                medication.Prescription__c = pre.Id;
                medication.Medicine__c = (String) med.get('medicineName');            
                medication.Dosage__c = (String) med.get('dosage');
                medication.Food_Timing__c = (String) med.get('foodTiming');
                medication.Frequency__c = (String) med.get('frequencyTiming');
                medication.Duration__c = (String) med.get('duration');
                medication.Patient_Instructions__c = (String) med.get('notes');
                medication.Route__c = (String) med.get('route');
                medicationList.add(medication);
            }
            
            if (!medicationList.isEmpty()) {
                insert medicationList;
            }

            return pre.Id;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static void completeAppointment(Id appointmentId) {
        try {
            Appointment__c app = new Appointment__c();
            app.Id = appointmentId;
            app.Appointment_Status__c ='Doctor Diagnosis Completed';
            update app;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static Id createMedicalRecord(Id patientId, Id appointmentId, Id prescriptionId, String diagnosisText, String treatmentText) {
        try {
            Patient__c patientRec = [
                SELECT Id, Emergency_Contact__c
                FROM Patient__c
                WHERE Id = :patientId
                LIMIT 1
            ];

            Appointment__c app = [
                SELECT Id, Appointment_Date__c, Dermatologist__c
                FROM Appointment__c
                WHERE Id = :appointmentId
                LIMIT 1
            ];

            List<Image_Analysis__c> imageList = [
                SELECT Id
                FROM Image_Analysis__c
                WHERE Patient__c = :patientId
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
            
            if (imageList.isEmpty()) {
                throw new AuraHandledException('No Image Analysis record found for this patient.');
            }
            
            Image_Analysis__c imageAnalysis = imageList[0];

            Medical_Record__c medical = new Medical_Record__c(
                Patient__c = patientId,
                Appointment__c = appointmentId,
                Prescription__c = prescriptionId,
                Dermatologist__c = app.Dermatologist__c,
                Visit_Date__c = System.now(),
                Doctor_Diagnosis_Summary__c = diagnosisText,
                Treatment__c = treatmentText,
                Emergency_Contact__c = patientRec.Emergency_Contact__c,
                Appointment_Date__c = app.Appointment_Date__c,
                Image_Analysis__c = imageAnalysis.Id
            );
            insert medical;
            
            Image_Analysis__c imageRecord = [
                SELECT Id, Patient_Workflow_Stage__c, Patient_Workflow_Progress__c
                FROM Image_Analysis__c
                WHERE Id = :imageAnalysis.Id
                LIMIT 1
            ];
            
            imageRecord.Patient_Workflow_Stage__c = 'Doctor Diagnosis Completed';
            imageRecord.Patient_Workflow_Progress__c = 100;
            update imageRecord;
                
            return medical.Id;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static Image_Analysis__c getPatientInfoView(Id patientId) {
        try {
            return [
                SELECT Id, Name, Condition__c, Risk_Level__c, Solution__c, Causes__c, ContentVersion_ID__c, Patient__c, Patient__r.Name, Patient__r.First_Name__c, Patient__r.Last_Name__c, Patient__r.Age__c, Patient__r.Gender__c, Patient__r.Blood_Group__c, Patient__r.Phone__c, Patient__r.Email__c, Patient__r.Emergency_Contact__c
                FROM Image_Analysis__c
                WHERE Patient__c = :patientId
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static void updateAvailability(Id dermatologistId, String statusValue) {
        try {
            Dermatologist__c d = new Dermatologist__c();
            d.Id = dermatologistId;
            d.Availability_Status__c = statusValue;
            update d;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static MedicalRecordWrapper getMedicalRecord(Id patientId) {
        try {
            List<Medical_Record__c> medicalList = [
                SELECT Id, Name, Status__c, Doctor_Diagnosis_Summary__c, Treatment__c, Emergency_Contact__c, Appointment_Date__c, Visit_Date__c, Patient__c, Patient__r.Name, Patient__r.First_Name__c, Patient__r.Last_Name__c, Appointment__c, Appointment__r.Name, Prescription__c, Prescription__r.Name, Dermatologist__c, Dermatologist__r.Name, Image_Analysis__c, Image_Analysis__r.Name, Uploaded_Image_Id__c
                FROM Medical_Record__c
                WHERE Patient__c = :patientId
                ORDER BY CreatedDate DESC
                LIMIT 1
            ];

            if (medicalList.isEmpty()) {
                throw new AuraHandledException('No Medical Record found for this patient.');
            }

            Medical_Record__c medicalRecord = medicalList[0];
            Image_Analysis__c aiAnalysis;

            if (medicalRecord.Image_Analysis__c != null) {
                List<Image_Analysis__c> aiList = [
                    SELECT Id, Name, Condition__c, Risk_Level__c, Solution__c, Causes__c, ContentVersion_ID__c, Patient__c, Patient__r.Name, CreatedDate
                    FROM Image_Analysis__c
                    WHERE Id = :medicalRecord.Image_Analysis__c
                    LIMIT 1
                ];

                if (!aiList.isEmpty()) {
                    aiAnalysis = aiList[0];
                }
            }

            List<Medication__c> medicationList = [
                SELECT Id, Medicine__c, Medicine__r.Name, Dosage__c, Food_Timing__c, Frequency__c, Duration__c, Route__c, Patient_Instructions__c, Prescription__c
                FROM Medication__c
                WHERE Prescription__c = :medicalRecord.Prescription__c
                ORDER BY CreatedDate DESC
            ];

            MedicalRecordWrapper wrapper = new MedicalRecordWrapper();
            wrapper.medicalRecord = medicalRecord;
            wrapper.aiAnalysis = aiAnalysis;
            wrapper.medicationList = medicationList;

            return wrapper;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static List<Product2> getMedicines() {
        try {
            return [
                SELECT Id, Name
                FROM Product2
                WHERE IsActive = true
                ORDER BY Name
            ];
        } catch(Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    public class MedicalRecordWrapper {
        @AuraEnabled
        public Medical_Record__c medicalRecord;
        
        @AuraEnabled
        public Image_Analysis__c aiAnalysis;
        
        @AuraEnabled
        public List<Medication__c> medicationList;
    }
}