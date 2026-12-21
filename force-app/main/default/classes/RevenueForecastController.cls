public class RevenueForecastController {

    public class MonthlyBreakdown {
        @AuraEnabled public String  month;
        @AuraEnabled public Decimal predicted;
        @AuraEnabled public Decimal profit;
        @AuraEnabled public Decimal loss;
    }

    public class ForecastItem {
        @AuraEnabled public Integer              year;
        @AuraEnabled public Decimal              revenue;
        @AuraEnabled public Decimal              pharmacy;
        @AuraEnabled public Decimal              consultation;
        @AuraEnabled public Decimal              confidenceHigh;
        @AuraEnabled public Decimal              confidenceLow;
        @AuraEnabled public String               confidence;
        @AuraEnabled public Decimal              profitScenario;
        @AuraEnabled public Decimal              lossScenario;
        @AuraEnabled public Decimal              deviation;
        @AuraEnabled public List<MonthlyBreakdown> monthlyBreakdown;
    }

    public class DashboardResult {
        @AuraEnabled public Integer          baseYear;
        @AuraEnabled public Decimal          totalRevenue;
        @AuraEnabled public Decimal          avgMonthly;
        @AuraEnabled public Decimal          projectedCurrentYear;
        @AuraEnabled public Decimal          growthRate;
        @AuraEnabled public String           trendDirection;
        @AuraEnabled public String           insight;
        @AuraEnabled public List<ForecastItem> forecast;
        @AuraEnabled public String           lastRefreshed;
    }

    // ── Seasonal weights (must sum to 1.0) ───────────────────────────────────
    private static final List<Decimal> SEASONAL_WEIGHTS = new List<Decimal>{
        0.07, 0.07, 0.08, 0.08, 0.09, 0.09,
        0.09, 0.09, 0.08, 0.09, 0.09, 0.08
    };
    private static final List<String> MONTH_NAMES = new List<String>{
        'Jan','Feb','Mar','Apr','May','Jun',
        'Jul','Aug','Sep','Oct','Nov','Dec'
    };

    @AuraEnabled(cacheable=false)
    public static DashboardResult getForecastData() {

        // ── 1. Fetch the stored AI forecast record ───────────────────────────
        List<Revenue_Forecast_Result__c> records = [
                       // This should say AI_Insight__c  
            SELECT AI_Insight__c, Last_Refreshed__c, Base_Year__c,
                   Total_Revenue__c, AI_Response__c, 
                   Trend_Direction__c, Growth_Rate__c
            FROM Revenue_Forecast_Result__c
            WHERE  Name = 'Latest Forecast'
            ORDER BY Last_Refreshed__c DESC
            LIMIT  1
        ];

        if (records.isEmpty()) {
            throw new AuraHandledException(
                'No forecast data found. Please run the Revenue Forecast Flow first.'
            );
        }

        Revenue_Forecast_Result__c rec = records[0];
        String aiResponse = rec.AI_Insight__c;

        System.debug('=== RAW AI_Insight__c (first 500) === ' + 
                     (aiResponse != null ? aiResponse.left(500) : 'NULL'));

        if (String.isBlank(aiResponse)) {
            throw new AuraHandledException(
                'AI_Insight__c is empty. Re-run the Revenue Forecast Flow.'
            );
        }

        // ── 2. Clean the JSON string ─────────────────────────────────────────
        aiResponse = aiResponse
            .replaceAll('(?i)```json', '')
            .replaceAll('```', '')
            .replaceAll('\\u00A0', ' ')
            .replaceAll('[\\u200B-\\u200D\\uFEFF]', '')
            .trim();

        Integer jsonStart = aiResponse.indexOf('{');
        Integer jsonEnd   = aiResponse.lastIndexOf('}');
        if (jsonStart >= 0 && jsonEnd > jsonStart) {
            aiResponse = aiResponse.substring(jsonStart, jsonEnd + 1);
        }

        System.debug('=== CLEANED JSON (first 500) === ' + aiResponse.left(500));

        // ── 3. Parse JSON ────────────────────────────────────────────────────
        Map<String, Object> parsed;
        try {
            parsed = (Map<String, Object>) JSON.deserializeUntyped(aiResponse);
        } catch (Exception ex) {
            throw new AuraHandledException(
                'JSON parse failed: ' + ex.getMessage() +
                ' | First 400 chars: ' + aiResponse.left(400)
            );
        }

        // ── 4. Build top-level result ────────────────────────────────────────
        DashboardResult result      = new DashboardResult();
        result.baseYear             = toInteger(parsed.get('baseYear'));
        result.totalRevenue         = toDecimal(parsed.get('totalRevenue'));
        result.avgMonthly           = toDecimal(parsed.get('avgMonthly'));
        result.projectedCurrentYear = toDecimal(parsed.get('projectedCurrentYear'));
        result.growthRate           = toDecimal(parsed.get('growthRate'));
        result.trendDirection       = strVal(parsed.get('trendDirection'), 'increasing');
        result.insight              = strVal(parsed.get('insight'), 'Revenue trend is stable.');
        result.lastRefreshed        = String.valueOf(rec.Last_Refreshed__c);

        // Fall back to stored field values if AI returned zeros
        if (result.totalRevenue == 0 && rec.Total_Revenue__c != null) {
            result.totalRevenue = rec.Total_Revenue__c;
        }
        if (result.growthRate == 0 && rec.Growth_Rate__c != null) {
            result.growthRate = rec.Growth_Rate__c;
        }
        if (result.trendDirection == 'increasing' && rec.Trend_Direction__c != null) {
            result.trendDirection = rec.Trend_Direction__c;
        }

        // Ensure growthRate is reasonable (default 10% if missing)
        if (result.growthRate == 0) {
            result.growthRate = 10.0;
        }

        System.debug('=== totalRevenue=' + result.totalRevenue 
                   + ' | avgMonthly=' + result.avgMonthly 
                   + ' | growthRate=' + result.growthRate);

        // ── 5. Parse forecast array ──────────────────────────────────────────
        List<Object>      forecastList = (List<Object>) parsed.get('forecast');
        List<ForecastItem> forecasts   = new List<ForecastItem>();

        if (forecastList != null && !forecastList.isEmpty()) {
            for (Object item : forecastList) {
                Map<String, Object> f = (Map<String, Object>) item;
                ForecastItem fi       = new ForecastItem();

                fi.year     = toInteger(f.get('year'));
                fi.revenue  = toDecimal(f.get('revenue'));
                fi.confidence = strVal(f.get('confidence'), 'medium');

                // ── If AI returned 0 for revenue, recalculate from prior year ──
                if (fi.revenue == 0 && !forecasts.isEmpty()) {
                    Decimal prior = forecasts[forecasts.size() - 1].revenue;
                    fi.revenue    = (prior * (1 + result.growthRate / 100)).setScale(2);
                } else if (fi.revenue == 0 && result.totalRevenue > 0) {
                    // First forecast year: project from actual avg monthly
                    Decimal avgM  = result.avgMonthly > 0
                                  ? result.avgMonthly
                                  : (result.totalRevenue / 3);
                    fi.revenue    = (avgM * 12 * (1 + result.growthRate / 100)).setScale(2);
                }

                // ── Derived splits ────────────────────────────────────────────
                fi.pharmacy     = toDecimalWithFallback(f.get('pharmacy'),    fi.revenue * 0.35);
                fi.consultation = toDecimalWithFallback(f.get('consultation'),fi.revenue * 0.65);
                fi.confidenceHigh = toDecimalWithFallback(f.get('confidenceHigh'), fi.revenue * 1.20);
                fi.confidenceLow  = toDecimalWithFallback(f.get('confidenceLow'),  fi.revenue * 0.80);
                fi.profitScenario = (fi.revenue * 1.15).setScale(2);
                fi.lossScenario   = (fi.revenue * 0.85).setScale(2);
                fi.deviation      = (fi.revenue * 0.15).setScale(2);

                // ── Monthly breakdown ─────────────────────────────────────────
                // Try to use AI-provided breakdown first; fall back to seasonal weights
                List<Object> aiMonths = (List<Object>) f.get('monthlyBreakdown');
                List<MonthlyBreakdown> months = new List<MonthlyBreakdown>();

                if (aiMonths != null && aiMonths.size() == 12) {
                    Boolean aiMonthsValid = true;
                    for (Object mo : aiMonths) {
                        Map<String, Object> m = (Map<String, Object>) mo;
                        if (toDecimal(m.get('predicted')) == 0) {
                            aiMonthsValid = false;
                            break;
                        }
                    }
                    if (aiMonthsValid) {
                        for (Object mo : aiMonths) {
                            Map<String, Object> m = (Map<String, Object>) mo;
                            MonthlyBreakdown mb   = new MonthlyBreakdown();
                            mb.month     = strVal(m.get('month'), '');
                            mb.predicted = toDecimal(m.get('predicted'));
                            mb.profit    = toDecimalWithFallback(m.get('profit'), mb.predicted * 1.15);
                            mb.loss      = toDecimalWithFallback(m.get('loss'),   mb.predicted * 0.85);
                            months.add(mb);
                        }
                    }
                }

                // Fall back to seasonal weight calculation if AI months were missing/zero
                if (months.isEmpty()) {
                    for (Integer i = 0; i < 12; i++) {
                        MonthlyBreakdown mb = new MonthlyBreakdown();
                        mb.month     = MONTH_NAMES[i];
                        mb.predicted = (fi.revenue * SEASONAL_WEIGHTS[i]).setScale(2);
                        mb.profit    = (mb.predicted * 1.15).setScale(2);
                        mb.loss      = (mb.predicted * 0.85).setScale(2);
                        months.add(mb);
                    }
                }

                fi.monthlyBreakdown = months;
                forecasts.add(fi);

                System.debug('Year=' + fi.year 
                           + ' | revenue=' + fi.revenue 
                           + ' | pharmacy=' + fi.pharmacy
                           + ' | consultation=' + fi.consultation
                           + ' | confidenceHigh=' + fi.confidenceHigh);
            }
        }else {
            // No forecast from AI — generate from scratch without Math.pow error
            Decimal baseRev = result.avgMonthly > 0 ? (result.avgMonthly * 12) : result.totalRevenue * 4;
            Integer baseYr  = result.baseYear > 0 ? result.baseYear : Date.today().year();
            Decimal rate    = result.growthRate / 100;
 
            List<String> confidenceLevels = new List<String>{'high','high','medium','medium','low'};
 
            // ── FIXED: compound manually without Math.pow ────────────────────
            Decimal compoundedRev = baseRev;
            for (Integer i = 0; i < 5; i++) {
                compoundedRev = (compoundedRev * (1 + rate)).setScale(2);
 
                ForecastItem fi   = new ForecastItem();
                fi.year           = baseYr + i + 1;
                fi.revenue        = compoundedRev;
                fi.pharmacy       = (fi.revenue * 0.35).setScale(2);
                fi.consultation   = (fi.revenue * 0.65).setScale(2);
                fi.confidenceHigh = (fi.revenue * 1.20).setScale(2);
                fi.confidenceLow  = (fi.revenue * 0.80).setScale(2);
                fi.confidence     = confidenceLevels[i];
                fi.profitScenario = (fi.revenue * 1.15).setScale(2);
                fi.lossScenario   = (fi.revenue * 0.85).setScale(2);
                fi.deviation      = (fi.revenue * 0.15).setScale(2);
 
                List<MonthlyBreakdown> months = new List<MonthlyBreakdown>();
                for (Integer m = 0; m < 12; m++) {
                    MonthlyBreakdown mb = new MonthlyBreakdown();
                    mb.month     = MONTH_NAMES[m];
                    mb.predicted = (fi.revenue * SEASONAL_WEIGHTS[m]).setScale(2);
                    mb.profit    = (mb.predicted * 1.15).setScale(2);
                    mb.loss      = (mb.predicted * 0.85).setScale(2);
                    months.add(mb);
                }
                fi.monthlyBreakdown = months;
                forecasts.add(fi);
            }
        }
 
        result.forecast = forecasts;
        return result;
    }

    // ── Helpers ──────────────────────────────────────────────────────────────

    private static Decimal toDecimal(Object val) {
        if (val == null) return 0;
        try { return Decimal.valueOf(String.valueOf(val)); }
        catch (Exception e) { return 0; }
    }

    /** Returns fallback if val is null or 0 */
    private static Decimal toDecimalWithFallback(Object val, Decimal fallback) {
        Decimal d = toDecimal(val);
        return (d == 0) ? fallback.setScale(2) : d;
    }

    private static Integer toInteger(Object val) {
        if (val == null) return 0;
        try { return Integer.valueOf(String.valueOf(val).split('\\.')[0]); }
        catch (Exception e) { return 0; }
    }

    private static String strVal(Object val, String defaultVal) {
        if (val == null || String.isBlank(String.valueOf(val))) return defaultVal;
        return String.valueOf(val);
    }
}