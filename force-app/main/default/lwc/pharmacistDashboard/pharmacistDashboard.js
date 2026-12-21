import { LightningElement, track } from 'lwc';

export default class PharmacistDashboard extends LightningElement {

    @track selectedPrescriptionId = null;
    @track selectedPrescriptionName = '';
    @track dispensingOrderId = null;

    @track showInventory = false;

    get showDispenser() {
        return !!this.selectedPrescriptionId && !this.dispensingOrderId;
    }

    get showCashier() {
        return !!this.dispensingOrderId;
    }

    handleViewPrescription(event) {
        this.selectedPrescriptionId = event.detail.prescriptionId;
        this.selectedPrescriptionName = event.detail.prescriptionName;
        console.log('Selected Prescription Id: ' + this.selectedPrescriptionId);
        console.log('Selected Prescription Name: ' + this.selectedPrescriptionName);
    }

    handleOpenInventory() { this.showInventory = true; }
    handleCloseInventory() { this.showInventory = false; }

    handleBack() {
        this.selectedPrescriptionId = null;
        this.selectedPrescriptionName = '';
    }

    handleDispensed(event) {
        this.dispensingOrderId = event.detail.dispensingOrderId;
    }

    handlePaymentComplete() {
        this.selectedPrescriptionId = null;
        this.selectedPrescriptionName = '';
        this.dispensingOrderId = null;

        setTimeout(() => {
            const listComponent = this.template.querySelector('c-prescription-list');
            if (listComponent) {    //Basically passing via child with triggering the refreshapex.
                listComponent.refreshList();
            }
        }, 0);
    }
}