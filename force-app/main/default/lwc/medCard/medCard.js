import { LightningElement, api, track } from 'lwc';

export default class MedCard extends LightningElement {
    @api medication;
    @track isChecked = false;

    connectedCallback() {
        this.isChecked = false;
    }

    get rowClass() {
        return this.isChecked ? 'med-row med-row--checked' : 'med-row';
    }

    handleChange(event) {
        this.isChecked = event.target.checked;
        this.dispatchEvent(new CustomEvent('checked', {
            detail: { medId: this.medication.Id, checked: this.isChecked }
        }));
    }
}