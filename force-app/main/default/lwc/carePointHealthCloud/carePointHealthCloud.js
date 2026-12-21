import { LightningElement, track } from 'lwc';
import { loadScript }              from 'lightning/platformResourceLoader';
import CHARTJS                     from '@salesforce/resourceUrl/chartjs';

// ── Einstein forecast ─────────────────────────────────────────────────────────
import runHeadlessPrediction from '@salesforce/apex/AgentAnalyticsController.runHeadlessPrediction';

// ── Future predictions ────────────────────────────────────────────────────────
import getFuturePredictions from '@salesforce/apex/FuturePredictionController.getFuturePredictions';
import getForecastData from '@salesforce/apex/RevenueForecastController.getForecastData';

// ── Agent Apex actions ────────────────────────────────────────────────────────
import getKPISummary               from '@salesforce/apex/AgentGetKPIBriefing.getKPISummary';
import getRevenueSummary           from '@salesforce/apex/AgentGetRevenue.getRevenueSummary';
import getDemographicsSummary      from '@salesforce/apex/AgentGetDemographics.getDemographicsSummary';
import getAIPerformanceSummary     from '@salesforce/apex/AgentGetAIPerformance.getAIPerformanceSummary';
import getAppointmentTrendSummary  from '@salesforce/apex/AgentGetAppointmentTrends.getAppointmentTrendSummary';
import getDoctorPerformanceSummary from '@salesforce/apex/AgentGetDoctorPerformance.getDoctorPerformanceSummary';
import getGeoHotspotSummary        from '@salesforce/apex/AgentGetGeoHotspots.getGeoHotspotSummary';

// ── Dashboard data ────────────────────────────────────────────────────────────
import getLoggedInUser              from '@salesforce/apex/CareProviderController.getLoggedInUser';
import getDashboardStats            from '@salesforce/apex/CarePointHealthCloudController.getDashboardStats';
import getPatientsByDisease         from '@salesforce/apex/CarePointHealthCloudController.getPatientsByDisease';
import getPatientsByGender          from '@salesforce/apex/CarePointHealthCloudController.getPatientsByGender';
import getPatientsByAge             from '@salesforce/apex/CarePointHealthCloudController.getPatientsByAge';
import getPatientsByCity            from '@salesforce/apex/CarePointHealthCloudController.getPatientsByCity';
import getRevenueByPaymentMode      from '@salesforce/apex/CarePointHealthCloudController.getRevenueByPaymentMode';
import getAppointmentTrends         from '@salesforce/apex/CarePointHealthCloudController.getAppointmentTrends';
import getDoctorPerformance         from '@salesforce/apex/CarePointHealthCloudController.getDoctorPerformance';
import getWorkflowAnalytics         from '@salesforce/apex/CarePointHealthCloudController.getWorkflowAnalytics';
import getAllRiskAnalysisCases       from '@salesforce/apex/CarePointHealthCloudController.getAllRiskAnalysisCases';
import getAvailableDoctorsAnalytics from '@salesforce/apex/CarePointHealthCloudController.getAvailableDoctorsAnalytics';
import getRecentActivities          from '@salesforce/apex/CarePointHealthCloudController.getRecentActivities';
import getAIAccuracy                from '@salesforce/apex/CarePointHealthCloudController.getAIAccuracy';
import getPatientsByDistrict        from '@salesforce/apex/CarePointHealthCloudController.getPatientsByDistrict';
import getDiseaseSpreadByArea       from '@salesforce/apex/CarePointHealthCloudController.getDiseaseSpreadByArea';
import getSevereCasesByDistrict     from '@salesforce/apex/CarePointHealthCloudController.getSevereCasesByDistrict';
import getAreaHeatmapData           from '@salesforce/apex/CarePointHealthCloudController.getAreaHeatmapData';

import LOGO from '@salesforce/resourceUrl/dashboard_logo';

// ── Constants ─────────────────────────────────────────────────────────────────
const AVATAR_COLORS = [
    { bg: '#d4e6f8', color: '#0a5c91' },
    { bg: '#d4f1e4', color: '#1a6e3e' },
    { bg: '#fde8cc', color: '#7e5109' },
    { bg: '#fde8e8', color: '#a93226' },
    { bg: '#e8d8f4', color: '#6c3483' },
    { bg: '#fef3cc', color: '#8a6000' },
];

const WORKFLOW_STAGES = [
    { id: 1, key: 'Uploaded Image',             label: 'Image Uploaded', icon: 'utility:image' },
    { id: 2, key: 'Requested for Appointment',  label: 'Appt Requested', icon: 'utility:add_datepicker' },
    { id: 3, key: 'Appointment Booked',         label: 'Appt Booked',    icon: 'utility:event' },
    { id: 4, key: 'Patient Visited Doctor',     label: 'Doctor Visited', icon: 'utility:user' },
    { id: 5, key: 'Doctor Diagnosis Completed', label: 'Diagnosis Done', icon: 'utility:task' },
];

const STAGE_PROGRESS = {
    'Uploaded Image': 20, 'Requested for Appointment': 40,
    'Appointment Booked': 60, 'Patient Visited Doctor': 80,
    'Doctor Diagnosis Completed': 100
};

const PALETTE = [
    '#0070d2','#27ae60','#e74c3c','#e67e22','#8e44ad',
    '#00aea9','#f39c12','#2980b9','#1abc9c','#e91e63'
];

const QUICK_CHIPS = [
    { id: 'kpi',     label: '📊 KPI Summary',        msg: 'Give me a full KPI summary for today' },
    { id: 'rev',     label: '💰 Revenue',             msg: 'What is our revenue breakdown by payment mode?' },
    { id: 'severe',  label: '🔴 Severe Cases',        msg: 'How many severe risk cases need attention?' },
    { id: 'ai',      label: '🤖 AI Accuracy',         msg: 'What is the AI diagnostic accuracy percentage?' },
    { id: 'appt',    label: '📅 Appt Trends',         msg: 'How are our appointments trending over 6 months?' },
    { id: 'doctor',  label: '👨‍⚕️ Doctor Performance', msg: 'Who is our top performing doctor?' },
    { id: 'geo',     label: '🗺 Geo Hotspots',        msg: 'Which city has the most patients?' },
    { id: 'disease', label: '🦠 Disease Breakdown',   msg: 'What diseases are most common in our patients?' },
];

// Toggle between 6M and 12M
const HORIZON = { SIX: '6m', TWELVE: '12m' };

export default class Care_point_health_cloud extends LightningElement {

    @track selectedForecastYear = 2027;
    @track monthlyChartData     = [];

    // ── Revenue Forecast (AI 5-year) ──────────────────────────────────
    @track forecastData         = null;
    @track forecastKpiTotal     = '—';
    @track forecastKpiAvg       = '—';
    @track forecastKpiProjected = '—';
    @track forecastKpiGrowth    = '—';
    @track forecastKpiTrend     = '—';
    @track forecastKpiInsight   = '';
    @track forecastYears        = [1, 2, 3, 4, 5]; // active button index
    @track activeForecastYears  = 5;
    @track filteredForecast     = [];

