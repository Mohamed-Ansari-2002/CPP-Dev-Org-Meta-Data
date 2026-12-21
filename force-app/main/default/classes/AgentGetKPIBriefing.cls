public with sharing class AgentGetKPIBriefing {
 
    public class Request {
        @InvocableVariable(label='Placeholder' required=false)
        public String placeholder;
    }
    public class Response {
        @InvocableVariable public String summary;
    }
 
    // ── Used by Agentforce (Invocable Method) ─────────────────────────────
    @InvocableMethod(
        label='Get Dashboard KPI Briefing'
        description='Returns KPI summary: patients, appointments, revenue, severe cases, diagnoses, AI analyses, active doctors.'
        category='CarePoint Analytics'
    )
    public static List<Response> execute(List<Request> requests) {
        Response res = new Response();
        res.summary  = buildSummary();
        return new List<Response>{ res };
    }
 
    // ── Used by LWC chatbot (AuraEnabled) ────────────────────────────────
    @AuraEnabled(cacheable=true)
    public static String getKPISummary() {
        return buildSummary();
    }
 
    private static String buildSummary() {
        try {
            CarePointHealthCloudController.DashboardStatsWrapper s =
                CarePointHealthCloudController.getDashboardStats();
            return
                'Today\'s dashboard summary: ' +
                s.totalPatients      + ' total patients registered. ' +
                s.todayAppointments  + ' appointments today (' +
                s.missedAppointments + ' missed). ' +
                s.severeCases        + ' severe risk cases need immediate attention. ' +
                s.doctorNeededCases  + ' cases awaiting doctor booking. ' +
                s.completedDiagnoses + ' diagnoses completed all-time. ' +
                s.aiAnalysisCases    + ' AI image analyses performed. ' +
                s.activeDoctors      + ' doctors currently on duty. ' +
                'Total revenue: ₹' + s.totalRevenue.setScale(0).toPlainString() + '.';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}