public class SOQLQueriesDemo2 {
    
    //WHERE CLAUSE
    public static void soqlQuery1(){
        List<Lead> leadList = [SELECT FirstName, LastName, Company, Status
                               FROM Lead
                               WHERE Status = 'Working - Contacted'];
        
        for(Lead lead : leadList){
            System.debug(lead.Id + ' == ' + lead.FirstName + ' == ' + lead.LastName + ' == ' + lead.Company + ' == ' + lead.Status);
        }
    }
    
    //GROUP BY CLAUSE
    public static void soqlQuery2(){	//Using Group By without using Aggregate Function (To Avoid Duplicate).
        List<AggregateResult> accList = [SELECT Name
                                         FROM Account
                                         GROUP BY Name];
        
        for (AggregateResult aggResult : accList) {
            System.debug('Account Name: ' + aggResult.get('Name'));
        }
        
        System.debug(accList.size());
    }
    
    //HAVING CLAUSE
    public static void soqlQuery3(){
        List<AggregateResult> oppList = [SELECT AccountId, SUM(Amount) Total_Amount
                                         FROM Opportunity
                                         GROUP BY AccountId
                                         HAVING SUM(Amount) < 500000];
        
        for (AggregateResult aggResult : oppList) {
            System.debug('Opportunity ID: ' + aggResult.get('Id') + '');
        }                             
    }
    
    //ORDER BY
    public static void soqlQuery5(){
        List<Account> accList = [SELECT Name
                                 FROM Account
                                 ORDER BY Name DESC];
        
        for(Account acc : accList){
            System.debug(acc.Name);
        }
    }
    
    //WHERE - ORDER BY
    public static void soqlQuery6(){
        List<Account> accList = [SELECT Name, Type, Industry
                                 FROM Account
                                 WHERE Type IN ('Customer - Direct', 'Customer - Channel')
                                 ORDER BY Name DESC];
        
        for(Account acc : accList){
            System.debug('Name: ' + acc.Name + ' Type: ' + acc.get('Type') + ' Industry: ' + acc.Industry);
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Relationship - Child To Parent
    public static void soqlQuery7(){
        List<Opportunity> oppList = [SELECT Name, Account.Name
                                     FROM Opportunity];
    }
    
    //Get the Account Name and Get the count of contact of Each Account Log => Name: Edge Communications Contact Count: 9
    public static void accountNameContactCount(){
        
        //Map<String, Contact> mapOfAccountContact = new Map<String, Contact>();
        
        List<Account> accountList = [SELECT Name, (SELECT Name FROM Contacts)
                                     FROM Account];
        
        /*for(Account account : accountList){
mapOfAccountContact.put(account.Name, account.Contacts);
}*/
        
        for(Account account : accountList){
            System.debug('Account Name: ' + account.Name + ' Contact Count: ' + account.Contacts.size());
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Get the Account Name and Get the Name of the contact of Each Account Log => Name: Edge Communications Contact Name: 
    public static void accountNameContactName(){
        
        List<Account> accountList = [SELECT Name, (SELECT Name FROM Contacts)
                                     FROM Account];
        
        for(Account account : accountList){
            for(Contact contact : account.Contacts){
                System.debug('Account Name: ' + account.Name + ' Contact Name: ' + contact.Name);
            }
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //Get the Parent ID First, And using parent Id access the child records.
    public static void customObjectRelationship(){
        
        Set<Project__c> projectSet = new Set<Project__c>([SELECT Id
                                                          FROM Project__c]);
        
        List<Resource__c> resourceList = [SELECT Name
                                          FROM Resource__c
                                          WHERE Project__c IN :projectSet];
        
        for(Resource__c resource : resourceList){
            System.debug('Resource Name: ' + resource.Name);
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //DML Operation on Account and Related Contact (Standard Object).
    public static void accountContactDML(){
        Account account = new Account();
        account.Name = 'Acme Kerala';
        
        try{
            insert account;
            System.debug('Account Record Inserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        Contact contact = new Contact();
        contact.FirstName = 'John';
        contact.LastName = 'Wick';
        contact.AccountId = account.Id;
        
        try{
            insert contact;
            System.debug('Contact Record Inserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //DML Operation on Project and Related Resource (Custom Object).
    public static void projectResourceDML(){
        Project__c project = new Project__c();
        project.Name = 'Project - 999+';
        
        try{
            insert project;
            System.debug('Project Record Inserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        Resource__c resource = new Resource__c();
        resource.Name = 'Employee - 7';
        resource.Project__c = project.Id;
        
        try{
            insert resource;
            System.debug('Resource Record Inserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    
    
    
}