    // ── Agent chat ────────────────────────────────────────────────────────────
    @track showAgentPanel    = false;
    @track agentConversation = [];
    @track agentThinking     = false;
    @track agentInputValue   = '';
    @track agentUnread       = 0;
    @track quickChips        = QUICK_CHIPS;

    // ── Dashboard loading ─────────────────────────────────────────────────────
    @track isLoading         = true;
    @track chartjsLoaded     = false;
    chartInitialized         = false;

    // ── User ──────────────────────────────────────────────────────────────────
    @track loggedInUser  = {};
    @track userInitials  = '';
    @track currentTime   = '';
    @track lastSynced    = '';
    logoUrl              = LOGO;

    // ── KPI values ────────────────────────────────────────────────────────────
    @track aiAccuracy                = 0;
    @track totalPatients             = 0;
    @track totalAppointments         = 0;
    @track todayAppointmentCount     = 0;
    @track totalRevenue              = '₹0';
    @track severeRiskCount           = 0;
    @track doctorNeededCount         = 0;
    @track completedAppointmentCount = 0;
    @track aiAnalysisCount           = 0;
    @track activeDoctorCount         = 0;
    @track missedAppointmentCount    = 0;

    // ── Chart data ────────────────────────────────────────────────────────────
    @track diseaseData        = [];
    @track genderData         = [];
    @track ageData            = [];
    @track cityData           = [];
    @track revenueData        = [];
    @track appointmentTrends  = [];
    @track doctorPerfData     = [];
    @track workflowData       = [];
    @track districtData       = [];
    @track diseaseSpreadData  = [];
    @track severeDistrictData = [];
    @track heatmapData        = [];

    // ── Queue / workflow ──────────────────────────────────────────────────────
    @track patientQueue         = [];
    @track filteredQueue        = [];
    @track activeFilter         = 'all';
    @track availableDoctors     = [];
    @track selectedWorkflowCase = null;
    @track workflowSteps        = [];
    @track workflowProgress     = 0;
    @track workflowStageLabel   = '';
    @track recentActivity       = [];

    // ── UI ────────────────────────────────────────────────────────────────────
    @track activeNav         = 'dashboard';
    @track showToast         = false;
    @track toastMessage      = '';
    @track toastType         = 'success';
    @track notificationCount = 0;

    // ── Future predictions ────────────────────────────────────────────────────
    @track futureLoading          = false;
    @track futureHorizon          = HORIZON.SIX;   // '6m' or '12m'
    @track predictions            = null;

    // KPI display cards (reactive — rebuilt when predictions or horizon changes)
    @track futureKPIs             = [];
    @track futureInsights         = [];
    @track futureDiseaseRows      = [];
    @track recommendedDoctors     = 0;

    // Formatted totals shown in KPI cards
    @track fRevTotal   = '—';
    @track fPatTotal   = '—';
    @track fApptTotal  = '—';
    @track fGrowthRev  = '—';
    @track fGrowthPat  = '—';
    @track fGrowthAppt = '—';

    _charts        = {};
    _clockInterval = null;

    // ══════════════════════════════════════════════════════════════════════════
    // LIFECYCLE
    // ══════════════════════════════════════════════════════════════════════════
    connectedCallback() {
        this._startClock();
        this._loadAll();
    }

    renderedCallback() {
        if (this.chartInitialized) return;
        this.chartInitialized = true;
        loadScript(this, CHARTJS)
            .then(() => {
                this.chartjsLoaded = true;
                setTimeout(() => this._renderAll(), 300);
            })
            .catch(err => console.error('ChartJS load error:', err));
    }

    disconnectedCallback() {
        if (this._clockInterval) clearInterval(this._clockInterval);
        Object.values(this._charts).forEach(c => { if (c) c.destroy(); });
    }

    // ══════════════════════════════════════════════════════════════════════════
    // NAV
    // ══════════════════════════════════════════════════════════════════════════
    handleNavDashboard()    { this.activeNav = 'dashboard'; }
    handleNavPatients()     { this.activeNav = 'patients'; }
    handleNavAppointments() { this.activeNav = 'appointments'; }
    handleNavDoctors()      { this.activeNav = 'doctors'; }
    handleNavRecords()      { this.activeNav = 'records'; }

    handleNavFutureAnalytics() {
        this.activeNav = 'futureAnalytics';
        // Load predictions fresh every time tab is opened
        this._loadPredictions();
    }

    // ══════════════════════════════════════════════════════════════════════════
    // FUTURE PREDICTIONS — load & render
    // ══════════════════════════════════════════════════════════════════════════

    handleYearSelect(event) {
        const year = parseInt(event.currentTarget.dataset.year, 10);
        this.selectedForecastYear = year;
        const yearData = (this.forecastData?.forecast || [])
            .find(f => f.year === year);
        if (yearData) {
            this.monthlyChartData = yearData.monthlyBreakdown || [];
            setTimeout(() => this._renderDeviationChart(yearData), 200);
        }
    }

    _renderDeviationChart(yearData) {
        if (!window.Chart || !yearData) return;
        const months  = (yearData.monthlyBreakdown || []).map(m => m.month);
        const predicted = yearData.monthlyBreakdown.map(m => Number(m.predicted) || 0);
        const profit    = yearData.monthlyBreakdown.map(m => Number(m.profit)    || 0);
        const loss      = yearData.monthlyBreakdown.map(m => Number(m.loss)      || 0);

        this._chart('deviationChart', {
            type: 'line',
            data: {
                labels: months,
                datasets: [
                    {
                        label           : 'Base Prediction',
                        data            : predicted,
                        borderColor     : '#0070d2',
                        backgroundColor : 'rgba(0,112,210,0.08)',
                        borderWidth     : 3,
                        pointRadius     : 5,
                        pointBackgroundColor: '#0070d2',
                        fill            : false,
                        tension         : 0.4,
                        order           : 1
                    },
                    {
                        label           : '📈 Profit Scenario',
                        data            : profit,
                        borderColor     : '#27ae60',
                        backgroundColor : 'rgba(39,174,96,0.15)',
                        borderWidth     : 2,
                        borderDash      : [5, 3],
                        pointRadius     : 4,
                        pointBackgroundColor: '#27ae60',
                        fill            : '+1',
                        tension         : 0.4,
                        order           : 0
                    },
                    {
                        label           : '📉 Loss Scenario',
                        data            : loss,
                        borderColor     : '#e74c3c',
                        backgroundColor : 'rgba(231,76,60,0.10)',
                        borderWidth     : 2,
                        borderDash      : [5, 3],
                        pointRadius     : 4,
                        pointBackgroundColor: '#e74c3c',
                        fill            : false,
                        tension         : 0.4,
                        order           : 2
                    }
                ]
            },
            options: {
                responsive          : true,
                maintainAspectRatio : false,
                interaction         : { mode: 'index', intersect: false },
                plugins: {
                    legend: {
                        position : 'top',
                        labels   : { font: { size: 10 }, boxWidth: 12 }
                    },
                    tooltip: {
                        callbacks: {
                            label: c => c.dataset.label + ': ₹' +
                                Number(c.parsed.y).toLocaleString('en-IN', 
                                { maximumFractionDigits: 0 })
                        }
                    }
                },
                scales: {
                    x: {
                        grid : { display: false },
                        ticks: { color: '#7f8c8d', font: { size: 10 } }
                    },
                    y: {
                        grid : { color: 'rgba(0,0,0,0.04)' },
                        ticks: {
                            color   : '#7f8c8d',
                            callback: v => '₹' + Number(v).toLocaleString('en-IN',
                                { maximumFractionDigits: 0 })
                        }
                    }
                }
            }
        });
    }
    async _loadPredictions() {
        try {
            this.futureLoading = true;
            const p = await getFuturePredictions();
            this.predictions = p;
            this._applyHorizon();

            // NEW — load AI revenue forecast
            await this._loadRevenueForecast();

        } catch (err) {
            this._toast('Prediction error: ' + (err.body?.message || err.message), 'error');
        } finally {
            this.futureLoading = false;
            // Charts render after DOM updates
            setTimeout(() => this._renderFutureCharts(), 400);
        }
    }

