import { LightningElement, api } from 'lwc';
import tokens from 'c/uiTokens';

const ROUTES = ['Oral', 'Topical', 'Injection'];
const FOOD_TIMINGS = ['Before Food', 'After Food', 'With Food', 'Anytime'];

let rowSeq = 0;
function nextId() {
    rowSeq += 1;
    return `row-${rowSeq}`;
}

function blankRow() {
    return {
        localId: nextId(),
        medicineName: '',
        dosage: '',
        route: 'Topical',
        frequencyTiming: '',
        foodTiming: 'Anytime',
        duration: '',
        notes: '',
        invalid: false
    };
}

export default class PrescriptionBuilder extends LightningElement {
    static stylesheets = [tokens];

    @api disabled = false;
    @api medicines = [];

    rows = [blankRow()];
    routeOptions = ROUTES;
    foodOptions = FOOD_TIMINGS;

    get medicineNames() {
        return (this.medicines || []).map((m) => m.Name);
    }

    get hasRows() {
        return this.rows.length > 0;
    }

    handleFieldChange(event) {
        const { id, field } = event.target.dataset;
        const value = event.target.value;
        this.rows = this.rows.map((row) =>
            row.localId === id ? { ...row, [field]: value, invalid: false } : row
        );
    }

    handleAddRow() {
        this.rows = [...this.rows, blankRow()];
    }

    handleRemoveRow(event) {
        const { id } = event.currentTarget.dataset;
        if (this.rows.length === 1) {
            this.rows = [blankRow()];
            return;
        }
        this.rows = this.rows.filter((row) => row.localId !== id);
    }

    /**
     * Public API consumed by the parent via lwc:ref at save time.
     */
    @api
    getRows() {
        return this.rows.map(({ medicineName, dosage, route, frequencyTiming, foodTiming, duration, notes }) => ({
            medicineName,
            dosage,
            route,
            frequencyTiming,
            foodTiming,
            duration,
            notes
        }));
    }

    @api
    isValid() {
        let valid = true;
        this.rows = this.rows.map((row) => {
            const rowInvalid = !row.medicineName.trim() || !row.dosage.trim();
            if (rowInvalid) valid = false;
            return { ...row, invalid: rowInvalid };
        });
        return valid;
    }

    @api
    reset() {
        this.rows = [blankRow()];
    }
}