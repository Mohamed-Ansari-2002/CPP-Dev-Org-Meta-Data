import { LightningElement, api, track } from 'lwc';
import getCartDetails from '@salesforce/apex/PharmacistController.getCartDetails';
import createDispensingOrder from '@salesforce/apex/PharmacistController.createDispensingOrder';
// Import the new method
import confirmDispensingOrder from '@salesforce/apex/PharmacistController.confirmDispensingOrder';

const parseFrequency = (freq) => {
    if (!freq) return 1;
    return freq.split('-')
        .map(n => parseInt(n, 10) || 0)
        .reduce((a, b) => a + b, 0) || 1;
};

const parseDurationDays = (duration) => {
    if (!duration) return 1;
    const lower = duration.toLowerCase().trim();
    const num = parseFloat(lower) || 1;

    if (lower.includes('month')) return Math.round(num * 30);
    if (lower.includes('week')) return Math.round(num * 7);
    if (lower.includes('day')) return Math.round(num);
    return 1;
};

const calcQty = (dosageForm, frequency, duration) => {
    const countBased = ['tablet', 'capsule'];
    const form = (dosageForm ?? '').toLowerCase();
    if (countBased.includes(form)) {
        const perDay = parseFrequency(frequency);
        const days = parseDurationDays(duration);
        return perDay * days;
    }
    return 1;
};

export default class CartSummary extends LightningElement {
    @api checkedMedications = [];
    @api prescriptionId;

    @track cartLines = [];
    @track handoverLines = [];
    @track isSaving = false;
    @track showHandover = false;
    @track showModal = false;

    // NEW TRACKED VARIABLE
    @track currentOrderId = null;

    isLoading = true;

    connectedCallback() {
        this.loadCartData();
    }

    async loadCartData() {
        this.isLoading = true;
        try {
            const medIds = this.checkedMedications.map(m => m.Id);
            const pricingData = await getCartDetails({ medicationIds: medIds });

            this.cartLines = this.checkedMedications.map(med => {
                const info = pricingData.find(p => p.Id === med.Id);

                // All three come from Apex response — not from raw med object
                const dosageForm = info?.DosageForm ?? '';
                const frequency = info?.Frequency ?? '';
                const duration = info?.Duration ?? '';  // ← "1 Month", "5 Days"

                const autoQty = calcQty(dosageForm, frequency, duration);

                return {
                    id: med.Id,
                    medId: med.Id,
                    medicineName: info?.Name ?? med.Name,
                    dosage: info?.Dosage ?? '',   // strength: "100mg"
                    duration: duration,                // duration: "1 Month"
                    frequency: frequency,               // "1-1-1"
                    dosageForm: dosageForm,              // "Tablet"
                    inventoryId: info?.InventoryId ?? null,
                    unitPrice: parseFloat(info?.UnitPrice ?? 0),
                    gstPct: parseFloat(info?.GstPct ?? 0),
                    qty: autoQty,
                    autoQty: autoQty
                };
            });

        } catch (error) {
            console.error('Cart load error:', error);
        } finally {
            this.isLoading = false;
        }
    }

    get displayLines() {
        return this.cartLines.map(line => ({
            ...line,
            lineTotal: (line.unitPrice * line.qty).toFixed(2),
            gstAmount: (line.unitPrice * line.qty * line.gstPct / 100).toFixed(2)
        }));
    }

    get subtotal() { return this.cartLines.reduce((s, l) => s + l.unitPrice * l.qty, 0).toFixed(2); }
    get totalGst() { return this.cartLines.reduce((s, l) => s + l.unitPrice * l.qty * l.gstPct / 100, 0).toFixed(2); }
    get grandTotal() { return (parseFloat(this.subtotal) + parseFloat(this.totalGst)).toFixed(2); }

    handleQty(event) {
        const { id, op } = event.currentTarget.dataset;
        this.cartLines = this.cartLines.map(line => {
            if (line.id !== id) return line;
            const newQty = op === 'inc'
                ? line.qty + 1
                : Math.max(1, line.qty - 1);
            return { ...line, qty: newQty };
        });
    }

    handleManualQty(event) {
        const id = event.currentTarget.dataset.id;
        const val = parseInt(event.target.value, 10);
        this.cartLines = this.cartLines.map(line => {
            if (line.id !== id) return line;
            return { ...line, qty: isNaN(val) || val < 1 ? 1 : val };
        });
    }

    get displayLines() {
        const countBased = ['tablet', 'capsule'];
        return this.cartLines.map(line => ({
            ...line,
            isCountBased: countBased.includes((line.dosageForm ?? '').toLowerCase()),
            lineTotal: (line.unitPrice * line.qty).toFixed(2),
            gstAmount: (line.unitPrice * line.qty * line.gstPct / 100).toFixed(2)
        }));
    }

    handleProceedToHandover() {
        this.isSaving = true;

        const linesPayload = JSON.stringify(
            this.cartLines.map(l => ({
                medId: l.medId,
                qty: l.qty,
                unitPrice: l.unitPrice,
                gstPct: l.gstPct,
                inventoryId: l.inventoryId
            }))
        );

        console.log('Line-Payload: ' + linesPayload);

        createDispensingOrder({
            prescriptionId: this.prescriptionId,
            medicationLinesJson: linesPayload
        })
            .then(orderId => {
                this.currentOrderId = orderId;

                this.handoverLines = this.cartLines.map(line => ({
                    ...line,
                    verified: false,
                    rowClass: 'handover-row'
                }));

                this.isSaving = false;
                this.showHandover = true;
            })
            .catch(error => {
                this.isSaving = false;
                console.error('Failed to prepare order: ' + JSON.stringify(error));
            });
    }

    handleBackToCart() {
        this.showHandover = false;
    }

    get verifiedCount() { return this.handoverLines.filter(l => l.verified).length; }
    get totalCount() { return this.handoverLines.length; }
    get allVerified() { return this.totalCount > 0 && this.handoverLines.every(l => l.verified); }
    get dispenseDisabled() { return !this.allVerified || this.isSaving; }

    get dispenseBtnLabel() {
        return this.allVerified ? 'Mark as Dispensed →' : `Verify all items first (${this.verifiedCount} / ${this.totalCount})`;
    }

    get dispenseBtnClass() {
        return this.allVerified ? 'dispense-btn dispense-btn--ready' : 'dispense-btn dispense-btn--locked';
    }

    handleHandoverTick(event) {
        const id = event.currentTarget.dataset.id;
        this.handoverLines = this.handoverLines.map(line => {
            if (line.id !== id) return line;
            const verified = !line.verified;
            return {
                ...line,
                verified,
                rowClass: verified ? 'handover-row handover-row--verified' : 'handover-row'
            };
        });
    }

    handleDispenseClick() {
        this.showModal = true;
    }

    handleModalCancel() {
        this.showModal = false;
    }

    handleModalConfirm() {
        this.showModal = false;
        this.isSaving = true;
        this.commitDispense();
    }

    commitDispense() {
        console.log('Confirming Order ID: ' + this.currentOrderId);

        confirmDispensingOrder({ orderId: this.currentOrderId })
            .then(() => {
                console.log('Order-Id: ' + this.currentOrderId);
                this.isSaving = false;
                this.dispatchEvent(new CustomEvent('dispensed', {
                    detail: { dispensingOrderId: this.currentOrderId }
                }));
            })
            .catch(error => {
                this.isSaving = false;
                console.error('Dispense confirmation failed: ' + JSON.stringify(error));
            });
    }
}