import { LightningElement, api } from 'lwc';
import tokens from 'c/uiTokens';

export default class AppointmentTabNav extends LightningElement {
    static stylesheets = [tokens];

    @api activeTab = 'queue'; // queue | completed
    @api queueCount = 0;
    @api completedCount = 0;

    get isQueue() {
        return this.activeTab === 'queue';
    }

    get isCompleted() {
        return this.activeTab === 'completed';
    }

    get queueTabClass() {
        return this.isQueue ? 'tab-btn active' : 'tab-btn';
    }

    get completedTabClass() {
        return this.isCompleted ? 'tab-btn active' : 'tab-btn';
    }

    get indicatorStyle() {
        return this.isQueue ? 'transform: translateX(0%);' : 'transform: translateX(100%);';
    }

    selectTab(event) {
        const tab = event.currentTarget.dataset.tab;
        if (tab === this.activeTab) return;
        this.dispatchEvent(new CustomEvent('tabchange', { detail: { tab } }));
    }
}