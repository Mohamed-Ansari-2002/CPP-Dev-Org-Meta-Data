public without sharing class PharmacistController {
    
    @AuraEnabled(cacheable=true)
    public static List<Prescription__c> getTodaysPrescriptions(String searchTerm, String filterType) {
        
        Integer month = 5; // May
        Integer year = 2026;
        
        Date startDate = Date.newInstance(year, month, 1);
        Date endDate = startDate.addMonths(1);
        
        //Original Code
        
        String query = 'SELECT Id, Name, CreatedDate, Patient__r.Name, Patient__r.First_Name__c, Patient__r.Last_Name__c ' +
            'FROM Prescription__c WHERE CreatedDate = TODAY AND Related_Appointment__r.Appointment_Status__c != \'Completed\'';
        
        
        
        //For Testing Purpose - Later Remove this and uncomment above to this query
        /*
String query = 'SELECT Id, Name, CreatedDate, Patient__r.Name, Patient__r.First_Name__c, Patient__r.Last_Name__c ' +
'FROM Prescription__c WHERE CreatedDate >= :startDate AND CreatedDate < :endDate';
*/
        
        
        
        if (String.isNotBlank(searchTerm)) {
            String safeTerm = String.escapeSingleQuotes(searchTerm.trim());
            String likeClause = '\'%' + safeTerm + '%\'';
            
            if (filterType == 'PatientName') {
                query += ' AND (Patient__r.First_Name__c LIKE ' + likeClause + 
                    ' OR Patient__r.Last_Name__c LIKE ' + likeClause + ')';
            } else if (filterType == 'PatientId') {
                query += ' AND Patient__r.Name LIKE ' + likeClause;
            }
        }
        
        query += ' ORDER BY CreatedDate DESC LIMIT 200';
        
        return Database.query(query);
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Medication__c> getMedications(Id prescriptionId) {
        try {
            return [
                SELECT Id, Name, Medicine__c, Medicine__r.Name, Dosage__c, Duration__c, Food_Timing__c, Frequency__c, Route__c, Patient_Instructions__c
                FROM Medication__c 
                WHERE Prescription__c = :prescriptionId
            ];
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching medications: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Id createDispensingOrder(Id prescriptionId, String medicationLinesJson) {
        try {
            List<Object> lines = (List<Object>) JSON.deserializeUntyped(medicationLinesJson);
            
            Prescription__c presc = [
                SELECT Id, Patient__c 
                FROM Prescription__c 
                WHERE Id = :prescriptionId 
                LIMIT 1
            ];
            
            Dispensing_Order__c order = new Dispensing_Order__c(
                Prescription__c = prescriptionId,
                Patient__c      = presc.Patient__c,
                Status__c       = 'Draft' 
            );
            insert order;
            
            Set<Id> medIds = new Set<Id>();
            Map<Id, Map<String, Object>> medDataMap = new Map<Id, Map<String, Object>>();
            
            for (Object item : lines) {
                Map<String, Object> row = (Map<String, Object>) item;
                Id medId = (Id) row.get('medId');
                medIds.add(medId);
                medDataMap.put(medId, row);
            }
            
            List<Medication__c> meds = [SELECT Id, Medicine__c FROM Medication__c WHERE Id IN :medIds];
            
            List<Dispensing_Order_Line__c> lineItems = new List<Dispensing_Order_Line__c>();
            for (Medication__c med : meds) {
                Map<String, Object> rowData = medDataMap.get(med.Id);
                
                Decimal qty       = Decimal.valueOf(String.valueOf(rowData.get('qty')));
                Decimal unitPrice = Decimal.valueOf(String.valueOf(rowData.get('unitPrice')));
                Decimal gstPct    = Decimal.valueOf(String.valueOf(rowData.get('gstPct')));
                
                Object rawInvId = rowData.get('inventoryId');
                Id inventoryId  = rawInvId != null ? (Id)String.valueOf(rawInvId) : null;
                
                Decimal totalLineAmt = qty * unitPrice;
                Decimal lineTaxAmt   = totalLineAmt * (gstPct / 100.0);
                
                lineItems.add(new Dispensing_Order_Line__c(
                    Dispensing_Order__c  = order.Id,
                    Medicine__c          = med.Medicine__c,
                    Quantity__c          = qty,
                    Unit_Price__c        = unitPrice,
                    Applied_GST__c       = gstPct,
                    Inventory_Batch__c   = inventoryId
                ));
            }
            insert lineItems; 
            
            return order.Id;
            
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void confirmDispensingOrder(Id orderId) {
        try {
            update new Dispensing_Order__c(
                Id = orderId,
                Status__c = 'Dispensed'
            );
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static List<Map<String, Object>> getCartDetails(List<Id> medicationIds) {
        List<Map<String, Object>> cartItems = new List<Map<String, Object>>();
        
        List<Medication__c> meds = [
            SELECT Id, Name, Medicine__c, Medicine__r.Name,
            Medicine__r.GST_Percentage__c, Medicine__r.Dosage_Form__c, Dosage__c, Frequency__c, Duration__c
            FROM Medication__c
            WHERE Id IN :medicationIds
        ];
        
        Set<Id> catalogIds = new Set<Id>();
        for (Medication__c m : meds) {
            catalogIds.add(m.Medicine__c);
        }
        
        List<Pharmacy_Inventory__c> activeInventory = [
            SELECT Id, Medicine__c, Selling_Price_MRP__c
            FROM Pharmacy_Inventory__c
            WHERE Medicine__c IN :catalogIds
            AND Is_Expired__c = FALSE
            AND Stock_Quantity__c > 0
            ORDER BY Expiry_Date__c ASC
        ];
        
        Map<Id, Pharmacy_Inventory__c> inventoryMap = new Map<Id, Pharmacy_Inventory__c>();
        for (Pharmacy_Inventory__c inv : activeInventory) {
            if (!inventoryMap.containsKey(inv.Medicine__c)) {
                inventoryMap.put(inv.Medicine__c, inv);
            }
        }
        
        for (Medication__c med : meds) {
            Map<String, Object> itemData = new Map<String, Object>();
            itemData.put('Id',         med.Id);
            itemData.put('Name',       med.Medicine__r.Name);
            itemData.put('DosageForm', med.Medicine__r.Dosage_Form__c ?? '');
            itemData.put('Frequency',  med.Frequency__c  ?? '');
            itemData.put('Dosage',     med.Dosage__c     ?? '');   // strength: "100mg"
            itemData.put('Duration',   med.Duration__c   ?? '');   // duration: "1 Month"
            itemData.put('GstPct',
                         med.Medicine__r.GST_Percentage__c != null
                         ? med.Medicine__r.GST_Percentage__c : 0);
            
            Pharmacy_Inventory__c invRecord = inventoryMap.get(med.Medicine__c);
            
            if (invRecord != null) {
                itemData.put('UnitPrice', invRecord.Selling_Price_MRP__c != null ? invRecord.Selling_Price_MRP__c : 0);
                itemData.put('InventoryId', invRecord.Id);
            } else {
                itemData.put('UnitPrice', 0);
                itemData.put('InventoryId', null);
            }
            
            cartItems.add(itemData);
        }
        
        return cartItems;
    }
    
    public class BillWrapper {
        @AuraEnabled public Patient_Bill__c bill;
        @AuraEnabled public List<Dispensing_Order_Line__c> lineItems;
        @AuraEnabled public Decimal totalTax;
    }
    
    @AuraEnabled
    public static BillWrapper getBillForOrder(Id dispensingOrderId) {
        try {
            BillWrapper wrapper = new BillWrapper();
            
            wrapper.bill = [
                SELECT Id, Name, Patient__c, Patient__r.First_Name__c, Patient__r.Last_Name__c,
                Appointment__c, Appointment__r.Name, Appointment__r.Dermatologist__r.Name,
                Consultation_Fee__c, Pharmacy_Total__c, Discount_Amount_Percentage__c,
                Net_Payable__c, Payment_Status__c, Payment_Mode__c, Dispensing_Order__c
                FROM Patient_Bill__c
                WHERE Dispensing_Order__c = :dispensingOrderId
                LIMIT 1
            ];
            
            wrapper.lineItems = [
                SELECT Id, Medicine__r.Name, Quantity__c, Unit_Price__c, 
                Total_Line_Amount__c, Line_Tax_Amount__c, Applied_GST__c
                FROM Dispensing_Order_Line__c
                WHERE Dispensing_Order__c = :dispensingOrderId
            ];
            
            Decimal taxSum = 0;
            for (Dispensing_Order_Line__c line : wrapper.lineItems) {
                if (line.Line_Tax_Amount__c != null) {
                    taxSum += line.Line_Tax_Amount__c;
                }
            }
            wrapper.totalTax = taxSum;
            
            return wrapper;
        } catch (Exception e) {
            throw new AuraHandledException('Bill not found: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void processPayment(Id billId, String paymentMethod, Decimal discountAmount) {
        try {
            Patient_Bill__c bill = [
                SELECT Id, Discount_Amount_Percentage__c, Payment_Status__c
                FROM Patient_Bill__c
                WHERE Id = :billId
            ];
            
            bill.Payment_Mode__c = paymentMethod;
            bill.Discount_Amount_Percentage__c = discountAmount;
            bill.Payment_Status__c = 'Paid';
            
            update bill;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String getBillPDFUrl(Id billId) {
        String orgUrl    = URL.getOrgDomainUrl().toExternalForm();
        String vfPageUrl = orgUrl + '/apex/CarePointBillPDF?id=' + billId;
        return vfPageUrl;
    }
}