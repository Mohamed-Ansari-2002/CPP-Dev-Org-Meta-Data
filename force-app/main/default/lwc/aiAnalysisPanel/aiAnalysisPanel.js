import { LightningElement, api } from 'lwc';
import tokens from 'c/uiTokens';

const RISK_STYLE = {
    low: { bg: 'var(--color-success-bg)', fg: 'var(--color-success)' },
    medium: { bg: 'var(--color-warn-bg)', fg: 'var(--color-warn)' },
    high: { bg: 'var(--color-danger-bg)', fg: 'var(--color-danger)' }
};

export default class AiAnalysisPanel extends LightningElement {
    static stylesheets = [tokens];

    @api isLoading = false;
    _analysis = {};

    @api
    get analysis() {
        return this._analysis;
    }
    set analysis(value) {
        this._analysis = value || {};
    }

    get hasAnalysis() {
        return !this.isLoading && !!this._analysis && !!this._analysis.Condition__c;
    }

    get isEmpty() {
        return !this.isLoading && !this.hasAnalysis;
    }

    get condition() {
        return this._analysis.Condition__c || '—';
    }

    get causes() {
        return this._analysis.Causes__c || 'No causes recorded.';
    }

    get solution() {
        return this._analysis.Solution__c || 'No suggested solution recorded.';
    }

    get riskLevel() {
        return this._analysis.Risk_Level__c || 'Unknown';
    }

    get riskStyle() {
        const key = (this.riskLevel || '').toLowerCase();
        const s = RISK_STYLE[key] || { bg: 'var(--color-bg)', fg: 'var(--color-ink-soft)' };
        return `background:${s.bg}; color:${s.fg};`;
    }
}