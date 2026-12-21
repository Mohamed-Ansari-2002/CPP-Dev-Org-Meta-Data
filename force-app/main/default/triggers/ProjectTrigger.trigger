trigger ProjectTrigger on Project__c (before delete) {

    if(Trigger.isDelete){
        System.debug('Project Trigger Working...');
    }
}