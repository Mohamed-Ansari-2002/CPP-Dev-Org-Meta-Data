import { LightningElement, track } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getLoggedInUser from '@salesforce/apex/CareProviderController.getLoggedInUser';
import getAppointments from '@salesforce/apex/CareProviderController.getAppointments';
import getPatientInfoView from '@salesforce/apex/CareProviderController.getPatientInfoView';
import getMedicines from '@salesforce/apex/CareProviderController.getMedicines';
import savePrescriptionApex from '@salesforce/apex/CareProviderController.savePrescription';
import completeAppointment from '@salesforce/apex/CareProviderController.completeAppointment';
import getCompletedAppointments from '@salesforce/apex/CareProviderController.getCompletedAppointments';
import getMedicalRecord from '@salesforce/apex/CareProviderController.getMedicalRecord';
import updateAvailability from '@salesforce/apex/CareProviderController.updateAvailability';
import createMedicalRecord from '@salesforce/apex/CareProviderController.createMedicalRecord';

export default class CareProviderDashboard extends LightningElement {

    @track appointments = [];
    @track allCompletedAppointments = [];
    @track completedAppointments = [];
    @track medicalData;
    @track userData;
    @track showTodayAppointments = true;
    @track showPreviousAppointments = false;
    @track dateRangeFilter = 'all';
    @track showProfile = false;
    @track showDashboard = true;
    @track showDiagnosis = false;
    @track showPrescription = false;
    @track showMedicalRecord = false;
    @track showPatientInfoView = false;
    @track selectedPatient = {};
    @track patientInfo;
    @track imageUrl = '';
    @track riskClass = '';
    @track showBreakBtn = true;
    @track showResumeBtn = false;
    @track openedFromCompleted = false;
    @track medicineRows = [
        {
            id: 1,
            medicineName: '',
            dosage: '',
            frequencyTiming: '',
            foodTiming: '',
            duration: '',
            notes: '',
            route: ''
        }
    ];
    @track medicineOptions = [];

    selectedPatientId;
    selectedAppointmentId;
    diagnosisText = '';
    treatmentText = '';
    dermatologistId;
    showCompletedScreen = false;

    dateRangeOptions = [
        { label: 'All Records',    value: 'all' },
        { label: 'Today',          value: 'today'   },
        { label: 'Last 3 Days',    value: '3'   },
        { label: 'Last 7 Days',    value: '7'   },
        { label: 'Last 30 Days',   value: '30'  },
        { label: 'Last 6 Months',  value: '180' },
        { label: 'Last 12 Months', value: '365' }
    ];

    frequencyOptions = [
        { label: 'Morning only (1-0-0)',              value: '1-0-0' },
        { label: 'Afternoon only (0-1-0)',            value: '0-1-0' },
        { label: 'Night only (0-0-1)',                value: '0-0-1' },
        { label: 'Morning & Afternoon (1-1-0)',       value: '1-1-0' },
        { label: 'Morning & Night (1-0-1)',           value: '1-0-1' },
        { label: 'Afternoon & Night (0-1-1)',         value: '0-1-1' },
        { label: 'Morning, Afternoon & Night (1-1-1)', value: '1-1-1' }
    ];

    foodOptions = [
        { label: 'Before Food', value: 'Before Food' },
        { label: 'After Food',  value: 'After Food'  }
    ];

    durationOptions = [
        { label: '1 Day',    value: '1 Day'    },
        { label: '2 Days',   value: '2 Days'   },
        { label: '3 Days',   value: '3 Days'   },
        { label: '5 Days',   value: '5 Days'   },
        { label: '1 Week',   value: '1 Week'   },
        { label: '2 Weeks',  value: '2 Weeks'  },
        { label: '1 Month',  value: '1 Month'  },
        { label: '3 Months', value: '3 Months' },
        { label: '6 Months', value: '6 Months' }
    ];

    routeOptions = [
        { label: 'Topical',   value: 'Topical'   },
        { label: 'Oral',      value: 'Oral'      },
        { label: 'Injection', value: 'Injection' }
    ];

