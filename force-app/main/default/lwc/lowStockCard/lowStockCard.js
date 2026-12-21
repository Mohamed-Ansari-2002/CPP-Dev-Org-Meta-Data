import { LightningElement, api } from 'lwc';

export default class LowStockCard extends LightningElement {
    @api row;

    get supplierName() {
        return this.row?.batch?.Supplier__r?.Name ?? '—';
    }

    get lscIconWrapClass() {
        return this.row?.stockStatus === 'OUT'
            ? 'lsc-icon-wrap lsc-icon-wrap--out'
            : 'lsc-icon-wrap';
    }

    get lscStockClass() {
        return this.row?.stockStatus === 'OUT'
            ? 'lsc-stock-num lsc-stock-num--out'
            : 'lsc-stock-num lsc-stock-num--low';
    }

    get stockLabel() {
        return this.row?.stockStatus === 'OUT' ? 'Out of stock' : 'Low stock';
    }

    handleOrder() {
        this.dispatchEvent(new CustomEvent('orderrequest', {
            detail: { row: this.row }
        }));
    }
}