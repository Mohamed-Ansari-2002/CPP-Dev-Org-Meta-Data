import { LightningElement } from 'lwc';
export default class CaseStudyNavigation extends LightningElement {

    handleSelect(event) {
        const selectedItem = event.detail.name;
        console.log('You have Selected: ' + selectedItem);

        const eventRef = new CustomEvent('navigate', {detail: selectedItem});
        this.dispatchEvent(eventRef);
    }
}