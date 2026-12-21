public with sharing class AgentGetDoctorPerformance {
 
    public class Request {
        @InvocableVariable(label='Placeholder' required=false)
        public String placeholder;
    }
    public class Response {
        @InvocableVariable public String summary;
    }
 
    @InvocableMethod(
        label='Get Doctor Performance Summary'
        description='Returns completed diagnoses count per doctor, ranked highest to lowest.'
        category='CarePoint Analytics'
    )
    public static List<Response> execute(List<Request> requests) {
        Response res = new Response();
        res.summary  = buildSummary();
        return new List<Response>{ res };
    }
 
    @AuraEnabled(cacheable=true)
    public static String getDoctorPerformanceSummary() {
        return buildSummary();
    }
 
    private static String buildSummary() {
        try {
            List<Appointment__c> data =
                CarePointHealthCloudController.getDoctorPerformance();
            Map<String, Integer> docMap = new Map<String, Integer>();
            for (Appointment__c a : data) {
                String name = a.Dermatologist__r?.Name ?? 'Unknown';
                docMap.put(name, (docMap.get(name) ?? 0) + 1);
            }
            List<String> lines = new List<String>();
            for (String k : docMap.keySet()) {
                lines.add(k + ': ' + docMap.get(k) + ' diagnoses');
            }
            return lines.isEmpty()
                ? 'No completed diagnoses recorded yet.'
                : 'Doctor performance (completed diagnoses) — ' +
                  String.join(lines, ' · ') + '.';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}