public class OpportunityBatchableDemo1 implements Database.Batchable<sObject>, Database.Stateful {

    Integer counter = 0;
    
    public Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator('SELECT Id FROM Opportunity WHERE StageName = \'Prospecting\'');
    }
    
    public void execute(Database.BatchableContext bc, List<Opportunity> oppList){
        for(Opportunity opp : oppList){
            opp.StageName = 'Needs Analysis';
            counter++;
        }
        try{
            update oppList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('Number of records processed : ' + counter);
    }
    
}