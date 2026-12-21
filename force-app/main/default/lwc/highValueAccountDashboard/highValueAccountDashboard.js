import { LightningElement, wire } from 'lwc';
import getAccounts from '@salesforce/apex/AccountDashboardController.getAccounts';

export default class HighValueAccountDashboard extends LightningElement {

    processedAccounts = [];
    totalRevenue = 0;

    @wire(getAccounts)
    wiredAccounts({ data, error }){
        if(error){
            console.log('Error: ', error);
        }
        
        if(data){
            //FILTER: Keep only 'Hot' rated accounts
            const hotAccounts = data.filter(account => account.Rating === 'Hot');

            this.processedAccounts = hotAccounts.map(account => {
                //Determine color based on revenue
                const isHighValue = account.AnnualRevenue > 1000000;
                const badgeColor = isHighValue ? 'status-green' : 'status-orange';
                const revenueLabel = isHighValue ? 'High Value' : 'Standard';

                return{
                    ...account, // SPREAD: Copies Id, Name, Industry safely
                    // Add NEW properties for the UI
                    cssClass: `account-card ${badgeColor}`,
                    displayRevenue: revenueLabel,
                    // Handle null revenue for display
                    actualRevenue: account.AnnualRevenue || 0   
                };
            });

            // 4. REDUCE: Calculate the Total Summary
            this.totalRevenue = hotAccounts.reduce((total, account) => {
                return total + (account.AnnualRevenue || 0);
            }, 0);
        }
    }

}