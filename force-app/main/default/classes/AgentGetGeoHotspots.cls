public with sharing class AgentGetGeoHotspots {
 
    public class Request {
        @InvocableVariable(label='Placeholder' required=false)
        public String placeholder;
    }
    public class Response {
        @InvocableVariable public String summary;
    }
 
    @InvocableMethod(
        label='Get Geographic Patient Hotspots'
        description='Returns cities with highest patient volume and districts with highest severe case concentration.'
        category='CarePoint Analytics'
    )
    public static List<Response> execute(List<Request> requests) {
        Response res = new Response();
        res.summary  = buildSummary();
        return new List<Response>{ res };
    }
 
    @AuraEnabled(cacheable=true)
    public static String getGeoHotspotSummary() {
        return buildSummary();
    }
 
    private static String buildSummary() {
        try {
            List<CarePointHealthCloudController.ChartDataWrapper> cityData =
                CarePointHealthCloudController.getPatientsByCity();
            List<CarePointHealthCloudController.ChartDataWrapper> severeData =
                CarePointHealthCloudController.getSevereCasesByDistrict();
            String cities = '';
            for (Integer i = 0; i < Math.min(3, cityData.size()); i++) {
                cities += cityData[i].label + ' (' + cityData[i].value + ') · ';
            }
            String severe = '';
            for (Integer i = 0; i < Math.min(3, severeData.size()); i++) {
                severe += severeData[i].label + ' (' + severeData[i].value + ' severe) · ';
            }
            return 'Top patient cities: '            + cities.removeEnd(' · ') + '. ' +
                   'Highest severe-case districts: ' + severe.removeEnd(' · ') + '.';
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
}