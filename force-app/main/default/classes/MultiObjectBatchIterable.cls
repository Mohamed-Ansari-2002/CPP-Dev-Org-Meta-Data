public class MultiObjectBatchIterable implements Database.Batchable<sObject>{
    
    //Suppose you want to process both Accounts and Contacts in the same batch.
    //You can’t do this with a single QueryLocator, so you use Iterable.
    public Iterable<sObject> start(Database.BatchableContext context){
        List<sObject> records = new List<sObject>();
        
        records.addAll([SELECT Id, Name, Type FROM Account WHERE Type IN ('Prospect', 'Customer - Direct')]);
        records.addAll([SELECT Id, LastName FROM Contact WHERE Name LIKE 'Contact%']);
        
        return records;
    }
    
    public void execute(Database.BatchableContext context, List<sObject> records){
        for(sObject record : records){
            if(record instanceOf Account){
                Account account = (Account)record;
                System.debug('Account Name: ' + account.Name);
            }else if(record instanceOf Contact){
                Contact contact = (Contact)record;
                System.debug('Contact LastName : ' + contact.LastName);
            }
        }
    }
    
    public void finish(Database.BatchableContext context){
        System.debug('Batch Completed.');
    }
}