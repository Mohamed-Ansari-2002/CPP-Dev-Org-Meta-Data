import { LightningElement, api, track } from 'lwc';
import getBillForOrder from '@salesforce/apex/PharmacistController.getBillForOrder';
import processPayment  from '@salesforce/apex/PharmacistController.processPayment';
import getBillPDFUrl   from '@salesforce/apex/PharmacistController.getBillPDFUrl';

const POLL_MS  = 3000;
const POLL_MAX = 10;

export default class CashierPanel extends LightningElement {
    @api dispensingOrderId;

    @track bill           = null;
    @track lineItems      = [];
    @track totalTax       = 0;
    @track selectedMethod = '';
    @track discountAmount = 0;
    @track isLoading      = true;
    @track isBillPending  = false;
    @track isProcessing   = false;
    @track isPrinting     = false;

    _pollTimer = null;
    _pollCount = 0;

    connectedCallback()    { this.loadBill(); }
    disconnectedCallback() { this.stopPolling(); }

    loadBill() {
        getBillForOrder({ dispensingOrderId: this.dispensingOrderId })
            .then(result => this.applyBillResult(result))
            .catch(() => {
                this.isLoading     = false;
                this.isBillPending = true;
                this.startPolling();
            });
    }

    applyBillResult(result) {
        this.stopPolling();
        this.bill           = result.bill ?? result;
        this.lineItems      = result.lineItems ?? [];
        this.totalTax       = parseFloat(result.totalTax ?? 0).toFixed(2);
        this.discountAmount = parseFloat(this.bill?.Discount_Amount_Percentage__c ?? 0);
        this.isLoading      = false;
        this.isBillPending  = false;
    }

    startPolling() {
        if (this._pollTimer) return;
        this._pollTimer = setInterval(() => {
            if (++this._pollCount > POLL_MAX) { this.stopPolling(); return; }
            getBillForOrder({ dispensingOrderId: this.dispensingOrderId })
                .then(result => this.applyBillResult(result))
                .catch(() => {});
        }, POLL_MS);
    }

    stopPolling() {
        clearInterval(this._pollTimer);
        this._pollTimer = null;
        this._pollCount = 0;
    }

    get billLoaded()  { return !!this.bill; }
    get isPaid()      { return this.bill?.Payment_Status__c === 'Paid'; }

    get patientName() {
        const f = this.bill?.Patient__r?.First_Name__c ?? '';
        const l = this.bill?.Patient__r?.Last_Name__c  ?? '';
        return (f + ' ' + l).trim();
    }

    get patientInitials() {
        return this.patientName.split(' ')
            .map(w => w[0] ?? '').join('').toUpperCase().slice(0, 2);
    }

    get doctorName() {
        return this.bill?.Appointment__r?.Dermatologist__r?.Name ?? '';
    }

    get grossTotal() {
        const c = parseFloat(this.bill?.Consultation_Fee__c ?? 0);
        const p = parseFloat(this.bill?.Pharmacy_Total__c   ?? 0);
        return (c + p).toFixed(2);
    }

    get netPayable() {
        return Math.max(0,
            parseFloat(this.grossTotal) - parseFloat(this.discountAmount)
        ).toFixed(2);
    }

    get statusBadgeClass() {
        return this.isPaid ? 'status-badge badge--paid' : 'status-badge badge--unpaid';
    }

    methodClass(m) {
        return this.selectedMethod === m
            ? 'method-btn method-btn--sel'
            : 'method-btn';
    }
    get cashClass() { return this.methodClass('Cash'); }
    get cardClass() { return this.methodClass('Card'); }
    get upiClass()  { return this.methodClass('UPI');  }

    get payBtnDisabled() {
        return !this.selectedMethod || this.isProcessing || this.isPaid;
    }

    get payBtnClass() {
        return this.selectedMethod
            ? 'pay-btn pay-btn--ready'
            : 'pay-btn pay-btn--locked';
    }

    handleDiscountChange(event) {
        const v = parseFloat(event.target.value);
        this.discountAmount = isNaN(v) || v < 0 ? 0 : v;
    }

    handleMethodSelect(event) {
        if (this.isPaid) return;
        this.selectedMethod = event.currentTarget.dataset.method;
    }

    handlePayment() {
        if (!this.selectedMethod || this.isPaid) return;
        this.isProcessing = true;

        processPayment({
            billId:         this.bill.Id,
            paymentMethod:  this.selectedMethod,
            discountAmount: parseFloat(this.discountAmount)
        })
        .then(() => getBillForOrder({ dispensingOrderId: this.dispensingOrderId }))
        .then(result => { this.isProcessing = false; this.applyBillResult(result); })
        .catch(() => { this.isProcessing = false; });
    }

    handlePrintBill() {
        if (this.isPrinting) return;
        this.isPrinting = true;

        getBillPDFUrl({ billId: this.bill.Id })
            .then(url => {
                window.open(url, '_blank');
            })
            .catch(error => {
                console.error('Failed to get bill URL:' + error);
            })
            .finally(() => {
                this.isPrinting = false;
            });
    }

    handleNewPatient() {
        this.dispatchEvent(new CustomEvent('paymentcomplete'));
    }
}