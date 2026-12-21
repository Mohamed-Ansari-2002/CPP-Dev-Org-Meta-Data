import { LightningElement, wire } from 'lwc';

//LMS Step-1
import { subscribe, MessageContext } from 'lightning/messageService';
import CMC from '@salesforce/messageChannel/ContactMessageChannel__c';

//Aware of MetaData and Check Compile time error.
import CITY from '@salesforce/schema/Contact.MailingCity';
import COUNTRY from '@salesforce/schema/Contact.MailingCountry';

import { NavigationMixin } from 'lightning/navigation';

export default class ContactDetail extends NavigationMixin(LightningElement) {  //Decorator or wrapper

    //LMS Step-2 wire MessageContext with the property.
    @wire(MessageContext) msgContext;
    selectedContactId;

    city = CITY;
    country = COUNTRY;

    viewRecord() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.selectedContactId,
                objectApiName: 'Contact',
                actionName: 'view'
            }
        });
    }

    editRecord() {
        this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
                recordId: this.selectedContactId,
                objectApiName: 'Contact',
                actionName: 'edit'
            }
        });
    }

    //LMS Step-3 Register for an event
    connectedCallback() {
        subscribe(this.msgContext, CMC, (message) => {
            this.selectedContactId = message.conId
            console.log("from connected call back " + this.selectedContactId);
        });
    }

}