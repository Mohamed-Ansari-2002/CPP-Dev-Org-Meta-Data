import { LightningElement, api } from 'lwc';
export default class ContactTile extends LightningElement {

    @api contact;

    handleClick() {
        console.log("Selected ContactId from Tile: " + this.contact.Id);

        const eventRef = new CustomEvent("contactclick", {
            bubbles: true,
            composed: true,
            detail: this.contact.Id
        });
        this.dispatchEvent(eventRef);
    }

}