public class SOQLQueriesDemo {
    //1. Square brackets expression : [];
    //2. Dynamic Query.

    public static void soqlQuery1(){
        //Return type: List of sObjects - sObject is a Generic Object that represents either a standard object or custom object.
        //Its a single record of standard object or custom object.
        List<Account> accList = [SELECT Name, Industry 
                                 FROM Account];
        
        for(Account acc : accList){
            if(acc.Industry != null){
                System.debug(acc.Id + ' === ' + acc.Name + ' === ' + acc.Industry);
            }else{
                System.debug(acc.Id + ' === ' + acc.Name);
            }
        }
    }
    
    public static void soqlQuery2A(){
        //Return Type : Single sObject //Always use Salesforce Id.
        Account acc = [SELECT Name, Industry 
                       FROM Account
                       WHERE Id = '001gK00000AIr9lQAD'];
        System.debug(acc.Id + ' === ' + acc.Name + ' === ' + acc.Industry);
    }
    
    public static void soqlQuery2B(){	//QueryException
        //Return Type : Single sObject
        Account acc = [SELECT Name, Industry 
                       FROM Account
                       WHERE Type = 'other'];
        System.debug(acc.Id + ' === ' + acc.Name + ' === ' + acc.Industry);
    }
    
    public static void soqlQuery2C(){
        //Return Type : Take always as a List, unless you are firing a query based on a salesforce Id.
        List<Account> accList = [SELECT Name, Industry	//List<Account> accList = List<Account>();
                        		 FROM Account
                      			 WHERE Type = 'other'];
        System.debug(accList.size());	//0
    }
    
    public static void soqlQuery3(){
        // Return Type : Integer
        Integer accCounter = [SELECT count() 
                              FROM Account
                              WHERE Type = 'Customer - Direct'];
        
        System.debug(accCounter);
    }
    
    public static void soqlQuery4(){
        // Return Type : Integer
        List<AggregateResult> oppAggregateResultList = [SELECT StageName, sum(Amount) Amt_Sum
                                                        FROM Opportunity
                                                        GROUP BY StageName];
        
        for(AggregateResult oppAggregateResult : oppAggregateResultList){
            System.debug(oppAggregateResult.get('StageName') + ' => ' + oppAggregateResult.get('Amt_Sum'));
        }
    }
    
    public static void soqlQuery_In_NotIN(){
        //Showcase Closed Opportunities
        /* List<Opportunity> oppList = [SELECT Name
                                        FROM Opportunity
                                        WHERE StageName IN ('Closed Won', 'Closed Lost')];
        
        for(Opportunity opp : oppList){
            System.debug(opp.Name);
        } */
        
        //Showcase Open Opportunities
        List<Opportunity> oppList = [SELECT Name
                                     FROM Opportunity
                                     WHERE StageName NOT IN ('Closed Won', 'Closed Lost')];
        
        for(Opportunity opp : oppList){
            System.debug(opp.Name);
        }
    }
    
    //Relationship Queries.............................................................................................................
    
    //Relationship => Child To Parent
    public static void childToParentQuery_with_or_without(){
        //Fetch all the contact details with or without accounts(Name);
        List<Contact> contactList = [SELECT FirstName, LastName, Account.Name, Account.Industry
                                     FROM Contact];
        
        for(Contact contact : contactList){
            System.debug('First Name: ' + contact.FirstName + ' Last Name: ' + contact.LastName + ' Account Name: ' + contact.Account.Name);
        }
    }
    
    public static void childToParentQuery_with(){
        //Fetch all the contact details with associated accounts(Name);
        List<Contact> contactList = [SELECT FirstName, LastName, Account.Name, Account.Industry
                                     FROM Contact
                                     WHERE AccountId != null];
        
        for(Contact contact : contactList){
            System.debug('First Name: ' + contact.FirstName + ' Last Name: ' + contact.LastName + ' Account Name: ' + contact.Account.Name);
        }
    }
    
    public static void childToParentQuery_without(){
        //Fetch all the contact details without associated accounts(Name);
        List<Contact> contactList = [SELECT FirstName, LastName, Account.Name, Account.Industry
                                     FROM Contact
                                     WHERE AccountId = null];
        
        for(Contact contact : contactList){
            System.debug('First Name: ' + contact.FirstName + ' Last Name: ' + contact.LastName + ' Account Name: ' + contact.Account.Name);
        }
    }
    
    //Relationship => Child To Parent
    public static void customChildToParentQuery_with_or_without(){
        //Fetch all the Employee details with or without Department(Name);
        List<Employee__c> empList = [SELECT Name, Department__r.Name
                                     FROM Employee__c];
        
        for(Employee__c emp : empList){
            System.debug('Employee Name: ' + emp.Name + ' Department: ' + emp.Department__r.Name);
        }
    }
    
