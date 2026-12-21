import { LightningElement, api, wire, track } from 'lwc';
import getMedications from '@salesforce/apex/PharmacistController.getMedications';

export default class MedicationDispenser extends LightningElement {
    @api prescriptionId;
    @api prescriptionName;
    @track checkedMedicationIds = new Set();
    @track showCart = false;

    medications = [];
    isLoading = true;

    @wire(getMedications, { prescriptionId: '$prescriptionId' })
    wiredMeds({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.medications = data.map(med => ({
                ...med,
                medicineName: med.Medicine__r?.Name ?? 'Unknown'
            }));
        } else if (error) {
            console.error(error);
        }
    }

    get hasCheckedMeds() {
        return this.checkedMedicationIds.size > 0;
    }

    get checkedMedications() {
        return this.medications.filter(m => this.checkedMedicationIds.has(m.Id));
    }

    handleMedChecked(event) {
        const { medId, checked } = event.detail;
        const updated = new Set(this.checkedMedicationIds);
        if (checked) updated.add(medId);
        else updated.delete(medId);
        this.checkedMedicationIds = updated;
    }

    handleReviewCart() {
        this.showCart = true;
    }

    get checkedCount() {
        return this.checkedMedicationIds.size;
    }

    handleBack() {
        if (this.showCart) {
            this.showCart = false;
            this.checkedMedicationIds = new Set();
        } else {
            this.dispatchEvent(new CustomEvent('back'));
        }
    }

    handleDispensed(event) {
        this.dispatchEvent(new CustomEvent('dispensed', { detail: event.detail }));
    }
}