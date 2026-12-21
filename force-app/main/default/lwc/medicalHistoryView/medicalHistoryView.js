import { LightningElement, api, wire } from 'lwc';
import tokens from 'c/uiTokens';
import getMedicalRecord from '@salesforce/apex/ExpCloudCareProviderController.getMedicalRecord';

export default class MedicalHistoryView extends LightningElement {
    static stylesheets = [tokens];

    @api patientId;

    record;
    aiAnalysis;
    medications = [];
    isLoading = true;
    hasError = false;
    errorMessage = '';

    @wire(getMedicalRecord, { patientId: '$patientId' })
    wiredRecord({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.hasError = false;
            this.record = data.medicalRecord;
            this.aiAnalysis = data.aiAnalysis;
            this.medications = data.medicationList || [];
        } else if (error) {
            this.hasError = true;
            this.errorMessage = (error.body && error.body.message) || 'Unable to load medical history.';
        }
    }

    get patientName() {
        return this.record && this.record.Patient__r ? this.record.Patient__r.Name : '—';
    }

    get visitDate() {
        if (!this.record || !this.record.Visit_Date__c) return '—';
        return new Date(this.record.Visit_Date__c).toLocaleString(undefined, {
            dateStyle: 'medium', timeStyle: 'short'
        });
    }

    get hasMedications() {
        return this.medications && this.medications.length > 0;
    }

    handleClose() {
        this.dispatchEvent(new CustomEvent('close'));
    }
}