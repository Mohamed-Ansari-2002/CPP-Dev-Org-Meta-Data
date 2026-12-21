trigger ResourceTrigger on Resource__c (before delete, before update) {

    /*if((Trigger.isInsert || Trigger.isUpdate) && Trigger.isBefore){
        ResourceHandler.assignProjectManagerToResource(trigger.new);
    }*/
    
    if(Trigger.isDelete){
        System.debug('Resource Trigger Working...');
    }
    
}