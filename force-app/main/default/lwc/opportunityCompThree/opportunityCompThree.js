import { LightningElement, track } from 'lwc';
import getWonOpportunities from '@salesforce/apex/OpportunityController.getWonOpportunities';
import getLostOpportunities from '@salesforce/apex/OpportunityController.getLostOpportunities';
import getAllOpportunities from '@salesforce/apex/OpportunityController.getAllOpportunities';
export default class OpportunityCompThree extends LightningElement {

    @track oppList = [];
    @track pagedData = [];  // Holds only data for current page

    pageNumber = 1;
    pageSize = 10;

    constructor() {
        super();
        this.loadAllDeals();
    }

    loadAllDeals() {
        getAllOpportunities()
            .then((result) => {
                this.oppList = result;

                this.pageNumber = 1; // Reset to page 1 on new search
                this.updatePagination();
            })
            .catch((error) => {
                alert(JSON.stringify(error.body.message));
            })
    }

    loadWonDeals() {
        getWonOpportunities()
            .then((result) => {
                this.oppList = result;

                this.pageNumber = 1; // Reset to page 1 on new search
                this.updatePagination();
            })
            .catch((error) => {
                alert(JSON.stringify(error.body.message));
            })
    }

    loadLostDeals() {
        getLostOpportunities()
            .then((result) => {
                this.oppList = result;

                this.pageNumber = 1; // Reset to page 1 on new search
                this.updatePagination();
            })
            .catch((error) => {
                alert(JSON.stringify(error.body.message));
            })
    }

    // --- Pagination Logic ---
    get totalPages() {
        return Math.max(1, Math.ceil(this.oppList.length / this.pageSize));
    }

    updatePagination() {
        const start = (this.pageNumber - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.pagedData = this.oppList.slice(start, end);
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