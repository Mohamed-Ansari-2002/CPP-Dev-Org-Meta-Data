public class ClosedWonSummaryBatch implements Database.Batchable<sObject>, Database.Stateful{
    
    Set<Id> opportunityIds;
    Integer totalClosedWon = 0;
    Decimal totalRevenue = 0;
    
    public ClosedWonSummaryBatch(Set<Id> opportunityIds){
        this.opportunityIds = opportunityIds;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator('SELECT Id, Name, Amount FROM Opportunity WHERE Id IN :opportunityIds');
    }
    
    public void execute(Database.BatchableContext bc, List<Opportunity> opportunityList){
        for(Opportunity opportunity : opportunityList){
            totalClosedWon++;
            
            if(opportunity.Amount != null){
                totalRevenue += opportunity.Amount;
            }
        }
    }
    
    public void finish(Database.BatchableContext bc){
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        
        email.setToAddresses(new List<String> {'mohamedansari1410@gmail.com'});
        email.setSubject('Closed Won Opportunities Summary');
        email.setPlainTextBody('Hello Sales Manager,' + '\n\n' +
                               'Summary of Opportunities closed as Won:' + '\n' +
                               'Total Opportunities Closed: ' + totalClosedWon + '\n' +
                               'Total Revenue: $' + totalRevenue + '\n\n' +
                               'Regards,' + '\n' +
                               'Salesforce System');
        
        Messaging.sendEmail(new List<Messaging.SingleEmailMessage>{email});
    }
}