public class ContactTriggerHandler {
    
    //Each Account can have 1-5 contacts, If exceeded 5 throw an error.
    public static void countOfContacts(List<Contact> contactList, Map<Id, Contact> oldMap){
        
        Set<Id> accountIds = new Set<Id>();
        
        for(Contact con : contactList){
            if(con.AccountId != null){
                accountIds.add(con.AccountId);
            }
        }
        
        Map<Id, Account> accountMap = new Map<Id, Account>([SELECT Id, (SELECT Id, lastName FROM Contacts)
                                                            FROM Account
                                                            WHERE Id IN: accountIds]);
        
        for(Contact con : contactList){
            if(con.AccountId != null && accountMap.containsKey(con.AccountId) && accountMap.get(con.AccountId).contacts.size() > 5){
                con.addError('We can have only 5 contacts for each account');
            }
        }
        
        /*  //Another Way to do same stuff above.....
List<Account> accountList = [SELECT Id, (SELECT Id FROM Contacts) 
FROM Account 
WHERE Id IN :accountIds];

Map<Id, Integer> accountMap = new Map<Id, Integer>();

for(Account acc : accountList){
accountMap.put(acc.Id, acc.Contacts.size());
}

for(Contact con : contactList){
if(accountMap.get(con.AccountId) > 5){
con.AddError('Error');
}
} */
        
        
    }
    
    //2. Before inserting a new Contact, check if another Contact with the same Email already exists under the same Account.
    //If yes, throw an error.
    public static void existingContactCheck(List<Contact> contactList){//		NOT WORKING....................
        
        Set<Id> accountIds = new Set<Id>();
        for(Contact contact : contactList){
            if(contact.AccountId != null){
                accountIds.add(contact.AccountId);
            }
        }
        
        //Query existing Contacts with Emails under those Accounts
        Map<Id, Set<String>> accountEmailMap = new Map<Id, Set<String>>();
       
        List<Contact> existingContactRecords = [SELECT Id, Email, AccountId
                                                FROM Contact
                                                WHERE AccountId IN :accountIds AND Email != null];
        
        for(Contact existingContact : existingContactRecords){
            if(!accountEmailMap.containsKey(existingContact.AccountId)){
                accountEmailMap.put(existingContact.AccountId, new Set<String>());
            }else{
                accountEmailMap.get(existingContact.AccountId).add(existingContact.Email.toLowerCase());
            }
            
        }
        
        //Check duplicates for new Contacts
        for(Contact contact : contactList){
            if(contact.AccountId != null && String.isNotBlank(contact.Email)){
                if(accountEmailMap.containsKey(contact.AccountId) && accountEmailMap.get(contact.AccountId).contains(contact.Email.toLowerCase())){
                    contact.addError('A Contact with the same Email already exists under this Account.');
                }
            }
        }
        
        
    }
    
    //Email Sending:
    public static void sendWelcomeEmail(List<Contact> contactList){
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        
        for(Contact contact : contactList){
            if(contact.Email != null){
                Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
                
                //Recipient
                mail.setToAddresses(new List<String> {contact.Email});
                
                //Subject & Body
                mail.setSubject('Welcome to our company.');
                mail.setPlainTextBody('Hello ' + contact.FirstName + ',\n\n Thank you for joining us!');
                
                //Prevent logging as an activity
                mail.setSaveAsActivity(false);
                
                emails.add(mail);
            }
        }
        
        if(!emails.isEmpty()){
            Messaging.sendEmail(emails);
        }
    }
    
    //When the Account is restored (undeleted), the child records should also come back.
    public static void logRestore(List<Contact> contactList){
        List<Undelete_Log__c> logs = new List<Undelete_Log__c>();
        
        for(Contact contact : contactList){
            Undelete_Log__c log = new Undelete_Log__c();
            log.Record_Id__c = contact.Id;
            log.Name = contact.Name;
            log.Restored_By__c = UserInfo.getUserId();
            log.Restored_Date__c = System.now();
            
            logs.add(log);
        }
        
        try{
            insert logs;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
}