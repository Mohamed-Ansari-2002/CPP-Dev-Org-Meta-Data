public class QeueableTriggerHandler implements Queueable{

    List<Account> accountList;
    
    public QeueableTriggerHandler(List<Account> accountList){
        this.accountList = accountList;
    }
    
    public void execute(QueueableContext context){
        List<Daily_Log__c> accountLogsList = new List<Daily_Log__c>();
        
        for(Account accountRecord : accountList){
            Daily_Log__c accountLog = new Daily_Log__c();
            
            accountLog.Name = accountRecord.Name;
            accountLogsList.add(accountLog);
        }
        
        try{
            insert accountLogsList;
            System.debug('Record Inserted Successfully');
        }catch(DmlException ex){
            System.debug('Exception Occurred in QeueableTriggerHandler : ' + ex.getMessage());
        }
    }
}