    async _loadRevenueForecast() {
        try {
            console.log('=== LOADING REVENUE FORECAST ===');
            const forecastResult = await getForecastData();
            console.log('=== FORECAST RESULT ===', JSON.stringify(forecastResult));
            
            if (!forecastResult) {
                console.log('=== FORECAST RESULT IS NULL ===');
                return;
            }
            
            this.forecastData        = forecastResult;
            this.forecastKpiTotal    = this._formatCurrency(forecastResult.totalRevenue);
            this.forecastKpiAvg      = this._formatCurrency(forecastResult.avgMonthly);
            this.forecastKpiProjected= this._formatCurrency(forecastResult.projectedCurrentYear);
            this.forecastKpiGrowth   = (forecastResult.growthRate || 0).toFixed(1) + '%';
            this.forecastKpiTrend    = forecastResult.trendDirection || 'increasing';
            this.forecastKpiInsight  = forecastResult.insight || '';
            this.filteredForecast    = (forecastResult.forecast || []).map(f => ({
                ...f,
                revenue      : this._formatCurrency(f.revenue),
                pharmacy     : this._formatCurrency(f.pharmacy),
                consultation : this._formatCurrency(f.consultation)
            }));

            // Auto-select first forecast year and render deviation chart
            if (forecastResult.forecast && forecastResult.forecast.length > 0) {
                this.selectedForecastYear = forecastResult.forecast[0].year;
                setTimeout(() => {
                    this._renderDeviationChart(forecastResult.forecast[0]);
                }, 600);
            }
            
            console.log('=== KPI TOTAL ===', this.forecastKpiTotal);
            console.log('=== FILTERED FORECAST ===', JSON.stringify(this.filteredForecast));
            
        } catch (err) {
            console.error('=== FORECAST ERROR ===', err);
            this._toast('Revenue forecast error: ' + (err.body?.message || err.message), 'error');
        }
    }

    _formatCurrency(val) {
        if (!val) return '₹0';
        return '₹' + Number(val).toLocaleString('en-IN', { maximumFractionDigits: 0 });
    }

    handleForecastYearFilter(event) {
        const years = parseInt(event.currentTarget.dataset.years, 10);
        this.activeForecastYears = years;
        this.filteredForecast = (this.forecastData?.forecast || [])
            .slice(0, years)
            .map(f => ({
                ...f,
                revenue      : this._formatCurrency(f.revenue),
                pharmacy     : this._formatCurrency(f.pharmacy),
                consultation : this._formatCurrency(f.consultation)
            }));
        setTimeout(() => this._renderRevenueForecastChart(), 200);
    }

    // Switch between 6-month and 12-month view
    handleHorizonChange(event) {
        this.futureHorizon = event.currentTarget.dataset.horizon;
        this._applyHorizon();
        setTimeout(() => this._renderFutureCharts(), 300);
    }

    // Rebuild all reactive display values from this.predictions based on horizon
    _applyHorizon() {
        if (!this.predictions) return;
        const p  = this.predictions;
        const is6 = this.futureHorizon === HORIZON.SIX;

        const revTotal  = is6 ? p.revenueTotal6M  : p.revenueTotal12M;
        const patTotal  = is6 ? p.patientTotal6M  : p.patientTotal12M;
        const apptTotal = is6 ? p.apptTotal6M     : p.apptTotal12M;

        this.fRevTotal   = '₹' + Number(revTotal).toLocaleString('en-IN');
        this.fPatTotal   = String(patTotal);
        this.fApptTotal  = String(apptTotal);
        this.fGrowthRev  = p.revenueGrowthRate  + '% / month';
        this.fGrowthPat  = p.patientGrowthRate  + '% / month';
        this.fGrowthAppt = p.apptGrowthRate     + '% / month';

        this.recommendedDoctors = p.recommendedDoctors || 0;
        this.futureInsights     = p.insights || [];

        // Disease table rows
        const diseaseList = is6 ? p.diseaseProjections6M : p.diseaseProjections12M;
        this.futureDiseaseRows = (diseaseList || []).map((d, i) => ({
            id         : i,
            condition  : d.condition,
            current    : d.current,
            forecast   : is6 ? d.forecast6M : d.forecast12M,
            growthRate : d.growthRate + '%',
            trend      : d.growthRate >= 0 ? '↑' : '↓',
            trendClass : d.growthRate >= 0 ? 'trend-up' : 'trend-down',
        }));
    }

    // Render all 4 future charts
    _renderFutureCharts() {
        if (!this.predictions || !window.Chart) return;
        const p   = this.predictions;
        const is6 = this.futureHorizon === HORIZON.SIX;

        const labels  = is6 ? p.labels6M  : p.labels12M;
        const revData = is6 ? p.revenue6Months  : p.revenue12Months;
        const patData = is6 ? p.patient6Months  : p.patient12Months;
        const apptData= is6 ? p.appt6Months     : p.appt12Months;

        // ── Revenue forecast line chart ────────────────────────────────────
        this._chart('futureRevenueChart', {
            type: 'line',
            data: {
                labels,
                datasets: [{
                    label          : 'Revenue Forecast (₹)',
                    data           : revData,
                    borderColor    : '#0070d2',
                    backgroundColor: 'rgba(0,112,210,.12)',
                    borderWidth    : 3,
                    pointRadius    : 5,
                    pointBackgroundColor: '#0070d2',
                    fill           : true,
                    tension        : 0.4,
                }]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    tooltip: { callbacks: { label: c => '₹' + Number(c.parsed.y).toLocaleString('en-IN') } }
                },
                scales: {
                    x: { grid: { display: false }, ticks: { color: '#7f8c8d', font: { size: 10 } } },
                    y: { grid: { color: 'rgba(0,0,0,.04)' }, ticks: { color: '#7f8c8d', callback: v => '₹' + Number(v).toLocaleString('en-IN') } }
                }
            }
        });

