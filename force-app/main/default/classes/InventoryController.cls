public without sharing class InventoryController {

    static final Integer LOW_STOCK_THRESHOLD   = 10;
    static final Integer EXPIRY_WARNING_DAYS   = 30;

    public class InventoryRow {
        @AuraEnabled public Pharmacy_Inventory__c batch;
        @AuraEnabled public String  stockStatus;
        @AuraEnabled public String  expiryStatus;
        @AuraEnabled public Integer daysToExpiry;
        @AuraEnabled public Boolean canOrder;
    }

    public class AlertSummary {
        @AuraEnabled public List<InventoryRow> lowStock;
        @AuraEnabled public List<InventoryRow> expiringSoon;
        @AuraEnabled public List<InventoryRow> expired;
        @AuraEnabled public Integer totalLow;
        @AuraEnabled public Integer totalExpiring;
        @AuraEnabled public Integer totalExpired;
    }

    @AuraEnabled(cacheable=true)
    public static List<InventoryRow> getAllInventory(String searchTerm) {
        String likeClause = String.isBlank(searchTerm)
            ? '%' : '%' + String.escapeSingleQuotes(searchTerm.trim()) + '%';

        List<Pharmacy_Inventory__c> batches = [
            SELECT Id, Name, Medicine__c, Medicine__r.Name,
                   Medicine__r.Dosage_Form__c,
                   Supplier__c, Supplier__r.Name,
                   Batch_Number__c, Stock_Quantity__c,
                   Selling_Price_MRP__c, Expiry_Date__c,
                   Is_Expired__c
            FROM Pharmacy_Inventory__c
            WHERE Medicine__r.Name LIKE :likeClause
               OR Batch_Number__c  LIKE :likeClause
               OR Supplier__r.Name LIKE :likeClause
            ORDER BY Expiry_Date__c ASC NULLS LAST
            LIMIT 200
        ];

        return buildRows(batches);
    }

    @AuraEnabled(cacheable=true)
    public static AlertSummary getAlertSummary() {
        Date today    = Date.today();
        Date warnDate = today.addDays(EXPIRY_WARNING_DAYS);

        List<Pharmacy_Inventory__c> batches = [
            SELECT Id, Name, Medicine__c, Medicine__r.Name,
                   Medicine__r.Dosage_Form__c,
                   Supplier__c, Supplier__r.Name,
                   Batch_Number__c, Stock_Quantity__c,
                   Selling_Price_MRP__c, Expiry_Date__c,
                   Is_Expired__c
            FROM Pharmacy_Inventory__c
            WHERE Stock_Quantity__c <= :LOW_STOCK_THRESHOLD
               OR Is_Expired__c = TRUE
               OR (Expiry_Date__c <= :warnDate AND Is_Expired__c = FALSE)
            ORDER BY Stock_Quantity__c ASC, Expiry_Date__c ASC
        ];

        AlertSummary summary = new AlertSummary();
        summary.lowStock     = new List<InventoryRow>();
        summary.expiringSoon = new List<InventoryRow>();
        summary.expired      = new List<InventoryRow>();

        for (InventoryRow row : buildRows(batches)) {
            if (row.stockStatus == 'LOW' || row.stockStatus == 'OUT') {
                summary.lowStock.add(row);
            }
            if (row.expiryStatus == 'EXPIRED') {
                summary.expired.add(row);
            } else if (row.expiryStatus == 'WARNING') {
                summary.expiringSoon.add(row);
            }
        }

        summary.totalLow      = summary.lowStock.size();
        summary.totalExpiring = summary.expiringSoon.size();
        summary.totalExpired  = summary.expired.size();

        return summary;
    }

    private static List<InventoryRow> buildRows(List<Pharmacy_Inventory__c> batches) {
        Date today    = Date.today();
        Date warnDate = today.addDays(EXPIRY_WARNING_DAYS);

        List<InventoryRow> rows = new List<InventoryRow>();
        for (Pharmacy_Inventory__c b : batches) {
            InventoryRow row  = new InventoryRow();
            row.batch         = b;
            row.canOrder      = b.Supplier__c != null;

            Integer qty = (Integer)(b.Stock_Quantity__c ?? 0);
            if      (qty == 0)                         row.stockStatus = 'OUT';
            else if (qty <= LOW_STOCK_THRESHOLD)       row.stockStatus = 'LOW';
            else                                       row.stockStatus = 'OK';

            if (b.Is_Expired__c || (b.Expiry_Date__c != null && b.Expiry_Date__c < today)) {
                row.expiryStatus = 'EXPIRED';
                row.daysToExpiry = 0;
            } else if (b.Expiry_Date__c != null && b.Expiry_Date__c <= warnDate) {
                row.expiryStatus = 'WARNING';
                row.daysToExpiry = today.daysBetween(b.Expiry_Date__c);
            } else {
                row.expiryStatus = 'OK';
                row.daysToExpiry = b.Expiry_Date__c != null
                    ? today.daysBetween(b.Expiry_Date__c) : 999;
            }

            rows.add(row);
        }
        return rows;
    }
}