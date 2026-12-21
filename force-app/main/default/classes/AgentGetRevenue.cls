public with sharing class AgentGetRevenue {
//Action 2
    public class Request {
        @InvocableVariable(label='Payment mode filter (optional)' required=false)
        public String paymentMode;
    }

    public class Response {
        @InvocableVariable public String  summary;
        @InvocableVariable public Decimal totalRevenue;
    }

    @InvocableMethod(
        label='Get Revenue by Payment Mode'
        description='Returns total revenue broken down by Cash, Card, and UPI.'
        category='CarePoint Analytics'
    )
    public static List<Response> execute(List<Request> requests) {
        String result = buildSummary();
        Response res  = new Response();
        res.summary   = result;
        return new List<Response>{ res };
    }

    @AuraEnabled(cacheable=true)
    public static String getRevenueSummary() {
        return buildSummary();
    }

    private static String buildSummary() {
        try {
            List<CarePointHealthCloudController.RevenueByModeWrapper> data =
                CarePointHealthCloudController.getRevenueByPaymentMode();

            Decimal total    = 0;
            String  breakdown = '';
            for (CarePointHealthCloudController.RevenueByModeWrapper r : data) {
                total     += r.totalAmount;
                breakdown += r.paymentMode + ': ₹' +
                             r.totalAmount.setScale(0).toPlainString() + '  |  ';
            }
            return 'Revenue breakdown — ' + breakdown +
                   'Total: ₹' + total.setScale(0).toPlainString() + '.';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}