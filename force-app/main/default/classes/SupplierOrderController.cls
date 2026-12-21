public without sharing class SupplierOrderController {

    public class SupplierOption {
        @AuraEnabled public String id;
        @AuraEnabled public String name;
    }

    // Get suppliers linked to a medicine via inventory
    @AuraEnabled(cacheable=true)
    public static List<SupplierOption> getSuppliersForMedicine(Id medicineId) {
        List<SupplierOption> options = new List<SupplierOption>();
        Set<Id> seen = new Set<Id>();

        for (Pharmacy_Inventory__c inv : [
            SELECT Supplier__c, Supplier__r.Name
            FROM Pharmacy_Inventory__c
            WHERE Medicine__c = :medicineId
              AND Supplier__c != null
        ]) {
            if (!seen.contains(inv.Supplier__c)) {
                seen.add(inv.Supplier__c);
                SupplierOption opt = new SupplierOption();
                opt.id   = inv.Supplier__c;
                opt.name = inv.Supplier__r.Name;
                options.add(opt);
            }
        }
        return options;
    }

    // Place a stock order
    @AuraEnabled
    public static Id placeStockOrder(
        Id     medicineId,
        Id     supplierId,
        Id     inventoryBatchId,
        Integer quantity,
        String  notes
    ) {
        try {
            Stock_Order__c order = new Stock_Order__c(
                Medicine__c         = medicineId,
                Supplier__c         = supplierId,
                Inventory_Batch__c  = inventoryBatchId,
                Quantity_Ordered__c = quantity,
                Notes__c            = notes,
                Status__c           = 'Submitted',
                Order_Date__c       = Date.today()
            );
            insert order;
            return order.Id;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // Recent orders for a medicine
    @AuraEnabled(cacheable=true)
    public static List<Stock_Order__c> getRecentOrders(Id medicineId) {
        return [
            SELECT Id, Name, Supplier__r.Name, Quantity_Ordered__c,
                   Status__c, Order_Date__c, Notes__c
            FROM Stock_Order__c
            WHERE Medicine__c = :medicineId
            ORDER BY Order_Date__c DESC
            LIMIT 10
        ];
    }
}