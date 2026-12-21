trigger AccountTrigger on Account (before insert, before update, after insert, after update, after delete, before delete) {

    /*if(Trigger.isInsert && Trigger.isBefore){
        AccountTriggerHandler.updateMessageApproach1(trigger.new, 'Hello World!!!');
        AccountTriggerHandler.employeeCountByRating(trigger.new);	//Employee Count by Rating Field changing Task.
    }
    if(Trigger.isUpdate && Trigger.isBefore){
        //AccountTriggerHandler.updateMessageApproach1(trigger.new, 'Hello World Again!!!');
    }
    if(Trigger.isInsert && Trigger.isAfter){
        //AccountTriggerHandler.updateMessageApproach2(trigger.new, 'Hello World!!!');
        AccountTriggerHandler.updateMessageApproach4(trigger.newMap, 'Hello World!!!');
        AccountTriggerHandler.createFollower(trigger.new);
        AccountTriggerHandler.shareAccountWithPOC(trigger.new);
    }
    if(Trigger.isUpdate && Trigger.isAfter){
         //AccountTriggerHandler.updateMessageApproach2(trigger.new, 'Hello World!!!');
         AccountTriggerHandler.updateMessageApproach4(trigger.newMap, 'Hello World Again!!!');
    }
    
    if(Trigger.isBefore && Trigger.isDelete){
        AccountTriggerHandler.preventDeletion(trigger.old);
    }
    if(Trigger.isAfter && Trigger.isDelete){
        AccountTriggerHandler.afterDeletionLog(trigger.old);
    }*/
    /*
    if(Trigger.isAfter && Trigger.isUpdate){
        AccountTriggerHandler.accountUpdateRelatedContact(Trigger.new, Trigger.oldMap);
    }
	*/
    if(Trigger.isBefore && Trigger.isInsert){
        //AccountTriggerHandler.validationForDuplicateNameInAccount(trigger.new);
        //AccountTriggerHandler.preventRecordCreation(Trigger.new);
    }
    if(Trigger.isAfter && Trigger.isInsert){
        //AccountRecursiveTriggerHandler.createChildAccounts(Trigger.new);
        //SetupNonSetupExample.addOwnerToQueueMember(Trigger.new);	//Setup + Non Setup
        //FutureMethodCalloutTriggerHandler.sendAccountToExternalSystem(Trigger.newMap.keySet());
        
        //Trigger => AsyncTriggerHandler Class => QeueableTriggerHandler Class.
        //AsyncTriggerHandler.accountInsertCreateRecord(Trigger.new);
        //AccountTriggerHandler.addAccountPocToQueue(Trigger.new);
    }
    if(Trigger.isBefore && Trigger.isDelete){
        //AccountTriggerHandler.preventRecordDeletion(Trigger.old);
    }
    
}