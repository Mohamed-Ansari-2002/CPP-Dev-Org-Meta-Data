public class LeadTriggerHandler {

    public static void updateLeadStatus(List<Lead> leadList){
        
        for(Lead lead : leadList){
            lead.Status = 'Open - Not Contacted';
        }
    }
    
    //--------------------------------------------------------------------------------------------------------------------------------------------
    
    //Assignment Rule for a LEAD.
    public static void leadAssignmentRule(List<Lead> newLeadList){
        
        List<Group> salesTeamQueue = [SELECT Id, Name
                                      FROM Group
                                      WHERE Type = 'Queue' AND Name IN ('APAC Sales Team', 'EMEA Sales Team')];
        
        Map<String, Id> salesTeamMap = new Map<String, Id>();
        
        for(Group queue : salesTeamQueue){
            salesTeamMap.put(queue.Name, queue.Id);
        }
        
        for(Lead lead : newLeadList){
            if(lead.Region__c == 'APAC'){
                lead.OwnerId = salesTeamMap.get('APAC Sales Team');
                System.debug('Lead is assigned to APAC Queue.');
            }else if(lead.Region__c == 'EMEA'){
                lead.OwnerId = salesTeamMap.get('EMEA Sales Team');
                System.debug('Lead is assigned to EMEA Queue.');
            }
        }
    }
    
    //--------------------------------------------------------------------------------------------------------------------------------------------
    
    
    
}