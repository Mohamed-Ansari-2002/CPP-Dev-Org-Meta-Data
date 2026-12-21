public with sharing class AgentGetAIPerformance {
 
    public class Request {
        @InvocableVariable(label='Placeholder' required=false)
        public String placeholder;
    }
    public class Response {
        @InvocableVariable public String  summary;
        @InvocableVariable public Decimal accuracyPercent;
    }
 
    @InvocableMethod(
        label='Get AI Diagnostic Performance'
        description='Returns AI accuracy % vs doctor diagnoses, plus Severe/Intermediate/Normal risk distribution.'
        category='CarePoint Analytics'
    )
    public static List<Response> execute(List<Request> requests) {
        Response res        = new Response();
        res.summary         = buildSummary();
        res.accuracyPercent = CarePointHealthCloudController.getAIAccuracy();
        return new List<Response>{ res };
    }
 
    @AuraEnabled(cacheable=true)
    public static String getAIPerformanceSummary() {
        return buildSummary();
    }
 
    private static String buildSummary() {
        try {
            Decimal accuracy = CarePointHealthCloudController.getAIAccuracy();
            List<CarePointHealthCloudController.ChartDataWrapper> riskData =
                CarePointHealthCloudController.getRiskAnalytics();
            String riskSummary = '';
            for (CarePointHealthCloudController.ChartDataWrapper r : riskData) {
                riskSummary += r.label + ': ' + r.value + ' cases · ';
            }
            return 'AI diagnostic accuracy: ' + accuracy +
                   '% match with doctor diagnoses. ' +
                   'Risk distribution — ' + riskSummary.removeEnd(' · ') + '.';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}