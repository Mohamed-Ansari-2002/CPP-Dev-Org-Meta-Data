import { LightningElement, wire } from 'lwc';
import getAllOpportunities from '@salesforce/apex/OpportunityController.getAllOpportunities';
export default class OpportunityComponent extends LightningElement {

    // Implicit call happens with the wire approach. 
    @wire(getAllOpportunities) wiredOpportunities;  //properties injected by framework data, error
}