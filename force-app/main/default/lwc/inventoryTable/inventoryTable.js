import { LightningElement, wire, track, api } from 'lwc';
import { refreshApex }   from '@salesforce/apex';
import getAllInventory    from '@salesforce/apex/InventoryController.getAllInventory';

export default class InventoryTable extends LightningElement {
    @track searchTerm = '';
    @track rows       = [];
    isLoading         = true;
    _wiredResult;
    _debounce;

    @wire(getAllInventory, { searchTerm: '$searchTerm' })
    wiredInventory(result) {
        console.log('Result: ' + JSON.stringify(result));
        this._wiredResult = result;
        this.isLoading    = false;
        if (result.data) this.rows = result.data;
    }

    get isEmpty() { return this.rows.length === 0 && !this.isLoading; }

    handleSearch(event) {
        clearTimeout(this._debounce);
        const val = event.target.value;
        this._debounce = setTimeout(() => {
            this.isLoading  = true;
            this.searchTerm = val;
        }, 350);
    }

    handleOrder(event) {
        this.dispatchEvent(new CustomEvent('orderrequest', {
            detail: event.detail
        }));
    }

    @api
    refresh() {
        this.isLoading = true;
        refreshApex(this._wiredResult);
    }
}