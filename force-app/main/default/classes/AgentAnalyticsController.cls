public without sharing class AgentAnalyticsController {
    
    // Enterprise config — add new chart types here; no other Apex changes needed
    private static final Map<String, String> SOQL_LIMIT = new Map<String, String>{
        'Appointments' => '40',
            'Revenue'      => '40',
            'Disease'      => '40',
            'DocPerf'      => '40',
            'Workflow'     => '40'
            };
                
                @AuraEnabled
                public static String runHeadlessPrediction(String chartDataType) {
                    
                    // Guard — this is what tells you if the button was missing data-type
                    if (String.isBlank(chartDataType)) {
                        throw new AuraHandledException(
                            'chartDataType cannot be blank. ' +
                            'Check that your LWC button has the data-type attribute set.'
                        );
                    }
                    
                    try {
                        String recordPayload = '';
                        
                        if (chartDataType == 'Revenue') {
                            List<Patient_Bill__c> data = [
                                SELECT Net_Payable__c, Payment_Mode__c, CreatedDate
                                FROM Patient_Bill__c
                                ORDER BY CreatedDate DESC
                                LIMIT 40
                            ];
                            recordPayload = JSON.serialize(data);
                            
                        } else {
                            throw new AuraHandledException(
                                'Unsupported chartDataType: ' + chartDataType
                            );
                        }
                        
                        ConnectApi.EinsteinPromptTemplateGenerationsInput promptInput =
                            new ConnectApi.EinsteinPromptTemplateGenerationsInput();
                        promptInput.isPreview = false;
                        
                        Map<String, ConnectApi.WrappedValue> valueMap =
                            new Map<String, ConnectApi.WrappedValue>();
                        
                        ConnectApi.WrappedValue wrappedData = new ConnectApi.WrappedValue();
                        wrappedData.value = recordPayload;
                        
                        // KEY POINT: open Prompt Builder → Predict_Future_Trends → Edit
                        // Copy the Input variable API name exactly as shown — it IS case-sensitive
                        valueMap.put('Input:HistoricalData', wrappedData);
                        promptInput.inputParams = valueMap;
                        
                        ConnectApi.EinsteinPromptTemplateGenerationsRepresentation output =
                            ConnectApi.EinsteinLLM.generateMessagesForPromptTemplate(
                                'Predict_Future_Trends',
                                promptInput
                            );
                        
                        return output.generations[0].text;
                        
                    } catch (AuraHandledException e) {
                        throw e;
                    } catch (Exception e) {
                        throw new AuraHandledException(
                            'Einstein error [' + chartDataType + ']: ' + e.getMessage()
                        );
                    }
                }
    
    // ── Enterprise payload builder ──────────────────────────────────────────
    // Add a new `else if` block here to support a new chart type.
    // No changes needed in LWC JS or HTML (just CHART_PREDICT_CONFIG map).
    private static String buildPayload(String chartDataType) {
        if (chartDataType == 'Appointments') {
            List<Appointment__c> data = [
                SELECT Appointment_Status__c, CreatedDate
                FROM Appointment__c
                ORDER BY CreatedDate DESC
                LIMIT 40
            ];
            return JSON.serialize(data);
            
        } else if (chartDataType == 'Revenue') {
            List<Patient_Bill__c> data = [
                SELECT Net_Payable__c, Payment_Mode__c, CreatedDate
                FROM Patient_Bill__c
                ORDER BY CreatedDate DESC
                LIMIT 40
            ];
            return JSON.serialize(data);
            
        } else if (chartDataType == 'Disease') {
            List<Image_Analysis__c> data = [
                SELECT Condition__c, Risk_Level__c, CreatedDate
                FROM Image_Analysis__c
                ORDER BY CreatedDate DESC
                LIMIT 40
            ];
            return JSON.serialize(data);
            
        } else if (chartDataType == 'DocPerf') {
            List<Appointment__c> data = [
                SELECT Appointment_Status__c, Dermatologist__r.Name, CreatedDate
                FROM Appointment__c
                WHERE Appointment_Status__c = 'Doctor Diagnosis Completed'
                ORDER BY CreatedDate DESC
                LIMIT 40
            ];
            return JSON.serialize(data);
            
        } else {
            throw new AuraHandledException(
                'Unsupported chartDataType: ' + chartDataType +
                '. Add it to AgentAnalyticsController.buildPayload().'
            );
        }
    }
}