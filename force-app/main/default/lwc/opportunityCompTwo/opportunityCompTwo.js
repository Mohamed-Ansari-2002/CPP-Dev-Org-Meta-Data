import { LightningElement, wire } from 'lwc';
import getWonOpportunities from '@salesforce/apex/OpportunityController.getWonOpportunities';

export default class OpportunityCompTwo extends LightningElement {

    oppList;

    // @wire(getWonOpportunities)
    // wiredGetWonOpportunities({data, error}){    //LWC Framework injects data and error.
    //     if(data){   
    //         this.oppList = [];  //Best Practice
    //         data.forEach(function(opp){ //Anonymous callback function
    //             const obj = {
    //                 Name: opp.Name,
    //                 Stage: opp.StageName,
    //                 CloseDate: opp.CloseDate,
    //                 Amount: opp.Amount,
    //                 Commission: opp.Amount * 0.10,
    //                 Id: opp.Id
    //             };

    //             console.log(JSON.stringify(obj));
                   //Callback Functions or Nested Functions will not have "this" context
    //             this.oppList.push(obj); //Leads to an error.
    //         })
    //     }else if(error){
    //         alert(JSON.stringify(error.body.message));
    //     }
    // }

    //------------------------------------------------------------------------------------------------------------------------------

    //Solution using Local Variable: 2nd Approach:
    // @wire(getWonOpportunities)
    // wiredGetWonOpportunities({data, error}){    //LWC Framework injects data and error.
    //     if(data){   
    //         this.oppList = [];  //Best Practice
    //         let _this = this;   //Fixing issue with the local variable.
    //         data.forEach(function(opp){ //Anonymous callback function
    //             const obj = {
    //                 Name: opp.Name,
    //                 Stage: opp.StageName,
    //                 CloseDate: opp.CloseDate,
    //                 Amount: opp.Amount,
    //                 Commission: opp.Amount * 0.10,
    //                 Id: opp.Id
    //             };

    //             console.log(JSON.stringify(obj));
    //             _this.oppList.push(obj); //Now it will works.
    //         })
    //     }else if(error){
    //         alert(JSON.stringify(error.body.message));
    //     }
    // }

    //------------------------------------------------------------------------------------------------------------------------------

    //3rd approach:
    //Using bind() method - to bind the callback with "this".
    //  @wire(getWonOpportunities)
    // wiredGetWonOpportunities({data, error}){    //LWC Framework injects data and error.
    //     if(data){   
    //         this.oppList = [];  //Best Practice
    //         data.forEach(function(opp){ //Anonymous callback function
    //             const obj = {
    //                 Name: opp.Name,
    //                 Stage: opp.StageName,
    //                 CloseDate: opp.CloseDate,
    //                 Amount: opp.Amount,
    //                 Commission: opp.Amount * 0.10,
    //                 Id: opp.Id
    //             };

    //             console.log(JSON.stringify(obj));
    //             //Callback Functions or Nested Functions will not have "this" context
    //             this.oppList.push(obj); //Leads to an error.
    //         }.bind(this))
    //     }else if(error){
    //         alert(JSON.stringify(error.body.message));
    //     }
    // }

    //------------------------------------------------------------------------------------------------------------------------------

    //Arrow Function: will have "this" context.
    @wire(getWonOpportunities)
    wiredGetWonOpportunities({data, error}){    //LWC Framework injects data and error.
        if(data){   
            this.oppList = [];  //Best Practice
            data.forEach(opp => { //Arrow Function.
                const obj = {
                    Name: opp.Name,
                    Stage: opp.StageName,
                    CloseDate: opp.CloseDate,
                    Amount: opp.Amount,
                    Commission: opp.Amount * 0.10,
                    Id: opp.Id
                };

                console.log(JSON.stringify(obj));
                //Callback Functions or Nested Functions will not have "this" context
                this.oppList.push(obj); //Leads to an error.
            });
            console.log('OUTPUT : ', this.oppList);
        }else if(error){
            alert(JSON.stringify(error.body.message));
        }
    }
}