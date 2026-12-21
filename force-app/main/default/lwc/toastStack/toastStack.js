import { LightningElement, api } from 'lwc';
import tokens from 'c/uiTokens';

export default class ToastStack extends LightningElement {
    static stylesheets = [tokens];

    @api toasts = [];

    handleDismiss(event) {
        const { id } = event.currentTarget.dataset;
        this.dispatchEvent(new CustomEvent('dismiss', { detail: { id } }));
    }

    iconFor(type) {
        if (type === 'success') return '✓';
        if (type === 'error') return '!';
        return 'i';
    }

    get items() {
        return (this.toasts || []).map((t) => ({
            ...t,
            cssClass: `toast toast-${t.type}`,
            icon: this.iconFor(t.type)
        }));
    }
}