    public static void customChildToParentQuery_with(){
        //Fetch all the Employee details with associated Department(Name);
        List<Employee__c> empList = [SELECT Name, Department__r.Name
                                     FROM Employee__c
                                     WHERE Department__c != null];
        
        for(Employee__c emp : empList){
            System.debug('Employee Name: ' + emp.Name + ' Department: ' + emp.Department__r.Name);
        }
    }
    
    public static void customChildToParentQuery_without(){
        //Fetch all the Employee details without Department(Name);
        List<Employee__c> empList = [SELECT Name, Department__r.Name
                                     FROM Employee__c
                                     WHERE Department__c = null];
        
        for(Employee__c emp : empList){
            System.debug('Employee Name: ' + emp.Name + ' Department: ' + emp.Department__r.Name);
        }
    }
    
    //PARENT To CHILD (Sub Query).......................................................................................................................
    
    //Parent to child relationship queries - with or without child records
    public static void standard_ParentToChildQuery1(){
        List<Account> accList = [SELECT Name, (SELECT FirstName, LastName FROM Contacts) //Contacts is a Child Relationship Name
                                 FROM Account];
        
        for(Account acc : accList){
            System.debug('Account Name: ' + acc.Name);
            
            for(Contact con : acc.Contacts){	//List of "Contacts" that available in Account Object.
                System.debug('First Name: ' + con.FirstName + ' Last Name: ' + con.LastName);
            }
        }
    }
    
    //Parent to child relationship queries - who have associated with child records
    public static void standard_ParentToChildQuery2(){
        List<Account> accList = [SELECT Name
                                 FROM Account
                                 WHERE Id IN (SELECT AccountId FROM Contact)];
        
        for(Account acc : accList){
            System.debug('Account Name: ' + acc.Name);
        }
    }
    
    //Parent to child relationship queries - who Do Not have associated with child records
    public static void standard_ParentToChildQuery3(){
        List<Account> accList = [SELECT Name
                                 FROM Account
                                 WHERE Id NOT IN (SELECT AccountId FROM Contact)];
        
        for(Account acc : accList){
            System.debug('Account Name: ' + acc.Name);
        }
    }
    
    //Parent to child relationship queries - with or without child records
    public static void custom_ParentToChildQuery1(){
        List<Department__c> departmentList = [SELECT Name, (SELECT Name FROM Employees__r)	//For Custom we have to use ( __r )
                                 			  FROM Department__c];
        
        for(Department__c department : departmentList){
            System.debug('Department Name: ' + department.Name);
            
            for(Employee__c employee : department.Employees__r){	//List of "Employees" that available in Department Object.
                System.debug('Employee Name: ' + employee.Name);
            }
        }
    }
    
    //Parent to child relationship queries - who have associated with child records
    public static void custom_ParentToChildQuery2(){
        List<Department__c> departmentList = [SELECT Name
                                 			  FROM Department__c
                                              WHERE Id IN (SELECT Department__c FROM Employee__c)];
        
        for(Department__c department : departmentList){
            System.debug('Department Name: ' + department.Name);
        }
    }
    
    //Parent to child relationship queries - who Do Not have associated with child records
    public static void custom_ParentToChildQuery3(){
        List<Department__c> departmentList = [SELECT Name
                                 			  FROM Department__c
                                              WHERE Id NOT IN (SELECT Department__c FROM Employee__c)];
        
        for(Department__c department : departmentList){
            System.debug('Department Name: ' + department.Name);
        }
    }
    
    //Best - Way - Filter to Fetch
    public static void parentToChildQuery4(){
        List<Account> accList = [SELECT Id
                                 FROM Account
                                 WHERE Name LIKE 'acc%'];
        
        List<Contact> conList = [SELECT FirstName, LastName, Account.Name
                                 FROM Contact
                                 WHERE AccountId IN :accList]; //Many doesn't know this approach
        
        for(Contact con : conList){
            System.debug(con.Account.Name + ' :: ' + con.FirstName + ' :: ' + con.LastName);
        }
    }
    
    public static void parentToChildQuery5(){
        Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id
                                                            FROM Account
                                                            WHERE Name LIKE 'acc%']);
        List<Contact> conList = [SELECT FirstName, LastName, Account.Name
                                 FROM Contact
                                 WHERE AccountId IN :accountMap.keySet()]; //Preffered Approach
        
        for(Contact con : conList){
            System.debug(con.Account.Name + ' :: ' + con.FirstName + ' :: ' + con.LastName);
        }
    }
}