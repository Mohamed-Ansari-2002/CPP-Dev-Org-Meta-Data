public class LeadManager {
    
    public static Lead createLead(String firstName, String lastName, String company, String status){
        Lead lead = new Lead();
        lead.FirstName = firstName;
        lead.LastName = lastName;
        lead.Company = company;
        lead.Status = status;
        
        try{
            insert lead;
            System.debug('Record Inserted Successfully!!!');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
            return null;
        }
        
        return lead;
    }
    
    public static Lead updateLead(Id leadId){
        Lead lead = new Lead();
        lead.Id = leadId;
        lead.Company = 'RIS';
        lead.Status = 'Open - Not Contacted';
        
        try{
            update lead;
            System.debug('Record Updated Successfully!!!');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
            return null;
        }
        
        return lead;
    }
    
    public static Lead deleteLead(Id leadId){
        Lead lead = new Lead();
        lead.Id = leadId;
        
        try{
            delete lead;
            System.debug('Record Deleted Successfully!!!');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        return lead;
    }
    
}