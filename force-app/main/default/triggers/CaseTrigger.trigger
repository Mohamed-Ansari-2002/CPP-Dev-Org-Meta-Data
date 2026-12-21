trigger CaseTrigger on Case (after insert, after update, after delete, after unDelete, before insert) {

    if(Trigger.isAfter && Trigger.isInsert){
        //CaseTriggerHandler.priorityHighCreateTask(trigger.new);
        //CaseTriggerHandler.addCaseOwnerToRole(Trigger.new);
    }
    if(Trigger.isBefore && Trigger.isInsert){
        //CaseTriggerHandler.assignToQueue(Trigger.new);
    }
    /*
    if(Trigger.isAfter){
        if(Trigger.isInsert || Trigger.isUpdate || Trigger.isDelete || Trigger.isUnDelete){
            AccountCasePriorityTriggerHandler.countCasePriorityHigh(Trigger.new, Trigger.old, Trigger.isDelete);
        }
    }
	*/
    
    if(Trigger.isInsert && Trigger.isAfter){
        CaseTriggerHandler.addUserToQueueAndAssignOwner(Trigger.new);
    }
}