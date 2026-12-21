import { LightningElement, wire, track } from 'lwc';
import USER_ID from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';

const FIELDS = [
    'User.User_Type__c'
];

export default class CarePointView extends LightningElement {
    @track isDoctor = false;
    @track isReceptionist = false;
    @track isPharmacist = false;
    @track showError = false;

    @wire(getRecord, {
        recordId: USER_ID,
        fields: FIELDS
    })
    wiredUser({ error, data }) {
        if (data) {
            const userType =
                data.fields.User_Type__c.value;
            if (userType === 'Doctor') {
                this.isDoctor = true;
                this.isReceptionist = false;
                this.isPharmacist = false;
                this.showError = false;
            }
            else if (userType === 'Receptionist') {
                this.isDoctor = false;
                this.isReceptionist = true;
                this.isPharmacist = false;
                this.showError = false;
            }
            else if (userType === 'Pharmacist') {
                this.isDoctor = false;
                this.isReceptionist = false;
                this.isPharmacist = true;
                this.showError = false;
            }
            else {
                this.showError = true;
            }
        }
        else if (error) {
            console.error(error);
            this.showError = true;
        }
    }
}