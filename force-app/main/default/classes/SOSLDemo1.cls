public class SOSLDemo1 {
    
    public static void soslDemoQuery1(String searchText){
        List<List<sobject>> records = [FIND :searchText IN NAME FIELDS
                                       RETURNING Account(Name, Industry WHERE AnnualRevenue > 10000),
                                       Contact(FirstName, LastName, Email LIMIT 2)];
        
        List<Account> accList = records[0];
        List<Contact> conList = records[1];
        
        System.debug('Accounts Records: ');
        for(Account account : accList){
            System.debug('Account Name: ' + account.Name + ' Industry: ' + account.Industry);
        }
        
        System.debug('Contacts Records: ');
        for(Contact contact : conList){
            System.debug('First Name: ' + contact.FirstName + ' Last Name: ' + contact.LastName + ' Email: ' + contact.Email);
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    public static void soslDemoQuery2(String searchText){
        List<List<sobject>> records = [FIND :searchText IN NAME FIELDS
                                       RETURNING Project__c(Name),
                                       Student__c(Name, Gender__c),
                                       Department__c(Name)];
        
        List<Project__c> projectList = records[0];
        List<Student__c> studentList = records[1];
        List<Department__c> departmentList = records[2];
        
        for(Project__c project : projectList){
            System.debug('Project Name: ' + project.Name);
        }
        
        for(Student__c student : studentList){
            System.debug('Student Name: ' + student.Name + ' Gender: ' + student.Gender__c);
        }
        
        for(Department__c department : departmentList){
            System.debug('Department Name: ' + department.Name);
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Using SOSL Updating the records.
    public static void usingSoslToUpdate(){
        String searchText = 'Account';
        List<List<sObject>> searchRecords = [FIND :searchText
                                             RETURNING Account(Id, Name, Type)];
        
        List<Account> accountToUpdateList = new List<Account>();
        
        if(!searchRecords.isEmpty()){
            List<Account> accountRecords = searchRecords[0];
            for(Account accountRecord : accountRecords){
                accountRecord.Name = accountRecord.Name + ' - Updated via SOSL';
                accountToUpdateList.add(accountRecord);
            }  
        }
        
        if(!accountToUpdateList.isEmpty()){
            update accountToUpdateList;
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
}