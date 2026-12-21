public class DmlTask {
    
    //1. Insert multiple Contacts for an existing Account in a single transaction.
    public static void addContactsToAccount(){
        List<Contact> contactList = new List<Contact>();
        
        for(Integer i = 1; i <= 5; i++){
            Contact contact = new Contact();
            contact.FirstName = 'Contact ' + i;
            contact.LastName = 'LastName ' + i;
            contact.AccountId = '001gK00000CjCB4QAN';
            contactList.add(contact);
        }
        try{
            insert contactList;
            System.debug('Record Inserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //===========================================================================================================================
    
    //2. Update all Opportunities of a specific Account to Stage = 'Prospecting'.
    public static void updateOpportunities(){
        List<Opportunity> oppList = [SELECT AccountId, StageName
                                     FROM Opportunity
                                     WHERE AccountId = '001gK00000AIr9lQAD'];
        
        for(Opportunity opp : oppList){
            opp.StageName = 'Prospecting';
        }
        
        try{
            update oppList;
            System.debug('Record Updated');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //===========================================================================================================================
    
    //3. Delete all inactive Leads older than 1 year in bulk safely with error handling.
    public static void inactiveLeadsDeletion(){
        List<Lead> leadList = [SELECT Id
                               FROM Lead
                               WHERE CreatedDate <= LAST_N_MONTHS:1];
        
        try{
            delete leadList;
            System.debug('Record Deleted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //===========================================================================================================================
    
    //4. Clone an existing Opportunity along with its related OpportunityLineItems.

    //===========================================================================================================================
    
    //5. Perform an upsert operation on custom object records based on an external Id field.
    public static void upsertOperation(){
        List<Student__c> studentList = new List<Student__c>();
        
        for(Integer i = 1; i <= 15; i++){
            Student__c student = new Student__c();
            student.Name = 'Student ' + i;
            student.Total_Marks__c = 450 + i;
            student.External_ID__c = 'ST-00' + i;
            
            studentList.add(student);
        }
        
        try{
            upsert studentList External_ID__c;
            System.debug('Record Upserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //===========================================================================================================================
    
    //6. Insert 200 new Case records in bulk while ensuring no governor limits are hit.
    public static void caseRecordBulkInsert(){
        List<Case> caseList = new List<Case>();
        
        for(Integer i=1; i<=200; i++){
            Case caseRecord = new Case();
            
            caseRecord.Status = 'New';
            caseRecord.Origin = 'Email';
            
            caseList.add(caseRecord);
        }
        
        try{
            insert caseList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //===========================================================================================================================

	//10. Handle partial success during bulk insert of Leads using Database.SaveResult.
    public static void partialDatabaseInsert(){
        Lead lead1 = new Lead(LastName = 'Lead - 1', Company = 'ABC Company', Status = 'Open - Not Contacted');
        Lead lead2 = new Lead(LastName = 'Lead - 2', Company = 'xyz Company');
        Lead lead3 = new Lead(LastName = 'Lead - 3', Company = 'ABCD Company', Status = 'Open - Not Contacted');
        
        List<Lead> leadList = new List<Lead>{lead1, lead2, lead3};
        
        List<Database.SaveResult> databaseResult = Database.Insert(leadList, false);
        
        for(Database.SaveResult result : databaseResult){
            if(result.isSuccess()){
                System.debug('Success => ' + result.getId());
            }else{
                for(Database.error error : result.getErrors()){
                    System.debug(error.getMessage());
                }
            }
        }
    }    
    
    //===========================================================================================================================
}