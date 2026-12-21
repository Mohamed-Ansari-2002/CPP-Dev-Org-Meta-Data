public without sharing class CarePointController {
    
    @AuraEnabled
    public static Patient__c registerPatient(Patient__c newPatient, String rawPassword) {
        try {
            List<Patient__c> existing = [SELECT Id FROM Patient__c WHERE Username__c = :newPatient.Username__c LIMIT 1];
            if(!existing.isEmpty()) throw new AuraHandledException('Username already exists.');
            
            Blob targetBlob = Blob.valueOf(rawPassword);
            Blob hash = Crypto.generateDigest('SHA-256', targetBlob);
            newPatient.Password_Hash__c = EncodingUtil.base64Encode(hash);
            
            insert newPatient;
            return [SELECT Id, Name, First_Name__c FROM Patient__c WHERE Id = :newPatient.Id LIMIT 1];
        } catch (DmlException e) {
            if (e.getDmlType(0) == StatusCode.DUPLICATES_DETECTED) {
                throw new AuraHandledException('This Username or Email is already registered. Please return to the login page.');
            } else {
                throw new AuraHandledException(e.getDmlMessage(0));
            }
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Boolean checkDuplicateEmail(String email) {
        List<Patient__c> existing = [SELECT Id FROM Patient__c WHERE Email__c = :email LIMIT 1];
        return !existing.isEmpty();
    }
    
    @AuraEnabled
    public static Boolean checkDuplicatePhone(String phone) {
        List<Patient__c> existing = [SELECT Id FROM Patient__c WHERE Phone__c = :phone LIMIT 1];
        return !existing.isEmpty();
    }
    
    @AuraEnabled
    public static Boolean checkDuplicateUsername(String username) {
        List<Patient__c> existing = [SELECT Id FROM Patient__c WHERE Username__c = :username LIMIT 1];
        return !existing.isEmpty();
    }
    
    @AuraEnabled
    public static Patient__c loginPatient(String username, String rawPassword) {
        List<Patient__c> patients = [SELECT Id, Name, First_Name__c, Password_Hash__c, Email__c 
                                     FROM Patient__c WHERE Username__c = :username LIMIT 1];
        
        if (patients.isEmpty()) {
            throw new AuraHandledException('Invalid Username or Password.');
        }
        
        Blob targetBlob = Blob.valueOf(rawPassword);
        Blob hash = Crypto.generateDigest('SHA-256', targetBlob);
        String encodedInput = EncodingUtil.base64Encode(hash);
        
        if (patients[0].Password_Hash__c != encodedInput) {
            throw new AuraHandledException('Invalid Username or Password.');
        }
        
        
        if (patients[0].Email__c != null) {
            sendLoginAlertEmail(patients[0].Email__c, patients[0].First_Name__c);
        }
        
        return patients[0];
    }
    
    @AuraEnabled
    public static void initiatePasswordReset(String usernameOrEmail) {
        List<Patient__c> patients = [SELECT Id, First_Name__c, Last_Name__c, Email__c FROM Patient__c 
                                     WHERE Username__c = :usernameOrEmail OR Email__c = :usernameOrEmail LIMIT 1];
        
        if (patients.isEmpty()) {
            throw new AuraHandledException('No account found with that Username or Email.');
        }
        
        if (patients[0].Email__c == null) {
            throw new AuraHandledException('This account does not have an email address on file.');
        }
        
        String token = EncodingUtil.convertToHex(Crypto.generateAesKey(128));
        patients[0].Reset_Token__c = token;
        patients[0].Token_Expiration__c = Datetime.now().addHours(1);
        
        update patients[0]; 
    }
    
    @future
    public static void sendLoginAlertEmail(String email, String firstName) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setToAddresses(new String[] { email });
        mail.setSubject('CarePoint Security: New Login Detected');
        mail.setHtmlBody(
            '<div style="font-family: Arial, sans-serif; padding: 20px;">' +
            '<h2 style="color: #0f172a;">New Login Alert</h2>' +
            '<p>Hi ' + firstName + ',</p>' +
            '<p>Your CarePoint account was just accessed from a new device.</p>' +
            '<p><b>Time:</b> ' + Datetime.now().format('MMMMM dd, yyyy hh:mm a z') + '</p>' +
            '<p>If this was you, no further action is required. If you did not log in, please reset your password immediately.</p>' +
            '</div>'
        );
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
    
    @AuraEnabled
    public static Boolean validateResetToken(String token) {
        if (String.isBlank(token)) return false;
        
        List<Patient__c> patients = [SELECT Id FROM Patient__c 
                                     WHERE Reset_Token__c = :token 
                                     AND Token_Expiration__c > :Datetime.now() LIMIT 1];
        
        return !patients.isEmpty();
    }
    
    @AuraEnabled
    public static void updatePassword(String token, String newRawPassword) {
        List<Patient__c> patients = [SELECT Id, Password_Hash__c, Reset_Token__c, Token_Expiration__c 
                                     FROM Patient__c 
                                     WHERE Reset_Token__c = :token 
                                     AND Token_Expiration__c > :Datetime.now() LIMIT 1];
        
        if (patients.isEmpty()) {
            throw new AuraHandledException('Invalid or expired token. Please request a new reset link.');
        }
        
        Blob targetBlob = Blob.valueOf(newRawPassword);
        Blob hash = Crypto.generateDigest('SHA-256', targetBlob);
        patients[0].Password_Hash__c = EncodingUtil.base64Encode(hash);
        
        patients[0].Reset_Token__c = null;
        patients[0].Token_Expiration__c = null;
        
        update patients[0];
    }
    
    @AuraEnabled
    public static String uploadImage(String base64Data, String fileName, String recordId) {
        try {
            ContentVersion cv = new ContentVersion();
            cv.Title = fileName;
            cv.PathOnClient = '/' + fileName;
            cv.VersionData = EncodingUtil.base64Decode(base64Data);
            cv.IsMajorVersion = true;
            insert cv;
            
            ContentDocumentLink cdl = new ContentDocumentLink();
            cdl.ContentDocumentId = [SELECT ContentDocumentId FROM ContentVersion WHERE Id = :cv.Id].ContentDocumentId;
            cdl.LinkedEntityId = recordId;
            cdl.ShareType = 'V';
            cdl.Visibility = 'AllUsers';
            insert cdl;
            
            return 'Success';
        } catch (Exception e) {
            throw new AuraHandledException('Upload failed: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static Patient__c getPatientProfile(String recordId) {
        try {
            return [SELECT Name, Age__c, First_Name__c, Last_Name__c, Username__c, Gender__c, Phone__c, Emergency_Contact__c, Blood_Group__c, Email__c, Date_of_Birth__c, Address__c 
                    FROM Patient__c WHERE Id = :recordId LIMIT 1];
        } catch (Exception e) {
            throw new AuraHandledException('Unable to load profile.');
        }
    }
    
    @AuraEnabled
    public static void updatePatientProfile(Patient__c patientData) {
        try {
            update patientData;
        } catch (Exception e) {
            throw new AuraHandledException('Update failed: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void deletePatientProfile(String recordId) {
        try {
            Patient__c patientToDelete = [SELECT Id FROM Patient__c WHERE Id = :recordId LIMIT 1];
            delete patientToDelete;
        } catch (Exception e) {
            throw new AuraHandledException('Delete failed: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String requestAmbulance(String patientId, String location, String phone, Decimal lat, Decimal lon) {
        try {
            Emergency_Request__c emergency = new Emergency_Request__c();
            emergency.Patient__c = patientId;
            emergency.Location_Details__c = location;
            emergency.Contact_Phone__c = phone;
            emergency.Dispatch_Coordinates__Latitude__s = lat;
            emergency.Dispatch_Coordinates__Longitude__s = lon;
            
            insert emergency;
            
            return [SELECT Name FROM Emergency_Request__c WHERE Id = :emergency.Id LIMIT 1].Name;
        } catch (Exception e) {
            throw new AuraHandledException('Failed to dispatch: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static String reverseGeocode(Decimal lat, Decimal lon) {
        try {
            String url = 'https://nominatim.openstreetmap.org/reverse?format=json&lat=' 
                + lat + '&lon=' + lon + '&zoom=18&addressdetails=1';
            
            HttpRequest req = new HttpRequest();
            req.setEndpoint(url);
            req.setMethod('GET');
            req.setHeader('Accept', 'application/json');
            req.setHeader('Accept-Language', 'en');
            req.setTimeout(10000);
            
            Http http = new Http();
            HttpResponse res = http.send(req);
            
            if (res.getStatusCode() != 200) {
                throw new AuraHandledException('Geocode API error: ' + res.getStatus());
            }
            
            Map<String, Object> data = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
            Map<String, Object> address = (Map<String, Object>) data.get('address');
            
            if (address == null) {
                return (String) data.get('display_name');
            }
            
            List<String> parts = new List<String>();
            
            String road = (String)(address.get('road') != null ? address.get('road') 
                                   : address.get('pedestrian') != null ? address.get('pedestrian') 
                                   : address.get('footway'));
            String neighbourhood = (String)(address.get('neighbourhood') != null ? address.get('neighbourhood') 
                                            : address.get('suburb'));
            String city = (String)(address.get('city') != null ? address.get('city') 
                                   : address.get('town') != null ? address.get('town') 
                                   : address.get('village') != null ? address.get('village') 
                                   : address.get('county'));
            String state = (String) address.get('state');
            String postcode = (String) address.get('postcode');
            String country = (String) address.get('country');
            
            if (String.isNotBlank(road)) parts.add(road);
            if (String.isNotBlank(neighbourhood)) parts.add(neighbourhood);
            if (String.isNotBlank(city)) parts.add(city);
            if (String.isNotBlank(state)) parts.add(state);
            if (String.isNotBlank(postcode)) parts.add(postcode);
            if (String.isNotBlank(country)) parts.add(country);
            
            return parts.isEmpty() ? (String) data.get('display_name') : String.join(parts, ', ');
            
        } catch (Exception e) {
            throw new AuraHandledException('Reverse geocode failed: ' + e.getMessage());
        }
    }
    
    //-----------------------------------------------
    
    //Version - 3 - Working for some user (Fetching Data Issue)
    /*
public class TimelineWrapper {
@AuraEnabled public Medical_Record__c record { get; set; }
@AuraEnabled public List<String> imageUrls { get; set; }
@AuraEnabled public List<Medication__c> medications { get; set; }
}

@AuraEnabled
public static Boolean checkPatientHistory(String patientId) {
try {
Integer recordCount = [SELECT COUNT() FROM Medical_Record__c WHERE Patient__c = :patientId LIMIT 1];
return recordCount > 0;
} catch (Exception e) {
return false;
}
}

@AuraEnabled
public static List<TimelineWrapper> getPatientTimeline(String patientId) {
List<TimelineWrapper> timeline = new List<TimelineWrapper>();

List<Medical_Record__c> records = [
SELECT Id, Name, Visit_Date__c, Doctor_Diagnosis_Summary__c, Treatment__c,
Image_Analysis_Risk_Level__c, Image_Analysis_Condition__c, Image_Analysis__r.Causes__c, Image_Analysis__r.Solution__c,
Dermatologist__r.Name, Dermatologist__r.Gender__c, Dermatologist__r.Phone__c, Dermatologist__r.Email__c,
Appointment__r.Name, Appointment__r.Appointment_Date__c, Appointment__r.Appointment_Time__c,
Prescription__c, Prescription__r.Name
FROM Medical_Record__c
WHERE Patient__c = :patientId
ORDER BY Visit_Date__c DESC
];

if (records.isEmpty()) return timeline;

Set<Id> prescIds = new Set<Id>();
for(Medical_Record__c mr : records) {
if(mr.Prescription__c != null) prescIds.add(mr.Prescription__c);
}

Map<Id, List<Medication__c>> medMap = new Map<Id, List<Medication__c>>();
if(!prescIds.isEmpty()) {
for(Medication__c med : [
SELECT Id, Name, Dosage__c, Duration__c, Food_Timing__c, Frequency__c, Patient_Instructions__c, Route__c, Prescription__c 
FROM Medication__c 
WHERE Prescription__c IN :prescIds
]) {
if(!medMap.containsKey(med.Prescription__c)) {
medMap.put(med.Prescription__c, new List<Medication__c>());
}
medMap.get(med.Prescription__c).add(med);
}
}

List<ContentDocumentLink> links = [
SELECT ContentDocumentId
FROM ContentDocumentLink
WHERE LinkedEntityId = :patientId
];

if (links.isEmpty()) {
for (Medical_Record__c mr : records) {
TimelineWrapper w = new TimelineWrapper();
w.record    = mr;
w.imageUrls = new List<String>();
timeline.add(w);
}
return timeline;
}

Set<Id> docIds = new Set<Id>();
for (ContentDocumentLink cdl : links) {
docIds.add(cdl.ContentDocumentId);
}

List<ContentVersion> versions = [
SELECT Id, ContentDocumentId, CreatedDate
FROM ContentVersion
WHERE ContentDocumentId IN :docIds AND IsLatest = true
ORDER BY CreatedDate DESC
];

Set<Id> cvIds = new Set<Id>();
for (ContentVersion cv : versions) {
cvIds.add(cv.Id);
}

Map<Id, ContentDistribution> existingDist = new Map<Id, ContentDistribution>();
for (ContentDistribution cd : [
SELECT Id, ContentVersionId, ContentDownloadUrl
FROM ContentDistribution
WHERE ContentVersionId IN :cvIds]) {
existingDist.put(cd.ContentVersionId, cd);
}

List<ContentDistribution> toInsert = new List<ContentDistribution>();
Set<Id> needsDist = new Set<Id>();
for (ContentVersion cv : versions) {
if (!existingDist.containsKey(cv.Id)) {
toInsert.add(new ContentDistribution(
Name                          = 'CarePoint-' + cv.Id,
ContentVersionId              = cv.Id,
PreferencesAllowViewInBrowser = true,
PreferencesLinkLatestVersion  = false,
PreferencesNotifyOnVisit      = false,
PreferencesPasswordRequired   = false,
PreferencesExpires            = false
));
needsDist.add(cv.Id);
}
}

if (!toInsert.isEmpty()) {
insert toInsert;
for (ContentDistribution cd : [
SELECT Id, ContentVersionId, ContentDownloadUrl
FROM ContentDistribution
WHERE ContentVersionId IN :needsDist]) {
existingDist.put(cd.ContentVersionId, cd);
}
}

Map<Id, String> cvToPublicUrl = new Map<Id, String>();
for (Id cvId : existingDist.keySet()) {
ContentDistribution cd = existingDist.get(cvId);
if (cd.ContentDownloadUrl != null) {
cvToPublicUrl.put(cvId, cd.ContentDownloadUrl);
}
}

Map<Id, Date> cvToDate = new Map<Id, Date>();
for (ContentVersion cv : versions) {
cvToDate.put(cv.Id, cv.CreatedDate.date());
}

for (Medical_Record__c mr : records) {
TimelineWrapper w = new TimelineWrapper();
w.record    = mr;
w.imageUrls = new List<String>();

w.medications = medMap.containsKey(mr.Prescription__c) ? medMap.get(mr.Prescription__c) : new List<Medication__c>();

if (mr.Visit_Date__c != null) {
Date visitDate = mr.Visit_Date__c.date();

for (Id cvId : cvToDate.keySet()) {
Date imgDate = cvToDate.get(cvId);

if (visitDate == imgDate && cvToPublicUrl.containsKey(cvId)) {
w.imageUrls.add(cvToPublicUrl.get(cvId));
}
}
}
timeline.add(w);
}

return timeline;
}

*/
    
    //-----------------------------------------------
    
    //Version - 4 - Working Fine Version (Optimized Version)
    /*

public class TimelineWrapper {
@AuraEnabled public Medical_Record__c record { get; set; }
@AuraEnabled public List<String> imageUrls { get; set; }
@AuraEnabled public List<Medication__c> medications { get; set; }
@AuraEnabled public List<Dispensing_Order_Line__c> billLines { get; set; }
@AuraEnabled public Decimal totalTax { get; set; }
@AuraEnabled public Patient_Bill__c bill { get; set; }
}

@AuraEnabled
public static Boolean checkPatientHistory(String patientId) {
try {
Integer recordCount = [SELECT COUNT() FROM Medical_Record__c WHERE Patient__c = :patientId LIMIT 1];
return recordCount > 0;
} catch (Exception e) {
return false;
}
}

@AuraEnabled
public static List<TimelineWrapper> getPatientTimeline(String patientId) {
try {
List<TimelineWrapper> timeline = new List<TimelineWrapper>();

List<Medical_Record__c> records = [
SELECT Id, Name, Visit_Date__c, Doctor_Diagnosis_Summary__c, Treatment__c,
Image_Analysis_Risk_Level__c, Image_Analysis_Condition__c, Image_Analysis__r.Causes__c, Image_Analysis__r.Solution__c,
Dermatologist__r.Name, Dermatologist__r.Gender__c, Dermatologist__r.Phone__c, Dermatologist__r.Email__c,
Appointment__c, Appointment__r.Name, Appointment__r.Appointment_Date__c, Appointment__r.Appointment_Time__c,
Prescription__c, Prescription__r.Name
FROM Medical_Record__c
WHERE Patient__c = :patientId
ORDER BY Visit_Date__c DESC
];

if (records.isEmpty()) return timeline;

// --- PREPARE SETS FOR BULK QUERIES ---
Set<Id> prescIds = new Set<Id>();
Set<Id> apptIds = new Set<Id>();
Set<Id> imageAnalysisIds = new Set<Id>();

for(Medical_Record__c mr : records) {
if(mr.Prescription__c != null) prescIds.add(mr.Prescription__c);
if(mr.Appointment__c != null) apptIds.add(mr.Appointment__c);
if(mr.Image_Analysis__c != null) imageAnalysisIds.add(mr.Image_Analysis__c);
}

// --- QUERY MEDICATIONS ---
Map<Id, List<Medication__c>> medMap = new Map<Id, List<Medication__c>>();
if(!prescIds.isEmpty()) {
for(Medication__c med : [
SELECT Id, Name, Medicine__c, Medicine__r.Name, Dosage__c, Duration__c, Food_Timing__c, Frequency__c, Patient_Instructions__c, Route__c, Prescription__c 
FROM Medication__c 
WHERE Prescription__c IN :prescIds
]) {
if(!medMap.containsKey(med.Prescription__c)) {
medMap.put(med.Prescription__c, new List<Medication__c>());
}
medMap.get(med.Prescription__c).add(med);
}
}

// --- QUERY PATIENT BILLS ---
Map<Id, Patient_Bill__c> billMap = new Map<Id, Patient_Bill__c>();
Set<Id> dispOrderIds = new Set<Id>(); // Collect Dispensing Order IDs for lines

if (!apptIds.isEmpty()) {
for(Patient_Bill__c pb : [
SELECT Id, Name, Net_Payable__c, Payment_Status__c, Payment_Mode__c, Appointment__c,
Consultation_Fee__c, Pharmacy_Total__c, Discount_Amount_Percentage__c, Bill_Date__c, Dispensing_Order__c
FROM Patient_Bill__c 
WHERE Appointment__c IN :apptIds
]) {
billMap.put(pb.Appointment__c, pb);
if (pb.Dispensing_Order__c != null) {
dispOrderIds.add(pb.Dispensing_Order__c);
}
}
}

// --- QUERY DISPENSING ORDER LINES ---
Map<Id, List<Dispensing_Order_Line__c>> linesMap = new Map<Id, List<Dispensing_Order_Line__c>>();
if (!dispOrderIds.isEmpty()) {
for (Dispensing_Order_Line__c line : [
SELECT Id, Medicine__r.Name, Quantity__c, Unit_Price__c, Total_Line_Amount__c, Line_Tax_Amount__c, Applied_GST__c, Dispensing_Order__c
FROM Dispensing_Order_Line__c
WHERE Dispensing_Order__c IN :dispOrderIds
]) {
if (!linesMap.containsKey(line.Dispensing_Order__c)) {
linesMap.put(line.Dispensing_Order__c, new List<Dispensing_Order_Line__c>());
}
linesMap.get(line.Dispensing_Order__c).add(line);
}
}

// --- QUERY IMAGES VIA IMAGE ANALYSIS ---
List<ContentDocumentLink> links = [
SELECT ContentDocumentId
FROM ContentDocumentLink
WHERE LinkedEntityId = :patientId
];

Map<Id, String> analysisToUrl = new Map<Id, String>();

if (!imageAnalysisIds.isEmpty()) {
List<ContentDocumentLink> analysisLinks = [
SELECT ContentDocumentId, LinkedEntityId
FROM ContentDocumentLink
WHERE LinkedEntityId IN :imageAnalysisIds
];

if (!analysisLinks.isEmpty()) {
Set<Id> analysisDocIds = new Set<Id>();
Map<Id, Id> docToAnalysis = new Map<Id, Id>();

for (ContentDocumentLink cdl : analysisLinks) {
analysisDocIds.add(cdl.ContentDocumentId);
docToAnalysis.put(cdl.ContentDocumentId, cdl.LinkedEntityId);
}

List<ContentVersion> analysisVersions = [
SELECT Id, ContentDocumentId
FROM ContentVersion
WHERE ContentDocumentId IN :analysisDocIds
AND IsLatest = true
];

Set<Id> analysisCvIds = new Set<Id>();
for (ContentVersion cv : analysisVersions) {
analysisCvIds.add(cv.Id);
}

Map<Id, ContentDistribution> existingAnalysisDist = new Map<Id, ContentDistribution>();
for (ContentDistribution cd : [
SELECT Id, ContentVersionId, ContentDownloadUrl
FROM ContentDistribution
WHERE ContentVersionId IN :analysisCvIds
]) {
existingAnalysisDist.put(cd.ContentVersionId, cd);
}

List<ContentDistribution> toInsertAnalysis = new List<ContentDistribution>();
Set<Id> needsAnalysisDist = new Set<Id>();
for (ContentVersion cv : analysisVersions) {
if (!existingAnalysisDist.containsKey(cv.Id)) {
toInsertAnalysis.add(new ContentDistribution(
Name                          = 'CarePoint-Analysis-' + cv.Id,
ContentVersionId              = cv.Id,
PreferencesAllowViewInBrowser = true,
PreferencesLinkLatestVersion  = false,
PreferencesNotifyOnVisit      = false,
PreferencesPasswordRequired   = false,
PreferencesExpires            = false
));
needsAnalysisDist.add(cv.Id);
}
}

if (!toInsertAnalysis.isEmpty()) {
try {
insert toInsertAnalysis;
for (ContentDistribution cd : [
SELECT Id, ContentVersionId, ContentDownloadUrl
FROM ContentDistribution
WHERE ContentVersionId IN :needsAnalysisDist
]) {
existingAnalysisDist.put(cd.ContentVersionId, cd);
}
} catch (Exception dmlEx) {
System.debug('Could not generate analysis public links: ' + dmlEx.getMessage());
}
}

for (ContentVersion cv : analysisVersions) {
Id analysisId = docToAnalysis.get(cv.ContentDocumentId);
ContentDistribution cd = existingAnalysisDist.get(cv.Id);
if (analysisId != null && cd != null && cd.ContentDownloadUrl != null) {
analysisToUrl.put(analysisId, cd.ContentDownloadUrl);
}
}
}
}



// --- FINAL STITCHING LOOP ---
for (Medical_Record__c mr : records) {
TimelineWrapper w = new TimelineWrapper();
w.record      = mr;
w.imageUrls   = new List<String>();
w.medications = medMap.containsKey(mr.Prescription__c) ? medMap.get(mr.Prescription__c) : new List<Medication__c>();
w.bill        = billMap.containsKey(mr.Appointment__c) ? billMap.get(mr.Appointment__c) : null;
w.billLines   = new List<Dispensing_Order_Line__c>();
w.totalTax    = 0.00; // Explicitly initialize totalTax

// Calculate tax if bill and lines exist
if (w.bill != null && w.bill.Dispensing_Order__c != null && linesMap.containsKey(w.bill.Dispensing_Order__c)) {
w.billLines = linesMap.get(w.bill.Dispensing_Order__c);
for (Dispensing_Order_Line__c line : w.billLines) {
if (line.Line_Tax_Amount__c != null) {
w.totalTax += line.Line_Tax_Amount__c;
}
}
}

if (mr.Image_Analysis__c != null && analysisToUrl.containsKey(mr.Image_Analysis__c)) {
w.imageUrls.add(analysisToUrl.get(mr.Image_Analysis__c));
}
timeline.add(w);
}

return timeline;

} catch (Exception e) {
throw new AuraHandledException('Server Error: ' + e.getMessage());
}
}
*/
    
    // Version - 5 - Final Corrected Version
    // - Keeps Version 4 bills, medications, dispensing lines
    // - Reverts image fetching back to Version 3 (patient-level CDL + date matching) — this is what actually works
    
    public class TimelineWrapper {
        @AuraEnabled public Medical_Record__c record { get; set; }
        @AuraEnabled public List<String> imageUrls { get; set; }
        @AuraEnabled public List<Medication__c> medications { get; set; }
        @AuraEnabled public List<Dispensing_Order_Line__c> billLines { get; set; }
        @AuraEnabled public Decimal totalTax { get; set; }
        @AuraEnabled public Patient_Bill__c bill { get; set; }
    }
    
    @AuraEnabled
    public static Boolean checkPatientHistory(String patientId) {
        try {
            Integer recordCount = [SELECT COUNT() FROM Medical_Record__c WHERE Patient__c = :patientId LIMIT 1];
            return recordCount > 0;
        } catch (Exception e) {
            return false;
        }
    }
    
    @AuraEnabled
    public static List<TimelineWrapper> getPatientTimeline(String patientId) {
        try {
            List<TimelineWrapper> timeline = new List<TimelineWrapper>();
            
            // --- STEP 1: FETCH MEDICAL RECORDS ---
            List<Medical_Record__c> records = [
                SELECT Id, Name, Visit_Date__c, Doctor_Diagnosis_Summary__c, Treatment__c,
                Image_Analysis_Risk_Level__c, Image_Analysis_Condition__c,
                Image_Analysis__r.Causes__c, Image_Analysis__r.Solution__c,
                Image_Analysis__r.ContentVersion_ID__c,
                Dermatologist__r.Name, Dermatologist__r.Gender__c,
                Dermatologist__r.Phone__c, Dermatologist__r.Email__c,
                Appointment__c, Appointment__r.Name,
                Appointment__r.Appointment_Date__c, Appointment__r.Appointment_Time__c,
                Prescription__c, Prescription__r.Name
                FROM Medical_Record__c
                WHERE Patient__c = :patientId
                ORDER BY Visit_Date__c DESC
            ];
            
            if (records.isEmpty()) return timeline;
            
            // --- STEP 2: PREPARE SETS FOR BULK QUERIES ---
            Set<Id> prescIds = new Set<Id>();
            Set<Id> apptIds  = new Set<Id>();
            
            for (Medical_Record__c mr : records) {
                if (mr.Prescription__c != null) prescIds.add(mr.Prescription__c);
                if (mr.Appointment__c  != null) apptIds.add(mr.Appointment__c);
            }
            
            // --- STEP 3: QUERY MEDICATIONS ---
            Map<Id, List<Medication__c>> medMap = new Map<Id, List<Medication__c>>();
            if (!prescIds.isEmpty()) {
                for (Medication__c med : [
                    SELECT Id, Name, Medicine__c, Medicine__r.Name, Dosage__c, Duration__c,
                    Food_Timing__c, Frequency__c, Patient_Instructions__c, Route__c, Prescription__c
                    FROM Medication__c
                    WHERE Prescription__c IN :prescIds
                ]) {
                    if (!medMap.containsKey(med.Prescription__c)) {
                        medMap.put(med.Prescription__c, new List<Medication__c>());
                    }
                    medMap.get(med.Prescription__c).add(med);
                }
            }
            
            // --- STEP 4: QUERY PATIENT BILLS ---
            Map<Id, Patient_Bill__c> billMap = new Map<Id, Patient_Bill__c>();
            Set<Id> dispOrderIds = new Set<Id>();
            
            if (!apptIds.isEmpty()) {
                for (Patient_Bill__c pb : [
                    SELECT Id, Name, Net_Payable__c, Payment_Status__c, Payment_Mode__c, Appointment__c,
                    Consultation_Fee__c, Pharmacy_Total__c, Discount_Amount_Percentage__c,
                    Bill_Date__c, Dispensing_Order__c
                    FROM Patient_Bill__c
                    WHERE Appointment__c IN :apptIds
                ]) {
                    billMap.put(pb.Appointment__c, pb);
                    if (pb.Dispensing_Order__c != null) {
                        dispOrderIds.add(pb.Dispensing_Order__c);
                    }
                }
            }
            
            // --- STEP 5: QUERY DISPENSING ORDER LINES ---
            Map<Id, List<Dispensing_Order_Line__c>> linesMap = new Map<Id, List<Dispensing_Order_Line__c>>();
            if (!dispOrderIds.isEmpty()) {
                for (Dispensing_Order_Line__c line : [
                    SELECT Id, Medicine__r.Name, Quantity__c, Unit_Price__c,
                    Total_Line_Amount__c, Line_Tax_Amount__c, Applied_GST__c, Dispensing_Order__c
                    FROM Dispensing_Order_Line__c
                    WHERE Dispensing_Order__c IN :dispOrderIds
                ]) {
                    if (!linesMap.containsKey(line.Dispensing_Order__c)) {
                        linesMap.put(line.Dispensing_Order__c, new List<Dispensing_Order_Line__c>());
                    }
                    linesMap.get(line.Dispensing_Order__c).add(line);
                }
            }
            
            /*
// --- STEP 6: QUERY IMAGES LINKED TO PATIENT (Version 3 approach — this is correct) ---
List<ContentDocumentLink> links = [
SELECT ContentDocumentId
FROM ContentDocumentLink
WHERE LinkedEntityId = :patientId
];

// If no images exist at all, stitch what we have and return early
if (links.isEmpty()) {
for (Medical_Record__c mr : records) {
TimelineWrapper w = new TimelineWrapper();
w.record      = mr;
w.imageUrls   = new List<String>();
w.medications = medMap.containsKey(mr.Prescription__c) ? medMap.get(mr.Prescription__c) : new List<Medication__c>();
w.bill        = billMap.containsKey(mr.Appointment__c) ? billMap.get(mr.Appointment__c) : null;
w.billLines   = new List<Dispensing_Order_Line__c>();
w.totalTax    = 0.00;

if (w.bill != null && w.bill.Dispensing_Order__c != null && linesMap.containsKey(w.bill.Dispensing_Order__c)) {
w.billLines = linesMap.get(w.bill.Dispensing_Order__c);
for (Dispensing_Order_Line__c line : w.billLines) {
if (line.Line_Tax_Amount__c != null) {
w.totalTax += line.Line_Tax_Amount__c;
}
}
}

timeline.add(w);
}
return timeline;
}

// --- STEP 7: GET CONTENT VERSIONS FOR PATIENT IMAGES ---
Set<Id> docIds = new Set<Id>();
for (ContentDocumentLink cdl : links) {
docIds.add(cdl.ContentDocumentId);
}

List<ContentVersion> versions = [
SELECT Id, ContentDocumentId, CreatedDate
FROM ContentVersion
WHERE ContentDocumentId IN :docIds AND IsLatest = true
ORDER BY CreatedDate DESC
];

Set<Id> cvIds = new Set<Id>();
for (ContentVersion cv : versions) {
cvIds.add(cv.Id);
}

// --- STEP 8: CREATE/REUSE CONTENT DISTRIBUTIONS FOR PUBLIC URLs ---
Map<Id, ContentDistribution> existingDist = new Map<Id, ContentDistribution>();
for (ContentDistribution cd : [
SELECT Id, ContentVersionId, ContentDownloadUrl
FROM ContentDistribution
WHERE ContentVersionId IN :cvIds
]) {
existingDist.put(cd.ContentVersionId, cd);
}

List<ContentDistribution> toInsert = new List<ContentDistribution>();
Set<Id> needsDist = new Set<Id>();
for (ContentVersion cv : versions) {
if (!existingDist.containsKey(cv.Id)) {
toInsert.add(new ContentDistribution(
Name                          = 'CarePoint-' + cv.Id,
ContentVersionId              = cv.Id,
PreferencesAllowViewInBrowser = true,
PreferencesLinkLatestVersion  = false,
PreferencesNotifyOnVisit      = false,
PreferencesPasswordRequired   = false,
PreferencesExpires            = false
));
needsDist.add(cv.Id);
}
}

if (!toInsert.isEmpty()) {
try {
insert toInsert;
for (ContentDistribution cd : [
SELECT Id, ContentVersionId, ContentDownloadUrl
FROM ContentDistribution
WHERE ContentVersionId IN :needsDist
]) {
existingDist.put(cd.ContentVersionId, cd);
}
} catch (Exception dmlEx) {
System.debug('Could not generate public links: ' + dmlEx.getMessage());
}
}

// --- STEP 9: BUILD cvId → Public URL MAP ---
Map<Id, String> cvToPublicUrl = new Map<Id, String>();
for (Id cvId : existingDist.keySet()) {
ContentDistribution cd = existingDist.get(cvId);
if (cd.ContentDownloadUrl != null) {
cvToPublicUrl.put(cvId, cd.ContentDownloadUrl);
}
}

// --- STEP 10: BUILD cvId → Upload Date MAP ---
Map<Id, Date> cvToDate = new Map<Id, Date>();
for (ContentVersion cv : versions) {
cvToDate.put(cv.Id, cv.CreatedDate.dateGmt());
}

// --- STEP 11: FINAL STITCHING LOOP ---
for (Medical_Record__c mr : records) {
TimelineWrapper w = new TimelineWrapper();
w.record      = mr;
w.imageUrls   = new List<String>();
w.medications = medMap.containsKey(mr.Prescription__c) ? medMap.get(mr.Prescription__c) : new List<Medication__c>();
w.bill        = billMap.containsKey(mr.Appointment__c) ? billMap.get(mr.Appointment__c) : null;
w.billLines   = new List<Dispensing_Order_Line__c>();
w.totalTax    = 0.00;

// Calculate tax from dispensing order lines
if (w.bill != null && w.bill.Dispensing_Order__c != null && linesMap.containsKey(w.bill.Dispensing_Order__c)) {
w.billLines = linesMap.get(w.bill.Dispensing_Order__c);
for (Dispensing_Order_Line__c line : w.billLines) {
if (line.Line_Tax_Amount__c != null) {
w.totalTax += line.Line_Tax_Amount__c;
}
}
}

// Match image to visit by date (Version 3 approach — files are linked to patient)
if (mr.Visit_Date__c != null) {
Date visitDate = mr.Visit_Date__c.dateGmt();
for (Id cvId : cvToDate.keySet()) {
Date imgDate = cvToDate.get(cvId);
if (visitDate == imgDate && cvToPublicUrl.containsKey(cvId)) {
w.imageUrls.add(cvToPublicUrl.get(cvId));
}
}
}

timeline.add(w);
}

return timeline;
*/
            
            // --- STEP 6: BUILD analysisId → ContentVersion ID MAP FROM MR ---
            Map<Id, Id> analysisToCV = new Map<Id, Id>();
            for (Medical_Record__c mr : records) {
                if (mr.Image_Analysis__c != null && mr.Image_Analysis__r.ContentVersion_ID__c != null) {
                    analysisToCV.put(mr.Image_Analysis__c, (Id) mr.Image_Analysis__r.ContentVersion_ID__c);
                }
            }
            
            // --- STEP 7: GET CONTENT DISTRIBUTIONS FOR THOSE CV IDs ---
            Map<Id, String> analysisToUrl = new Map<Id, String>();
            
            if (!analysisToCV.isEmpty()) {
                Set<Id> cvIds = new Set<Id>(analysisToCV.values());
                
                // Check existing CDs
                Map<Id, ContentDistribution> existingDist = new Map<Id, ContentDistribution>();
                for (ContentDistribution cd : [
                    SELECT Id, ContentVersionId, ContentDownloadUrl
                    FROM ContentDistribution
                    WHERE ContentVersionId IN :cvIds
                ]) {
                    existingDist.put(cd.ContentVersionId, cd);
                }
                
                // Build analysisId → URL map
                for (Id analysisId : analysisToCV.keySet()) {
                    Id cvId = analysisToCV.get(analysisId);
                    ContentDistribution cd = existingDist.get(cvId);
                    if (cd != null && cd.ContentDownloadUrl != null) {
                        analysisToUrl.put(analysisId, cd.ContentDownloadUrl);
                    }
                }
            }
            
            // --- STEP 8: FINAL STITCHING LOOP ---
            for (Medical_Record__c mr : records) {
                TimelineWrapper w = new TimelineWrapper();
                w.record      = mr;
                w.imageUrls   = new List<String>();
                w.medications = medMap.containsKey(mr.Prescription__c) ? medMap.get(mr.Prescription__c) : new List<Medication__c>();
                w.bill        = billMap.containsKey(mr.Appointment__c) ? billMap.get(mr.Appointment__c) : null;
                w.billLines   = new List<Dispensing_Order_Line__c>();
                w.totalTax    = 0.00;
                
                if (w.bill != null && w.bill.Dispensing_Order__c != null && linesMap.containsKey(w.bill.Dispensing_Order__c)) {
                    w.billLines = linesMap.get(w.bill.Dispensing_Order__c);
                    for (Dispensing_Order_Line__c line : w.billLines) {
                        if (line.Line_Tax_Amount__c != null) w.totalTax += line.Line_Tax_Amount__c;
                    }
                }
                
                // Direct match via ContentVersion_ID__c — no date comparison, no CDL query
                if (mr.Image_Analysis__c != null && analysisToUrl.containsKey(mr.Image_Analysis__c)) {
                    w.imageUrls.add(analysisToUrl.get(mr.Image_Analysis__c));
                }
                
                timeline.add(w);
            }
            
            return timeline;
            
        } catch (Exception e) {
            throw new AuraHandledException('Server Error: ' + e.getMessage());
        }
    }
    
    //-----------------------------------------------
    
    @AuraEnabled
    public static Image_Analysis__c getLatestAnalysis(Id patientId) {
        Datetime fiveMinutesAgo = System.now().addMinutes(-5);
        
        List<Image_Analysis__c> results = [
            SELECT Id, Risk_Level__c, Causes__c, Condition__c, Solution__c, CreatedDate 
            FROM Image_Analysis__c 
            WHERE Patient__c = :patientId 
            AND CreatedDate >= :fiveMinutesAgo 
            ORDER BY CreatedDate DESC 
            LIMIT 1
        ];
        
        if (!results.isEmpty()) {
            return results[0];
        }
        return null;
    }
    
    @AuraEnabled
    public static void updateDoctorNeeded(Id analysisId, Boolean isNeeded) {
        try {
            Image_Analysis__c analysis = new Image_Analysis__c(
                Id = analysisId,
                Doctor_Needed__c = isNeeded
            );
            update analysis;
        } catch (Exception e) {
            throw new AuraHandledException('Failed to update record: ' + e.getMessage());
        }
    }
}