public class CarePointBillPDFController {
    public Patient_Bill__c bill { get; set; }
    public List<Dispensing_Order_Line__c> lines { get; set; }
    public Decimal totalTax { get; set; }

    public CarePointBillPDFController(ApexPages.StandardController stdController) {
        Id billId = stdController.getId();

        bill = [SELECT Name, Patient__r.First_Name__c, Patient__r.Last_Name__c,
                       Consultation_Fee__c, Pharmacy_Total__c, Discount_Amount_Percentage__c,
                       Net_Payable__c, Payment_Status__c, Payment_Mode__c, Dispensing_Order__c,
                       Appointment__r.Name, Appointment__r.Dermatologist__r.Name
                FROM Patient_Bill__c
                WHERE Id = :billId];

        lines = [SELECT Medicine__r.Name, Quantity__c, Unit_Price__c,
                        Total_Line_Amount__c, Line_Tax_Amount__c, Applied_GST__c
                 FROM Dispensing_Order_Line__c
                 WHERE Dispensing_Order__c = :bill.Dispensing_Order__c];

        totalTax = 0;
        for (Dispensing_Order_Line__c l : lines) {
            if (l.Line_Tax_Amount__c != null) {
                totalTax += l.Line_Tax_Amount__c;
            }
        }
    }
}