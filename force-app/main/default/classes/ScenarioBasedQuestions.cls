public class ScenarioBasedQuestions {

    //We want to fetch all Accounts with more than 3 Contacts and display their names.
    public static void method1(){
        List<Contact> contactList = [SELECT Name, AccountId, Account.Name
                                     FROM Contact];
        
        Map<Id, List<Contact>> accountIdContactMap = new Map<Id, List<Contact>>();
        
        for(Contact contact : contactList){
            if(!accountIdContactMap.containsKey(contact.AccountId)){
                accountIdContactMap.put(contact.AccountId, new List<Contact>());
            }else{
                accountIdContactMap.get(contact.AccountId).add(contact);
            }
        }
        
        for(Id accId : accountIdContactMap.keySet()){
            List<Contact> contactsRecords = accountIdContactMap.get(accId);
            
            if(contactsRecords.size() > 3){
                System.debug('AccoundId : ' + accId + ' has more than 3 contacts => ' + contactsRecords);
            }
        }
    }
    
    
}