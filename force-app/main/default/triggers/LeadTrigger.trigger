trigger LeadTrigger on Lead (before update, before insert) {

    /*
     switch on Trigger.operationType {
        when BEFORE_UPDATE{
            LeadTriggerHandler.updateLeadStatus(trigger.new);
        }
    }
    */
    
    if(Trigger.isInsert && Trigger.isBefore){
        LeadTriggerHandler.leadAssignmentRule(Trigger.new);
    }
    
}