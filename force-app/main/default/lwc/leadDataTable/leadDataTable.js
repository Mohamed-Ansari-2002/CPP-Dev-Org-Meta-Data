import { LightningElement, wire, track } from 'lwc';
import getAllLeads from "@salesforce/apex/LeadController.getAllLeads";

import { subscribe, MessageContext } from 'lightning/messageService';
import { refreshApex } from '@salesforce/apex';
import REFRESH_CHANNEL from '@salesforce/messageChannel/RefreshMessageChannel__c';

const COLS = [
    { 
        label: "Name", 
        fieldName: "Name",
        type: "text",
    },

    { label: "Company", fieldName: "Company" },
    { label: "Status", fieldName: "Status" },
    { label: "Lead Source", fieldName: "LeadSource" }
]

export default class LeadDataTable extends LightningElement {

    columns = COLS;
    isLoading = true;

    @track wiredAllLeads = []; // Holds all data from DB
    @track pagedData = [];  // Holds only data for current page
    pageNumber = 1;
    pageSize = 12;

    wiredRefreshResult; //For RefreshApex
    subscription = null;

    @wire(MessageContext) messageContext;

    @wire(getAllLeads)
    wiredLeads(result){
        this.wiredRefreshResult = result

        if(result.data){
            this.wiredAllLeads = result.data;
            this.isLoading = false;
        }

        if(result.error){
            console.log("Error in wiredLead : " + result.error.body.message);
            this.isLoading = false;
            this.wiredAllLeads = [];
        }

        this.pageNumber = 1; // Reset to page 1 on new search
        this.updatePagination();
    }

    connectedCallback() {
        this.subscribeToMessageChannel();
    }

    subscribeToMessageChannel(){
        if(!this.subscription){
            this.subscription = subscribe(this.messageContext, REFRESH_CHANNEL, (payload) => this.handleMessage(payload));
        }
    }

    handleMessage(payload){
        if(payload.message === 'refresh'){
            refreshApex(this.wiredRefreshResult);
        }
    }

    // --- Pagination Logic ---
    get totalPages() {
        return Math.max(1, Math.ceil(this.wiredAllLeads.length / this.pageSize));
    }
    
    updatePagination() {
        const start = (this.pageNumber - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.pagedData = this.wiredAllLeads.slice(start, end);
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