public without sharing class RequestImageUpload {
    @InvocableMethod(label='Request Patient Image Upload' description='Triggers the custom LWC upload UI in the chat.')
    public static List<ActionResponse> requestUpload(List<String> patientAutoNumbers) {
        List<ActionResponse> responses = new List<ActionResponse>();
        
        // 1. Query the database to find the actual Salesforce Record ID using the PAT-0001 Auto-Number
        List<Patient__c> patients = [
            SELECT Id, Name 
            FROM Patient__c 
            WHERE Name IN :patientAutoNumbers
        ];
        
        // 2. Create a Map to link PAT-0001 to its true 18-character Id
        Map<String, String> nameToIdMap = new Map<String, String>();
        for(Patient__c p : patients) {
            nameToIdMap.put(p.Name, p.Id);
        }
        
        // 3. Process the AI's requests
        for(String autoNum : patientAutoNumbers) {
            ImageUploadData data = new ImageUploadData();
            
            // Swap the Auto-Number from the chat for the real Salesforce ID!
            if (nameToIdMap.containsKey(autoNum)) {
                data.patientId = nameToIdMap.get(autoNum);
            } else {
                data.patientId = ''; // If not found, leave blank to fail gracefully
            }
            
            data.promptMessage = 'Please securely upload your image below:';
            
            ActionResponse res = new ActionResponse();
            res.uploadData = data;
            responses.add(res);
        }
        return responses;
    }
}