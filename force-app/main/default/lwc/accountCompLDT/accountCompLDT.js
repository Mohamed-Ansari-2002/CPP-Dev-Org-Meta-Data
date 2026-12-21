import { LightningElement, wire } from 'lwc';
import getAccounts from "@salesforce/apex/AccountController.getAccounts"
import deleteAccount from "@salesforce/apex/AccountController.deleteAccount"
import { refreshApex } from '@salesforce/apex'; //works with only wire.

import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { _showToast } from 'c/utility';

import { deleteRecord } from 'lightning/uiRecordApi';   //Alternate to Apex Delete Method.

const COLS = [
    { label: 'Name', type: 'text', fieldName: 'Name' },
    { label: 'Type', type: 'text', fieldName: 'Type' },
    { label: 'Annual Revenue', type: 'currency', fieldName: 'AnnualRevenue' },
    { label: 'Rating', type: 'text', fieldName: 'Rating' }
]

export default class AccountCompLDT extends LightningElement {

    @wire(getAccounts) wiredAccounts;
    columnsList = COLS;
    accountId;

    handleRowSelection(event) {
        const rows = event.detail.selectedRows;
        if (rows.length > 0) {    //As a Best Practice
            this.accountId = rows[0].Id;
            console.log('You have Selected ' + this.accountId);
        }
    }

    handleClick() {
        // deleteAccount({ sid: this.accountId })
        deleteRecord(this.accountId)
            .then(() => {
                // alert('Record has been deleted successfully!');
                this.displayToast('COMPLETE', 'Record has been deleted successfully', 'success');
                //get the reference of lightning-datatable
                const ldtRef = this.template.querySelector('lightning-datatable');

                //Assign selectedRows to an empty array.
                ldtRef.selectedRows = [];
                refreshApex(this.wiredAccounts);
            })
            .catch(error => {
                // alert(error.body.message);
                _showToast(this, 'INCOMPLETE', error.body.message, 'error');
            })
    }

    displayToast(title, message, variant){
        const eventRef = new ShowToastEvent({title, message, variant}); 
        this.dispatchEvent(eventRef);
    }

}