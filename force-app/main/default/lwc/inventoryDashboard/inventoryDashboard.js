import { LightningElement, track, wire } from 'lwc';
import { refreshApex }   from '@salesforce/apex';
import getAlertSummary   from '@salesforce/apex/InventoryController.getAlertSummary';

export default class InventoryDashboard extends LightningElement {
    @track activeTab      = 'all';
    @track showOrderPanel = false;
    @track selectedRow    = null;
    @track summary        = null;
    _wiredSummary;

    @wire(getAlertSummary)
    wiredSummary(result) {
        this._wiredSummary = result;
        if (result.data) this.summary = result.data;
    }

    get summaryLoaded() { return !!this.summary; }
    get isAllView()     { return this.activeTab === 'all'; }
    get isAlertView()   { return this.activeTab === 'alerts'; }

    get allTabClass() {
        return this.activeTab === 'all'
            ? 'tab-btn tab-btn--active' : 'tab-btn';
    }

    get alertTabClass() {
        return this.activeTab === 'alerts'
            ? 'tab-btn tab-btn--active' : 'tab-btn';
    }

    showAll()    { this.activeTab = 'all';    this.showOrderPanel = false; }
    showAlerts() { this.activeTab = 'alerts'; this.showOrderPanel = false; }

    handleShowExpired()  { this.activeTab = 'alerts'; }
    handleShowExpiring() { this.activeTab = 'alerts'; }
    handleShowLow()      { this.activeTab = 'alerts'; }

    handleOrderRequest(event) {
        this.selectedRow    = event.detail.row;
        this.showOrderPanel = true;
    }

    handleOrderComplete() {
        this.showOrderPanel = false;
        this.selectedRow    = null;
        refreshApex(this._wiredSummary);
    }

    handleOrderCancel() {
        this.showOrderPanel = false;
        this.selectedRow    = null;
    }

    handleRefresh() {
        refreshApex(this._wiredSummary);
        this.template.querySelector('c-inventory-table')
            ?.refresh();
    }

    handleClose() {
        this.dispatchEvent(new CustomEvent('close'));
    }
}