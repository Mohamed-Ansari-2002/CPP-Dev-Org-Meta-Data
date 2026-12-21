public class BatchableAccountInsert implements Database.Batchable<Account>{

    Integer accountRecordCount;
    
    public BatchableAccountInsert(Integer accountRecordCount){ 
        this.accountRecordCount = accountRecordCount;
    }
    
    public Iterable<Account> start(Database.BatchableContext context){
        List<Account> accountList = new List<Account>();
        
        for(Integer i=1; i<= accountRecordCount; i++){
            Account accountRecord = new Account();
            
            accountRecord.Name = 'Batch Account Name : ' + i;
            accountList.add(accountRecord);
        }
        
        return accountList;
    }
    
    public void execute(Database.BatchableContext context, List<Account> accountList){
        try{
            insert accountList;
            System.debug('Inserted Successfully');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public void finish(Database.BatchableContext context){
        System.debug('Batch Executed Successfully');
    }
}