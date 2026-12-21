import { LightningElement, api } from 'lwc';
import tokens from 'c/uiTokens';

export default class AppointmentQueueList extends LightningElement {
    static stylesheets = [tokens];

    @api isLoading = false;
    _appointments = [];

    @api
    get appointments() {
        return this._appointments;
    }
    set appointments(value) {
        this._appointments = (value || []).map((appt) => ({
            id: appt.Id,
            patientId: appt.Patient__c,
            title: appt.Patient__r ? appt.Patient__r.Name : 'Unknown Patient',
            subtitle: this.formatDate(appt.Appointment_Date__c),
            meta: appt.Dermatologist__r && appt.Dermatologist__r.Availability_Status__c
                ? `Your status: ${appt.Dermatologist__r.Availability_Status__c}`
                : null
        }));
    }

    formatDate(value) {
        if (!value) return 'Date not set';
        const d = new Date(value);
        return d.toLocaleString(undefined, {
            weekday: 'short', month: 'short', day: 'numeric',
            hour: '2-digit', minute: '2-digit'
        });
    }

    get hasAppointments() {
        return this._appointments.length > 0;
    }

    get isEmpty() {
        return !this.isLoading && this._appointments.length === 0;
    }

    get skeletonRows() {
        return [1, 2, 3];
    }

    handleSelect(event) {
        const { recordId } = event.detail;
        const appt = this._appointments.find((a) => a.id === recordId);
        if (!appt) return;
        this.dispatchEvent(new CustomEvent('appointmentopen', {
            detail: { appointmentId: appt.id, patientId: appt.patientId }
        }));
    }
}