public class OpportunityQueueableDemo1 implements Queueable{

    public void execute(QueueableContext qc){
        List<Opportunity> oppList = [SELECT Id
                                     FROM Opportunity
                                     WHERE StageName = 'Needs Analysis'];
        
        for(Opportunity opp : oppList){
            opp.StageName = 'Prospecting';
        }
        
        try{
            update oppList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
}