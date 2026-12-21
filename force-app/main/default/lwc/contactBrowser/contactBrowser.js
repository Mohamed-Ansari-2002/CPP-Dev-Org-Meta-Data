import { LightningElement , wire } from 'lwc';
import getContacts from '@salesforce/apex/CaseStudyController.getContacts';
import { subscribe } from 'lightning/empApi';
import { refreshApex } from '@salesforce/apex';

//LMS Step-1
import { publish, MessageContext } from 'lightning/messageService';
import CMC from '@salesforce/messageChannel/ContactMessageChannel__c';

export default class ContactBrowser extends LightningElement {

    //LMS Step-2 wire MessageContext with the property.
    @wire(MessageContext) msgContext;

    channelName = '/data/ContactChangeEvent';

    accountId = '';
    contactList;
    selectedContactId;  //To store the Contact Id, coming from tile and grid.
    wiredReponseContacts; //RefreshApex

    //Subscribe when component loads
    connectedCallback() {
        this.handleSubscribe();
    }

    handleSubscribe() {
        // Invoke subscribe method of empApi. 
        // replayId -1 means "receive new events sent after subscription"
        subscribe(this.channelName, -1, () => {
            refreshApex(this.wiredReponseContacts);
        })
        .then(response => {
            console.log('Successfully subscribed to : ' + response.channel);
        });
    }

    @wire(getContacts, {accId: '$accountId'})   //Wire is reactive.
    wiredGetContacts(response){
        this.wiredReponseContacts = response;
        if(response.data){
            this.contactList = [];
            response.data.forEach((con) => {
                const obj = {
                    Id: con.Id,
                    Name: con.FirstName + ' ' + con.LastName,
                    Email: con.Email,
                    Phone: con.Phone,
                    PhotoUrl: '/profilephoto/005/T'
                };

                this.contactList.push(obj);
            });

            console.log(JSON.stringify(this.contactList));
        }
    }

    handleFilter(event){
        this.accountId = event.detail;
        console.log('AccountId from Browser : ' + this.accountId);
    }

    handleContactClick(event){
        this.selectedContactId = event.detail;
        console.log("ContactId from Browser: " + this.selectedContactId);

        //LMS Step-3
        publish(this.msgContext, CMC, {conId: this.selectedContactId}); //"conId" => PayLoad.
    }
}