public class RevenueKpiController {

    @AuraEnabled(cacheable=false)
    public static String getRevenueDataForPrompt() {
        
        List<AggregateResult> rows = [
            SELECT CALENDAR_YEAR(Bill_Date__c) yr,
                   CALENDAR_MONTH(Bill_Date__c) mo,
                   SUM(Net_Payable__c) total,
                   COUNT(Id) cnt
            FROM Patient_Bill__c
            WHERE Payment_Status__c = 'Paid'
              AND Bill_Date__c = LAST_N_MONTHS:12
            GROUP BY CALENDAR_YEAR(Bill_Date__c), CALENDAR_MONTH(Bill_Date__c)
            ORDER BY CALENDAR_YEAR(Bill_Date__c) ASC, 
                     CALENDAR_MONTH(Bill_Date__c) ASC
        ];
        
        String output = 'Month, Total Revenue, Bill Count\n';
        for (AggregateResult r : rows) {
            Integer mo = (Integer) r.get('mo');
            String moStr = mo < 10 ? '0' + mo : String.valueOf(mo);
            output += r.get('yr') + '-' + moStr 
                    + ', ' + r.get('total') 
                    + ', ' + r.get('cnt') + '\n';
        }
        
        return output;
    }
}