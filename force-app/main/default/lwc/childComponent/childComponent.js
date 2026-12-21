import { api, LightningElement, track, wire } from 'lwc';
import getRecords from '@salesforce/apex/DataTableController.getRecords';

export default class ChildComponent extends LightningElement {

    @api activeTab;      // Received from Parent
    @api fieldApiName;   // Received from Parent
    @api searchValue;    // Received from Parent

    handleTabChange(event) {
        const selectedTab = event.target.value;
        
        // Tell Parent the user clicked a new tab, so Parent can update the Dropdown Fields
        const eventRef = new CustomEvent('objectchange', {
            detail: { objectName: selectedTab }
        })
        this.dispatchEvent(eventRef);
    }

    


    // //Checking which Tab is in active.
    // handleActiveTab(event){
    //     const selectedObject = event.target.value;
    //     // const selectedObject = this.template.querySelector('lightning-tabset').value;
    //     console.log('Tab Clicked:', selectedObject);

    //     this.activeTab = selectedObject;
    //     this.pageNumber = 1; // Reset page when switching tabs

    //     // Send to parent
    //     this.dispatchEvent(
    //         new CustomEvent('objectchange', {
    //             detail: { objectName: selectedObject } 
    //             //Passing "selectedObject" => Used "objectchange" In Parent Component - Its a Custom Event.
    //         })
    //     );

    //     this.updatePagination();
    // }

    // updatePagination() {
    //     const start = (this.pageNumber - 1) * this.pageSize;
    //     const end = start + this.pageSize;

    //     this.pagedAccounts = this.accountList.slice(start, end);
    //     this.pagedContacts = this.contactList.slice(start, end);
    //     this.pagedOpportunities = this.opportunityList.slice(start, end);
    //     this.pagedCases = this.caseList.slice(start, end);
    // }

    

    

    

    

    // //Search Wire
    // @wire(getRecords, {
    //     objectName: '$objectApiName',   //Passing arguments to Apex Code.
    //     fieldName: '$fieldApiName',
    //     searchKey: '$searchValue'
    // })
    // wiredRecords({ data, error }){
    //     if(error){
    //         console.log('Error: ', error);
    //     }

    //     if(data){
    //         //place returned data into the proper list according to objectApiName
    //         console.log('Search Result:', data);
    //         if (this.objectApiName === 'Account') {
    //             this.accountList = data;
    //         } else if (this.objectApiName === 'Contact') {
    //             this.contactList = data.map(contact => ({
    //                 ...contact,
    //                 AccountName: contact.Account ? contact.Account.Name : ''
    //             }));
    //         } else if (this.objectApiName === 'Opportunity') {
    //             this.opportunityList = data.map(opportunity => ({
    //                 ...opportunity,
    //                 AccountName: opportunity.Account ? opportunity.Account.Name : ''
    //             }));
    //         } else if (this.objectApiName === 'Case') {
    //             this.caseList = data;
    //         }

    //         //update columns and pagination for the active tab
    //         this.pageNumber = 1;
    //         this.updatePagination();
    //     }
    // }

    // //Pagination
    // get totalPages() {
    //     let currentListLength = 0;
    //     if (this.activeTab === 'Account') currentListLength = this.accountList.length;
    //     else if (this.activeTab === 'Contact') currentListLength = this.contactList.length;
    //     else if (this.activeTab === 'Opportunity') currentListLength = this.opportunityList.length;
    //     else if (this.activeTab === 'Case') currentListLength = this.caseList.length;
    //     return Math.max(1, Math.ceil(currentListLength / this.pageSize));
    // }

    // get isPrevDisabled() {
    //     return this.pageNumber === 1;
    // }

    // get isNextDisabled() {
    //     return this.pageNumber >= this.totalPages;
    // }

    // handlePrevious() {
    //     if (this.pageNumber > 1) {
    //         this.pageNumber--;
    //         this.updatePagination();
    //     }
    // }

    // handleNext() {
    //     if (this.pageNumber < this.totalPages) {
    //         this.pageNumber++;
    //         this.updatePagination();
    //     }
    // }
}