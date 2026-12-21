public class CarePointFHIRService {

    private static final String MULE_FHIR_ENDPOINT =
        'https://carepoint-application-kfpp1n.5sc6y6-2.usa-e2.cloudhub.io/push-to-fhir';
        //'https://alabaster-annex-settling.ngrok-free.dev/push-to-fhir';
        

    @future(callout=true)
    public static void pushToFHIRAsync(String medicalRecordId) {

        System.debug('[FHIR Service] Starting FHIR push for: ' + medicalRecordId);

        try {
            Map<String, String> bodyMap = new Map<String, String>{
                'medicalRecordId' => medicalRecordId
            };
            String requestBody = JSON.serialize(bodyMap);

            HttpRequest req = new HttpRequest();
            req.setEndpoint(MULE_FHIR_ENDPOINT);
            req.setMethod('POST');
            req.setHeader('Content-Type', 'application/json');
            req.setHeader('Accept', 'application/json');
            req.setHeader('X-Source', 'Salesforce-CarePoint-Trigger');
            req.setBody(requestBody);
            req.setTimeout(60000);

            Http http = new Http();
            HttpResponse res = http.send(req);

            System.debug('[FHIR Service] MuleSoft response status: ' + res.getStatusCode());
            System.debug('[FHIR Service] MuleSoft response body: ' + res.getBody());

            if (res.getStatusCode() == 200) {
                Map<String, Object> parsed = 
                    (Map<String, Object>) JSON.deserializeUntyped(res.getBody());

                Boolean success  = (Boolean) parsed.get('success');
                String  bundleId = (String)  parsed.get('fhirBundleId');

                if (success == true && bundleId != null) {
                    System.debug('[FHIR Service] Successfully pushed. Bundle ID: ' + bundleId);
                } else {
                    System.debug('[FHIR Service] Mule returned success=false: ' + res.getBody());
                }
            } else {
                System.debug('[FHIR Service] Non-200 response: ' 
                    + res.getStatusCode() + ' | ' + res.getBody());
            }

        } catch (Exception e) {
            System.debug('[FHIR Service] Exception: ' + e.getMessage()
                + ' | Stack: ' + e.getStackTraceString());
        }
    }
}