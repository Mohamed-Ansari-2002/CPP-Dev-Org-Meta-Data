trigger HierarchyOpportunityTrigger on Opportunity (before insert) {
    
    Opportunity_Limit__c limits = Opportunity_Limit__c.getInstance();
    Decimal maxLimit = limits.Maximum_Opportunity__c;
    
    Integer todayCount = [SELECT COUNT() 
                          FROM Opportunity
                          WHERE CreatedById = :UserInfo.getUserId()
                          AND CreatedDate = TODAY];
    
    if(todayCount + Trigger.new.size() > maxLimit){
        for(Opportunity opp : Trigger.new){
            opp.addError('You cannot create more than ' + maxLimit + ' Opportunities today.');
        }
    }
    
}