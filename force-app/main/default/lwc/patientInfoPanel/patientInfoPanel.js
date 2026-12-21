import { LightningElement, api } from 'lwc';
import tokens from 'c/uiTokens';

export default class PatientInfoPanel extends LightningElement {
    static stylesheets = [tokens];

    @api isLoading = false;
    _patient = {};

    @api
    get patient() {
        return this._patient;
    }
    set patient(value) {
        this._patient = value || {};
    }

    get fullName() {
        const f = this._patient.First_Name__c || '';
        const l = this._patient.Last_Name__c || '';
        return `${f} ${l}`.trim() || this._patient.Name || '—';
    }

    get initials() {
        const name = this.fullName;
        if (!name || name === '—') return 'PT';
        return name.trim().split(/\s+/).slice(0, 2).map((p) => p[0]).join('').toUpperCase();
    }

    get details() {
        const p = this._patient;
        return [
            { label: 'Age', value: p.Age__c != null ? `${p.Age__c} yrs` : '—' },
            { label: 'Gender', value: p.Gender__c || '—' },
            { label: 'Blood Group', value: p.Blood_Group__c || '—' },
            { label: 'Phone', value: p.Phone__c || '—' },
            { label: 'Email', value: p.Email__c || '—' },
            { label: 'Emergency Contact', value: p.Emergency_Contact__c || '—' }
        ];
    }
}