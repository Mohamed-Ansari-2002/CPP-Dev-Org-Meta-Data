import { LightningElement, api } from 'lwc';

export default class InventoryRow extends LightningElement {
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

    get rowClass() {
        if (this.row?.expiryStatus === 'EXPIRED') return 'inv-row inv-row--expired';
        if (this.row?.stockStatus  === 'OUT')     return 'inv-row inv-row--out';
        if (this.row?.expiryStatus === 'WARNING'
         || this.row?.stockStatus  === 'LOW')     return 'inv-row inv-row--warn';
        return 'inv-row';
    }

    get stockClass() {
        if (this.row?.stockStatus === 'OUT') return 'stock-num stock-num--out';
        if (this.row?.stockStatus === 'LOW') return 'stock-num stock-num--low';
        return 'stock-num stock-num--ok';
    }

    get stockBarStyle() {
        const qty = this.row?.batch?.Stock_Quantity__c ?? 0;
        const pct = Math.min(100, (qty / 100) * 100);
        const color = this.row?.stockStatus === 'OUT' ? '#ef4444'
                    : this.row?.stockStatus === 'LOW' ? '#f59e0b' : '#10b981';
        return `width:${pct}%;background:${color}`;
    }

    get stockBadgeClass() {
        if (this.row?.stockStatus === 'OUT') return 'badge badge--danger';
        if (this.row?.stockStatus === 'LOW') return 'badge badge--warning';
        return 'badge badge--ok';
    }

    get stockLabel() {
        if (this.row?.stockStatus === 'OUT') return 'Out of stock';
        if (this.row?.stockStatus === 'LOW') return 'Low stock';
        return 'In stock';
    }

    get expiryBadgeClass() {
        if (this.row?.expiryStatus === 'EXPIRED') return 'badge badge--danger';
        if (this.row?.expiryStatus === 'WARNING') return 'badge badge--warning';
        return '';
    }

    get expiryLabel() {
        if (this.row?.expiryStatus === 'EXPIRED') return 'Expired';
        if (this.row?.expiryStatus === 'WARNING')
            return `Expires in ${this.row.daysToExpiry}d`;
        return '';
    }

    get expiryClass() {
        if (this.row?.expiryStatus === 'EXPIRED') return 'expiry-cell expiry-cell--danger';
        if (this.row?.expiryStatus === 'WARNING') return 'expiry-cell expiry-cell--warn';
        return 'expiry-cell';
    }

    handleOrder() {
        this.dispatchEvent(new CustomEvent('orderrequest', {
            detail: { row: this.row }
        }));
    }
}