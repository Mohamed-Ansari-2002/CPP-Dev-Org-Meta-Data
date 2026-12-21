public class CollectionOpportunities {
    
    public static void createOpportunities(Integer numberOfOpportunitiesRecords){
        List<Opportunity> opportunityList = new List<Opportunity>();
        
        for(Integer i = 1; i <= numberOfOpportunitiesRecords; i++){
            Opportunity opportunity = new Opportunity();
            Opportunity.Name = 'Demo Opportunity' + i;
            Opportunity.CloseDate = Date.newInstance(2025, 08, 23);
            Opportunity.StageName = 'Qualification';
            
            opportunityList.add(opportunity);
        }
        
        try{
            insert opportunityList;
            System.debug('Opportunity Record Inserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public static void updateOpportunities(Decimal amount, Id accountId){
        List<Opportunity> opportunityList = [SELECT Id, Name FROM Opportunity
                                             WHERE Name LIKE 'Demo Opportunity%'];
        
        for(Opportunity opportunity : opportunityList){
            opportunity.AccountId = accountId;
            opportunity.Amount = amount;
        }
        
        try{
            update opportunityList;
            System.debug('Opportunity Record Updated');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        } 
    }
    
    public static void deleteOpportunities(){
        List<Opportunity> opportunityList = [SELECT Id, Name FROM Opportunity
                                             WHERE Name LIKE 'Demo Opportunity%'];
        
        try{
            delete opportunityList;
            System.debug('Opportunity Record Deleted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
}