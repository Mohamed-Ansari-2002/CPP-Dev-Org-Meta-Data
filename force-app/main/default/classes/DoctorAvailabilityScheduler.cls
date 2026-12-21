global class DoctorAvailabilityScheduler implements Schedulable {

    global void execute(SchedulableContext sc) {

        ReceptionistController.updateDoctorAvailabilityStatus();
    }
}