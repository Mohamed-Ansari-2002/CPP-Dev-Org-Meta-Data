public class DMLDemo1 {
    
    //Standalone DML:
    public static void standaloneDMLDemo(){
        Contact c1 = new Contact(FirstName = 'Phil', LastName = 'Smith');
        Contact c2 = new Contact(FirstName = 'Joe');
        Contact c3 = new Contact(FirstName = 'Jhon', LastName = 'Wick');
        
        List<Contact> contactList = new List<Contact>{c1, c2, c3};
            
            try{
                insert contactList;	//Standalone DML
            }catch(DmlException ex){
                System.debug(ex.getMessage());
            }
    }
    
    //Database DML:
    public static void databaseDMLDemo1(){
        Contact c1 = new Contact(FirstName = 'Phil', LastName = 'Smith');
        Contact c2 = new Contact(FirstName = 'Joe');
        Contact c3 = new Contact(FirstName = 'Jhon', LastName = 'Wick');
        
        List<Contact> contactList = new List<Contact>{c1, c2, c3};
            
        //Database DML
        List<Database.SaveResult> contactSaveResultList = Database.insert(contactList, false);
        												  //Second argument is a boolean (All or None).
        
        //Iterate via the contactSaveResultList
        for(Database.SaveResult contactSaveResult : contactSaveResultList){
            if(contactSaveResult.isSuccess()){	//isSuccess(), getErrors(), getId()
                System.debug('Contact has been created ' + contactSaveResult.getId());
            }else{
                for(Database.Error error : contactSaveResult.getErrors()){
                    //System.debug(error); // If we print 'error' means it will display's the three methods:getFields(), getMessage(), getStatusCode().
                    //getFields=(LastName);getMessage=Required fields are missing: [LastName];getStatusCode=REQUIRED_FIELD_MISSING;
                    System.debug(error.getMessage());
                }
            }
        }
    }
    
    //Database DML (Custom Object):
    public static void databaseDMLDemo2(){
        Employee__c employee1 = new Employee__c(Name = 'Jorwin', Role__c = 'Salesforce Developer');
        Employee__c employee2 = new Employee__c(Name = 'Yogesh', Role__c = 'Senior Salesforce Developer');
        Employee__c employee3 = new Employee__c(Name = 'Preethi');
        
        List<Employee__c> employeeList = new List<Employee__c>{employee1, employee2, employee3};
        
        List<Database.SaveResult> saveResult = Database.Insert(employeeList, false);
        
        for(Database.SaveResult result : saveResult){
            if(result.isSuccess()){
                System.debug('Employee Id : ' + result.getId());
            }else{
                for(Database.Error error : result.getErrors()){
                    System.debug('Error Message' + error.getMessage());
                    System.debug('Error Fields' + error.getFields());
                    System.debug('Error Status Code' + error.getStatusCode());
                }
            }
        }
        
        
    }
    
    
}