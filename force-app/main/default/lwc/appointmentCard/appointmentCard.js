import { LightningElement, api } from 'lwc';

const VARIANT_META = {
    pending: { bar: 'var(--color-warn)', pillBg: 'var(--color-warn-bg)', pillFg: 'var(--color-warn)' },
    completed: { bar: 'var(--color-success)', pillBg: 'var(--color-success-bg)', pillFg: 'var(--color-success)' },
    risk: { bar: 'var(--color-danger)', pillBg: 'var(--color-danger-bg)', pillFg: 'var(--color-danger)' }
};

export default class AppointmentCard extends LightningElement {
    @api recordId;
    @api title;
    @api subtitle;
    @api statusLabel;
    @api meta;
    @api variant = 'pending'; // pending | completed | risk

    get barStyle() {
        const m = VARIANT_META[this.variant] || VARIANT_META.pending;
        return `background:${m.bar};`;
    }

    get pillStyle() {
        const m = VARIANT_META[this.variant] || VARIANT_META.pending;
        return `background:${m.pillBg}; color:${m.pillFg};`;
    }

    get hasMeta() {
        return !!this.meta;
    }

    handleActivate() {
        this.dispatchEvent(new CustomEvent('select', {
            detail: { recordId: this.recordId }
        }));
    }

    handleKeydown(event) {
        if (event.key === 'Enter' || event.key === ' ') {
            event.preventDefault();
            this.handleActivate();
        }
    }
}