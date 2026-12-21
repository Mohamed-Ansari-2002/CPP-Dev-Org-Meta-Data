import { LightningElement } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class CarePointFooter extends NavigationMixin(LightningElement) {
    goHome() {
        this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'Home' } });
    }
    goAbout() {
        this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'about_us__c' } });
    }
    goMoreInfo() {
        this[NavigationMixin.Navigate]({ type: 'comm__namedPage', attributes: { name: 'more_info__c' } });
    }
}