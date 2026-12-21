public class OpportunityBatchSchedulable implements Database.Batchable<SObject>{

    public Database.QueryLocator start(Database.BatchableContext context){
        return Database.getQueryLocator('SELECT Id, Name FROM Opportunity WHERE Name LIKE \'Demo%\' LIMIT 5');
    }
    
    public void execute(Database.BatchableContext context, List<Opportunity> opportunityList){
        for(Opportunity opportunity : opportunityList){
            opportunity.Name = opportunity.Name + ' Batch Scheduled Update';
        }
        
        try{
            update opportunityList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public void finish(Database.BatchableContext context){
        System.debug('Batch finished at: ' + System.now());
    }
}