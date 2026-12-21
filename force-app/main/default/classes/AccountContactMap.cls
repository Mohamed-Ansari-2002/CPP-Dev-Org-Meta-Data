public class AccountContactMap {

    //Create a Account Map of List of Contact.
    public static void method1(){
        
        List<Contact> contactList = [SELECT AccountId 
                                     FROM Contact
                                     WHERE AccountId != null];
        
        Map<Id, List<Contact>> AccountContactMap = new Map<Id, List<Contact>>();
        
        for(Contact contact : contactList){
            if(!AccountContactMap.containsKey(contact.AccountId)){
                AccountContactMap.put(contact.AccountId, new List<Contact>());
            }
            else{
                AccountContactMap.get(contact.AccountId).add(contact);
            }
        }
        
        /*
        for(List<Contact> contactRecordList : AccountContactMap.values()){
            for(Contact contactRecord : contactRecordList){
                System.debug('Account Id: ' + contactRecord.AccountId + ' ||| ' + 'Contact Id : ' + contactRecord.Id);
            }
        }
		*/
        
        //If you also want to loop by AccountId (key + value):
        for(Id accId : AccountContactMap.keySet()){
            System.debug('Account Id : ' + accId);
            
            List<Contact> conList = AccountContactMap.get(accId);
            for(Contact con : conList){
                System.debug('Contact Id : ' + con.Id);
            }
        }
    }
}