        // ── Patient growth line chart ──────────────────────────────────────
        this._chart('futurePatientChart', {
            type: 'line',
            data: {
                labels,
                datasets: [{
                    label          : 'New Patient Registrations',
                    data           : patData,
                    borderColor    : '#27ae60',
                    backgroundColor: 'rgba(39,174,96,.12)',
                    borderWidth    : 3,
                    pointRadius    : 5,
                    pointBackgroundColor: '#27ae60',
                    fill           : true,
                    tension        : 0.4,
                }]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: {
                    x: { grid: { display: false }, ticks: { color: '#7f8c8d', font: { size: 10 } } },
                    y: { grid: { color: 'rgba(0,0,0,.04)' }, ticks: { color: '#7f8c8d' } }
                }
            }
        });

        // ── Appointment forecast bar chart ─────────────────────────────────
        this._chart('futureAppointmentChart', {
            type: 'bar',
            data: {
                labels,
                datasets: [{
                    label          : 'Appointments Forecast',
                    data           : apptData,
                    backgroundColor: PALETTE,
                    borderRadius   : 5,
                    borderSkipped  : false,
                }]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                plugins: { legend: { display: false } },
                scales: {
                    x: { grid: { display: false }, ticks: { color: '#7f8c8d', font: { size: 10 } } },
                    y: { grid: { color: 'rgba(0,0,0,.04)' }, ticks: { color: '#7f8c8d' } }
                }
            }
        });

        // ── Disease forecast bar chart ────────────────────────────────────
        const diseaseList = is6 ? p.diseaseProjections6M : p.diseaseProjections12M;
        const diseaseLabels   = (diseaseList || []).map(d => d.condition);
        const diseaseCurrent  = (diseaseList || []).map(d => d.current);
        const diseaseForecast = (diseaseList || []).map(d => is6 ? d.forecast6M : d.forecast12M);

        this._chart('futureDiseaseChart', {
            type: 'bar',
            data: {
                labels: diseaseLabels,
                datasets: [
                    {
                        label          : 'Current',
                        data           : diseaseCurrent,
                        backgroundColor: 'rgba(0,112,210,.6)',
                        borderRadius   : 4,
                        borderSkipped  : false,
                    },
                    {
                        label          : 'Forecasted',
                        data           : diseaseForecast,
                        backgroundColor: 'rgba(142,68,173,.7)',
                        borderRadius   : 4,
                        borderSkipped  : false,
                    }
                ]
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                plugins: { legend: { position: 'top', labels: { font: { size: 10 }, boxWidth: 10 } } },
                scales: {
                    x: { grid: { display: false }, ticks: { color: '#7f8c8d', font: { size: 10 } } },
                    y: { grid: { color: 'rgba(0,0,0,.04)' }, ticks: { color: '#7f8c8d' } }
                }
            }
        });

