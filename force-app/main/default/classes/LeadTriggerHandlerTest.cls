@isTest
public class LeadTriggerHandlerTest {
    
    @isTest
    static void testLeadStatusUpdate(){
        Lead lead = new Lead(FirstName = 'James', LastName = 'Goslin', Company = 'L&T', Status = 'Open - Not Contacted');
        try{
            insert lead;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        Lead leadCheck = [SELECT Status FROM Lead LIMIT 1];
        System.assertEquals('Open - Not Contacted', leadCheck.Status, 'Check the logic');
        
        lead.Status = 'Working - Contacted';
        try{
            update lead;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        leadCheck = [SELECT Status FROM Lead LIMIT 1];
        System.assertEquals('Working - Contacted', leadCheck.Status, 'Check the logic');
    }
}