public class PharmacyInventoryHandler {
    
    public static void deductStock(List<Dispensing_Order__c> newList, Map<Id, Dispensing_Order__c> oldMap) {
        Set<Id> dispensedOrderIds = new Set<Id>();
        
        for(Dispensing_Order__c order : newList) {
            if(order.Status__c == 'Dispensed' && oldMap.get(order.Id).Status__c != 'Dispensed') {
                dispensedOrderIds.add(order.Id);
            }
        }
        
        if(dispensedOrderIds.isEmpty()) return;
        
        List<Dispensing_Order_Line__c> lines = [
            SELECT Id, Inventory_Batch__c, Quantity__c, Dispensing_Order__c 
            FROM Dispensing_Order_Line__c 
            WHERE Dispensing_Order__c IN :dispensedOrderIds 
            AND Inventory_Batch__c != null
        ];
        
        if(lines.isEmpty()) return;
        
        Map<Id, Decimal> batchDeductionMap = new Map<Id, Decimal>();
        for(Dispensing_Order_Line__c line : lines) {
            Decimal currentQty = batchDeductionMap.containsKey(line.Inventory_Batch__c) ? batchDeductionMap.get(line.Inventory_Batch__c) : 0;
            batchDeductionMap.put(line.Inventory_Batch__c, currentQty + line.Quantity__c);
        }
        
        List<Pharmacy_Inventory__c> batchesToUpdate = [
            SELECT Id, Stock_Quantity__c, Batch_Number__c, Medicine__r.Name
            FROM Pharmacy_Inventory__c 
            WHERE Id IN :batchDeductionMap.keySet() 
            FOR UPDATE
        ];
        
        List<Pharmacy_Inventory__c> finalUpdates = new List<Pharmacy_Inventory__c>();
        
        for(Pharmacy_Inventory__c batch : batchesToUpdate) {
            Decimal deductionAmount = batchDeductionMap.get(batch.Id);
            
            if(batch.Stock_Quantity__c < deductionAmount) {
                for(Dispensing_Order__c order : newList) {
                    order.addError('Insufficient stock for ' + batch.Medicine__r.Name + ' (Batch: ' + batch.Batch_Number__c + '). Available: ' + batch.Stock_Quantity__c);
                }
                return;
            } else {
                batch.Stock_Quantity__c -= deductionAmount;
                finalUpdates.add(batch);
            }
        }
        
        if(!finalUpdates.isEmpty()) {
            update finalUpdates;
        }
    }
    
    public static void createBillForDispensedOrders(
        List<Dispensing_Order__c> newList,
        Map<Id, Dispensing_Order__c> oldMap
    ) {
        Set<Id> orderIds = new Set<Id>();
        
        for (Dispensing_Order__c order : newList) {
            Boolean isDispensed = order.Status__c == 'Dispensed';
            
            Boolean justDispensed = oldMap == null
                ? isDispensed
                : (isDispensed && oldMap.get(order.Id).Status__c != 'Dispensed');
                    
                    if (justDispensed) {
                        orderIds.add(order.Id);
                    }
        }
        
        if (orderIds.isEmpty()) return;
        
        // Prevent duplicate bills — skip if bill already exists
        Set<Id> alreadyBilled = new Set<Id>();
        for (Patient_Bill__c existing : [
            SELECT Dispensing_Order__c
            FROM Patient_Bill__c
            WHERE Dispensing_Order__c IN :orderIds
        ]) {
            alreadyBilled.add(existing.Dispensing_Order__c);
        }
        
        // Fetch orders with everything needed to build the bill
        List<Dispensing_Order__c> orders = [
            SELECT Id,
            Prescription__c,
            Prescription__r.Patient__c,
            Prescription__r.Related_Appointment__c,
            Grand_Total__c,
            (
                SELECT Quantity__c, Unit_Price__c, Applied_GST__c
                FROM Dispensing_Order_Lines__r
            )
            FROM Dispensing_Order__c
            WHERE Id IN :orderIds
        ];
        
        List<Patient_Bill__c> billsToInsert = new List<Patient_Bill__c>();
        
        for (Dispensing_Order__c order : orders) {
            
            // Skip if bill already exists for this order
            if (alreadyBilled.contains(order.Id)) continue;
            
            // Calculate pharmacy total from line items
            // (Grand_Total__c formula may not be available immediately
            //  on insert, so we calculate manually as a safety net)
            Decimal pharmacyTotal = 0;
            for (Dispensing_Order_Line__c line : order.Dispensing_Order_Lines__r) {
                Decimal base = (line.Unit_Price__c  ?? 0) * (line.Quantity__c ?? 0);
                Decimal gst  = base * ((line.Applied_GST__c ?? 0) / 100);
                pharmacyTotal += base + gst;
            }
            
            billsToInsert.add(new Patient_Bill__c(
                Dispensing_Order__c        = order.Id,
                Patient__c                 = order.Prescription__r.Patient__c,
                Appointment__c             = order.Prescription__r.Related_Appointment__c,
                Payment_Status__c          = 'Unpaid',
                Discount_Amount_Percentage__c = 0,
                Bill_Date__c               = Date.today()
                // Consultation_Fee__c  → formula field, auto-calculates
                // Pharmacy_Total__c    → formula field from Grand_Total__c
                // Net_Payable__c       → formula field, auto-calculates
            ));
        }
        
        if (!billsToInsert.isEmpty()) {
            insert billsToInsert;
        }
    }
}