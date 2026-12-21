import { LightningElement, api } from 'lwc';
import tokens from 'c/uiTokens';

const MAX_LEN = 1000;

export default class DiagnosisTreatmentForm extends LightningElement {
    static stylesheets = [tokens];

    @api disabled = false;

    diagnosisText = '';
    treatmentText = '';
    touched = false;
    maxLen = MAX_LEN;

    handleDiagnosisInput(event) {
        this.diagnosisText = event.target.value;
        this.touched = true;
    }

    handleTreatmentInput(event) {
        this.treatmentText = event.target.value;
        this.touched = true;
    }

    get diagnosisCount() {
        return `${this.diagnosisText.length}/${MAX_LEN}`;
    }

    get treatmentCount() {
        return `${this.treatmentText.length}/${MAX_LEN}`;
    }

    get diagnosisInvalid() {
        return this.touched && !this.diagnosisText.trim();
    }

    get treatmentInvalid() {
        return this.touched && !this.treatmentText.trim();
    }

    /**
     * Public API consumed by the parent via lwc:ref at save time.
     */
    @api
    getValues() {
        return {
            diagnosisText: this.diagnosisText.trim(),
            treatmentText: this.treatmentText.trim()
        };
    }

    @api
    isValid() {
        this.touched = true;
        return !!this.diagnosisText.trim() && !!this.treatmentText.trim();
    }

    @api
    reset() {
        this.diagnosisText = '';
        this.treatmentText = '';
        this.touched = false;
    }
}