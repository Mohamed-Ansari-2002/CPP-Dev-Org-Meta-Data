import { LightningElement, api } from 'lwc';

export default class ExpiryCard extends LightningElement {
    @api row;

    get supplierName() {
        return this.row?.batch?.Supplier__r?.Name ?? '—';
    }

    get formattedExpiry() {
        const d = this.row?.batch?.Expiry_Date__c;
        if (!d) return '—';
        return new Date(d).toLocaleDateString('en-IN', {
            day: '2-digit', month: 'short', year: 'numeric'
        });
    }

    handleOrder() {
        this.dispatchEvent(new CustomEvent('orderrequest', {
            detail: { row: this.row }
        }));
    }
}