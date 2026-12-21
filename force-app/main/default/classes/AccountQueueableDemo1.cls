public class AccountQueueableDemo1 implements Queueable{

    public void execute(QueueableContext qc){
        List<Account> accList = [SELECT Id
                                 FROM Account
                                 WHERE Name LIKE 'Account%'];
        
        for(Account acc : accList){
            acc.Type = 'Other';
        }
        
        try{
            update accList;
            OpportunityQueueableDemo1 demo1 = new OpportunityQueueableDemo1();
            System.enqueueJob(demo1);
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
}