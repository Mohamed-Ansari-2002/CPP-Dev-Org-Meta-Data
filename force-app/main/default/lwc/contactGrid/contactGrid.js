import { LightningElement, api } from 'lwc';

export default class ContactGrid extends LightningElement {

    @api conList;

    handleClick(event) {
        //It will get the reference of <tr> that have been clicked.
        const trRef = event.currentTarget;  //Fetch the current tr, its change by current value.

        //use get attribute method to fetch the value of custom attribute.
        const contactId = trRef.getAttribute("data-sid");   //getAttribute() => Part of LightningElement.
        console.log('ContactId : ' + contactId);

        const eventRef = new CustomEvent("contactclick", { detail: contactId });
        this.dispatchEvent(eventRef);
    }
}