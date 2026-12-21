public with sharing class DataTableController {
    /*
    @AuraEnabled(cacheable = true)
    public static List<Account> fetchAccountRecords(){
        try{
            return [SELECT Name, Phone, Rating
                    FROM Account];
        }catch(Exception ex){
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    @AuraEnabled(cacheable = true)
    public static List<Contact> fetchContactRecords(){
        try{
            return [SELECT LastName, Account.Name, Email, Phone
                    FROM Contact];
        }catch(Exception ex){
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    @AuraEnabled(cacheable = true)
    public static List<Opportunity> fetchOpportunityRecords(){
        try{
            return [SELECT Name, Account.Name, Amount, StageName
                    FROM Opportunity];
        }catch(Exception ex){
            throw new AuraHandledException(ex.getMessage());
        }
    }
    
    @AuraEnabled(cacheable = true)
    public static List<Case> fetchCaseRecords(){
        try{
            return [SELECT CaseNumber, Status, ContactEmail
                    FROM Case];
        }catch(Exception ex){
            throw new AuraHandledException(ex.getMessage());
        }
    }
	*/
    
    @AuraEnabled(cacheable = true)
    public static List<sObject> getRecords(String objectName, String fieldName, String searchKey){
        
        Map<String, String> objectFieldMap = new Map<String, String>{
            'Account'     => 'Id, Name, Phone, Rating',
            'Contact'     => 'Id, LastName, Account.Name, Email, Phone' ,
            'Opportunity' => 'Id, Name, Account.Name, Amount, StageName',
            'Case'        => 'Id, CaseNumber, Status, Priority'
        };
                    
        //Storing the fields based on the Object.    
        String fields = objectFieldMap.get(objectName);
        
        if(fields == null) {
        	throw new AuraHandledException('Unsupported object: ' + objectName);
        }
        
        String query = 'SELECT ' + fields + ' FROM ' + objectName;
        
        if(String.isNotBlank(searchKey)){            
            if(fieldName == 'Amount'){
                try{
                    Decimal searchAmount = Decimal.valueOf(searchKey);
                    query += ' WHERE ' + fieldName + ' = ' + searchAmount;
                }catch(Exception ex){
                    return new List<sObject>();
                }
            }else{
                query += ' WHERE ' + fieldName + ' LIKE \'%' + searchKey + '%\'';
            }
    	}
        
        return Database.query(query);
    }
}