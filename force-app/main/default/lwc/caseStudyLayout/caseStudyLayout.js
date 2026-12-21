import { LightningElement } from 'lwc';
export default class CaseStudyLayout extends LightningElement {

    //Define a property to store the selected value coming from caseStudyNavigation:
    selectedItem;

    handleNavigate(event){
        this.selectedItem = event.detail;
        console.log('Layout Received => : '+ this.selectedItem);
    }

    //Define a getter methods for conditional display.
    get isBrowse(){
        return this.selectedItem === "browse";
    }

    get isCalc(){
        return this.selectedItem === "calc";
    }

    get isReport(){
        return this.selectedItem === "report";
    }

    get isDeal(){
        return this.selectedItem === "deal";
    }

    get isGraph(){
        return this.selectedItem === "graph";
    }
}