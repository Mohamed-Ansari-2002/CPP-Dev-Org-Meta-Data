public class AccountScheduler implements Schedulable{

    public void execute(SchedulableContext context){
        List<Account> accountRecords = [SELECT Id, Name
                                        FROM Account
                                        WHERE Name LIKE 'Account%' LIMIT 2];
        
        for(Account account : accountRecords){
            account.Name = account.Name + ' - Scheduled Update';
        }
        
        try{
            update accountRecords;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        System.debug('Scheduler executed at: ' + System.now());
    }
}