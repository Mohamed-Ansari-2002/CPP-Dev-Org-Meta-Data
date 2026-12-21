trigger OpportunityTrigger on Opportunity (after insert, after update, before update) {
    
    /*
    if((Trigger.isInsert || Trigger.isUpdate) && (Trigger.isAfter)){
        OpportunityTriggerHandler.postMessageOnChatter(trigger.new, trigger.oldMap);
    }
	*/
    
    /*
    if((Trigger.isInsert || Trigger.isUpdate) && Trigger.isBefore){
        OpportunityTriggerHandler.opportunityAmount(trigger.new);
        OpportunityTriggerHandler.stageClosedLostUpdateReason(trigger.new);
    }    
    
    if(Trigger.isUpdate && Trigger.isAfter){
        OpportunityTriggerHandler.opportunityStageUpdateCreateTask(trigger.new, trigger.oldMap);
    }
    
    //Sending Email...
    if(Trigger.isAfter && Trigger.isInsert){
        OpportunityTriggerHandler.afterInsert(trigger.new);
    }
	*/
    
    //Opportunities Closed Won → Send Summary Email using Batch.
    if(Trigger.isAfter && Trigger.isUpdate){
        //OpportunityTriggerHandler.handleAfterUpdate(Trigger.new, Trigger.oldMap);
    }
    
    if(Trigger.isAfter && Trigger.isUpdate){
        //OpportunityTriggerHandler.rollUpSelfLookup(Trigger.new);
        OpportunityClosedWonCountTriggerHandler.countOfClosedWonPerAccount(Trigger.new, Trigger.oldMap);
    }
    
    
    
}