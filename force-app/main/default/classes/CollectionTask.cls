public class CollectionTask {
    
    //1. Given a list of Accounts, remove duplicates and display only unique Account Names.
    public static void uniqueAccounts(){
        List<Account> accList = [SELECT Name
                                 FROM Account];
        
        List<String> uniqueNamesList = new List<String>();
        
        for(Account acc: accList){
            if(!uniqueNamesList.contains(acc.Name)){
                uniqueNamesList.add(acc.Name);
                System.debug('Account Name: ' + acc.Name);
            }
        }
        
        System.debug('Count of Accounts: ' + uniqueNamesList.size());
    }
    
    //============================================================================================================================
    
    //2. From a List of Contacts, group them by their AccountId using a Map.
    public static void listOfContacts(){        
        List<Contact> listOfContact = [SELECT AccountId
                                       FROM Contact
                                       WHERE AccountId != null];
        
        Map<Id, List<Contact>> mapOfContact = new Map<Id, List<Contact>>();
        
        for(Contact contact : listOfContact){
            if(!mapOfContact.containsKey(contact.AccountId)){
                mapOfContact.put(contact.AccountId, new List<Contact>());
            }else{
                mapOfContact.get(contact.AccountId).add(contact);
            }
        }
        
        for(String contact : mapOfContact.keySet()){
            System.debug('Account Id: ' + mapOfContact.get(contact));
        }
    }	
    
    //============================================================================================================================
    
    //3. You have a Set of Email IDs; find out which ones already exist as Usernames in the User object.
    
    public static void duplicateEmail(){
        
        Set<String> emails = new Set<String>{'preethi.abc@cct.com', 'epic.orgfarm@salesforce.com', 'abc@xyz.com'};
            
            List<User> userEmail = [SELECT Email
                                    FROM User
                                    WHERE Email IN :emails];
        
        for(User userRecord : userEmail){
            System.debug(userRecord.Email);
        }
    }
    
    //============================================================================================================================
    
    //4. Given a List of Opportunities, categorize them into 'Won' and 'Lost' using two separate Lists.
    
    public static void separationOfWonAndLost(){
        List<Opportunity> existingOpportunities = [SELECT Id, Name, StageName
                                                   FROM Opportunity
                                                   WHERE StageName IN ('Closed Won', 'Closed Lost')];
        
        List<Opportunity> closedWonList = new List<Opportunity>();
        List<Opportunity> closedLostList = new List<Opportunity>();
        
        for(Opportunity opportunityRecord : existingOpportunities){
            if(opportunityRecord.StageName == 'Closed Won'){
                closedWonList.add(opportunityRecord);
            }else{
                closedLostList.add(opportunityRecord);
            }
        }
        
        System.debug('Closed Won List');
        for(Opportunity oppWonRecord : closedWonList){
            System.debug('Id : ' + oppWonRecord.Id + 'Name : ' + oppWonRecord.Name + 'StageName : ' + oppWonRecord.StageName);
        }
        
        System.debug('Closed Lost List');
        for(Opportunity oppLostRecord : closedLostList){
            System.debug('Id : ' + oppLostRecord.Id + 'Name : ' + oppLostRecord.Name + 'StageName : ' + oppLostRecord.StageName);
        }
    }
    
    //============================================================================================================================
    
    //5. Using a Map<Id, Account>, fetch related Contacts for all Accounts in the Map.
    
    public static void fetchContactsforAllAccounts(){
        Map<Id, Account> accountContactsMap = new Map<Id, Account>([SELECT Id,Name, (SELECT Id, Name FROM Contacts) FROM Account]);
        
        for(Id accountId : accountContactsMap.keySet()){
            Account account = accountContactsMap.get(accountId);
            System.debug('Account Name: ' + account.Name);
            
            List<Contact> contactList = account.Contacts;
            System.debug('Contacts : ' + contactList);
        }
    }
    
    //============================================================================================================================
    
    //6. From a List of Leads, find those with duplicate Email addresses.
    
    public static void findDuplicateEmailInLeads(){
        List<AggregateResult> duplicateEmail = [SELECT Email, Count(Id) total_count
                                                FROM Lead
                                                WHERE Email != null
                                                GROUP BY Email];
        
        for(AggregateResult aggregateResultRecord : duplicateEmail){
            
            String email = (String)aggregateResultRecord.get('Email');
            Integer emailCount = (Integer)aggregateResultRecord.get('total_count');
            
            if(emailCount >= 2){
                System.debug(email);
            }
        }        
    }
    
    //============================================================================================================================
    
    //7. Store unique Opportunity Stages from a list of records into a Set and display them.
    
    public static void uniqueOpportunityStage(){
        
        List<Opportunity> existingOpportunities = [SELECT Name, StageName
                                                   FROM Opportunity];
        
        Set<String> stageNames = new Set<String>();
        
        for(Opportunity opportunityRecord : existingOpportunities){
            stageNames.add(opportunityRecord.StageName);
        }
        
        for(String uniqueStageName : stageNames){
            System.debug(uniqueStageName);
        }
    }
    
    //===========================================================================================================================
    
    //8. Using a Map, relate each Case to its Account and count how many Cases each Account has.
    
    public static void FetchAccountCaseCount(){
        List<AggregateResult> results = [SELECT AccountId, Count(Id) case_count
                                         FROM Case
                                         WHERE AccountId != null
                                         GROUP BY AccountId];
        
        Map<Id, Integer> eachAccountCaseCountMap = new Map<Id, Integer>();
        
        for(AggregateResult record : results){
            Id accountId = (Id)record.get('AccountId');
            Integer caseCount = (Integer)record.get('case_count');
            
            eachAccountCaseCountMap.put(accountId, caseCount);
        }
        
        System.debug('Account → Case Count Map: ' + eachAccountCaseCountMap);
    }
    
    //===========================================================================================================================
    
    //9. Given a List of mixed sObjects (Accounts and Contacts), separate them into two different Lists.
    
    public static void mixedsObject(){
        List<sObject> mixedList = new List<sObject>{
            new Account(Name = 'TechCorp', Industry = 'IT'),
            new Contact(FirstName = 'John', LastName = 'Doe'),
            new Account(Name = 'HealthPlus', Industry = 'Healthcare'),
            new Contact(FirstName = 'Jane', LastName = 'Smith')
        };
                    
            List<Account> accountList = new List<Account>();
        	List<Contact> contactList = new List<Contact>();
        
        for(sObject record : mixedList){
            if(record instanceOf Account){
                accountList.add((Account) record);
            }else if(record instanceOf Contact){
                contactList.add((Contact) record);
            }
        }
        
        System.debug('Accounts: ' + accountList);
    	System.debug('Contacts: ' + contactList);
    }
    
    //===========================================================================================================================
    
    //10. From a List of Accounts, create a Map where the key is Industry and value is a List of Accounts in that Industry.
    
    public static void fetchAccountMap(){
        List<Account> accountList = [SELECT Industry
                                     FROM Account
                                     WHERE Industry != null];
        
        Map<String, List<Account>> accountIndustryMap = new Map<String, List<Account>>();
        
        for(Account accountRecord : accountList){
            if(!accountIndustryMap.containsKey(accountRecord.Industry)){
                accountIndustryMap.put(accountRecord.Industry, new List<Account>());
            }else{
                accountIndustryMap.get(accountRecord.Industry).add(accountRecord);
            }
        }
        
        for(String accountIndustry : accountIndustryMap.keySet()){
            System.debug('Industry : ' + accountIndustry + ' - Account Record : ' + accountIndustryMap.get(accountIndustry));
        }
    }
    
    //===========================================================================================================================
    
    
}