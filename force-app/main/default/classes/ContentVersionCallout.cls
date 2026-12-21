public class ContentVersionCallout {
    
    @future(callout=true)
    public static void analyzeImages(List<Id> cdlIds) {
        
        List<ContentDocumentLink> links = [
            SELECT ContentDocumentId, LinkedEntityId 
            FROM ContentDocumentLink 
            WHERE Id IN :cdlIds
        ];
        
        Map<Id, Id> docToPatientMap = new Map<Id, Id>();
        for (ContentDocumentLink link : links) {
            docToPatientMap.put(link.ContentDocumentId, link.LinkedEntityId);
        }
        
        List<ContentVersion> cvList = [
            SELECT Id, ContentDocumentId, FileExtension 
            FROM ContentVersion 
            WHERE ContentDocumentId IN :docToPatientMap.keySet() 
            AND IsLatest = true
        ];
        
        // Build ONE payload with all image IDs — single callout
        List<Map<String, String>> imagePayloads = new List<Map<String, String>>();
        Map<Id, Id> cvToPatientMap = new Map<Id, Id>();
        
        for (ContentVersion cv : cvList) {
            String ext = cv.FileExtension != null ? cv.FileExtension.toLowerCase() : '';
            if (ext == 'jpg' || ext == 'png' || ext == 'jpeg') {
                cvToPatientMap.put(cv.Id, docToPatientMap.get(cv.ContentDocumentId));
                Map<String, String> entry = new Map<String, String>{
                    'contentVersionId' => cv.Id,
                        'patientId'        => docToPatientMap.get(cv.ContentDocumentId)
                        };
                            imagePayloads.add(entry);
            }
        }
        
        if (imagePayloads.isEmpty()) return;
        
        // Single HTTP callout with all IDs
        HttpRequest req = new HttpRequest();
        //Ngrok
        //req.setEndpoint('https://alabaster-annex-settling.ngrok-free.dev/analyze-image'); 	//@Ansari
        //req.setEndpoint('https://spool-overkill-landlady.ngrok-free.dev/analyze-image');	//@Zahir
        
        //CloudHub:
        //req.setEndpoint('https://carepoint-application-qivclk.5sc6y6-3.usa-e2.cloudhub.io/analyze-image');
        req.setEndpoint('https://carepoint-5jmgym.5sc6y6-1.usa-e2.cloudhub.io/analyze-image');
        
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(JSON.serialize(imagePayloads));
        req.setTimeout(120000);
        
        Http http = new Http();
        HttpResponse res = http.send(req);
        
        if (res.getStatusCode() == 200) {
            List<Object> results = (List<Object>) JSON.deserializeUntyped(res.getBody());
            List<Image_Analysis__c> analysesToInsert = new List<Image_Analysis__c>();
            
            for (Object r : results) {
                Map<String, Object> result = (Map<String, Object>) r;
                String cvId = (String) result.get('contentVersionId');
                String causesText = '';
                
                if (result.get('causes') != null) {
                    List<Object> causesObjList = (List<Object>) result.get('causes');
                    List<String> causesList = new List<String>();
                    for (Object obj : causesObjList) causesList.add((String) obj);
                    causesText = String.join(causesList, '\n');
                }
                
                analysesToInsert.add(new Image_Analysis__c(
                    ContentVersion_ID__c = cvId,
                    Patient__c           = cvToPatientMap.get((Id) cvId),
                    Risk_Level__c        = (String) result.get('riskLevel'),
                    Condition__c         = (String) result.get('possibleCondition'),
                    Causes__c            = causesText,
                    Solution__c          = (String) result.get('solution'),
                    Doctor_Needed__c     = (Boolean) result.get('doctorNeeded')
                ));
            }
            
            if (!analysesToInsert.isEmpty()) insert analysesToInsert;
        }
    }
}