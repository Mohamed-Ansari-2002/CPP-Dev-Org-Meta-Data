import { LightningElement, wire } from 'lwc';
import { _showToast } from 'c/utility';
import { publish, MessageContext } from 'lightning/messageService';
import REFRESH_CHANNEL from '@salesforce/messageChannel/RefreshMessageChannel__c';

export default class LeadRecordForm extends LightningElement {

    //Get the Context
    @wire(MessageContext) messageContext;  //LMS

    handleSuccess() {
        _showToast(this, "Success", "Record created successfully", "success", "dismissable");

        const inputFields = this.template.querySelectorAll('lightning-input-field');

        //Loop through them and reset after success.
        if (inputFields) {
            inputFields.forEach(field => {
                field.reset();
            });
        }

        //Publish the signal
        const payLoad = { message: 'refresh' };
        publish(this.messageContext, REFRESH_CHANNEL, payLoad);

        console.log('Signal sent to refresh data!');
    }

    handleError() {
        _showToast(this, "Error", "Something went wrong while saving.", "error", "sticky");
    }
}