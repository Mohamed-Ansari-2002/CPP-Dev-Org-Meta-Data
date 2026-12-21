public with sharing class AgentGetAppointmentTrends {
 
    public class Request {
        @InvocableVariable(label='Placeholder' required=false)
        public String placeholder;
    }
    public class Response {
        @InvocableVariable public String summary;
    }
 
    @InvocableMethod(
        label='Get Appointment Trend Summary'
        description='Returns appointment trends over the last 6 months: completed, missed, scheduled counts and completion rate.'
        category='CarePoint Analytics'
    )
    public static List<Response> execute(List<Request> requests) {
        Response res = new Response();
        res.summary  = buildSummary();
        return new List<Response>{ res };
    }
 
    @AuraEnabled(cacheable=true)
    public static String getAppointmentTrendSummary() {
        return buildSummary();
    }
 
    private static String buildSummary() {
        try {
            List<Appointment__c> appts =
                CarePointHealthCloudController.getAppointmentTrends();
            Integer completed = 0, missed = 0, scheduled = 0;
            for (Appointment__c a : appts) {
                if      (a.Appointment_Status__c == 'Doctor Diagnosis Completed') completed++;
                else if (a.Appointment_Status__c == 'Missed')                     missed++;
                else                                                               scheduled++;
            }
            String rate = appts.size() > 0
                ? ((Decimal) completed / appts.size() * 100).setScale(1) + '%'
                : '0%';
            return 'Last 6 months — ' + appts.size() + ' total appointments: ' +
                   completed + ' completed, ' +
                   scheduled + ' scheduled/active, ' +
                   missed    + ' missed. ' +
                   'Completion rate: ' + rate + '.';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}