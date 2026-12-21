import { LightningElement, api } from 'lwc';

export default class InventoryAlerts extends LightningElement {
    @api summary;

    get hasExpired()  { return this.summary?.totalExpired  > 0; }
    get hasExpiring() { return this.summary?.totalExpiring > 0; }
    get hasLow()      { return this.summary?.totalLow      > 0; }

    get allClear() {
        return !this.hasExpired && !this.hasExpiring && !this.hasLow;
    }

    handleOrder(event) {
        this.dispatchEvent(new CustomEvent('orderrequest', {
            detail: event.detail
        }));
    }
}