    columns = [
        { label: 'Appointment', fieldName: 'Name'                   },
        { label: 'Date',        fieldName: 'Appointment_Date__c'    },
        // { label: 'Time',        fieldName: 'Appointment_Time__c'    },
        { label: 'Status',      fieldName: 'Appointment_Status__c'  },
        { label: 'Patient',     fieldName: 'patientName'            },
        {
            type: 'button',
            typeAttributes: {
                label:   { fieldName: 'actionLabel' },
                name:    'open',
                variant: 'brand'
            }
        }
    ];

    /* ─────────────────────────────────────────
       LIFECYCLE
    ───────────────────────────────────────── */

    connectedCallback() {
        this.loadAppointments();
        this.loadUser();
        this.loadMedicines();
    }

    /* ─────────────────────────────────────────
       NAVIGATION
    ───────────────────────────────────────── */

    showTodayAppointmentList() {
        this.showTodayAppointments    = true;
        this.showPreviousAppointments = false;
        this.loadAppointments();
    }

    showPreviousAppointmentList() {
        this.showTodayAppointments    = false;
        this.showPreviousAppointments = true;
        this.loadAppointments();
    }

    openCompletedAppointments() {
        this.resetScreens();
        this.showDashboard       = false;
        this.showCompletedScreen = true;
        this.dateRangeFilter     = 'all';
        this.loadCompletedAppointments();
    }

    goToDashboard() {
        this.resetScreens();
        this.showDashboard       = true;
        this.showCompletedScreen = false;
        this.loadAppointments();
    }

    goBack() {
        if (this.showMedicalRecord) {
            this.resetScreens();
            if (this.openedFromCompleted) {
                this.showCompletedScreen = true;
            } else {
                this.showDashboard = true;
            }
            return;
        }

        if (this.showPrescription) {
            this.resetScreens();
            this.showDiagnosis = true;
            return;
        }

        if (this.showDiagnosis) {
            this.resetScreens();
            this.showPatientInfoView = true;
            return;
        }
    }

    goToDiagnosis() {
        this.resetScreens();
        this.showDiagnosis = true;
    }

    goToPrescription() {
        this.resetScreens();
        this.showPrescription = true;
    }

    startDiagnosis() {
        this.showPatientInfoView = false;
        this.showDiagnosis       = true;
    }

    resetScreens() {
        this.showPatientInfoView = false;
        this.showDashboard       = false;
        this.showCompletedScreen = false;
        this.showDiagnosis       = false;
        this.showPrescription    = false;
        this.showMedicalRecord   = false;
        this.medicalData         = null;
    }

    /* ─────────────────────────────────────────
       PROFILE
    ───────────────────────────────────────── */

    openProfile() {
        this.showProfile = true;
    }

    closeProfile() {
        this.showProfile = false;
    }

    /* ─────────────────────────────────────────
       LOAD METHODS
    ───────────────────────────────────────── */

