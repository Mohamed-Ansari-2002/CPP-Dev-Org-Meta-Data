public class CollectionDemo {
    
    static public void createAccounts(Integer numberOfAccounts){
        //Collections
        List<Account> accList = new List<Account>(); //Bulk Operation
        
        for(Integer i=1; i <= numberOfAccounts; i++){
            Account acc = new Account(Name = 'Demo Account' + i);
            accList.add(acc);
        }
        
        try{
            insert accList; //Bulk Insert
            System.debug('Record Inserted!!!');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public static void updateAccounts(String accountType){
        List<Account> accList = [SELECT Id, Name FROM Account
                                 WHERE Name LIKE 'Demo Account%'];
        
        for(Account acc : accList){
            acc.Type = accountType;
        }
        
        try{
            update accList; //Bulk Update
            System.debug('Record Updated!!!');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public static void deleteAccounts(){
        List<Account> accList = [SELECT Id, Name FROM Account
                                 WHERE Name LIKE 'Demo Account%'];
        
        try{
            delete accList; //Bulk Delete
            System.debug('Record Deleted!!!');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //Fetch all Accounts that have more than 3 Contacts.
    public static void getAccountsWithMoreThan3Contacts(){
        List<Contact> contactList = [SELECT Name, AccountId
                                     FROM Contact
                                     WHERE AccountId != null];
        
        Map<Id, List<Contact>> accToContactMap = new Map<Id, List<Contact>>();
        
        for(Contact contact : contactList){
            if(accToContactMap.containsKey(contact.AccountId)){
                accToContactMap.put(contact.AccountId, new List<Contact>());
            }else{
                accToContactMap.get(contact.AccountId).add(contact);
            } 
        }
        
    }
}