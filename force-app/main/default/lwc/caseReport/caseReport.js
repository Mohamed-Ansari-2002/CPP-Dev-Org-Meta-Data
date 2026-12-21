import { LightningElement, wire, track } from 'lwc';
import getAllCases from '@salesforce/apex/CaseController.getAllCases';
import getNewCases from '@salesforce/apex/CaseController.getNewCases';
import getClosedCases from '@salesforce/apex/CaseController.getClosedCases';
import getCasesByAccountId from '@salesforce/apex/CaseController.getCasesByAccountId';

export default class CaseReport extends LightningElement {

    @track caseList = [];
    @track pagedData = [];  // Holds only data for current page

    pageNumber = 1;
    pageSize = 10;

    //Initialize as undefined so the wire doesn't fire automatically on load
    accountId = undefined;

    constructor(){
        super();
        this.loadAllCases();
    }

    @wire(getCasesByAccountId, { accountId: '$accountId' })
    wiredCases({ data, error }) {
        if (data) {
            this.caseList = data;

            this.pageNumber = 1;
            this.updatePagination();
        }

        if (error) {
            console.log('Error Occured in wiredCases: ' + error.body.message);
        }
    }

    loadAllCases() {
        getAllCases()
            .then(result => {
                this.caseList = result;
                
                this.pageNumber = 1;
                this.updatePagination();
            })
            .catch(error => {
                console.log("Error in Fetch All Cases: " + error.body.message);
            })
    }

    loadNewStatus() {
        getNewCases()
            .then(result => {
                this.caseList = result;

                this.pageNumber = 1;
                this.updatePagination();
            })
            .catch(error => {
                console.log("Error in New Status: " + error.body.message);
            })
    }

    loadClosedStatus() {
        getClosedCases()
            .then(result => {
                this.caseList = result;

                this.pageNumber = 1;
                this.updatePagination();
            })
            .catch(error => {
                console.log("Error in Closed Status: " + error.body.message);
            })
    }

    handleFilter(event) {
        this.accountId = event.detail;
        console.log('AccountId from Case Report : ' + this.accountId);
    }

    // --- Pagination Logic ---
    get totalPages() {
        return Math.max(1, Math.ceil(this.caseList.length / this.pageSize));
    }

    updatePagination() {
        const start = (this.pageNumber - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.pagedData = this.caseList.slice(start, end);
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