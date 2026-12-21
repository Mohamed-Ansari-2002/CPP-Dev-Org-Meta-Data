import { LightningElement, wire } from 'lwc';
import { refreshApex } from '@salesforce/apex';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';
import tokens from 'c/uiTokens';

import getDermatologistStatus from '@salesforce/apex/ExpCloudCareProviderController.getDermatologistStatus';
import getAppointments from '@salesforce/apex/ExpCloudCareProviderController.getAppointments';
import getCompletedAppointments from '@salesforce/apex/ExpCloudCareProviderController.getCompletedAppointments';
import updateAvailability from '@salesforce/apex/ExpCloudCareProviderController.updateAvailability';

const POLL_INTERVAL_MS = 30000;
// TODO: replace 'Login' with the API name of your Experience Cloud login page.
const LOGIN_PAGE_API_NAME = 'Login';
const STORAGE_KEY_ID = 'doc_portal_doctorId';
const STORAGE_KEY_NAME = 'doc_portal_doctorName';
let toastSeq = 0;

export default class DoctorPortalApp extends NavigationMixin(LightningElement) {
    static stylesheets = [tokens];

    isResolvingSession = true;
    view = 'list';        // list | workspace | history
    activeTab = 'queue';  // queue | completed

    doctorName = '';
    dermatologistId;
    availabilityStatus = 'Available';

    selectedAppointmentId;
    selectedPatientId;
    historyPatientId;

    queueAppointments = [];
    completedAppointments = [];
    isLoadingQueue = true;
    isLoadingCompleted = true;

    lastSyncedSeconds = 0;
    toasts = [];

    _wiredQueue;
    _wiredCompleted;
    _pollTimer;
    _tickTimer;

    // Resolves which doctor is using this guest session — from the URL state
    // the login page navigated with, falling back to sessionStorage (e.g. on
    // a manual page refresh where state isn't re-sent).
    @wire(CurrentPageReference)
    getPageRef(pageRef) {
        if (!pageRef) return;

        const stateId = pageRef.state && pageRef.state.doctorId;
        const stateName = pageRef.state && pageRef.state.doctorName;

        if (stateId) {
            this.dermatologistId = stateId;
            this.doctorName = stateName ? decodeURIComponent(stateName) : '';
            sessionStorage.setItem(STORAGE_KEY_ID, this.dermatologistId);
            sessionStorage.setItem(STORAGE_KEY_NAME, this.doctorName);
        } else {
            const cachedId = sessionStorage.getItem(STORAGE_KEY_ID);
            if (cachedId) {
                this.dermatologistId = cachedId;
                this.doctorName = sessionStorage.getItem(STORAGE_KEY_NAME) || '';
            } else {
                this.redirectToLogin();
                return;
            }
        }

        this.isResolvingSession = false;
    }

    @wire(getDermatologistStatus, { dermatologistId: '$dermatologistId' })
    wiredDermatologist({ data }) {
        if (data) {
            this.availabilityStatus = data.Availability_Status__c || 'Available';
            if (data.Name) this.doctorName = data.Name;
        }
    }

    @wire(getAppointments, { dermatologistId: '$dermatologistId' })
    wiredAppointments(result) {
        this._wiredQueue = result;
        if (result.data) {
            this.queueAppointments = result.data;
            this.isLoadingQueue = false;
        } else if (result.error) {
            this.isLoadingQueue = false;
            this.notify('error', 'Unable to load today\u2019s queue.');
        }
    }

    @wire(getCompletedAppointments, { dermatologistId: '$dermatologistId' })
    wiredCompleted(result) {
        this._wiredCompleted = result;
        if (result.data) {
            this.completedAppointments = result.data;
            this.isLoadingCompleted = false;
        } else if (result.error) {
            this.isLoadingCompleted = false;
            this.notify('error', 'Unable to load completed history.');
        }
    }

    connectedCallback() {
        this._tickTimer = setInterval(() => {
            this.lastSyncedSeconds += 1;
        }, 1000);
        this._pollTimer = setInterval(() => this.refreshAll(), POLL_INTERVAL_MS);
    }

    disconnectedCallback() {
        clearInterval(this._tickTimer);
        clearInterval(this._pollTimer);
    }

    refreshAll() {
        if (!this.dermatologistId) return;
        Promise.all([
            this._wiredQueue ? refreshApex(this._wiredQueue) : Promise.resolve(),
            this._wiredCompleted ? refreshApex(this._wiredCompleted) : Promise.resolve()
        ]).then(() => {
            this.lastSyncedSeconds = 0;
        });
    }

    redirectToLogin() {
        sessionStorage.removeItem(STORAGE_KEY_ID);
        sessionStorage.removeItem(STORAGE_KEY_NAME);
        this[NavigationMixin.Navigate]({
            type: 'comm__namedPage',
            attributes: { name: LOGIN_PAGE_API_NAME }
        });
    }

    handleSignOut() {
        this.redirectToLogin();
    }

    get isListView() {
        return this.view === 'list';
    }

    get isWorkspaceView() {
        return this.view === 'workspace';
    }

    get isHistoryView() {
        return this.view === 'history';
    }

    get isQueueTab() {
        return this.activeTab === 'queue';
    }

    get isCompletedTab() {
        return this.activeTab === 'completed';
    }

    handleTabChange(event) {
        this.activeTab = event.detail.tab;
    }

    handleStatusChange(event) {
        const newStatus = event.detail.status;
        const previous = this.availabilityStatus;
        this.availabilityStatus = newStatus;

        updateAvailability({ dermatologistId: this.dermatologistId, statusValue: newStatus })
            .then(() => {
                this.notify('success', `Availability set to ${newStatus}.`);
            })
            .catch((e) => {
                this.availabilityStatus = previous;
                this.notify('error', (e.body && e.body.message) || 'Could not update availability.');
            });
    }

    handleAppointmentOpen(event) {
        this.selectedAppointmentId = event.detail.appointmentId;
        this.selectedPatientId = event.detail.patientId;
        this.view = 'workspace';
    }

    handleHistoryOpen(event) {
        this.historyPatientId = event.detail.patientId;
        this.view = 'history';
    }

    handleWorkspaceClose() {
        this.view = 'list';
        this.selectedAppointmentId = undefined;
        this.selectedPatientId = undefined;
    }

    handleHistoryClose() {
        this.view = 'list';
        this.historyPatientId = undefined;
    }

    handleCompleted() {
        this.activeTab = 'completed';
        this.view = 'list';
        this.selectedAppointmentId = undefined;
        this.selectedPatientId = undefined;
        this.refreshAll();
    }

    handleNotify(event) {
        toastSeq += 1;
        const id = `toast-${toastSeq}`;
        const { type, message } = event.detail;
        this.toasts = [...this.toasts, { id, type, message }];
        setTimeout(() => this.removeToast(id), 4500);
    }

    handleDismissToast(event) {
        this.removeToast(event.detail.id);
    }

    removeToast(id) {
        this.toasts = this.toasts.filter((t) => t.id !== id);
    }

    notify(type, message) {
        this.handleNotify({ detail: { type, message } });
    }
}