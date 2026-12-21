import { LightningElement, api, wire } from 'lwc';
import tokens from 'c/uiTokens';
import getPatientInfoView from '@salesforce/apex/ExpCloudCareProviderController.getPatientInfoView';
import getMedicines from '@salesforce/apex/ExpCloudCareProviderController.getMedicines';
import savePrescription from '@salesforce/apex/ExpCloudCareProviderController.savePrescription';
import createMedicalRecord from '@salesforce/apex/ExpCloudCareProviderController.createMedicalRecord';
import completeAppointment from '@salesforce/apex/ExpCloudCareProviderController.completeAppointment';

export default class PatientWorkspace extends LightningElement {
    static stylesheets = [tokens];

    @api appointmentId;
    @api patientId;

    imageAnalysis;
    medicines = [];
    isLoadingInfo = true;
    isSaving = false;

    @wire(getPatientInfoView, { patientId: '$patientId' })
    wiredInfo({ data, error }) {
        this.isLoadingInfo = false;
        if (data) {
            this.imageAnalysis = data;
        } else if (error) {
            this.notify('error', (error.body && error.body.message) || 'Unable to load patient analysis.');
        }
    }

    @wire(getMedicines)
    wiredMedicines({ data }) {
        if (data) this.medicines = data;
    }

    get patientRecord() {
        if (!this.imageAnalysis) return {};
        return {
            Name: this.imageAnalysis.Patient__r ? this.imageAnalysis.Patient__r.Name : null,
            First_Name__c: this.imageAnalysis.Patient__r ? this.imageAnalysis.Patient__r.First_Name__c : null,
            Last_Name__c: this.imageAnalysis.Patient__r ? this.imageAnalysis.Patient__r.Last_Name__c : null,
            Age__c: this.imageAnalysis.Patient__r ? this.imageAnalysis.Patient__r.Age__c : null,
            Gender__c: this.imageAnalysis.Patient__r ? this.imageAnalysis.Patient__r.Gender__c : null,
            Blood_Group__c: this.imageAnalysis.Patient__r ? this.imageAnalysis.Patient__r.Blood_Group__c : null,
            Phone__c: this.imageAnalysis.Patient__r ? this.imageAnalysis.Patient__r.Phone__c : null,
            Email__c: this.imageAnalysis.Patient__r ? this.imageAnalysis.Patient__r.Email__c : null,
            Emergency_Contact__c: this.imageAnalysis.Patient__r ? this.imageAnalysis.Patient__r.Emergency_Contact__c : null
        };
    }

    handleClose() {
        this.dispatchEvent(new CustomEvent('close'));
    }

    notify(type, message) {
        this.dispatchEvent(new CustomEvent('notify', { detail: { type, message } }));
    }

    async handleSaveAndComplete() {
        const diagnosisForm = this.refs.diagnosisForm;
        const prescriptionBuilder = this.refs.prescriptionBuilder;

        const diagnosisValid = diagnosisForm.isValid();
        const prescriptionValid = prescriptionBuilder.isValid();

        if (!diagnosisValid || !prescriptionValid) {
            this.notify('error', 'Please complete the diagnosis, treatment plan, and prescription details before saving.');
            return;
        }

        this.isSaving = true;
        try {
            const { diagnosisText, treatmentText } = diagnosisForm.getValues();
            const rows = prescriptionBuilder.getRows();

            const prescriptionId = await savePrescription({
                patientId: this.patientId,
                appointmentId: this.appointmentId,
                medicineRows: JSON.stringify(rows)
            });

            await createMedicalRecord({
                patientId: this.patientId,
                appointmentId: this.appointmentId,
                prescriptionId,
                diagnosisText,
                treatmentText
            });

            await completeAppointment({ appointmentId: this.appointmentId });

            this.notify('success', 'Diagnosis saved and appointment marked complete.');
            this.dispatchEvent(new CustomEvent('completed', { detail: { appointmentId: this.appointmentId } }));
        } catch (e) {
            this.notify('error', (e.body && e.body.message) || 'Something went wrong while saving the record.');
        } finally {
            this.isSaving = false;
        }
    }
}