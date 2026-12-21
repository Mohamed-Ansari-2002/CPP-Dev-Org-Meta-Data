import { LightningElement, api, track } from 'lwc';
import getSuppliersForMedicine from '@salesforce/apex/SupplierOrderController.getSuppliersForMedicine';
import getRecentOrders         from '@salesforce/apex/SupplierOrderController.getRecentOrders';
import placeStockOrder         from '@salesforce/apex/SupplierOrderController.placeStockOrder';

export default class SupplierOrder extends LightningElement {
    @api inventoryRow;

    @track suppliers        = [];
    @track recentOrders     = [];
    @track selectedSupplier = '';
    @track quantity         = 50;
    @track notes            = '';
    @track isLoading        = true;
    @track isSubmitting     = false;
    @track orderSuccess     = false;

    _selectValueApplied = false;

    connectedCallback() {
        this.loadData();
    }

    normalizeId(id) {
        return id ? String(id).substring(0, 15) : id;
    }

    async loadData() {
        this.isLoading = true;
        this._selectValueApplied = false;
        try {
            const batch = this.inventoryRow.batch;
            const medId = batch.Medicine__c;
            const batchSupplierId = batch.Supplier__c;
            const batchSupplierName = batch.Supplier__r ? batch.Supplier__r.Name : 'Current Supplier';

            console.log('Supplier Name: ' + (batch.Supplier__r ? batch.Supplier__r.Name : 'null'));
            console.log('Batch Supplier Name: ' + batchSupplierName);

            const [fetchedSuppliers, orders] = await Promise.all([
                getSuppliersForMedicine({ medicineId: medId }),
                getRecentOrders({ medicineId: medId })
            ]);

            this.recentOrders = orders;

            alert('batchSupplierId:' + batchSupplierId);
            alert('fetchedSuppliers:' + JSON.stringify(fetchedSuppliers));

            let mappedSuppliers = (fetchedSuppliers || []).map(s => ({
                id: s.Id || s.id,
                name: s.Name || s.name
            }));

            const batchSupplierId15 = this.normalizeId(batchSupplierId);

            const existsInList = mappedSuppliers.some(
                s => this.normalizeId(s.id) === batchSupplierId15
            );
            if (batchSupplierId && !existsInList) {
                mappedSuppliers.unshift({
                    id: batchSupplierId,
                    name: batchSupplierName
                });
            }

            const matchedSupplier = mappedSuppliers.find(
                s => this.normalizeId(s.id) === batchSupplierId15
            );

            if (batchSupplierId && matchedSupplier) {
                this.selectedSupplier = matchedSupplier.id;
            } else if (mappedSuppliers.length > 0) {
                this.selectedSupplier = mappedSuppliers[0].id;
            }

            console.log('selectedSupplier set to:', this.selectedSupplier);

            this.suppliers = mappedSuppliers.map(s => ({
                ...s,
                isSelected: this.normalizeId(s.id) === this.normalizeId(this.selectedSupplier)
            }));

        } catch (e) {
            console.error('Supplier load error:', e);
        } finally {
            this.isLoading = false;
        }
    }

    renderedCallback() {
        if (!this.isLoading && this.selectedSupplier && !this._selectValueApplied) {
            const selectEl = this.template.querySelector('select.form-select');
            if (selectEl) {
                selectEl.value = this.selectedSupplier;
                this._selectValueApplied = true;
            }
        }
    }

    get submitDisabled() {
        return !this.selectedSupplier || this.quantity < 1 || this.isSubmitting;
    }

    get submitBtnClass() {
        return this.submitDisabled
            ? 'submit-btn submit-btn--locked'
            : 'submit-btn submit-btn--ready';
    }

    handleSupplierChange(e) {
        this.selectedSupplier = e.target.value;
    }

    handleQtyChange(e) { this.quantity = parseInt(e.target.value, 10) || 1; }
    handleNotesChange(e) { this.notes = e.target.value; }

    handleSubmit() {
        this.isSubmitting = true;
        placeStockOrder({
            medicineId:       this.inventoryRow.batch.Medicine__c,
            supplierId:       this.selectedSupplier,
            inventoryBatchId: this.inventoryRow.batch.Id,
            quantity:         this.quantity,
            notes:            this.notes
        })
        .then(() => {
            this.isSubmitting = false;
            this.orderSuccess = true;
            setTimeout(() => {
                this.dispatchEvent(new CustomEvent('ordercomplete'));
            }, 1800);
        })
        .catch(err => {
            this.isSubmitting = false;
            console.error('Order submission failed:', err);
        });
    }

    handleCancel() {
        this.dispatchEvent(new CustomEvent('cancel'));
    }
}