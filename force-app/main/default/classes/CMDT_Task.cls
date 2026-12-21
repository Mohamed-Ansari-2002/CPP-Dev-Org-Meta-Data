public class CMDT_Task {
    
    public static Map<String, List<String>> getStateDistrictMap(){
        List<India__mdt> records = [SELECT District__c, State__c
                                    FROM India__mdt];
        
        Map<String, List<String>> stateAndDistrictMap = new Map<String, List<String>>();
        
        for(India__mdt record : records){
            List<String> listOfDistricts = record.District__c.split(',');
            
            stateAndDistrictMap.put(record.State__c, listOfDistricts);
        }
        
        return stateAndDistrictMap;
        //System.debug(stateAndDistrictMap);
    }
    
    public static List<String> getDistrictsByState(String stateName){
        Map<String, List<String>> stateDistrictMap = getStateDistrictMap();
        
        return stateDistrictMap.containsKey(stateName) ? stateDistrictMap.get(stateName) : new List<String>();
    }
}