public with sharing class CarePointHealthCloudController {

    // ═══════════════════════════════════════════════════
    // WRAPPER CLASSES
    // ═══════════════════════════════════════════════════

    public class DashboardStatsWrapper {
        @AuraEnabled public Integer totalPatients;
        @AuraEnabled public Integer totalAppointments;
        @AuraEnabled public Integer todayAppointments;
        @AuraEnabled public Integer severeCases;
        @AuraEnabled public Integer doctorNeededCases;
        @AuraEnabled public Integer completedDiagnoses;
        @AuraEnabled public Integer aiAnalysisCases;
        @AuraEnabled public Integer activeDoctors;
        @AuraEnabled public Integer missedAppointments;
        @AuraEnabled public Decimal totalRevenue;
    }
     
    public class ChartDataWrapper {
        @AuraEnabled public String label;
        @AuraEnabled public Integer value;
        public ChartDataWrapper(String label, Integer value) {
            this.label = label;
            this.value = value;
        }
    }

    public class RevenueByModeWrapper {
        @AuraEnabled public String paymentMode;
        @AuraEnabled public Decimal totalAmount;
        public RevenueByModeWrapper(String mode, Decimal amount) {
            this.paymentMode = mode;
            this.totalAmount = amount;
        }
    }

    // ═══════════════════════════════════════════════════
    // 1. DASHBOARD STATS — All KPI counts in ONE call
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static DashboardStatsWrapper getDashboardStats() {
        try {
            DashboardStatsWrapper stats = new DashboardStatsWrapper();

            // Total Patients
            stats.totalPatients = [SELECT COUNT() FROM Patient__c WHERE Email__c != null];
            // Total Appointments (all time)
            stats.totalAppointments = [SELECT COUNT() FROM Appointment__c];
            // Today Appointments
            stats.todayAppointments = [SELECT COUNT() FROM Appointment__c WHERE Appointment_Date__c = TODAY];
            // Missed Appointments (today)
            stats.missedAppointments = [SELECT COUNT() FROM Appointment__c WHERE Appointment_Status__c = 'Missed' AND Appointment_Date__c = TODAY];
            // Completed Diagnoses (all time)
            stats.completedDiagnoses = [SELECT COUNT() FROM Appointment__c WHERE Appointment_Status__c ='Doctor Diagnosis Completed' ];
            // Total AI Analysis Cases
            stats.aiAnalysisCases = [SELECT COUNT() FROM Image_Analysis__c];
            // Severe Risk Cases
            stats.severeCases = [SELECT COUNT() FROM Image_Analysis__c WHERE Risk_Level__c = 'Severe'];
            // Doctor Needed Cases (unbooked)
            stats.doctorNeededCases = [SELECT COUNT() FROM Image_Analysis__c WHERE Doctor_Needed__c = true AND Id NOT IN 
                (SELECT Image_Analysis__c FROM Appointment__c WHERE Image_Analysis__c != null)];
            // Active Doctors On Duty
            stats.activeDoctors = [SELECT COUNT() FROM Dermatologist__c WHERE Availability_Status__c = 'On Duty'];
            // Total Revenue (sum of all bill amounts)
            AggregateResult[] revResult = [SELECT SUM(Net_Payable__c) total FROM Patient_Bill__c WHERE Net_Payable__c != null];
			stats.totalRevenue = (Decimal) revResult[0].get('total');            
            if (stats.totalRevenue == null) stats.totalRevenue = 0;
            return stats;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    
    // ═══════════════════════════════════════════════════
    // 2. PATIENT BY DISEASE — Donut chart
    //    Groups Image_Analysis__c by Condition__c
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<ChartDataWrapper> getPatientsByDisease() {
        try {
            List<ChartDataWrapper> result = new List<ChartDataWrapper>();

            AggregateResult[] grouped = [
                SELECT Condition__c label, COUNT(Id) cnt
                FROM Image_Analysis__c
                WHERE Condition__c != null
                GROUP BY Condition__c
                ORDER BY COUNT(Id) DESC
                LIMIT 10
            ];

            for (AggregateResult ar : grouped) {
                result.add(new ChartDataWrapper(
                    (String) ar.get('label'),
                    ((Integer) ar.get('cnt'))
                ));
            }
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 3. PATIENT BY GENDER — Donut chart
    //    Groups Patient__c by Gender__c
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<ChartDataWrapper> getPatientsByGender() {
        try {
            List<ChartDataWrapper> result = new List<ChartDataWrapper>();

            AggregateResult[] grouped = [
                SELECT Gender__c label, COUNT(Id) cnt
                FROM Patient__c
                WHERE Gender__c != null
                GROUP BY Gender__c
            ];

            for (AggregateResult ar : grouped) {
                result.add(new ChartDataWrapper(
                    (String) ar.get('label'),
                    ((Integer) ar.get('cnt'))
                ));
            }
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 4. PATIENT BY AGE GROUP — Bar chart
    //    Buckets Patient__c.Age__c into ranges
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<ChartDataWrapper> getPatientsByAge() {
        try {
            // Fetch all patients with age
            List<Patient__c> patients = [
                SELECT Age__c FROM Patient__c
                WHERE Age__c != null
            ];

            // Age buckets
            Map<String, Integer> buckets = new Map<String, Integer>{
                '0-17'  => 0,
                '18-30' => 0,
                '31-45' => 0,
                '46-60' => 0,
                '61+'   => 0
            };

            for (Patient__c p : patients) {
                Integer age = Integer.valueOf(p.Age__c);
                if (age <= 17)       buckets.put('0-17',  buckets.get('0-17')  + 1);
                else if (age <= 30)  buckets.put('18-30', buckets.get('18-30') + 1);
                else if (age <= 45)  buckets.put('31-45', buckets.get('31-45') + 1);
                else if (age <= 60)  buckets.put('46-60', buckets.get('46-60') + 1);
                else                 buckets.put('61+',   buckets.get('61+')   + 1);
            }

            List<ChartDataWrapper> result = new List<ChartDataWrapper>();
            List<String> order = new List<String>{'0-17','18-30','31-45','46-60','61+'};
            for (String key : order) {
                result.add(new ChartDataWrapper(key, buckets.get(key)));
            }
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 5. PATIENT BY CITY — Pie chart
    //    Groups Patient__c by City__c
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<ChartDataWrapper> getPatientsByCity() {
        try {
            List<ChartDataWrapper> result = new List<ChartDataWrapper>();

            AggregateResult[] grouped = [
                SELECT City__c label, COUNT(Id) cnt
                FROM Patient__c
                WHERE City__c != null
                GROUP BY City__c
                ORDER BY COUNT(Id) DESC
                LIMIT 8
            ];

            for (AggregateResult ar : grouped) {
                result.add(new ChartDataWrapper(
                    (String) ar.get('label'),
                    ((Integer) ar.get('cnt'))
                ));
            }
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 6. REVENUE BY PAYMENT MODE — Donut chart
    //    Groups Prescription__c by Payment_Mode__c
    //    (Cash, Card, UPI)
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<RevenueByModeWrapper> getRevenueByPaymentMode() {
        try {
            List<RevenueByModeWrapper> result = new List<RevenueByModeWrapper>();

            AggregateResult[] grouped = [
                SELECT Payment_Mode__c mode, SUM(Net_Payable__c) total
                FROM Patient_Bill__c
                WHERE Payment_Mode__c != null
                AND Net_Payable__c != null
                GROUP BY Payment_Mode__c
            ];

            for (AggregateResult ar : grouped) {
                result.add(new RevenueByModeWrapper(
                    (String)  ar.get('mode'),
                    (Decimal) ar.get('total')
                ));
            }
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 7. APPOINTMENT TRENDS — Bar chart (last 6 months)
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getAppointmentTrends() {
        try {
            return [
                SELECT Id, Appointment_Status__c, CreatedDate
                FROM Appointment__c
                WHERE CreatedDate = LAST_N_MONTHS:6
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 8. DOCTOR PERFORMANCE — Bar chart
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<Appointment__c> getDoctorPerformance() {
        try {
            return [
                SELECT Id, Appointment_Status__c,
                       Dermatologist__c, Dermatologist__r.Name
                FROM Appointment__c
                WHERE Appointment_Status__c = 'Doctor Diagnosis Completed'
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 9. WORKFLOW ANALYTICS — Horizontal bar
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<Image_Analysis__c> getWorkflowAnalytics() {
        try {
            return [
                SELECT Id, Patient_Workflow_Stage__c, Risk_Level__c
                FROM Image_Analysis__c
                WHERE Doctor_Needed__c = true
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 10. ALL RISK ANALYSIS CASES — Patient queue table
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<Image_Analysis__c> getAllRiskAnalysisCases() {
        try {
            return [
                SELECT Id, Name,
                       Condition__c, Risk_Level__c, Doctor_Needed__c,
                       Patient_Workflow_Stage__c, Patient_Workflow_Progress__c,
                       Patient__c,
                       Patient__r.Name,
                       Patient__r.First_Name__c,
                       Patient__r.Last_Name__c,
                       Patient__r.Phone__c,
                       Patient__r.Email__c
                FROM Image_Analysis__c
                WHERE Doctor_Needed__c = true
                ORDER BY CreatedDate DESC
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 11. AVAILABLE DOCTORS — Sidebar panel
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<Dermatologist__c> getAvailableDoctorsAnalytics() {
        try {
            return [
                SELECT Id, Name,
                       Availability_Status__c,
                       Shift_Start_Time__c,
                       Shift_End_Time__c
                FROM Dermatologist__c
                WHERE Availability_Status__c = 'On Duty'
                ORDER BY Name ASC
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 12. RECENT ACTIVITIES — Activity feed
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<Image_Analysis__c> getRecentActivities() {
        try {
            return [
                SELECT Id, Name, Condition__c, Risk_Level__c,
                       CreatedDate,
                       Patient__r.Name,
                       Patient__r.First_Name__c,
                       Patient__r.Last_Name__c
                FROM Image_Analysis__c
                ORDER BY CreatedDate DESC
                LIMIT 10
            ];
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    // ═══════════════════════════════════════════════════
    // 13. RISK ANALYTICS — Donut (Severe/Inter/Normal)
    // ═══════════════════════════════════════════════════
    @AuraEnabled(cacheable=true)
    public static List<ChartDataWrapper> getRiskAnalytics() {
        try {
            List<ChartDataWrapper> result = new List<ChartDataWrapper>();

            AggregateResult[] grouped = [
                SELECT Risk_Level__c label, COUNT(Id) cnt
                FROM Image_Analysis__c
                WHERE Risk_Level__c != null
                GROUP BY Risk_Level__c
            ];

            for (AggregateResult ar : grouped) {
                result.add(new ChartDataWrapper(
                    (String)  ar.get('label'),
                    ((Integer) ar.get('cnt'))
                ));
            }
            return result;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }
    
    @AuraEnabled(cacheable=true)
    public static Decimal getAIAccuracy() {
    
        Integer totalCases = [
            SELECT COUNT()
            FROM Image_Analysis__c
        ];
    
        Integer correctCases = [
            SELECT COUNT()
            FROM Image_Analysis__c
            WHERE AI_Prediction_Correct__c = true
        ];
    
        if(totalCases == 0) {
            return 0;
        }
    
        Decimal accuracy = ((Decimal)correctCases / totalCases) * 100;
    
        return accuracy.setScale(1);
    }
    @AuraEnabled(cacheable=true)
    public static List<ChartDataWrapper> getPatientsByDistrict() {
    
        List<ChartDataWrapper> result = new List<ChartDataWrapper>();
    
        AggregateResult[] grouped = [
            SELECT City__c district,
                   COUNT(Id) total
            FROM Patient__c
            WHERE City__c != null
            GROUP BY City__c
            ORDER BY COUNT(Id) DESC
        ];
    
        for(AggregateResult ar : grouped){
    
            result.add(
                new ChartDataWrapper(
                    (String)ar.get('district'),
                    (Integer)ar.get('total')
                )
            );
        }
    
        return result;
    }
    
    @AuraEnabled(cacheable=true)
    public static List<ChartDataWrapper> getDiseaseSpreadByArea() {
    
        List<ChartDataWrapper> result = new List<ChartDataWrapper>();
    
        AggregateResult[] grouped = [
            SELECT Patient__r.Area__c area,
                   COUNT(Id) total
            FROM Image_Analysis__c
            WHERE Patient__r.Area__c != null
            GROUP BY Patient__r.Area__c
            ORDER BY COUNT(Id) DESC
        ];
    
        for(AggregateResult ar : grouped){
    
            result.add(
                new ChartDataWrapper(
                    (String)ar.get('area'),
                    (Integer)ar.get('total')
                )
            );
        }
    
        return result;
    }
    @AuraEnabled(cacheable=true)
    public static List<ChartDataWrapper> getSevereCasesByDistrict() {
    
        List<ChartDataWrapper> result = new List<ChartDataWrapper>();
    
        AggregateResult[] grouped = [
            SELECT Patient__r.City__c district,
                   COUNT(Id) total
            FROM Image_Analysis__c
            WHERE Risk_Level__c = 'Severe'
            AND Patient__r.City__c != null
            GROUP BY Patient__r.City__c
            ORDER BY COUNT(Id) DESC
        ];
    
        for(AggregateResult ar : grouped){
    
            result.add(
                new ChartDataWrapper(
                    (String)ar.get('district'),
                    (Integer)ar.get('total')
                )
            );
        }
    
        return result;
    }
    @AuraEnabled(cacheable=true)
    public static List<ChartDataWrapper> getAreaHeatmapData() {
    
        List<ChartDataWrapper> result =
            new List<ChartDataWrapper>();
    
        AggregateResult[] grouped = [
    
            SELECT City__c label,
                   COUNT(Id) total
    
            FROM Patient__c
    
            WHERE City__c != null
    
            GROUP BY City__c
        ];
    
        for(AggregateResult ar : grouped){
    
            result.add(
                new ChartDataWrapper(
                    (String) ar.get('label'),
                    (Integer) ar.get('total')
                )
            );
        }
    
        return result;
    }

}