    loadUser() {
        getLoggedInUser()
            .then(result => {
                this.userData = result;
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }

    loadAppointments() {
        getAppointments()
            .then(result => {
                const today       = new Date();
                const todayString = today.toISOString().split('T')[0];

                let filtered;

                if (this.showPreviousAppointments) {
                    filtered = result.filter(row =>
                        row.Appointment_Status__c === 'Patient Visited' &&
                        row.Appointment_Date__c < todayString
                    );
                } else {
                    // default = Today
                    filtered = result.filter(row =>
                        row.Appointment_Status__c === 'Patient Visited' &&
                        row.Appointment_Date__c === todayString
                    );
                }

                this.appointments = filtered.map(row => ({
                    ...row,
                    patientName: row.Patient__r ? row.Patient__r.Name : '',
                    actionLabel: 'Start to Diagnosis'
                }));

                if (result.length > 0) {
                    this.dermatologistId = result[0].Dermatologist__c;
                    const doctorStatus   = result[0].Dermatologist__r.Availability_Status__c;
                    if (doctorStatus === 'On Duty') {
                        this.showBreakBtn   = true;
                        this.showResumeBtn  = false;
                    } else {
                        this.showBreakBtn   = false;
                        this.showResumeBtn  = true;
                    }
                }
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }

    loadCompletedAppointments() {
        getCompletedAppointments()
            .then(result => {
                const mapped = result.map(row => ({
                    ...row,
                    patientName: row.Patient__r ? row.Patient__r.Name : '',
                    actionLabel: 'Open MR'
                }));
                this.allCompletedAppointments = mapped;
                this.completedAppointments    = mapped;
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }

    loadPatientInfoView() {
        getPatientInfoView({ patientId: this.selectedPatientId })
            .then(result => {
                this.patientInfo = result;

                if (result.ContentVersion_ID__c) {
                    this.imageUrl =
                        '/sfc/servlet.shepherd/version/download/' +
                        result.ContentVersion_ID__c;
                }

                if (result.Risk_Level__c === 'Severe') {
                    this.riskClass = 'severeBadge';
                } else if (result.Risk_Level__c === 'Intermediate') {
                    this.riskClass = 'intermediateBadge';
                } else {
                    this.riskClass = 'normalBadge';
                }

                this.showDashboard       = false;
                this.showCompletedScreen = false;
                this.showPatientInfoView = true;
                this.showDiagnosis       = false;
                this.showPrescription    = false;
                this.showMedicalRecord   = false;
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }
    loadMedicines() {

        getMedicines()

            .then(result => {

                this.medicineOptions = result.map(m => {

                    return {

                        label: m.Name,
                        value: m.Id
                    };
                });
            })

            .catch(error => {

                this.showToast(
                    'Error',
                    error.body.message,
                    'error'
                );
            });
    }

    loadMedicalRecord() {
        getMedicalRecord({ patientId: this.selectedPatientId })
            .then(result => {
                this.medicalData = result;

                if (result.aiAnalysis && result.aiAnalysis.ContentVersion_ID__c) {
                    this.imageUrl =
                        '/sfc/servlet.shepherd/version/download/' +
                        result.aiAnalysis.ContentVersion_ID__c;
                }

                this.showDashboard       = false;
                this.showDiagnosis       = false;
                this.showPrescription    = false;
                this.showMedicalRecord   = true;
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }

    /* ─────────────────────────────────────────
       FILTER
    ───────────────────────────────────────── */

    handleDateRangeChange(event) {
        this.dateRangeFilter = event.detail.value;
        this.applyCompletedFilter();
    }

    applyCompletedFilter() {

        /* ================= ALL RECORDS ================= */

        if (this.dateRangeFilter === 'all') {

            this.completedAppointments =

                [...this.allCompletedAppointments];

            return;
        }

        const today = new Date();


        /* ================= TODAY ================= */

        if (this.dateRangeFilter === 'today') {

            const todayString =

                today.toISOString().split('T')[0];

            this.completedAppointments =

                this.allCompletedAppointments.filter(row =>

                    row.Appointment_Date__c ===
                    todayString
                );

            return;
        }


        /* ================= DAYS FILTER ================= */

        const days =

            parseInt(
                this.dateRangeFilter,
                10
            );

        const cutoff = new Date();

        cutoff.setDate(
            cutoff.getDate() - days
        );

        cutoff.setHours(0, 0, 0, 0);


        this.completedAppointments =

            this.allCompletedAppointments.filter(row => {

                return new Date(
                    row.Appointment_Date__c
                ) >= cutoff;
            });
    }

    /* ─────────────────────────────────────────
       ROW ACTION
    ───────────────────────────────────────── */

    handleRowAction(event) {
        const row = event.detail.row;

        this.selectedPatient      = row;
        this.selectedPatientId    = row.Patient__c;
        this.selectedAppointmentId = row.Id;

        if (row.Risk_Level__c === 'Severe') {
            this.riskClass = 'severeBadge';
        } else if (row.Risk_Level__c === 'Intermediate') {
            this.riskClass = 'intermediateBadge';
        } else {
            this.riskClass = 'normalBadge';
        }

        if (row.Appointment_Status__c === 'Doctor Diagnosis Completed') {
            this.openedFromCompleted     = true;
            this.showCompletedScreen     = false;
            this.showDashboard           = false;
            this.showPatientInfoView     = false;
            this.showDiagnosis           = false;
            this.showPrescription        = false;
            this.showMedicalRecord       = true;
            this.loadMedicalRecord();
            return;
        }

        this.openedFromCompleted = false;
        this.resetFormData();
        this.loadPatientInfoView();
    }

    /* ─────────────────────────────────────────
       DIAGNOSIS
    ───────────────────────────────────────── */

    handleDiagnosisChange(event) {
        this.diagnosisText = event.target.value;
    }

    handleTreatmentChange(event) {
        this.treatmentText = event.target.value;
    }

    /*
    saveDiagnosis() {
        saveDoctorDiagnosis({
            patientId:     this.selectedPatientId,
            appointmentId: this.selectedAppointmentId,
            diagnosisText: this.diagnosisText,
            treatmentText: this.treatmentText
        })
        .then(() => {
            this.showToast('Success', 'Diagnosis Saved', 'success');
            this.showDiagnosis    = false;
            this.showPrescription = true;
        })
        .catch(error => {
            this.showToast('Error', error.body.message, 'error');
        });
    }*/

    /* ─────────────────────────────────────────
       PRESCRIPTION
    ───────────────────────────────────────── */

    addMedicineRow() {
        const newRow = {
            id:              Date.now(),
            medicineName:    '',
            dosage:          '',
            frequencyTiming: '',
            foodTiming:      '',
            duration:        '',
            notes:           '',
            route:           ''
        };
        this.medicineRows = [...this.medicineRows, newRow];
    }

    handleMedicineChange(event) {
        const field = event.target.dataset.field;
        const rowId = Number(event.target.dataset.id);
        const value = event.detail.value || event.target.value;

        this.medicineRows = this.medicineRows.map(row => {
            if (row.id === rowId) {
                return { ...row, [field]: value };
            }
            return row;
        });
    }

    removeMedicineRow(event) {
        const rowId = Number(event.currentTarget.dataset.id);

        if (this.medicineRows.length === 1) {
            this.showToast('Warning', 'At least one medicine required', 'warning');
            return;
        }
        this.medicineRows = this.medicineRows.filter(row => row.id !== rowId);
    }

    savePrescription() {
        savePrescriptionApex({
            patientId:     this.selectedPatientId,
            appointmentId: this.selectedAppointmentId,
            medicineRows:  JSON.stringify(this.medicineRows)
        })
        .then(result => {
            return createMedicalRecord({
                patientId:     this.selectedPatientId,
                appointmentId: this.selectedAppointmentId,
                prescriptionId: result,
                diagnosisText: this.diagnosisText,
                treatmentText: this.treatmentText
            });
        })
        .then(() => {
            return completeAppointment({
                appointmentId: this.selectedAppointmentId
            });
        })
        .then(() => {
            this.showToast('Success', 'Diagnosis Completed Successfully', 'success');
            this.loadAppointments();
            this.loadCompletedAppointments();
            this.loadMedicalRecord();
            this.showPrescription  = false;
            this.showMedicalRecord = true;
        })
        .catch(error => {
            this.showToast('Error', error.body.message, 'error');
        });
    }

    /* ─────────────────────────────────────────
       AVAILABILITY
    ───────────────────────────────────────── */

    handleBreak() {
        this.changeAvailability('On Break');
    }

    handleResumeDuty() {
        this.changeAvailability('On Duty');
    }

    changeAvailability(statusValue) {
        updateAvailability({
            dermatologistId: this.dermatologistId,
            statusValue:     statusValue
        })
        .then(() => {
            if (statusValue === 'On Break') {
                this.showBreakBtn  = false;
                this.showResumeBtn = true;
            } else {
                this.showBreakBtn  = true;
                this.showResumeBtn = false;
            }
            this.showToast('Success', 'Status changed to ' + statusValue, 'success');
        })
        .catch(error => {
            this.showToast('Error', error.body.message, 'error');
        });
    }

    /* ─────────────────────────────────────────
       COMPUTED
    ───────────────────────────────────────── */

    get patientInitials() {
        if (
            this.medicalData &&
            this.medicalData.medicalRecord &&
            this.medicalData.medicalRecord.Patient__r &&
            this.medicalData.medicalRecord.Patient__r.Name
        ) {
            return this.medicalData.medicalRecord.Patient__r.Name
                .split(' ')
                .map(part => part.charAt(0))
                .join('')
                .toUpperCase();
        }
        return 'PT';
    }

    /* ─────────────────────────────────────────
       HELPERS
    ───────────────────────────────────────── */

    resetFormData() {
        this.diagnosisText = '';
        this.treatmentText = '';
        this.medicineRows  = [
            {
                id:              1,
                medicineName:    '',
                dosage:          '',
                frequencyTiming: '',
                foodTiming:      '',
                duration:        '',
                notes:           '',
                route:           ''
            }
        ];
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}