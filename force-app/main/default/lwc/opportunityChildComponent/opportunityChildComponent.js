import { api, LightningElement, track, wire } from 'lwc';
import getRecords from '@salesforce/apex/DataTableController.getRecords';

export default class OpportunityChildComponent extends LightningElement {

    @api fieldApiName;
    @api searchValue;
    
    @track allRecords = []; // Holds all data from DB
    @track pagedData = [];  // Holds only data for current page
        
    pageNumber = 1;
    pageSize = 10;
    
    columns = [
        { label : 'Opportunity Name', fieldName: 'Name' },
        { label : 'Account Name', fieldName: 'AccountName' },
        { label : 'Amount', fieldName: 'Amount' },
        { label : 'Stage', fieldName: 'StageName' }
    ]
    
    // Wire: Fetches data whenever searchValue or fieldApiName changes
    @wire(getRecords, { objectName: 'Opportunity', fieldName: '$fieldApiName', searchKey: '$searchValue' })
    wiredAccounts({ data, error }) {
        if (data) {
            this.allRecords = data.map(opp => {
                return{
                    ...opp,
                    AccountName: opp.Account ? opp.Account.Name : 'Not Found!'
                }
            });
            this.pageNumber = 1; // Reset to page 1 on new search
            this.updatePagination();
        } else if (error) {
            console.error('Error:', error);
        }
    }
    
    // --- Pagination Logic ---
    get totalPages() {
        return Math.max(1, Math.ceil(this.allRecords.length / this.pageSize));
    }
    
    updatePagination() {
        const start = (this.pageNumber - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.pagedData = this.allRecords.slice(start, end);
    }
    
    handlePrevious() {
        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.updatePagination();
        }
    }
    
    handleNext() {
        if (this.pageNumber < this.totalPages) {
            this.pageNumber++;
            this.updatePagination();
        }
    }
}