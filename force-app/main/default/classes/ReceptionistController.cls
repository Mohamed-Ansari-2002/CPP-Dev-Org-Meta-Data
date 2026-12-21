public class ReceptionistController {

    // AUTO UPDATE AVAILABILITY STATUS BASED ON SHIFT TIME
    @AuraEnabled
    public static void updateDoctorAvailabilityStatus() {
    
        try {
            // INDIA TIMEZONE (IST)  
            DateTime istNow = System.now();
         	Time currentTime = Time.newInstance(istNow.hour(),istNow.minute(),istNow.second(),0);
            //  ALL DOCTORS  
            List<Dermatologist__c> doctors = [
                SELECT
                    Id,
                    Availability_Status__c,
                    Shift_Start_Time__c,
                    Shift_End_Time__c
                FROM Dermatologist__c
            ];
    
            List<Dermatologist__c>doctorsToUpdate = new List<Dermatologist__c>();
            for (Dermatologist__c doc : doctors) {
                if (doc.Shift_Start_Time__c == null ||doc.Shift_End_Time__c == null) {
                    continue;
                }
                String newStatus = '';
                //  CONVERT TO MINUTES  
                Integer currentMinutes =currentTime.hour() * 60 + currentTime.minute();
                Integer startMinutes =doc.Shift_Start_Time__c.hour() * 60 + doc.Shift_Start_Time__c.minute();
                Integer endMinutes =doc.Shift_End_Time__c.hour() * 60 + doc.Shift_End_Time__c.minute();
    
    
                //NORMAL SHIFT  
    
                if (startMinutes < endMinutes) {
    
                    if (currentMinutes < startMinutes){
    
                        newStatus = 'Off Duty';
                    }
                    else if (currentMinutes >= startMinutes && currentMinutes <= endMinutes) {
    
                        newStatus = 'On Duty';
                    }
                    else {
                        newStatus ='Shift Completed';
                    }
                }
                //OVERNIGHT SHIFT  
    
                else {
    
                    if (currentMinutes >= startMinutes || currentMinutes <= endMinutes ) {
    
                        newStatus = 'On Duty';
                    }
                    else {
    
                        newStatus = 'Off Duty';
                    }
                }
    
    
                // UPDATE ONLY IF CHANGED  
    
                if (doc.Availability_Status__c != newStatus) {
                    
                    doc.Availability_Status__c = newStatus;
    
                    doctorsToUpdate.add(doc);
                }
            }
      
            if (!doctorsToUpdate.isEmpty()) {
                
                update doctorsToUpdate;
            }
        }
    
        catch (Exception e) {
    
            throw new AuraHandledException(e.getMessage());
        }
    }


    // GET ONLY ON DUTY DOCTORS FOR RECEPTIONIST DROPDOWN
    @AuraEnabled
    public static List<Dermatologist__c> getAvailableDoctors() {
        try {
            // FIRST AUTO UPDATE ALL DOCTORS STATUS
            updateDoctorAvailabilityStatus();

            // RETURN ONLY ON DUTY DOCTORS
            return [
                SELECT Id, Name,
                       Availability_Status__c,
                       Shift_Start_Time__c,
                       Shift_End_Time__c
                FROM Dermatologist__c
                WHERE Availability_Status__c = 'On Duty'
                ORDER BY Name ASC
            ];

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }


    // GET AVAILABLE TIME SLOTS BASED ON DOCTOR SHIFT
    @AuraEnabled(cacheable=true)
    public static List<String> getAvailableTimeSlots(
        Id doctorId,
        Date appointmentDate
    ) {
        try {
            Dermatologist__c doctor = [
                SELECT Shift_Start_Time__c, Shift_End_Time__c
                FROM Dermatologist__c
                WHERE Id = :doctorId
                LIMIT 1
            ];

            List<String> allSlots = new List<String>();

            Time currentSlot = doctor.Shift_Start_Time__c;
            Time shiftEnd    = doctor.Shift_End_Time__c;

            // LUNCH BREAK 1PM - 2PM
            Time lunchStart = Time.newInstance(13, 0, 0, 0);
            Time lunchEnd   = Time.newInstance(14, 0, 0, 0);

            // NORMAL SHIFT SLOT GENERATION
            if (doctor.Shift_Start_Time__c < doctor.Shift_End_Time__c) {

                while (currentSlot < shiftEnd) {

                    // SKIP LUNCH BREAK
                    if (currentSlot >= lunchStart && currentSlot < lunchEnd) {
                        
                        currentSlot = lunchEnd;
                        
                        continue;
                    }

                    Time slotEnd = currentSlot.addMinutes(25);

                    // DONT ADD SLOT IF IT GOES BEYOND SHIFT END
                    if (slotEnd > shiftEnd) break;

                    String startText = formatTimeValue(currentSlot);
                    String endText   = formatTimeValue(slotEnd);

                    allSlots.add(startText + ' - ' + endText);

                    // NEXT SLOT EVERY 30 MINS
                    currentSlot = currentSlot.addMinutes(30);
                }
            }

            // OVERNIGHT SHIFT SLOT GENERATION (e.g. 9PM - 4AM)
            else {

                // FIRST PART: from shift start to midnight
                Time midnight = Time.newInstance(23, 59, 0, 0);

                while (currentSlot <= midnight) {

                    Time slotEnd = currentSlot.addMinutes(25);

                    String startText = formatTimeValue(currentSlot);
                    String endText   = formatTimeValue(slotEnd);

                    allSlots.add(startText + ' - ' + endText);

                    currentSlot = currentSlot.addMinutes(30);
                }

                // SECOND PART: from midnight to shift end
                currentSlot = Time.newInstance(0, 0, 0, 0);

                while (currentSlot < shiftEnd) {

                    Time slotEnd = currentSlot.addMinutes(25);

                    if (slotEnd > shiftEnd) break;

                    String startText = formatTimeValue(currentSlot);
                    String endText   = formatTimeValue(slotEnd);

                    allSlots.add(startText + ' - ' + endText);

                    currentSlot = currentSlot.addMinutes(30);
                }
            }


            // GET ALREADY BOOKED SLOTS
            List<Appointment__c> bookedAppointments = [
                SELECT Appointment_Time__c
                FROM Appointment__c
                WHERE Dermatologist__c = :doctorId
                AND   Appointment_Date__c = :appointmentDate
            ];

            Set<String> bookedSlots = new Set<String>();

            for (Appointment__c app : bookedAppointments) {
                String bookedStart = formatTimeValue(app.Appointment_Time__c);
                Time   bookedEnd   = app.Appointment_Time__c.addMinutes(25);
                String bookedEndTx = formatTimeValue(bookedEnd);
                bookedSlots.add(bookedStart + ' - ' + bookedEndTx);
            }


            // RETURN ONLY AVAILABLE SLOTS
            List<String> availableSlots = new List<String>();

            for (String slot : allSlots) {
                if (!bookedSlots.contains(slot)) {
                    availableSlots.add(slot);
                }
            }

            return availableSlots;

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }


    // HELPER: FORMAT TIME AS HH:MM AM/PM
    private static String formatTimeValue(Time t) {
        Integer hours   = t.hour();
        Integer minutes = t.minute();
        String  ampm    = hours >= 12 ? 'PM' : 'AM';
        Integer h12     = Math.mod(hours, 12);
        if (h12 == 0) h12 = 12;
        String minStr = minutes < 10 ? '0' + minutes : String.valueOf(minutes);
        return h12 + ':' + minStr + ' ' + ampm;
    }


    // CREATE APPOINTMENT
    @AuraEnabled
    public static void createAppointment(
        Id     patientId,
        Id     doctorId,
        Date   appDate,
        String appTime,
        String appointmentType,
        String visitMode,
        String priority,
        Id imageAnalysisId
    ) {
        try {
            // appTime comes as "9:00 AM - 9:25 AM" → take only start part
            String startPart = appTime.split(' - ')[0].trim(); // → "9:00 AM"

            // PARSE HH:MM AM/PM
            List<String> parts = startPart.split(' ');
            List<String> timeParts = parts[0].split(':');
            Integer hh = Integer.valueOf(timeParts[0]);
            Integer mm = Integer.valueOf(timeParts[1]);
            String  ampm = parts[1];

            if (ampm == 'PM' && hh != 12) hh += 12;
            if (ampm == 'AM' && hh == 12) hh = 0;

            Time convertedTime = Time.newInstance(hh, mm, 0, 0);

            Appointment__c app = new Appointment__c();
            app.Patient__c            = patientId;
            app.Dermatologist__c      = doctorId;
            app.Appointment_Date__c   = appDate;
            app.Appointment_Time__c   = convertedTime;
            app.Appointment_Status__c = 'Scheduled';
            app.Appointment_Type__c =appointmentType;
			app.Visit_Mode__c =visitMode;
			app.Priority__c =priority;
            app.Image_Analysis__c = imageAnalysisId;

            insert app;
            
            // UPDATE IMAGE WORKFLOW
            Image_Analysis__c imageRecord = [
            
                SELECT
                    Id,
                    Patient_Workflow_Stage__c,
                    Patient_Workflow_Progress__c
                FROM Image_Analysis__c
                WHERE Id = :imageAnalysisId
                LIMIT 1
            ];
            
            imageRecord.Patient_Workflow_Stage__c ='Appointment Booked';
            imageRecord.Patient_Workflow_Progress__c =60;
            
            update imageRecord;

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    // GET ONLY UNBOOKED DOCTOR NEEDED CASES
    
	@AuraEnabled(cacheable=true)
    public static List<Image_Analysis__c>
    getDoctorNeededCases() {
    
        try {
    
            return [
    
                SELECT
                    Id,
                    Name,
                    Patient__c,
    
                    Patient__r.Name,
                    Patient__r.First_Name__c,
                    Patient__r.Last_Name__c,
                    Patient__r.Email__c,
                    Patient__r.Phone__c,
                    Patient__r.Emergency_Contact__c,
    
                    Condition__c,
                    Risk_Level__c,
                    Doctor_Needed__c
                FROM Image_Analysis__c
                WHERE Doctor_Needed__c = true
                AND Id NOT IN (SELECT Image_Analysis__c FROM Appointment__c WHERE Image_Analysis__c != null)
                ORDER BY CreatedDate DESC
            ];
        }
    
        catch (Exception e) {
    
            throw new AuraHandledException(e.getMessage());
        }
    }


    // GET TODAY APPOINTMENTS
    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getTodayAppointments() {
        try {
            return [
                SELECT  Id,
                        Name,
                
                        Appointment_Date__c,
                        Appointment_Time__c,
                        Appointment_Status__c,
                
                        Appointment_Type__c,
                        Visit_Mode__c,
                
                        Patient__c,
                        Patient__r.Name,
                
                        Dermatologist__c,
                        Dermatologist__r.Name
                FROM Appointment__c
                WHERE Appointment_Date__c = TODAY
                ORDER BY Appointment_Time__c ASC
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }


    // GET PATIENTS
    @AuraEnabled(cacheable=true)
    public static List<Patient__c> getPatients() {
        try {
            return [
                SELECT Id, Name, First_Name__c, Last_Name__c, Phone__c, Email__c
                FROM Patient__c
                ORDER BY Name ASC
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    // GET BOOKED APPOINTMENT
    
    @AuraEnabled(cacheable=true)
    public static List<Appointment__c>
    getBookedAppointments() {
    
        try {
    
            return [
    
                SELECT
                    Id,
                    Name,
                    Appointment_Date__c,
                    Appointment_Time__c,
                    Appointment_Status__c,
                    Appointment_Type__c,
                    Visit_Mode__c,
                    Priority__c,
    
                    Patient__r.Name,
                    Patient__r.First_Name__c,
                    Patient__r.Last_Name__c,
                    Patient__r.Phone__c,
                    Patient__r.Email__c,
    
                    Dermatologist__r.Name
                FROM Appointment__c
                ORDER BY CreatedDate DESC
            ];
        }
    
        catch (Exception e) {
    
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    //UPDATE PATIENT WORKFLOW

    @AuraEnabled
    public static void updatePatientWorkflow(
        Id patientId,
        String workflowStage,
        Id appointmentId,
        Id imageAnalysisId

    ) {

        try {

            Patient__c patient = [

                SELECT
                    Id,
                    Workflow_Stage__c,
                    Workflow_Progress__c,
                    Appointment__c,
                    Image_Analysis__c
                FROM Patient__c
                WHERE Id = :patientId
                LIMIT 1
            ];


            //STAGE : UPLOADED IMAGE

            if (workflowStage == 'Uploaded Image') {

                patient.Workflow_Stage__c ='Uploaded Image';
                patient.Workflow_Progress__c =20;
                patient.Image_Analysis__c =imageAnalysisId;
            }


            //STAGE : REQUESTED FOR APPOINTMENT

            else if (workflowStage =='Requested for Appointment') {
                
				patient.Workflow_Stage__c ='Requested for Appointment';
                patient.Workflow_Progress__c =40;
            }


            //STAGE : APPOINTMENT BOOKED

            else if (workflowStage =='Appointment Booked') {

                patient.Workflow_Stage__c ='Appointment Booked';
                patient.Workflow_Progress__c =60;
                patient.Appointment__c =appointmentId;
            }

            //STAGE : PATIENT VISITED DOCTOR

            else if (workflowStage =='Patient Visited Doctor') {

                patient.Workflow_Stage__c ='Patient Visited Doctor';
                patient.Workflow_Progress__c =80;
            }

            //STAGE : DOCTOR DIAGNOSIS COMPLETED
            else if (workflowStage =='Doctor Diagnosis Completed') {

                patient.Workflow_Stage__c ='Doctor Diagnosis Completed';
                patient.Workflow_Progress__c =100;
            }


            //STAGE : RESCHEDULED APPOINTMENT
            else if (workflowStage =='Rescheduled Appointment') {

                patient.Workflow_Stage__c ='Rescheduled Appointment';
                patient.Workflow_Progress__c =50;
                patient.Appointment__c =appointmentId;
            }
            update patient;
        }

        catch (Exception e) {

            throw new AuraHandledException(e.getMessage());
        }
    }



    //CREATE RESCHEDULE APPOINTMENT

    @AuraEnabled
    public static Id createRescheduledAppointment(

        Id oldAppointmentId,
        Date newAppointmentDate,
        Time newAppointmentTime

    ) {

        try {

            //OLD APPOINTMENT

            Appointment__c oldAppointment = [

                SELECT

                    Id,
                    Name,

                    Patient__c,
                    Dermatologist__c,

                    Appointment_Date__c,
                    Appointment_Time__c,

                    Appointment_Status__c
                FROM Appointment__c
                WHERE Id = :oldAppointmentId
                LIMIT 1
            ];

            //MARK OLD APPOINTMENT AS MISSED

            oldAppointment.Appointment_Status__c ='Missed';

            update oldAppointment;

            //CREATE NEW APPOINTMENT

            Appointment__c newAppointment =new Appointment__c();

            newAppointment.Patient__c =oldAppointment.Patient__c;
            newAppointment.Dermatologist__c =oldAppointment.Dermatologist__c;
            newAppointment.Appointment_Date__c =newAppointmentDate;
            newAppointment.Appointment_Time__c =newAppointmentTime;
            newAppointment.Appointment_Status__c ='Rescheduled';

            insert newAppointment;

            //UPDATE PATIENT WORKFLOW

            Patient__c patient = [

                SELECT
                    Id,
                    Workflow_Stage__c,
                    Workflow_Progress__c,
                    Appointment__c
                FROM Patient__c
                WHERE Id = :oldAppointment.Patient__c
                LIMIT 1
            ];

            patient.Workflow_Stage__c ='Rescheduled Appointment';
            patient.Workflow_Progress__c =50;
            patient.Appointment__c =newAppointment.Id;

            update patient;

            return newAppointment.Id;
        }

        catch (Exception e) {

            throw new AuraHandledException(e.getMessage());
        }
    }

   //GET PATIENT WORKFLOW

   @AuraEnabled(cacheable=true)
    public static List<Image_Analysis__c> getPatientImageWorkflows(
        String patientCode
    ) {
        try {
    
            List<Patient__c> patients = [
                SELECT Id
                FROM Patient__c
                WHERE Name = :patientCode
                LIMIT 1
            ];
    
            if (patients.isEmpty()) {
                throw new AuraHandledException('No patient found with ID: ' + patientCode);
            }
    
            List<Image_Analysis__c> images = [
                SELECT
                    Id,
                    Name,
                    Condition__c,
                    Risk_Level__c,
                    Doctor_Needed__c,
                    Patient_Workflow_Stage__c,
                    Patient_Workflow_Progress__c,
                    CreatedDate,
                    Patient__r.Name,
                    Patient__r.First_Name__c,
                    Patient__r.Last_Name__c,
    
                    /* linked appointment for this image */
                    (SELECT Id,Name,Appointment_Date__c,Appointment_Time__c,Appointment_Status__c,Dermatologist__r.Name
                     FROM Appointments__r 
                     ORDER BY CreatedDate 
                     DESC
                     LIMIT 1)
    
                FROM Image_Analysis__c 
                WHERE Patient__c = :patients[0].Id
                ORDER BY CreatedDate DESC
            ];
    
            if (images.isEmpty()) {
                throw new AuraHandledException('No image records found for: ' + patientCode);
            }
    
            return images;
    
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void markPatientVisited(
        Id appointmentId
    ) {
    
        try {
            //GET APPOINTMENT
    
            Appointment__c app = [
    
                SELECT
                    Id,
                    Appointment_Status__c,
                    Image_Analysis__c
                FROM Appointment__c
                WHERE Id = :appointmentId
                LIMIT 1
            ];
    
            //UPDATE APPOINTMENT STATUS
            app.Appointment_Status__c ='Patient Visited';
    
            update app;
    
    
            //UPDATE IMAGE WORKFLOW
    
            if (app.Image_Analysis__c != null) {
    
                Image_Analysis__c imageRecord = [
    
                    SELECT
                        Id,
                        Patient_Workflow_Stage__c,
                        Patient_Workflow_Progress__c
    
                    FROM Image_Analysis__c
                    WHERE Id = :app.Image_Analysis__c
                    LIMIT 1
                ];
    
                imageRecord.Patient_Workflow_Stage__c ='Patient Visited Doctor';
                imageRecord.Patient_Workflow_Progress__c =80;
    
                update imageRecord;
            }
    
        }
    
        catch (Exception e) {
    
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    
}//by zahir