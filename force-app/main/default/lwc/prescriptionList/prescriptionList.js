import { LightningElement, wire, track, api } from 'lwc';
import getTodaysPrescriptions from '@salesforce/apex/PharmacistController.getTodaysPrescriptions';
import { refreshApex } from '@salesforce/apex';

export default class PrescriptionList extends LightningElement {
    @track searchTerm = '';
    @track filterType = 'PatientName';

    isLoading = false;
    prescriptions = [];
    _debounceTimer;

    _wiredResult;

    @wire(getTodaysPrescriptions, { searchTerm: '$searchTerm', filterType: '$filterType' })
    wiredPrescriptions(result) {
        this.isLoading = false;
        this._wiredResult = result;
        const { data, error } = result;
        if (data) {
            this.prescriptions = data.map(rx => ({
                ...rx,
                patientId: rx.Patient__r?.Name || 'No ID',
                patientFullName: [
                    rx.Patient__r?.First_Name__c,
                    rx.Patient__r?.Last_Name__c
                ].filter(Boolean).join(' ') || 'Unknown Patient'
            }));
        } else if (error) {
            console.error('Error fetching prescriptions:' + error);
        }
    }

    get isEmpty() {
        return this.prescriptions.length === 0;
    }

    handleInventoryClick() {
        this.dispatchEvent(new CustomEvent('openinventory'));
    }

    handleFilterChange(event) {
        this.isLoading = true;
        this.filterType = event.target.value;
        console.log('Filter Type: ' + this.filterType);
    }

    handleSearch(event) {
        clearTimeout(this._debounceTimer);
        const val = event.target.value;
        console.log('Value: ' + val);
        this._debounceTimer = setTimeout(() => {
            this.isLoading = true;
            this.searchTerm = val;
        }, 350);
    }

    handleViewClick(event) {
        const { id, name } = event.currentTarget.dataset;
        this.dispatchEvent(new CustomEvent('viewprescription', {
            detail: { prescriptionId: id, prescriptionName: name }
        }));
    }

    @api
    refreshList() {
        this.isLoading = true;
        refreshApex(this._wiredResult)
            .then(() => { this.isLoading = false; })
            .catch(err => {
                this.isLoading = false;
                console.error('Refresh failed:' + err);
            });
    }
}