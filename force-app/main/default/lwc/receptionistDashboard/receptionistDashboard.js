import { LightningElement, track, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import markPatientVisited      from '@salesforce/apex/ReceptionistController.markPatientVisited';
import getDoctorNeededCases    from '@salesforce/apex/ReceptionistController.getDoctorNeededCases';
import getAvailableTimeSlots   from '@salesforce/apex/ReceptionistController.getAvailableTimeSlots';
import getAvailableDoctors     from '@salesforce/apex/ReceptionistController.getAvailableDoctors';
import createAppointment       from '@salesforce/apex/ReceptionistController.createAppointment';
import getBookedAppointments   from '@salesforce/apex/ReceptionistController.getBookedAppointments';
import getPatientImageWorkflows from '@salesforce/apex/ReceptionistController.getPatientImageWorkflows';
import getPatients              from '@salesforce/apex/ReceptionistController.getPatients';  // ← add this

// ─────────────────────────────────────────────
// Stage order & progress map
// ─────────────────────────────────────────────
const STAGES = [
    'Uploaded Image',
    'Requested for Appointment',
    'Appointment Booked',
    'Patient Visited Doctor',
    'Doctor Diagnosis Completed',
];

const PROGRESS_MAP = {
    'Uploaded Image'               : 20,
    'Requested for Appointment'    : 40,
    'Appointment Booked'           : 60,
    'Patient Visited Doctor'       : 80,
    'Doctor Diagnosis Completed'   : 100,
};

const SHORT_STAGE = {
    'Uploaded Image'               : 'Uploaded',
    'Requested for Appointment'    : 'Requested',
    'Appointment Booked'           : 'Booked',
    'Patient Visited Doctor'       : 'Visited',
    'Doctor Diagnosis Completed'   : 'Completed',
};

export default class ReceptionistDashboard extends LightningElement {

    // ─── patient queue ───────────────────────
    @track patientList       = [];
    @track filteredPatients  = [];
    selectedFilter           = 'All';
    _wiredCasesResult        = null;   
    _wiredBookedResult       = null;   
    _pollingInterval         = null; 
    isLoadingSlots           = false;  
    @track patientSuggestions    = [];   
    @track showSuggestions       = false;
    allPatients               = [];   

    // ─── booking panel ───────────────────────
    @track showBookingPanel  = false;
    @track doctorOptions     = [];
    @track appointmentTimeOptions = [];
    patientId          = '';
    selectedPatientName = '';
    selectedCondition  = '';
    selectedRisk       = '';
    emergencyPhone     = '';
    selectedDoctor     = '';
    appointmentDate    = '';
    appointmentTime    = '';
    appointmentType    = '';
    visitMode          = '';
    priority           = '';
    imageAnalysisId    = '';

    // ─── booked appointments ─────────────────
    @track showBookedAppointments = false;
    @track bookedAppointments     = [];
    @track showAppointmentView    = false;
    @track selectedAppointment    = {};

    // ─────────────────────────────────────────
    // WORKFLOW SEARCH PANEL — tracked state
    // ─────────────────────────────────────────
    @track showWorkflowSearchPanel = false; // master toggle for the whole panel

    // Screen 1 – empty  (no search yet)
    @track showEmptyState          = true;

    // Screen 2 – image cards
    @track showImageList           = false;
    @track workflowImageList       = [];

    // Screen 3 – workflow detail
    @track showImageDetail         = false;
    @track selectedImage           = null;
    @track workflowStage           = '';
    @track workflowProgress        = 0;

    // search field & UX state
    @track workflowSearchPatientId = '';
    @track workflowSearchError     = '';
    @track isSearchingWorkflow     = false;

    // ─────────────────────────────────────────
    // Combobox option lists
    // ─────────────────────────────────────────
    appointmentTypeOptions = [
        { label: 'Consultation', value: 'Consultation' },
        { label: 'Follow Up',    value: 'Follow Up'    },
        { label: 'Emergency',    value: 'Emergency'    },
    ];
    visitModeOptions = [
        { label: 'In Person',  value: 'In Person'  },
        { label: 'Video Call', value: 'Video Call' },
    ];
    priorityOptions = [
        { label: 'Normal',   value: 'Normal'   },
        { label: 'High',     value: 'High'     },
        { label: 'Critical', value: 'Critical' },
    ];

    // ─────────────────────────────────────────
    // Datatable column definitions
    // ─────────────────────────────────────────
    columns = [
        { label: 'Patient ID',   fieldName: 'patientCode'  },
        { label: 'Patient Name', fieldName: 'patientName'  },
        { label: 'Email',        fieldName: 'patientEmail' },
        { label: 'Phone',        fieldName: 'patientPhone' },
        { label: 'Condition',    fieldName: 'Condition__c' },
        {
            label: 'Risk Level', fieldName: 'riskBadge',
            cellAttributes: { class: { fieldName: 'riskClass' } },
        },
        { type: 'button', typeAttributes: { label: 'Book Appointment', name: 'book', variant: 'brand' } },
    ];

    bookedColumns = [
        { label: 'Appointment', fieldName: 'Name'          },
        { label: 'Patient',     fieldName: 'patientName'   },
        { label: 'Doctor',      fieldName: 'doctorName'    },
        { label: 'Date',        fieldName: 'Appointment_Date__c' },
        { type: 'button', typeAttributes: { label: 'View Appointment', name: 'view',    variant: 'brand'  } },
        {
            type: 'button',
            typeAttributes: {
                label:    { fieldName: 'visitButtonLabel'   },
                name:     'visited',
                variant:  { fieldName: 'visitButtonVariant' },
                disabled: { fieldName: 'isVisited'          },
            },
        },
    ];

    // ─────────────────────────────────────────
    // Lifecycle
    // ─────────────────────────────────────────
    connectedCallback() {
        //this.loadDoctorNeededCases();
        this.loadDoctors();
        this._startPolling(); 
        this.loadAllPatientCodes();          
    }
    disconnectedCallback() {
        this._stopPolling();
    }
    _startPolling() {
        this._pollingInterval = setInterval(() => {
            this._silentRefresh();
        }, 5000); // refreshes data every 5 seconds silently
    }
    _stopPolling() {
        if (this._pollingInterval) {
            clearInterval(this._pollingInterval);
            this._pollingInterval = null;
        }
    }
    _silentRefresh() {
        // Only refreshes data — NO panels close, NO UI reset, NO flicker
        if (this._wiredCasesResult) {
            refreshApex(this._wiredCasesResult);
        }
        if (this._wiredBookedResult) {
            refreshApex(this._wiredBookedResult);
        }
    }
    loadAllPatientCodes() {
        getPatients()
            .then(result => {
                // getPatients already exists in your Apex — returns Id, Name
                this.allPatients  = result.map(p =>({
                    code    : p.Name,                                          // PAT-0007
                    phone   : p.Phone__c   || '',
                    email   : p.Email__c   || '',
                    display : `${p.First_Name__c || ''} ${p.Last_Name__c || ''}`.trim(),
                })); 
            })
            .catch(() => {});
    }

    // ─────────────────────────────────────────
    // RESET — close every sub-panel
    // ─────────────────────────────────────────
    resetAllViews() {
        this.showBookedAppointments  = false;
        this.showAppointmentView     = false;
        this.showBookingPanel        = false;
        this.showWorkflowSearchPanel = false;
        this._resetWorkflowScreens();
    }

    /** Reset only the inner workflow screens (keep panel open) */
    _resetWorkflowScreens() {
        this.showEmptyState    = true;
        this.showImageList     = false;
        this.showImageDetail   = false;
        this.workflowImageList = [];
        this.selectedImage     = null;
        this.workflowStage     = '';
        this.workflowProgress  = 0;
        this.workflowSearchError = '';
    }

    // ─────────────────────────────────────────
    // OPEN WORKFLOW SEARCH PANEL
    // ─────────────────────────────────────────
    openWorkflowSearchPanel() {
        this.resetAllViews();
        this.showWorkflowSearchPanel  = true;
        this.showEmptyState           = true;
        this.workflowSearchPatientId  = '';
        this.workflowSearchError      = '';
    }

    closeWorkflowSearchPanel() {
        this.resetAllViews();
        this.filteredPatients = [...this.patientList];
    }

    // ─────────────────────────────────────────
    // SEARCH HANDLERS
    // ─────────────────────────────────────────
    handleWorkflowPatientIdChange(event) {
        const typed = event.target.value;
        this.workflowSearchPatientId = typed;

        if (!typed || typed.trim() === '') {
            this.patientSuggestions = [];
            this.showSuggestions    = false;
            return;
        }

        const lower = typed.toLowerCase();

        // Match on patient code, phone, or email
        const matches = this.allPatients
            .filter(p =>
                p.code.toLowerCase().includes(lower)  ||
                p.phone.toLowerCase().includes(lower) ||
                p.email.toLowerCase().includes(lower)
            )
            .slice(0, 8);

        // Each suggestion carries the patient code (used for search)
        // plus a hint label so the user sees WHY it matched
        this.patientSuggestions = matches.map(p => {
            let hint = p.code;
            if (p.phone.toLowerCase().includes(lower)) hint = p.phone;
            else if (p.email.toLowerCase().includes(lower)) hint = p.email;
            return { code: p.code, hint };
        });

        this.showSuggestions = this.patientSuggestions.length > 0;
    }
    
    handleSuggestionClick(event) {
        const selected = event.currentTarget.dataset.value;
        this.workflowSearchPatientId = selected;
        this.patientSuggestions      = [];
        this.showSuggestions         = false;
        // Auto trigger search immediately after selection
        this.searchPatientWorkflow();
    }

    handleSearchBlur() {
        // Small delay so click registers before hiding
        setTimeout(() => {
            this.showSuggestions = false;
        }, 200);
    }

    /** Allow pressing Enter to trigger search */
    handleSearchKeydown(event) {
        if (event.key === 'Enter') this.searchPatientWorkflow();
    }

    searchPatientWorkflow() {
        const pid = this.workflowSearchPatientId.trim();
        if (!pid) {
            this.workflowSearchError = 'Please enter a Patient ID (e.g. PAT-0007).';
            return;
        }

        // Reset screens before fetching
        this.workflowSearchError  = '';
        this.isSearchingWorkflow  = true;
        this.showEmptyState       = false;
        this.showImageList        = false;
        this.showImageDetail      = false;
        this.workflowImageList    = [];
        this.selectedImage        = null;

        getPatientImageWorkflows({ patientCode: pid })
            .then(result => {
                this.isSearchingWorkflow = false;
                // Enrich each row with display-computed fields
                this.workflowImageList = result.map(row => this._enrichImageRow(row));
                // ── conditional rendering: show Screen 2 ──
                this.showImageList  = true;
                this.showEmptyState = false;
            })
            .catch(error => {
                this.isSearchingWorkflow = false;
                this.workflowSearchError = error.body
                    ? error.body.message
                    : 'Something went wrong. Please try again.';
                this.showEmptyState = true;
            });
    }

    clearWorkflowSearch() {
        this.workflowSearchPatientId = '';
        this._resetWorkflowScreens();
    }

    // ─────────────────────────────────────────
    // OPEN WORKFLOW DETAIL  (Screen 3)
    // ─────────────────────────────────────────
    /**
     * Clicking the card body navigates to workflow detail.
     * Uses dataset.id set on the card wrapper.
     */
    handleImgCardClick(event) {
        const imgId = event.currentTarget.dataset.id;
        this._openWorkflowDetail(imgId);
    }

    /**
     * Clicking the "Open Workflow ›" button also works.
     * stopPropagation so the card-click doesn't fire twice.
     */
    handleOpenWorkflowBtn(event) {
        event.stopPropagation();
        const imgId = event.currentTarget.dataset.id;
        this._openWorkflowDetail(imgId);
    }

    _openWorkflowDetail(imgId) {
        const row = this.workflowImageList.find(r => r.Id === imgId);
        if (!row) return;

        this.selectedImage = row;

        if (!row.Doctor_Needed__c) {
            // Not doctor-needed → treat as fully uploaded
            this.workflowStage    = 'Uploaded Image';
            this.workflowProgress = 100;
        } else {
            this.workflowStage    = row.Patient_Workflow_Stage__c || 'Uploaded Image';
            this.workflowProgress = PROGRESS_MAP[this.workflowStage] || 20;
        }

        // ── conditional rendering: show Screen 3, hide Screen 2 ──
        this.showImageList   = false;
        this.showImageDetail = true;
    }

    backToImageList() {
        // ── conditional rendering: show Screen 2, hide Screen 3 ──
        this.showImageDetail = false;
        this.showImageList   = true;
        this.selectedImage   = null;
    }

    // ─────────────────────────────────────────
    // COMPUTED: progress bar style
    // ─────────────────────────────────────────
    get progressStyle() {
        return `width:${this.workflowProgress}%`;
    }

    // ─────────────────────────────────────────
    // COMPUTED: error visibility
    // ─────────────────────────────────────────
    get hasWorkflowError() {
        return !!this.workflowSearchError;
    }

    // ─────────────────────────────────────────
    // COMPUTED: 5-stage step classes
    // ─────────────────────────────────────────
    get uploadedImageClass()         { return this._stepClass('Uploaded Image'); }
    get requestedAppointmentClass()  { return this._stepClass('Requested for Appointment'); }
    get appointmentBookedClass()     { return this._stepClass('Appointment Booked'); }
    get patientVisitedClass()        { return this._stepClass('Patient Visited Doctor'); }
    get diagnosisCompletedClass()    { return this._stepClass('Doctor Diagnosis Completed'); }

    _stepClass(stage) {
        const curIdx   = STAGES.indexOf(this.workflowStage);
        const stageIdx = STAGES.indexOf(stage);
        if (stageIdx < curIdx)  return 'wfStepNode wfStepCompleted';
        if (stageIdx === curIdx) return 'wfStepNode wfStepActive';
        return 'wfStepNode wfStepPending';
    }

    // ─────────────────────────────────────────
    // COMPUTED: connector classes (green when preceding stage done)
    // ─────────────────────────────────────────
    get connectorClass1() { return this._connClass(0); }
    get connectorClass2() { return this._connClass(1); }
    get connectorClass3() { return this._connClass(2); }
    get connectorClass4() { return this._connClass(3); }

    _connClass(afterIdx) {
        const curIdx = STAGES.indexOf(this.workflowStage);
        return afterIdx < curIdx ? 'wfConnector wfConnectorDone' : 'wfConnector';
    }

    // ─────────────────────────────────────────
    // HELPER: enrich a raw Apex image row
    // ─────────────────────────────────────────
    _enrichImageRow(row) {
        const stageKey  = row.Doctor_Needed__c
            ? (row.Patient_Workflow_Stage__c || 'Uploaded Image')
            : 'Uploaded Image';
        const pct       = row.Doctor_Needed__c ? (PROGRESS_MAP[stageKey] || 20) : 100;

        return {
            ...row,
            displayStage   : stageKey,
            stageShort     : SHORT_STAGE[stageKey] || stageKey,
            progressPct    : pct,
            miniBarStyle   : `width:${pct}%`,
            riskBadgeClass : this._riskClass(row.Risk_Level__c),
        };
    }

    _riskClass(risk) {
        if (risk === 'Severe')       return 'wfBadge wfBadgeSevere';
        if (risk === 'Intermediate') return 'wfBadge wfBadgeIntermediate';
        return 'wfBadge wfBadgeNormal';
    }

    // ═════════════════════════════════════════
    // PATIENT QUEUE  (unchanged from original)
    // ═════════════════════════════════════════
    showAllPatients() {
        this.resetAllViews();
        this.selectedFilter   = 'All';
        this.filteredPatients = [...this.patientList];
    }
    showSeverePatients() {
        this.resetAllViews();
        this.selectedFilter   = 'Severe';
        this.filteredPatients = this.patientList.filter(r => r.Risk_Level__c === 'Severe');
    }
    showIntermediatePatients() {
        this.resetAllViews();
        this.selectedFilter   = 'Intermediate';
        this.filteredPatients = this.patientList.filter(r => r.Risk_Level__c === 'Intermediate');
    }
    showNormalPatients() {
        this.resetAllViews();
        this.selectedFilter   = 'Normal';
        this.filteredPatients = this.patientList.filter(r => r.Risk_Level__c === 'Normal');
    }

    @wire(getDoctorNeededCases)
    wiredCases(result) {
        this._wiredCasesResult = result;
        if (result.data) {
            this.patientList = result.data.map(row => {
                let riskClass = '';
                if (row.Risk_Level__c === 'Severe')            riskClass = 'slds-text-color_error slds-text-title_bold';
                else if (row.Risk_Level__c === 'Intermediate') riskClass = 'yellowText slds-text-title_bold';
                else                                           riskClass = 'slds-text-color_success slds-text-title_bold';
                return {
                    ...row,
                    patientCode     : row.Patient__r ? row.Patient__r.Name : '',
                    patientName     : row.Patient__r ? `${row.Patient__r.First_Name__c} ${row.Patient__r.Last_Name__c}` : '',
                    patientEmail    : row.Patient__r ? row.Patient__r.Email__c : '',
                    patientPhone    : row.Patient__r ? row.Patient__r.Phone__c : '',
                    emergencyContact: row.Patient__r ? row.Patient__r.Emergency_Contact__c : '',
                    riskBadge       : row.Risk_Level__c,
                    riskClass,
                };
            });
            this.filteredPatients = [...this.patientList];
        } else if (result.error) {
            this.showToast('Error', result.error.body.message, 'error');
        }
    }

    // ═════════════════════════════════════════
    // DOCTORS & SLOTS  (unchanged)
    // ═════════════════════════════════════════
    loadDoctors() {
        getAvailableDoctors()
            .then(result => {
                this.doctorOptions = result.map(row => {
                    let shiftText = '';
                    if (row.Shift_Start_Time__c && row.Shift_End_Time__c) {
                        shiftText = ` (${this.formatTime(row.Shift_Start_Time__c)} - ${this.formatTime(row.Shift_End_Time__c)})`;
                    }
                    return { label: row.Name + shiftText, value: row.Id };
                });
            })
            .catch(error => this.showToast('Error', error.body.message, 'error'));
    }

    loadAvailableSlots() {
        if (!this.selectedDoctor || !this.appointmentDate) return;
        this.isLoadingSlots = true;
        getAvailableTimeSlots({ doctorId: this.selectedDoctor, appointmentDate: this.appointmentDate })
            .then(result => {
                this.isLoadingSlots         = false;
                this.appointmentTimeOptions = result.map(slot => ({ label: slot, value: slot }));
                // If no slots available, warn the receptionist instantly
                if (result.length === 0) {
                    this.showToast('Warning', 'No available slots for this date. Try another date.', 'warning');
                }
            })
            .catch(error => {
                this.isLoadingSlots = false;
                this.showToast('Error', error.body.message, 'error');
            });
    }

    formatTime(timeValue) {
        if (!timeValue) return '';
        try {
            const parts   = timeValue.split(':');
            let hours     = parseInt(parts[0], 10);
            const minutes = parts[1];
            const ampm    = hours >= 12 ? 'PM' : 'AM';
            hours         = hours % 12 || 12;
            return `${hours}:${minutes} ${ampm}`;
        } catch { return ''; }
    }

    // ═════════════════════════════════════════
    // BOOKING  (unchanged)
    // ═════════════════════════════════════════
    handleRowAction(event) {
        const { action, row } = event.detail;
        if (action.name !== 'book') return;
        this.imageAnalysisId     = row.Id;
        this.patientId           = row.Patient__c;
        this.selectedPatientName = row.patientName;
        this.selectedCondition   = row.Condition__c;
        this.selectedRisk        = row.Risk_Level__c;
        this.emergencyPhone      = row.emergencyContact;
        this.showBookingPanel    = true;
    }

    handleDoctorChange(event) {
        this.selectedDoctor        = event.detail.value;
        this.appointmentTime       = '';
        this.appointmentTimeOptions = [];
        if (this.appointmentDate) this.loadAvailableSlots();
    }
    handleDate(event) {
        this.appointmentDate        = event.target.value;
        this.appointmentTime        = '';
        this.appointmentTimeOptions = [];

        // Instantly react as soon as date is picked and doctor is already selected
        if (this.selectedDoctor && this.appointmentDate) {
            this.isLoadingSlots = true;   // show spinner while slots load
            this.loadAvailableSlots();
        }
    }
    get minDate() {
        const today = new Date();
        return today.toISOString().split('T')[0];
    }
    get maxDate() {
        const today = new Date();
        // Next 7 days
        today.setDate(today.getDate() + 7);
        return today.toISOString().split('T')[0];
    }
    handleTime(event)            { this.appointmentTime   = event.detail.value; }
    handleEmergencyPhone(event)  { this.emergencyPhone    = event.target.value; }
    handleAppointmentType(event) { this.appointmentType   = event.detail.value; }
    handleVisitMode(event)       { this.visitMode         = event.detail.value; }
    handlePriority(event)        { this.priority          = event.detail.value; }
    handleSymptoms(event)        { this.symptoms          = event.target.value; }
    handleNotes(event)           { this.notes             = event.target.value; }

    resetForm() {
        this.selectedDoctor = this.appointmentDate = this.appointmentTime =
        this.emergencyPhone = this.appointmentType = this.visitMode =
        this.priority       = this.symptoms        = this.notes = '';
    }

    closePanel() {
        this.showBookingPanel = false;
        this.patientId = this.selectedPatientName = this.selectedCondition = this.selectedRisk = '';
        this.resetForm();
    }

    createAppointment() {
        createAppointment({
            patientId       : this.patientId,
            doctorId        : this.selectedDoctor,
            appDate         : this.appointmentDate,
            appTime         : this.appointmentTime,
            appointmentType : this.appointmentType,
            visitMode       : this.visitMode,
            priority        : this.priority,
            imageAnalysisId : this.imageAnalysisId,
        })
        .then(() => {
            this.showToast('Success', 'Appointment Created Successfully', 'success');
            this.closePanel();
            this.showBookedAppointments = false;
            this.showAppointmentView    = false;
            refreshApex(this._wiredCasesResult);
        })
        .catch(error => this.showToast('Error', error.body.message, 'error'));
    }

    // ═════════════════════════════════════════
    // BOOKED APPOINTMENTS  (unchanged)
    // ═════════════════════════════════════════
    openBookedAppointments() {
        this.resetAllViews();
        getBookedAppointments()
            .then(result => {
                this.bookedAppointments = result.map(row => ({
                    ...row,
                    patientName         : row.Patient__r ? row.Patient__r.Name : '',
                    doctorName          : row.Dermatologist__r ? row.Dermatologist__r.Name : '',
                    formattedDateTime   : this.formatAppointmentDateTime(row.Appointment_Date__c, row.Appointment_Time__c),
                    visitButtonLabel    : row.Appointment_Status__c === 'Patient Visited' ? 'Marked'       : 'Mark Visited',
                    visitBtnClass    : row.Appointment_Status__c === 'Patient Visited' ? 'darkTableBtnMarked' : 'darkTableBtnVisit',
                    //visitButtonVariant  : row.Appointment_Status__c === 'Patient Visited' ? 'success'      : 'brand',
                    isVisited           : row.Appointment_Status__c === 'Patient Visited',
                }));
                this.showBookedAppointments = true;
                this.showAppointmentView    = false;
            })
            .catch(error => this.showToast('Error', error.body.message, 'error'));
    }

    formatAppointmentDateTime(dateValue, timeValue) {
        if (!dateValue || !timeValue) return '';
        try {
            const totalMs  = parseInt(timeValue, 10);
            const totalMin = Math.floor(totalMs / 60000);
            let   hours    = Math.floor(totalMin / 60);
            let   minutes  = totalMin % 60;
            let   endHour  = hours;
            let   endMin   = minutes + 25;
            if (endMin >= 60) { endHour++; endMin -= 60; }
            const sAp = hours   >= 12 ? 'PM' : 'AM';
            const eAp = endHour >= 12 ? 'PM' : 'AM';
            hours    = hours    % 12 || 12;
            endHour  = endHour  % 12 || 12;
            return `${dateValue} at ${hours}:${String(minutes).padStart(2,'0')} ${sAp} to ${endHour}:${String(endMin).padStart(2,'0')} ${eAp}`;
        } catch { return ''; }
    }

    handleBookedRowAction(event) {
        const { action, row } = event.detail;
        if (action.name === 'visited') {
            // AFTER
            markPatientVisited({ appointmentId: row.Id })
                .then(() => {
                    this.showToast('Success', 'Patient marked as visited', 'success');
                    // Instantly update only that one row — no flicker, no reload
                    this.bookedAppointments = this.bookedAppointments.map(apt =>
                        apt.Id === row.Id
                            ? { ...apt,
                                visitButtonLabel   : 'Marked',
                                visitButtonVariant : 'success',
                                isVisited          : true,
                                Appointment_Status__c: 'Patient Visited' }
                            : apt
                    );

                    // Silently sync with server in background
                    refreshApex(this._wiredBookedResult);
                })
                .catch(error => this.showToast('Error', error.body.message, 'error'));
            return;
        }
        if (action.name === 'view') {
            this.selectedAppointment = {
                ...row,
                formattedDateTime: this.formatAppointmentDateTime(row.Appointment_Date__c, row.Appointment_Time__c),
            };
            this.showAppointmentView    = true;
            this.showBookedAppointments = false;
        }
    }
    handleViewClick(event) {
        const id  = event.currentTarget.dataset.id;
        const row = this.bookedAppointments.find(r => r.Id === id);
        if (!row) return;
        this.selectedAppointment = {
            ...row,
            formattedDateTime: this.formatAppointmentDateTime(
                row.Appointment_Date__c,
                row.Appointment_Time__c
            ),
        };
        this.showAppointmentView    = true;
        this.showBookedAppointments = false;
    }

    handleVisitClick(event) {
        const id  = event.currentTarget.dataset.id;
        const row = this.bookedAppointments.find(r => r.Id === id);
        if (!row || row.isVisited) return;
        markPatientVisited({ appointmentId: id })
            .then(() => {
                this.showToast('Success', 'Patient marked as visited', 'success');
                this.bookedAppointments = this.bookedAppointments.map(apt =>
                    apt.Id === id
                        ? { ...apt,
                            visitButtonLabel : 'Marked',
                            visitBtnClass    : 'darkTableBtnMarked',
                            isVisited        : true,
                            Appointment_Status__c: 'Patient Visited' }
                        : apt
                );
                refreshApex(this._wiredBookedResult);
            })
            .catch(error => this.showToast('Error', error.body.message, 'error'));
    }

    closeAppointmentView() {
        this.showAppointmentView    = false;
        this.showBookedAppointments = true;
    }

    // ═════════════════════════════════════════
    // UTILITY
    // ═════════════════════════════════════════
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}