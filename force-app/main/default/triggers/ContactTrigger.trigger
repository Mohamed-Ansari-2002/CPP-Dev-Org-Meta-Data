trigger ContactTrigger on Contact (after insert, after update, after delete, after unDelete) {

    /*if(Trigger.isInsert){
        ContactTriggerHandler.countOfContacts(Trigger.new, null);
    }
    if(Trigger.isUpdate){
        ContactTriggerHandler.countOfContacts(Trigger.new, Trigger.oldMap);
    }
    if(Trigger.isBefore && Trigger.isInsert){
        ContactTriggerHandler.existingContactCheck(trigger.new);
    }
    if(Trigger.isAfter && Trigger.isInsert){
        ContactTriggerHandler.sendWelcomeEmail(trigger.new);
    }
    if(Trigger.isAfter && Trigger.isUnDelete){
        ContactTriggerHandler.logRestore(trigger.new);
    }
	*/
    
    if(Trigger.isAfter){
        if(Trigger.isInsert || Trigger.isUpdate || Trigger.isDelete || Trigger.isUnDelete){
            AccountContactCountTriggerHandler.contactCount(Trigger.new, Trigger.old, Trigger.isDelete);
        }
    }
}