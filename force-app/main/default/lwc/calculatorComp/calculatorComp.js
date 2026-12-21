import { LightningElement, api } from 'lwc';
export default class CalculatorComp extends LightningElement {

    //Properties
    @api firstNumber = 20;
    @api secondNumber = 10;
    result;

    //callback hooks
    //1. use to assign a private property, simple pre-fetch, no public property, it will be undefined.
    constructor(){
        super();
        this.result = 10;
    }

    //2. public properties will be assigned.
    //3. connectedCallback - DOM
    connectedCallback() {
        //used to deal with public property.
    }
    //constructor and connectedCallback only from web standard.
    //4. Render - LWC
    //5. RenderCallback => Whenever the property is changing it will call again and again.
    renderedCallback(){
        //Used to deal with 3rd party js and 3rd party css.
    }

    //6. disconnectedCallback 
    
    //7. errorCallback - When the error is happen on the hook cycle it will show, 
    //only on the below component in hierarchy, not on same component, which means error in below component.
   

    hasValue = false;

    //DOM Handlers:
    handleFirstNumberBlur(event){
        this.firstNumber = event.target.value;
    }

    handleSecondNumberBlur(event){
        this.secondNumber = event.target.value;
    }

    add(){
        this.hasValue = true;
        this.result = parseInt(this.firstNumber) + parseInt(this.secondNumber);
    }

    sub(){
        this.hasValue = true;
        this.result = this.firstNumber - this.secondNumber;
    }

    mult(){
        this.hasValue = true;
        this.result = this.firstNumber * this.secondNumber;
    }

    div(){
        this.hasValue = true;
        this.result = this.firstNumber / this.secondNumber;
    }
}