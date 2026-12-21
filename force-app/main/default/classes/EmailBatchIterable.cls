public class EmailBatchIterable implements Database.Batchable<String>{

    public Iterable<String> start(Database.BatchableContext context){
        List<String> emails = new List<String>{
            'test1@example.com', 
            'test2@example.com', 
            'test3@example.com'
        };
            
        return emails;
    }
    
    public void execute(Database.BatchableContext context, List<String> emails){
        for(String email : emails){
            System.debug('Processing email: ' + email); 
            //send email or validation 
        }
    }
    
    public void finish(Database.BatchableContext context){
        System.debug('All emails processed.');
    }
}