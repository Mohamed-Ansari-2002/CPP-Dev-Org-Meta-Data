@isTest
class CollectionOpportunitiesTest {

    @isTest
    static void testCreateOpportunities(){
        CollectionOpportunities.createOpportunities(3);
        
        List<Opportunity> oppList = [SELECT ID, Name, CloseDate, StageName
                                     FROM Opportunity 
                                     WHERE Name Like 'Demo Opportunity%'];
        
        System.assertEquals(3, oppList.size(), 'Check with the logic');
    }
    
    @isTest
    static void testUpdateOpportunities(){
        
        // First create Opps
        CollectionOpportunities.createOpportunities(3);
        
         // Create an Account for linking
        Account acc = new Account(Name = 'Test Account');
        insert acc;
        
        CollectionOpportunities.updateOpportunities(1000, acc.Id);
        List<Opportunity> oppList = [SELECT ID, Amount, AccountId
                                     FROM Opportunity 
                                     WHERE Name Like 'Demo Opportunity%'];
        
        for(Opportunity opp : oppList){
            System.assertEquals(1000, opp.Amount, 'Check with the logic');
            System.assertEquals(acc.Id, opp.AccountId, 'Check with the logic');
        }
    }
}