import { LightningElement, track } from 'lwc';

export default class ParentComponent extends LightningElement {

    selectedObject = 'Account'; //Default Object.
    selectedField = '';
    @track fieldOptions = [];

    searchInput = '';
    searchText = '';

    connectedCallback() {
        this.updateFields();   //load fields on load
    }

    handleObjectFromChild(event){   //Custom Event, Getting Object Name from a 'Child'.
        const newObject = event.detail.objectName;
        console.log('Parent received object change:' + newObject);
        if(!newObject || newObject === this.selectedObject){
            return;
        }

        this.selectedObject = newObject;
        console.log('Object from Child:' + this.selectedObject);

        this.searchInput = "";
        this.searchText = "";
        this.selectedField = '';    //After getting new object Reset the value.
        
        // Dynamically update dropdown fields based on object
        this.updateFields();
    }

    updateFields(){
        if (this.selectedObject === 'Account') {
            this.fieldOptions = [   //Setting Field Options
                { label: 'None', value: '' }, // Added None option
                { label: 'Name', value: 'Name' },
                { label: 'Phone', value: 'Phone' },
                { label: 'Rating', value: 'Rating' }
            ];
        }
        else if (this.selectedObject === 'Contact') {
            this.fieldOptions = [
                { label: 'None', value: '' }, // Added None option
                { label: 'Last Name', value: 'LastName' },
                { label: 'Account Name', value: 'Account.Name' },
                { label: 'Email', value: 'Email' },
                { label: 'Phone', value: 'Phone' }
            ];
        }
        else if (this.selectedObject === 'Opportunity') {
            this.fieldOptions = [
                { label: 'None', value: '' }, // Added None option
                { label: 'Opportunity Name', value: 'Name' },
                { label: 'Account Name', value: 'Account.Name' },
                { label: 'Stage', value: 'StageName' },
                { label: 'Amount', value: 'Amount' }
            ];
        }
        else if (this.selectedObject === 'Case') {
            this.fieldOptions = [
                { label: 'None', value: '' }, // Added None option
                { label: 'Case Number', value: 'CaseNumber' },
                { label: 'Status', value: 'Status' },
                { label: 'Priority', value: 'Priority' }
            ];
        }else{
            this.fieldOptions = [];
        }

        this.selectedField = '';
    }

    handleFieldChange(event){
        this.selectedField = event.detail.value;
        console.log('Selected Field:' + this.selectedField);
    }

    handleInputChange(event){
        this.searchInput = event.detail.value;

        if(!this.searchInput){
            this.searchText = '';   //Reset the "searchText" so then it will return whole Data Table.
        }
    }

    handleSearch(){
        this.searchText = this.searchInput;
    }
}