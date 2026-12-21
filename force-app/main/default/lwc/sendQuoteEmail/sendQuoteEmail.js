import { LightningElement, api, wire, track } from 'lwc';
import getRelatedContacts from '@salesforce/apex/QuoteEmailController.getRelatedContacts';
import sendQuoteEmail from '@salesforce/apex/QuoteEmailController.sendQuoteEmail';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';

export default class SendQuoteEmail extends LightningElement {

    @api recordId; // Automatically gets Quote ID
    @track contactOptions = [];
    selectedContactId;
    subject = 'Your Quote is Ready';
    body = '<p>Hello, please find the attached quote for your review.</p>';

    @wire(getRelatedContacts, { quoteId: '$recordId' })
    wiredContacts({ error, data }) {
        if (data) {
            this.contactOptions = data.map(con => ({
                label: `${con.Name} (${con.Email})`,
                value: con.Id
            }));
        }
    }

    handleContactChange(event) { this.selectedContactId = event.detail.value; }
    handleSubjectChange(event) { this.subject = event.detail.value; }
    handleBodyChange(event) { this.body = event.detail.value; }

    handleSend() {
        if (!this.selectedContactId) {
            this.showToast('Error', 'Please select a contact', 'error');
            return;
        }

        sendQuoteEmail({
            quoteId: this.recordId,
            contactId: this.selectedContactId,
            subject: this.subject,
            body: this.body
        })
            .then(() => {
                this.showToast('Success', 'Email sent and logged!', 'success');
                this.dispatchEvent(new CloseActionScreenEvent());
            })
            .catch(error => {
                this.showToast('Error', error.body.message, 'error');
            });
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    handleCancel() {
        this.dispatchEvent(new CloseActionScreenEvent());
    }
}