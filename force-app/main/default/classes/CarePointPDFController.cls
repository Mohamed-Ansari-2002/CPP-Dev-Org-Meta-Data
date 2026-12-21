public without sharing class CarePointPDFController {
    public String patientFullName { get; set; }
    public String patientId { get; set; }
    public Decimal patientAge { get; set; }
    public String doctorName { get; set; }
    public DateTime prescDateTime { get; set; }
    public String prescName { get; set; }
    public List<Medication__c> medications { get; set; }

    public CarePointPDFController() {
        String prescId = ApexPages.currentPage().getParameters().get('id');
        
        if(String.isNotBlank(prescId)) {
            medications = [SELECT Name, Medicine__c, Medicine__r.Name, Dosage__c, Duration__c, Food_Timing__c, Frequency__c, Route__c, Patient_Instructions__c 
                           FROM Medication__c WHERE Prescription__c = :prescId];
                           
            List<Medical_Record__c> mrList = [SELECT Patient__r.Name, Patient__r.First_Name__c, Patient__r.Last_Name__c, Patient__r.Age__c, 
                                                     Dermatologist__r.Name, Prescription__r.Name, Prescription__r.Prescription_Date_and_Time__c 
                                              FROM Medical_Record__c WHERE Prescription__c = :prescId LIMIT 1];
                                              
            if(!mrList.isEmpty()) {
                patientFullName = mrList[0].Patient__r.First_Name__c + ' ' + mrList[0].Patient__r.Last_Name__c;
                patientId = mrList[0].Patient__r.Name;
                patientAge = mrList[0].Patient__r.Age__c;
                doctorName = mrList[0].Dermatologist__r.Name;
                prescName = mrList[0].Prescription__r.Name;
                prescDateTime = mrList[0].Prescription__r.Prescription_Date_and_Time__c;
            }
        }
    }
}