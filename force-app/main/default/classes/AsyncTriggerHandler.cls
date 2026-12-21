public class AsyncTriggerHandler{
    
    public static void accountInsertCreateRecord(List<Account> accountList){
        System.debug('Started Execution From Async Handler');
        
        try{
            System.enqueueJob(new QeueableTriggerHandler(accountList));
            System.debug('Queueable Invoked.');
        }catch(Exception ex){
            System.debug('Exception Occurred' + ex.getMessage());
        }
    }
}