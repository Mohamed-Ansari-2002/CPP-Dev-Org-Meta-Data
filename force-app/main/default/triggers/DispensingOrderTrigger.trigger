trigger DispensingOrderTrigger on Dispensing_Order__c (after update) {
    
    if (Trigger.isAfter && Trigger.isUpdate) {
        PharmacyInventoryHandler.deductStock(Trigger.new, Trigger.oldMap);
        PharmacyInventoryHandler.createBillForDispensedOrders(Trigger.new, Trigger.oldMap);
    }
}