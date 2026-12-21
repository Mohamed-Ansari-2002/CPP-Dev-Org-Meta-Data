import { LightningElement, wire } from 'lwc';
import getAccounts from '@salesforce/apex/CaseStudyController.getAccounts';

export default class AccountFilter extends LightningElement {

    options;

    @wire(getAccounts)
    wiredAccounts({ data }) {
        if (data) {
            this.options = [];
            data.forEach((acc) => {
                const obj = {
                    label: acc.Name,
                    value: acc.Id
                };
                this.options.push(obj);
            });
        }
    }

    handleChange(event) {
        const item = event.target.value;
        console.log('You have selected : ' + item);

        const eventRef = new CustomEvent('filter', {detail: item});
        this.dispatchEvent(eventRef);
    }
}