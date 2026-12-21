public class ContactBatchableDemo implements Database.Batchable<sObject>{
    
    private String namePattern;
    private String emailValue;
    
    public ContactBatchableDemo(String namePattern, String emailValue){
        this.namePattern = namePattern;
        this.emailValue = emailValue;
    }
    
    public Database.QueryLocator start(Database.BatchableContext bc){
        return Database.getQueryLocator('SELECT Id FROM Contact WHERE Name LIKE :namePattern');
    }
    
    public void execute(Database.BatchableContext bc, List<Contact> contactList){
        for(Contact contact : contactList){
            contact.Email = emailValue;
        }
        
        try{
            update contactList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public void finish(Database.BatchableContext bc){
        System.debug('Batches Executed Successfully...');
    }
}