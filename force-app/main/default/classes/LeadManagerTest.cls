@isTest
class LeadManagerTest {
    
    @testSetup
    static void testSetupData(){
        Lead lead = LeadManager.createLead('FN', 'LN', 'TCS', 'Open - Not Contacted');
        //insert lead;
    }
    
    @isTest
    static void insertOperationTest(){
        
        Lead lead = [SELECT ID, LastName, Company FROM Lead];	//Positive
        System.assertEquals('LN', lead.LastName);
        System.assertEquals('TCS', lead.Company);
        
        Lead lead2 = LeadManager.createLead('FN', '', 'TCS', 'Open - Not Contacted');	//Negative
        System.assertEquals(null, lead2);
    }
    
    @isTest
    static void updateOperationTest(){
        Lead leadInsert = LeadManager.createLead('FN', 'LN', 'TCS', 'Open - Not Contacted');
        
        Lead leadToUpdate = [SELECT Id FROM Lead];
        Lead leadVariable = LeadManager.updateLead(leadToUpdate.Id);
        System.assertEquals('RIS', leadVariable.Company);
        
        //Lead leadVariable2 = LeadManager.updateLead('');
        //System.assertEquals(null, leadVariable2);
    }
    
    @isTest
    static void deleteOperationTest(){
        Lead leadInsert = LeadManager.createLead('FN', 'LN', 'TCS', 'Open - Not Contacted');
        
        Lead leadToDelete = [SELECT Id FROM Lead LIMIT 1];
        LeadManager.deleteLead(leadToDelete.Id);
        
        List<Lead> results = [SELECT Id FROM Lead WHERE Id = :leadToDelete.Id];        
        System.assertEquals(0, results.size());
        
    }
}