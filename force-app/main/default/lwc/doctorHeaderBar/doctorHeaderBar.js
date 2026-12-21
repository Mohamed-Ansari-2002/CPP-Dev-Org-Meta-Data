import { LightningElement, api } from 'lwc';
import tokens from 'c/uiTokens';

const STATUS_OPTIONS = ['Available', 'In Consultation', 'Offline'];

export default class DoctorHeaderBar extends LightningElement {
    static stylesheets = [tokens];

    @api doctorName = 'Doctor';
    @api roleLabel = 'Dermatologist';
    @api availabilityStatus = 'Available';
    @api lastSyncedSeconds = 0;
    @api canEditAvailability = false;

    clockLabel = '';
    statusOptions = STATUS_OPTIONS;
    _clockTimer;

    connectedCallback() {
        this.updateClock();
        this._clockTimer = setInterval(() => this.updateClock(), 1000);
    }

    disconnectedCallback() {
        clearInterval(this._clockTimer);
    }

    updateClock() {
        const now = new Date();
        this.clockLabel = now.toLocaleTimeString(undefined, {
            hour: '2-digit',
            minute: '2-digit',
            second: '2-digit'
        });
    }

    get initials() {
        if (!this.doctorName) return 'DR';
        const parts = this.doctorName.trim().split(/\s+/);
        return parts.slice(0, 2).map((p) => p[0]).join('').toUpperCase();
    }

    get statusClass() {
        const slug = (this.availabilityStatus || 'available').toLowerCase().replace(/\s+/g, '-');
        return `status-select status-${slug}`;
    }

    get syncLabel() {
        if (this.lastSyncedSeconds <= 1) return 'Synced just now';
        return `Synced ${this.lastSyncedSeconds}s ago`;
    }

    get isDisabled() {
        return !this.canEditAvailability;
    }

    handleStatusChange(event) {
        this.dispatchEvent(new CustomEvent('statuschange', {
            detail: { status: event.target.value }
        }));
    }

    handleSignOut() {
        this.dispatchEvent(new CustomEvent('signout'));
    }
}