        this._renderRevenueForecastChart();
    }

    _renderRevenueForecastChart() {
        if (!this.forecastData || !window.Chart) return;

        // const forecast = this.filteredForecast.length 
        //     ? this.filteredForecast 
        //     : (this.forecastData.forecast || []);

       const rawForecast = (this.forecastData.forecast || [])
        .slice(0, this.activeForecastYears);

        const labels   = rawForecast.map(f => String(f.year));
        const revenues = rawForecast.map(f => Number(f.revenue) || 0);
        const highBand = rawForecast.map(f => Number(f.confidenceHigh) || 0);
        const lowBand  = rawForecast.map(f => Number(f.confidenceLow) || 0);

        this._chart('revenueForecastChart', {
            type: 'line',
            data: {
                labels,
                datasets: [
                    {
                        label           : 'Predicted Revenue',
                        data            : revenues,
                        borderColor     : '#0070d2',
                        backgroundColor : 'rgba(0,112,210,0.12)',
                        borderWidth     : 3,
                        pointRadius     : 6,
                        pointBackgroundColor: '#0070d2',
                        fill            : true,
                        tension         : 0.4,
                    },
                    {
                        label           : 'High Confidence',
                        data            : highBand,
                        borderColor     : 'rgba(39,174,96,0.5)',
                        backgroundColor : 'rgba(39,174,96,0.06)',
                        borderWidth     : 1.5,
                        borderDash      : [6, 4],
                        pointRadius     : 3,
                        fill            : '+1',
                        tension         : 0.4,
                    },
                    {
                        label           : 'Low Confidence',
                        data            : lowBand,
                        borderColor     : 'rgba(231,76,60,0.5)',
                        backgroundColor : 'rgba(231,76,60,0.06)',
                        borderWidth     : 1.5,
                        borderDash      : [6, 4],
                        pointRadius     : 3,
                        fill            : false,
                        tension         : 0.4,
                    }
                ]
            },
            options: {
                responsive          : true,
                maintainAspectRatio : false,
                interaction         : { mode: 'index', intersect: false },
                plugins: {
                    legend: { position: 'top', labels: { font: { size: 10 }, boxWidth: 10 } },
                    tooltip: {
                        callbacks: {
                            label: c => c.dataset.label + ': ₹' + 
                                Number(c.parsed.y).toLocaleString('en-IN', { maximumFractionDigits: 0 })
                        }
                    }
                },
                scales: {
                    x: { grid: { display: false }, ticks: { color: '#7f8c8d', font: { size: 11 } } },
                    y: { 
                        grid: { color: 'rgba(0,0,0,0.04)' }, 
                        ticks: { 
                            color: '#7f8c8d', 
                            callback: v => '₹' + Number(v).toLocaleString('en-IN', { maximumFractionDigits: 0 }) 
                        } 
                    }
                }
            }
        });
    }

    // ══════════════════════════════════════════════════════════════════════════
    // AGENT PANEL
    // ══════════════════════════════════════════════════════════════════════════
    toggleAgentPanel() {
        this.showAgentPanel = !this.showAgentPanel;
        if (this.showAgentPanel) {
            this.agentUnread = 0;
            if (this.agentConversation.length === 0) {
                this._addMessage(
                    '👋 Hi! I am your CarePoint Analytics Agent.\n\nAsk me about KPIs, revenue, patient demographics, AI accuracy, appointment trends, doctor performance, or geographic hotspots.\n\nTap a chip below or type your question.',
                    'bot'
                );
            }
            Promise.resolve().then(() => {
                const el = this.refs?.agentMessages;
                if (el) el.scrollTop = el.scrollHeight;
            });
        }
    }

    closeAgentPanel() { this.showAgentPanel = false; }
    handleChipClick(event) {
        const msg = event.currentTarget.dataset.msg;
        if (msg) this._sendToAgent(msg);
    }
    handleAgentInputChange(e) { this.agentInputValue = e.target.value; }
    handleAgentKeydown(e) {
        if (e.key === 'Enter' && (this.agentInputValue || '').trim()) this.sendAgentMessage();
    }
    sendAgentMessage() {
        const msg = (this.agentInputValue || '').trim();
        if (!msg) return;
        this.agentInputValue = '';
        this._sendToAgent(msg);
    }

    async _sendToAgent(userText) {
        this._addMessage(userText, 'user');
        this.agentThinking = true;
        try {
            const q = userText.toLowerCase();
            let response = '';
            if (q.includes('kpi') || q.includes('summary') || q.includes('dashboard') || q.includes('overview') || q.includes('how is') || q.includes('total patient') || (q.includes('how many') && q.includes('patient'))) {
                response = await getKPISummary();
            } else if (q.includes('revenue') || q.includes('payment') || q.includes('cash') || q.includes('upi') || q.includes('card') || q.includes('billing') || q.includes('income') || q.includes('money')) {
                response = await getRevenueSummary();
            } else if (q.includes('disease') || q.includes('condition') || q.includes('what disease') || q.includes('most common')) {
                response = await getDemographicsSummary({ type: 'disease' });
            } else if (q.includes('age') || q.includes('young') || q.includes('old') || q.includes('age group')) {
                response = await getDemographicsSummary({ type: 'age' });
            } else if (q.includes('city') || q.includes('location') || q.includes('which city')) {
                response = await getDemographicsSummary({ type: 'city' });
            } else if (q.includes('gender') || q.includes('male') || q.includes('female')) {
                response = await getDemographicsSummary({ type: 'gender' });
            } else if (q.includes('ai') || q.includes('accuracy') || q.includes('risk') || q.includes('severe') || q.includes('diagnostic')) {
                response = await getAIPerformanceSummary();
            } else if (q.includes('trend') || q.includes('appointment') || q.includes('missed') || q.includes('completion') || q.includes('6 month') || q.includes('scheduled')) {
                response = await getAppointmentTrendSummary();
            } else if (q.includes('doctor') || q.includes('performance') || q.includes('dermatologist') || q.includes('top doctor') || q.includes('diagnos')) {
                response = await getDoctorPerformanceSummary();
            } else if (q.includes('district') || q.includes('geographic') || q.includes('hotspot') || q.includes('map') || q.includes('where') || q.includes('region')) {
                response = await getGeoHotspotSummary();
            } else if (q.includes('predict') || q.includes('future') || q.includes('forecast') || q.includes('next')) {
                response = this.predictions
                    ? '📈 Future forecast loaded! Switch to the Future Analytics tab to see revenue, patient, appointment, and disease projections with interactive charts.'
                    : 'Switch to the Future Analytics tab for AI-powered forecasts.';
            } else {
                response = 'I can help with:\n\n📊 KPI Summary  |  💰 Revenue\n🦠 Disease  |  👥 Demographics\n🤖 AI Accuracy  |  📅 Appointment Trends\n👨‍⚕️ Doctor Performance  |  🗺 Geo Hotspots\n📈 Future Forecasts\n\nTap a chip below or rephrase your question.';
            }
            this._addMessage(response || 'No data returned.', 'bot');
        } catch (err) {
            this._addMessage('⚠️ Error: ' + (err?.body?.message || err?.message || 'Unknown error.'), 'bot');
        } finally {
            this.agentThinking = false;
        }
    }

    _addMessage(text, role) {
        const msg = {
            id      : Date.now() + '_' + Math.random(),
            text, role,
            isBot   : role === 'bot',
            time    : new Date().toLocaleTimeString('en-IN', { hour: '2-digit', minute: '2-digit' }),
            cssClass: role === 'user' ? 'agent-msg user-msg' : 'agent-msg bot-msg',
        };
        this.agentConversation = [...this.agentConversation, msg];
        if (role === 'bot' && !this.showAgentPanel) this.agentUnread++;
        Promise.resolve().then(() => {
            const el = this.refs?.agentMessages;
            if (el) el.scrollTop = el.scrollHeight;
        });
    }

    // ══════════════════════════════════════════════════════════════════════════
    // DATA LOADING
    // ══════════════════════════════════════════════════════════════════════════
    async _loadAll() {
        try {
            this.isLoading = true;
            const [
                aiAccuracy, districtAnalytics, diseaseSpread, severeDistrict, heatmapData,
                user, stats, disease, gender, age, city, revenue,
                appts, docPerf, workflow, queue, doctors, activities
            ] = await Promise.all([
                getAIAccuracy(),
                getPatientsByDistrict(), getDiseaseSpreadByArea(), getSevereCasesByDistrict(), getAreaHeatmapData(),
                getLoggedInUser(), getDashboardStats(),
                getPatientsByDisease(), getPatientsByGender(), getPatientsByAge(),
                getPatientsByCity(), getRevenueByPaymentMode(),
                getAppointmentTrends(), getDoctorPerformance(), getWorkflowAnalytics(),
                getAllRiskAnalysisCases(), getAvailableDoctorsAnalytics(), getRecentActivities()
            ]);

            this._processUser(user);
            this._processStats(stats);
            this._processQueue(queue);
            this._processDoctors(doctors);
            this._processActivities(activities);

            this.aiAccuracy        = aiAccuracy        || 0;
            this.districtData      = districtAnalytics || [];
            this.diseaseSpreadData = diseaseSpread      || [];
            this.severeDistrictData= severeDistrict     || [];
            this.heatmapData       = heatmapData        || [];
            this.diseaseData       = disease  || [];
            this.genderData        = gender   || [];
            this.ageData           = age      || [];
            this.cityData          = city     || [];
            this.revenueData       = revenue  || [];
            this.appointmentTrends = appts    || [];
            this.doctorPerfData    = docPerf  || [];
            this.workflowData      = workflow || [];
            this.lastSynced = new Date().toLocaleTimeString('en-IN', { hour: '2-digit', minute: '2-digit' });
        } catch (err) {
            this._toast('Error: ' + (err.body?.message || err.message), 'error');
        } finally {
            this.isLoading = false;
            setTimeout(() => {
                if (this.chartjsLoaded) this._renderAll();
                this.applyHeatmapColors();
            }, 500);
        }
    }

    _processUser(u) {
        if (!u) return;
        this.loggedInUser = u;
        const p = (u.Name || '').trim().split(' ');
        this.userInitials = p.length >= 2 ? (p[0][0] + p[p.length - 1][0]).toUpperCase() : (u.Name || '??').substring(0, 2).toUpperCase();
    }

    _processStats(s) {
        if (!s) return;
        this.totalPatients             = s.totalPatients      || 0;
        this.totalAppointments         = s.totalAppointments  || 0;
        this.todayAppointmentCount     = s.todayAppointments  || 0;
        this.severeRiskCount           = s.severeCases        || 0;
        this.doctorNeededCount         = s.doctorNeededCases  || 0;
        this.completedAppointmentCount = s.completedDiagnoses || 0;
        this.aiAnalysisCount           = s.aiAnalysisCases    || 0;
        this.activeDoctorCount         = s.activeDoctors      || 0;
        this.missedAppointmentCount    = s.missedAppointments || 0;
        this.totalRevenue = '₹' + Number(s.totalRevenue || 0).toLocaleString('en-IN', { maximumFractionDigits: 0 });
        this.notificationCount = this.severeRiskCount;
    }

    _processQueue(cases) {
        if (!cases) { this.patientQueue = []; this.filteredQueue = []; return; }
        const enriched = cases.map((c, i) => {
            const col = AVATAR_COLORS[i % AVATAR_COLORS.length];
            const fn  = c.Patient__r?.First_Name__c || '';
            const ln  = c.Patient__r?.Last_Name__c  || '';
            const fullName = fn && ln ? `${fn} ${ln}` : (c.Patient__r?.Name || 'Unknown');
            const initials = ((fn[0] || '') + (ln[0] || '')).toUpperCase() || '??';
            let riskClass  = 'risk-badge risk-normal';
            if      (c.Risk_Level__c === 'Severe')      riskClass = 'risk-badge risk-severe';
            else if (c.Risk_Level__c === 'Intermediate') riskClass = 'risk-badge risk-inter';
            return { ...c, patientFullName: fullName, initials, avatarStyle: `background:${col.bg};color:${col.color}`, riskClass, workflowStageLabel: c.Patient_Workflow_Stage__c || 'Uploaded Image', patientPhone: c.Patient__r?.Phone__c || '' };
        });
        this.patientQueue  = enriched;
        this.filteredQueue = enriched;
    }

    _processDoctors(doctors) {
        if (!doctors) { this.availableDoctors = []; return; }
        const cols = ['#0070d2','#27ae60','#8e44ad','#e67e22','#e74c3c'];
        this.availableDoctors = doctors.map((d, i) => ({ ...d, initials: (d.Name || '??').split(' ').map(w => w[0]).join('').substring(0, 2).toUpperCase(), avatarStyle: `background:${cols[i % cols.length]}22;color:${cols[i % cols.length]}` }));
    }

    _processActivities(activities) {
        if (!activities) return;
        const cols = ['#27ae60','#0070d2','#8e44ad','#e67e22','#e74c3c'];
        this.recentActivity = activities.slice(0, 8).map((a, i) => {
            const fn   = a.Patient__r?.First_Name__c || '';
            const ln   = a.Patient__r?.Last_Name__c  || '';
            const name = fn && ln ? `${fn} ${ln}` : (a.Patient__r?.Name || 'Unknown');
            const t    = new Date(a.CreatedDate);
            return { id: a.Id, text: `${name} — ${a.Condition__c || 'AI Analysis'} (${a.Risk_Level__c})`, time: t.toLocaleTimeString('en-IN', { hour: '2-digit', minute: '2-digit' }), dotStyle: `background:${cols[i % cols.length]};width:10px;height:10px;border-radius:50%;flex-shrink:0;margin-top:3px` };
        });
    }

    applyHeatmapColors() {
        const districts = this.template.querySelectorAll('.district');
        districts.forEach(d => {
            const city  = d.dataset.city;
            const found = this.heatmapData.find(x => x.label === city);
            const total = found ? found.value : 0;
            let color   = '#27ae60';
            if (total > 100) color = '#e74c3c';
            else if (total > 50) color = '#f39c12';
            d.style.fill = color;
            d.addEventListener('mouseenter', () => { d.style.opacity = '.8'; });
            d.addEventListener('mouseleave', () => { d.style.opacity = '1'; });
        });
    }

    // ══════════════════════════════════════════════════════════════════════════
    // EINSTEIN AI PREDICTION (existing revenue chart forecast)
    // ══════════════════════════════════════════════════════════════════════════
    async handleAIPrediction(event) {
        const dataType = event.currentTarget.dataset.type;
        if (!dataType) { this._toast('Button missing data-type attribute.', 'error'); return; }
        const chart = this._charts['revenueChart'];
        if (!chart) { this._toast('Chart not initialised yet.', 'error'); return; }
        if (chart._aiApplied) { this._toast('Forecast already applied. Reload to reset.', 'info'); return; }
        this.isLoading = true;
        this._toast('Einstein is analysing revenue data…', 'info');
        try {
            const raw   = await runHeadlessPrediction({ chartDataType: dataType });
            const clean = raw.replace(/```json/gi,'').replace(/```/g,'').trim();
            const predicted = JSON.parse(clean);
            if (!Array.isArray(predicted) || !predicted.length || predicted[0].label === 'Error') { this._toast('Einstein could not generate a forecast.', 'error'); return; }
            predicted.map(p => `Forecast: ${p.label}`).forEach(l => chart.data.labels.push(l));
            predicted.map(p => Number(p.value)).forEach(v => chart.data.datasets[0].data.push(v));
            const existing = Array.isArray(chart.data.datasets[0].backgroundColor) ? [...chart.data.datasets[0].backgroundColor] : ['#0070d2','#27ae60','#e67e22'];
            const fc = ['#8e44ad','#a55bbf','#bc72d1','#d389e3'];
            chart.data.datasets[0].backgroundColor = [...existing, ...fc.slice(0, predicted.length)];
            chart._aiApplied = true;
            chart.update();
            this._toast('Einstein revenue forecast loaded!', 'success');
        } catch (err) {
            this._toast('Forecast failed: ' + (err.body?.message || err.message), 'error');
        } finally {
            this.isLoading = false;
        }
    }

    // ══════════════════════════════════════════════════════════════════════════
    // CURRENT ANALYTICS CHARTS
    // ══════════════════════════════════════════════════════════════════════════
    _renderAll() {
        this._chart('diseaseChart',       { type: 'doughnut', data: { labels: this.diseaseData.map(d => d.label),    datasets: [{ data: this.diseaseData.map(d => d.value), backgroundColor: PALETTE, borderWidth: 3, borderColor: '#fff', hoverOffset: 5 }] }, options: { responsive: true, maintainAspectRatio: false, cutout: '65%', plugins: { legend: { position: 'right', labels: { font: { size: 10 }, boxWidth: 10 } } } } });
        this._chart('genderChart',        { type: 'doughnut', data: { labels: this.genderData.map(d => d.label),    datasets: [{ data: this.genderData.map(d => d.value), backgroundColor: ['#0070d2','#e74c3c','#27ae60','#8e44ad'], borderWidth: 3, borderColor: '#fff' }] }, options: { responsive: true, maintainAspectRatio: false, cutout: '65%', plugins: { legend: { position: 'bottom', labels: { font: { size: 10 }, boxWidth: 10 } } } } });
        this._chart('ageChart',           { type: 'bar',      data: { labels: this.ageData.map(d => d.label),       datasets: [{ label: 'Patients', data: this.ageData.map(d => d.value), backgroundColor: ['#0070d2','#00aea9','#27ae60','#e67e22','#8e44ad'], borderRadius: 5, borderSkipped: false }] }, options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { x: { grid: { display: false }, ticks: { color: '#7f8c8d', font: { size: 10 } } }, y: { grid: { color: 'rgba(0,0,0,.05)' }, ticks: { color: '#7f8c8d' } } } } });
        this._chart('cityChart',          { type: 'pie',      data: { labels: this.cityData.map(d => d.label),      datasets: [{ data: this.cityData.map(d => d.value), backgroundColor: PALETTE, borderWidth: 2, borderColor: '#fff', hoverOffset: 5 }] }, options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'right', labels: { font: { size: 10 }, boxWidth: 10 } } } } });
        this._chart('revenueChart',       { type: 'doughnut', data: { labels: this.revenueData.map(d => d.paymentMode), datasets: [{ data: this.revenueData.map(d => Number(d.totalAmount)), backgroundColor: ['#0070d2','#27ae60','#e67e22'], borderWidth: 3, borderColor: '#fff' }] }, options: { responsive: true, maintainAspectRatio: false, cutout: '65%', plugins: { legend: { position: 'bottom', labels: { font: { size: 10 }, boxWidth: 10 } }, tooltip: { callbacks: { label: c => `${c.label}: ₹${Number(c.parsed).toLocaleString('en-IN')}` } } } } });
        this._chart('districtChart',      { type: 'bar',      data: { labels: this.districtData.map(d => d.label),      datasets: [{ label: 'Patients',      data: this.districtData.map(d => d.value),      backgroundColor: '#0070d2', borderRadius: 6 }] }, options: { indexAxis: 'y', responsive: true, maintainAspectRatio: false } });
        this._chart('diseaseSpreadChart', { type: 'bar',      data: { labels: this.diseaseSpreadData.map(d => d.label),  datasets: [{ label: 'Disease Cases', data: this.diseaseSpreadData.map(d => d.value),  backgroundColor: '#f39c12', borderRadius: 6 }] }, options: { responsive: true, maintainAspectRatio: false } });
        this._chart('severeDistrictChart',{ type: 'bar',      data: { labels: this.severeDistrictData.map(d => d.label), datasets: [{ label: 'Severe Cases',  data: this.severeDistrictData.map(d => d.value), backgroundColor: '#e74c3c', borderRadius: 6 }] }, options: { responsive: true, maintainAspectRatio: false } });

        const mMap = {};
        (this.appointmentTrends || []).forEach(a => { const k = new Date(a.CreatedDate).toLocaleString('en-IN', { month: 'short', year: '2-digit' }); if (!mMap[k]) mMap[k] = { S: 0, C: 0, M: 0 }; if (a.Appointment_Status__c === 'Doctor Diagnosis Completed') mMap[k].C++; else if (a.Appointment_Status__c === 'Missed') mMap[k].M++; else mMap[k].S++; });
        const ml = Object.keys(mMap);
        this._chart('apptTrendsChart', { type: 'bar', data: { labels: ml, datasets: [{ label: 'Completed', data: ml.map(l => mMap[l].C), backgroundColor: '#27ae60', borderRadius: 3, borderSkipped: false }, { label: 'Scheduled', data: ml.map(l => mMap[l].S), backgroundColor: '#0070d2', borderRadius: 3, borderSkipped: false }, { label: 'Missed', data: ml.map(l => mMap[l].M), backgroundColor: '#e74c3c', borderRadius: 3, borderSkipped: false }] }, options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { position: 'top', labels: { font: { size: 10 }, boxWidth: 10 } } }, scales: { x: { grid: { display: false }, ticks: { font: { size: 10 }, color: '#7f8c8d' } }, y: { grid: { color: 'rgba(0,0,0,.05)' }, ticks: { color: '#7f8c8d' } } } } });

        const dMap = {}; (this.doctorPerfData || []).forEach(a => { const n = a.Dermatologist__r?.Name || 'Unknown'; dMap[n] = (dMap[n] || 0) + 1; });
        const ds = Object.entries(dMap).sort((a, b) => b[1] - a[1]);
        this._chart('docPerfChart', { type: 'bar', data: { labels: ds.map(e => e[0]), datasets: [{ label: 'Completed', data: ds.map(e => e[1]), backgroundColor: PALETTE, borderRadius: 5, borderSkipped: false }] }, options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { x: { grid: { display: false }, ticks: { color: '#7f8c8d', font: { size: 10 } } }, y: { grid: { color: 'rgba(0,0,0,.05)' }, ticks: { color: '#7f8c8d' } } } } });

        const sMap = {}; WORKFLOW_STAGES.forEach(s => { sMap[s.key] = 0; }); (this.workflowData || []).forEach(p => { const st = p.Patient_Workflow_Stage__c || 'Uploaded Image'; if (sMap[st] !== undefined) sMap[st]++; });
        this._chart('workflowChart', { type: 'bar', data: { labels: WORKFLOW_STAGES.map(s => s.label), datasets: [{ label: 'Cases', data: WORKFLOW_STAGES.map(s => sMap[s.key]), backgroundColor: ['#0070d2','#00aea9','#8e44ad','#27ae60','#e74c3c'], borderRadius: 4, borderSkipped: false }] }, options: { indexAxis: 'y', responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: { x: { grid: { color: 'rgba(0,0,0,.05)' }, ticks: { color: '#7f8c8d' } }, y: { grid: { display: false }, ticks: { color: '#5a7184', font: { size: 10 } } } } } });
    }

    _chart(ref, config) {
        const canvas = this.refs[ref];
        if (!canvas) return;
        if (this._charts[ref]) this._charts[ref].destroy();
        this._charts[ref] = new window.Chart(canvas, config);
    }

    // ══════════════════════════════════════════════════════════════════════════
    // CLOCK / FILTERS / TOAST / SEARCH / WORKFLOW
    // ══════════════════════════════════════════════════════════════════════════
    _startClock() {
        const tick = () => { this.currentTime = new Date().toLocaleTimeString('en-IN', { hour: '2-digit', minute: '2-digit', second: '2-digit' }); };
        tick(); this._clockInterval = setInterval(tick, 1000);
    }

    handleSearch(e) {
        const q = e.target.value.toLowerCase();
        this.filteredQueue = q ? this.patientQueue.filter(p => (p.patientFullName || '').toLowerCase().includes(q) || (p.Condition__c || '').toLowerCase().includes(q)) : this.patientQueue;
    }

    handleViewWorkflow(e) {
        const rec = this.patientQueue.find(p => p.Id === e.currentTarget.dataset.id);
        if (!rec) return;
        this.selectedWorkflowCase = rec;
        const stage = rec.Patient_Workflow_Stage__c || 'Uploaded Image';
        this.workflowProgress   = STAGE_PROGRESS[stage] || 20;
        this.workflowStageLabel = stage;
        const idx = WORKFLOW_STAGES.findIndex(s => s.key === stage);
        this.workflowSteps = WORKFLOW_STAGES.map((s, i) => ({ ...s, cssClass: i < idx ? 'wf-step wf-done' : i === idx ? 'wf-step wf-active' : 'wf-step wf-pending' }));
    }

    openNotifications() { this._toast(`${this.notificationCount} severe cases need attention!`, 'error'); }
    filterAll()          { this.activeFilter = 'all';          this.filteredQueue = this.patientQueue; }
    filterSevere()       { this.activeFilter = 'severe';       this.filteredQueue = this.patientQueue.filter(p => p.Risk_Level__c === 'Severe'); }
    filterIntermediate() { this.activeFilter = 'intermediate'; this.filteredQueue = this.patientQueue.filter(p => p.Risk_Level__c === 'Intermediate'); }
    filterNormal()       { this.activeFilter = 'normal';       this.filteredQueue = this.patientQueue.filter(p => p.Risk_Level__c === 'Normal'); }

    _toast(msg, type = 'success') { this.toastMessage = msg; this.toastType = type; this.showToast = true; setTimeout(() => { this.showToast = false; }, 3500); }

    // ══════════════════════════════════════════════════════════════════════════
    // COMPUTED GETTERS
    // ══════════════════════════════════════════════════════════════════════════
    get isDashboardTab()        { return this.activeNav === 'dashboard'; }
    get isFutureAnalyticsTab()  { return this.activeNav === 'futureAnalytics'; }
    get is6MActive()            { return this.futureHorizon === HORIZON.SIX; }
    get is12MActive()           { return this.futureHorizon === HORIZON.TWELVE; }
    get horizon6BtnClass()      { return 'horizon-btn' + (this.is6MActive  ? ' active' : ''); }
    get horizon12BtnClass()     { return 'horizon-btn' + (this.is12MActive ? ' active' : ''); }
    get hasFutureInsights()     { return this.futureInsights && this.futureInsights.length > 0; }
    get hasDiseaseRows()        { return this.futureDiseaseRows && this.futureDiseaseRows.length > 0; }
    get horizonLabel()          { return this.is6MActive ? 'Next 6 Months' : 'Next 12 Months'; }

    get hasAgentUnread()    { return this.agentUnread > 0; }
    get hasQueueData()      { return this.filteredQueue && this.filteredQueue.length > 0; }
    get hasDoctors()        { return this.availableDoctors && this.availableDoctors.length > 0; }
    get hasNotifications()  { return this.notificationCount > 0; }
    get hasWorkflowCase()   { return !!this.selectedWorkflowCase; }
    get hasActivity()       { return this.recentActivity && this.recentActivity.length > 0; }

    get todayDateLabel()        { return new Date().toLocaleDateString('en-IN', { weekday: 'short', year: 'numeric', month: 'short', day: 'numeric' }); }
    get aiAccuracyBarStyle()    { return `width:${this.aiAccuracy}%`; }
    get workflowProgressStyle() { return `width:${this.workflowProgress}%`; }
    get todayApptBarStyle()     { return `width:${Math.min(100,(this.todayAppointmentCount/60)*100)}%`; }
    get totalApptBarStyle()     { return `width:${Math.min(100,(this.totalAppointments/500)*100)}%`; }
    get severeBarStyle()        { return `width:${Math.min(100,(this.severeRiskCount/20)*100)}%`; }
    get doctorNeededBarStyle()  { return `width:${Math.min(100,(this.doctorNeededCount/30)*100)}%`; }
    get completedBarStyle()     { return `width:${Math.min(100,(this.completedAppointmentCount/200)*100)}%`; }
    get aiBarStyle()            { return `width:${Math.min(100,(this.aiAnalysisCount/300)*100)}%`; }
    get doctorBarStyle()        { return `width:${Math.min(100,(this.activeDoctorCount/20)*100)}%`; }
    get missedBarStyle()        { return `width:${Math.min(100,(this.missedAppointmentCount/15)*100)}%`; }

    get toastClass()  { return `toast toast-${this.toastType}`; }
    get toastIcon()   { return this.toastType === 'error' ? 'utility:error' : this.toastType === 'info' ? 'utility:info' : 'utility:success'; }

    get navDashboardClass()        { return this.activeNav === 'dashboard'       ? 'nav-item active' : 'nav-item'; }
    get navPatientsClass()         { return this.activeNav === 'patients'        ? 'nav-item active' : 'nav-item'; }
    get navApptsClass()            { return this.activeNav === 'appointments'    ? 'nav-item active' : 'nav-item'; }
    get navDoctorsClass()          { return this.activeNav === 'doctors'         ? 'nav-item active' : 'nav-item'; }
    get navRecordsClass()          { return this.activeNav === 'records'         ? 'nav-item active' : 'nav-item'; }
    get navFutureAnalyticsClass()  { return this.activeNav === 'futureAnalytics' ? 'nav-item active' : 'nav-item'; }

    get filterAllClass()    { return this.activeFilter === 'all'          ? 'filter-btn active' : 'filter-btn'; }
    get filterSevereClass() { return this.activeFilter === 'severe'       ? 'filter-btn active' : 'filter-btn'; }
    get filterInterClass()  { return this.activeFilter === 'intermediate' ? 'filter-btn active' : 'filter-btn'; }
    get filterNormalClass() { return this.activeFilter === 'normal'       ? 'filter-btn active' : 'filter-btn'; }

    get forecastTrendIcon()  { return this.forecastKpiTrend === 'increasing' ? 'utility:arrowup' : 'utility:arrowdown'; }
    get forecastYear1Class() { return 'forecast-yr-btn' + (this.activeForecastYears === 1 ? ' active' : ''); }
    get forecastYear2Class() { return 'forecast-yr-btn' + (this.activeForecastYears === 2 ? ' active' : ''); }
    get forecastYear3Class() { return 'forecast-yr-btn' + (this.activeForecastYears === 3 ? ' active' : ''); }
    get forecastYear4Class() { return 'forecast-yr-btn' + (this.activeForecastYears === 4 ? ' active' : ''); }
    get forecastYear5Class() { return 'forecast-yr-btn' + (this.activeForecastYears === 5 ? ' active' : ''); }
}