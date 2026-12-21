public with sharing class FuturePredictionController {

    // ── Wrapper returned to LWC ───────────────────────────────────────────────
    public class PredictionWrapper {

        // Revenue
        @AuraEnabled public Decimal revenueCurrentMonth;
        @AuraEnabled public Decimal revenueGrowthRate;        // % per month
        @AuraEnabled public List<Decimal> revenue6Months;     // list of 6 monthly values
        @AuraEnabled public List<Decimal> revenue12Months;    // list of 12 monthly values
        @AuraEnabled public Decimal revenueTotal6M;
        @AuraEnabled public Decimal revenueTotal12M;

        // Patients
        @AuraEnabled public Integer patientCurrentCount;
        @AuraEnabled public Decimal patientGrowthRate;
        @AuraEnabled public List<Integer> patient6Months;
        @AuraEnabled public List<Integer> patient12Months;
        @AuraEnabled public Integer patientTotal6M;
        @AuraEnabled public Integer patientTotal12M;

        // Appointments
        @AuraEnabled public Integer apptCurrentMonth;
        @AuraEnabled public Decimal apptGrowthRate;
        @AuraEnabled public List<Integer> appt6Months;
        @AuraEnabled public List<Integer> appt12Months;
        @AuraEnabled public Integer apptTotal6M;
        @AuraEnabled public Integer apptTotal12M;

        // Disease forecast (top 5 conditions)
        @AuraEnabled public List<DiseaseProjection> diseaseProjections6M;
        @AuraEnabled public List<DiseaseProjection> diseaseProjections12M;

        // Chart labels
        @AuraEnabled public List<String> labels6M;
        @AuraEnabled public List<String> labels12M;

        // Insights
        @AuraEnabled public List<String> insights;

        // Doctor recommendation
        @AuraEnabled public Integer recommendedDoctors;
    }

    public class DiseaseProjection {
        @AuraEnabled public String  condition;
        @AuraEnabled public Integer current;
        @AuraEnabled public Decimal forecast6M;
        @AuraEnabled public Decimal forecast12M;
        @AuraEnabled public Decimal growthRate;
       public DiseaseProjection(String c, Integer cur, Decimal rate) {

            this.condition  = c;
            this.current    = cur;
            this.growthRate = rate;
        
            Decimal val6 = cur;
            for(Integer i = 0; i < 6; i++) {
                val6 = val6 * (1 + rate / 100);
            }
            this.forecast6M = Integer.valueOf(val6.setScale(0));
        
            Decimal val12 = cur;
            for(Integer i = 0; i < 12; i++) {
                val12 = val12 * (1 + rate / 100);
            }
            this.forecast12M = Integer.valueOf(val12.setScale(0));
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // MAIN METHOD — called by LWC
    // ─────────────────────────────────────────────────────────────────────────
    @AuraEnabled(cacheable=false)  // cacheable=false so it recalculates on every call
    public static PredictionWrapper getFuturePredictions() {
        try {
            PredictionWrapper result = new PredictionWrapper();

            // ── 1. REVENUE ────────────────────────────────────────────────────
            // Get last 6 months of revenue grouped by month
            List<AggregateResult> revByMonth = [
                SELECT CALENDAR_MONTH(CreatedDate) mth,
                       CALENDAR_YEAR(CreatedDate)  yr,
                       SUM(Net_Payable__c)          total
                FROM   Patient_Bill__c
                WHERE  CreatedDate = LAST_N_MONTHS:6
                AND    Net_Payable__c != null
                GROUP BY CALENDAR_YEAR(CreatedDate), CALENDAR_MONTH(CreatedDate)
                ORDER BY CALENDAR_YEAR(CreatedDate), CALENDAR_MONTH(CreatedDate)
            ];

            List<Decimal> historicRevenue = new List<Decimal>();
            for (AggregateResult ar : revByMonth) {
                historicRevenue.add((Decimal)(ar.get('total') ?? 0));
            }

            // Pad to at least 2 data points
            while (historicRevenue.size() < 2) historicRevenue.add(50000);

            Decimal revGrowth = calcGrowthRate(historicRevenue);
            Decimal lastRev   = historicRevenue[historicRevenue.size() - 1];

            result.revenueCurrentMonth = lastRev;
            result.revenueGrowthRate   = revGrowth.setScale(2);
            result.revenue6Months      = projectDecimal(lastRev, revGrowth, 6);
            result.revenue12Months     = projectDecimal(lastRev, revGrowth, 12);
            result.revenueTotal6M      = sumDecimals(result.revenue6Months).setScale(0);
            result.revenueTotal12M     = sumDecimals(result.revenue12Months).setScale(0);

            // ── 2. PATIENTS ───────────────────────────────────────────────────
            List<AggregateResult> patByMonth = [
                SELECT CALENDAR_MONTH(CreatedDate) mth,
                       CALENDAR_YEAR(CreatedDate)  yr,
                       COUNT(Id)                   cnt
                FROM   Patient__c
                WHERE  CreatedDate = LAST_N_MONTHS:6
                AND    Email__c != null
                GROUP BY CALENDAR_YEAR(CreatedDate), CALENDAR_MONTH(CreatedDate)
                ORDER BY CALENDAR_YEAR(CreatedDate), CALENDAR_MONTH(CreatedDate)
            ];

            List<Decimal> historicPat = new List<Decimal>();
            for (AggregateResult ar : patByMonth) {
                historicPat.add(Decimal.valueOf((Integer)ar.get('cnt')));
            }
            while (historicPat.size() < 2) historicPat.add(50);

            Decimal patGrowth  = calcGrowthRate(historicPat);
            Integer lastPat    = Integer.valueOf(historicPat[historicPat.size() - 1]);
            Integer totalPats  = [SELECT COUNT() FROM Patient__c WHERE Email__c != null];

            result.patientCurrentCount = totalPats;
            result.patientGrowthRate   = patGrowth.setScale(2);
            result.patient6Months      = projectInteger(lastPat, patGrowth, 6);
            result.patient12Months     = projectInteger(lastPat, patGrowth, 12);
            result.patientTotal6M      = sumIntegers(result.patient6Months);
            result.patientTotal12M     = sumIntegers(result.patient12Months);

            // ── 3. APPOINTMENTS ───────────────────────────────────────────────
            List<AggregateResult> apptByMonth = [
                SELECT CALENDAR_MONTH(CreatedDate) mth,
                       CALENDAR_YEAR(CreatedDate)  yr,
                       COUNT(Id)                   cnt
                FROM   Appointment__c
                WHERE  CreatedDate = LAST_N_MONTHS:6
                GROUP BY CALENDAR_YEAR(CreatedDate), CALENDAR_MONTH(CreatedDate)
                ORDER BY CALENDAR_YEAR(CreatedDate), CALENDAR_MONTH(CreatedDate)
            ];

            List<Decimal> historicAppt = new List<Decimal>();
            for (AggregateResult ar : apptByMonth) {
                historicAppt.add(Decimal.valueOf((Integer)ar.get('cnt')));
            }
            while (historicAppt.size() < 2) historicAppt.add(80);

            Decimal apptGrowth  = calcGrowthRate(historicAppt);
            Integer lastAppt    = Integer.valueOf(historicAppt[historicAppt.size() - 1]);

            result.apptCurrentMonth = lastAppt;
            result.apptGrowthRate   = apptGrowth.setScale(2);
            result.appt6Months      = projectInteger(lastAppt, apptGrowth, 6);
            result.appt12Months     = projectInteger(lastAppt, apptGrowth, 12);
            result.apptTotal6M      = sumIntegers(result.appt6Months);
            result.apptTotal12M     = sumIntegers(result.appt12Months);

            // ── 4. DISEASE PROJECTIONS ────────────────────────────────────────
            List<AggregateResult> diseaseGroups = [
                SELECT Condition__c cond, COUNT(Id) cnt
                FROM   Image_Analysis__c
                WHERE  Condition__c != null
                GROUP BY Condition__c
                ORDER BY COUNT(Id) DESC
                LIMIT  5
            ];

            // Get 3-month old count per disease to derive growth
            List<AggregateResult> diseaseOld = [
                SELECT Condition__c cond, COUNT(Id) cnt
                FROM   Image_Analysis__c
                WHERE  Condition__c != null
                AND    CreatedDate < LAST_N_MONTHS:3
                GROUP BY Condition__c
            ];
            Map<String, Integer> oldCounts = new Map<String, Integer>();
            for (AggregateResult ar : diseaseOld) {
                oldCounts.put((String)ar.get('cond'), (Integer)ar.get('cnt'));
            }

            result.diseaseProjections6M  = new List<DiseaseProjection>();
            result.diseaseProjections12M = new List<DiseaseProjection>();

            for (AggregateResult ar : diseaseGroups) {
                String  cond    = (String)ar.get('cond');
                Integer current = (Integer)ar.get('cnt');
                Integer old     = oldCounts.containsKey(cond) ? oldCounts.get(cond) : current;
                // Monthly growth rate derived from (current - old) / old / 3 months
                Decimal rate = old > 0 ? ((current - old) * 100.0 / old / 3) : 5.0;
                rate = rate.setScale(2);
                // Clamp growth rate between -5% and 25%
                if (rate > 25) rate = 25;
                if (rate < -5) rate = -5;
                result.diseaseProjections6M.add(new DiseaseProjection(cond, current, rate));
                result.diseaseProjections12M.add(new DiseaseProjection(cond, current, rate));
            }

            // ── 5. CHART LABELS ───────────────────────────────────────────────
            result.labels6M  = buildMonthLabels(6);
            result.labels12M = buildMonthLabels(12);

            // ── 6. INSIGHTS ───────────────────────────────────────────────────
            result.insights = buildInsights(result);

            // ── 7. DOCTOR RECOMMENDATION ─────────────────────────────────────
            Integer activeDocs = [
                SELECT COUNT() FROM Dermatologist__c
                WHERE Availability_Status__c = 'On Duty'
            ];
            // Recommend 1 extra doctor per 15% increase in projected appointments
            Decimal apptIncrease = result.apptTotal12M > 0 && lastAppt * 12 > 0
                ? (result.apptTotal12M - lastAppt * 12) * 100.0 / (lastAppt * 12)
                : 0;
            result.recommendedDoctors = activeDocs + Integer.valueOf(Math.floor(apptIncrease / 15));

            return result;

        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // HELPERS
    // ─────────────────────────────────────────────────────────────────────────

    // Compound monthly growth projection — Decimal
    private static List<Decimal> projectDecimal(Decimal base, Decimal rate, Integer months) {
        List<Decimal> proj = new List<Decimal>();
        Decimal val = base;
        for (Integer i = 0; i < months; i++) {
            val = (val * (1 + rate / 100)).setScale(0);
            proj.add(val);
        }
        return proj;
    }

    // Compound monthly growth projection — Integer
    private static List<Integer> projectInteger(Integer base, Decimal rate, Integer months) {
        List<Integer> proj = new List<Integer>();
        Decimal val = base;
        for (Integer i = 0; i < months; i++) {
            val = (val * (1 + rate / 100));
            proj.add(Integer.valueOf(val.setScale(0)));
        }
        return proj;
    }

    // Average month-over-month growth rate from a list of historics
    private static Decimal calcGrowthRate(List<Decimal> data) {
        if (data.size() < 2) return 5.0; // default 5%
        Decimal totalRate = 0;
        Integer count     = 0;
        for (Integer i = 1; i < data.size(); i++) {
            if (data[i-1] > 0) {
                totalRate += (data[i] - data[i-1]) / data[i-1] * 100;
                count++;
            }
        }
        Decimal avg = count > 0 ? totalRate / count : 5.0;
        // Clamp: min 1%, max 20%
        if (avg < 1)  avg = 1;
        if (avg > 20) avg = 20;
        return avg.setScale(2);
    }

    private static Decimal sumDecimals(List<Decimal> vals) {
        Decimal s = 0;
        for (Decimal v : vals) s += v;
        return s;
    }

    private static Integer sumIntegers(List<Integer> vals) {
        Integer s = 0;
        for (Integer v : vals) s += v;
        return s;
    }

    // Build "Jul '26", "Aug '26" … style labels from today forward
    private static List<String> buildMonthLabels(Integer count) {
        List<String> labels = new List<String>();
        String[] MONTHS = new String[]{
            'Jan','Feb','Mar','Apr','May','Jun',
            'Jul','Aug','Sep','Oct','Nov','Dec'
        };
        Date d = Date.today();
        for (Integer i = 1; i <= count; i++) {
            Date future = d.addMonths(i);
            String yr   = String.valueOf(future.year()).substring(2);
            labels.add(MONTHS[future.month() - 1] + ' \'' + yr);
        }
        return labels;
    }

    private static List<String> buildInsights(PredictionWrapper r) {
        List<String> ins = new List<String>();

        // Revenue insight
        Decimal revPct = r.revenueCurrentMonth > 0
            ? (r.revenueTotal12M - r.revenueCurrentMonth * 12) / (r.revenueCurrentMonth * 12) * 100
            : 0;
        ins.add('💰 Revenue projected to ' +
            (revPct >= 0 ? 'grow by ' + revPct.setScale(0) + '%' : 'decline by ' + Math.abs(revPct).setScale(0) + '%') +
            ' over the next 12 months.');

        // Patient insight
        Decimal patPct = r.patientCurrentCount > 0
            ? (r.patientTotal12M - r.patientCurrentCount) * 100.0 / r.patientCurrentCount
            : 0;
        ins.add('👥 Patient base expected to ' +
            (patPct >= 0 ? 'increase by ' + patPct.setScale(0) + '%' : 'decrease by ' + Math.abs(patPct).setScale(0) + '%') +
            ' — adding ~' + r.patientTotal12M + ' new registrations.');

        // Appointment insight
        Decimal apptPct = r.apptCurrentMonth > 0
            ? (r.apptTotal12M - r.apptCurrentMonth * 12) * 100.0 / (r.apptCurrentMonth * 12)
            : 0;
        ins.add('📅 Appointment volume projected at ' + r.apptTotal12M +
            ' over 12 months (' + (apptPct >= 0 ? '+' : '') + apptPct.setScale(0) + '% vs current run-rate).');

        // Doctor insight
        ins.add('👨‍⚕️ Based on projected demand, ' + r.recommendedDoctors +
            ' doctors on duty recommended by end of year.');

        // Disease insight
        if (!r.diseaseProjections12M.isEmpty()) {
            DiseaseProjection top = r.diseaseProjections12M[0];
            ins.add('🦠 ' + top.condition + ' remains the highest-volume condition — ' +
                top.forecast12M + ' projected cases in 12 months.');
        }

        return ins;
    }
}