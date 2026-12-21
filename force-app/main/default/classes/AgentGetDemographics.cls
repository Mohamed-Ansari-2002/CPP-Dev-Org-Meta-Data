public with sharing class AgentGetDemographics {
 
    public class Request {
        @InvocableVariable(label='Type: disease | age | city | gender' required=true)
        public String type;
    }
    public class Response {
        @InvocableVariable public String summary;
    }
 
    @InvocableMethod(
        label='Get Patient Demographics'
        description='Returns patient distribution by disease, age group, city, or gender.'
        category='CarePoint Analytics'
    )
    public static List<Response> execute(List<Request> requests) {
        String dtype = (requests[0]?.type ?? 'disease').toLowerCase();
        Response res = new Response();
        res.summary  = buildSummary(dtype);
        return new List<Response>{ res };
    }
 
    @AuraEnabled(cacheable=true)
    public static String getDemographicsSummary(String type) {
        return buildSummary(type != null ? type.toLowerCase() : 'disease');
    }
 
    private static String buildSummary(String dtype) {
        try {
            List<CarePointHealthCloudController.ChartDataWrapper> data;
            String label;
            if      (dtype == 'age')    { data = CarePointHealthCloudController.getPatientsByAge();     label = 'age group'; }
            else if (dtype == 'city')   { data = CarePointHealthCloudController.getPatientsByCity();    label = 'city'; }
            else if (dtype == 'gender') { data = CarePointHealthCloudController.getPatientsByGender();  label = 'gender'; }
            else                        { data = CarePointHealthCloudController.getPatientsByDisease(); label = 'disease'; }
            String result = 'Patient breakdown by ' + label + ': ';
            for (CarePointHealthCloudController.ChartDataWrapper d : data) {
                result += d.label + ' (' + d.value + ') · ';
            }
            return result.removeEnd(' · ');
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}