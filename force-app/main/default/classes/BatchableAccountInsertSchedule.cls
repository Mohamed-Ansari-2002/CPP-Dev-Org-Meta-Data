public class BatchableAccountInsertSchedule implements Schedulable{

    public void execute(SchedulableContext context){
        System.debug('Scheduled Successfully');
        
        try{
            Database.executeBatch(new BatchableAccountInsert(5));
            System.debug('Batch Called Successfully...');
        }catch(Exception ex){
            System.debug(ex.getMessage());
        }
    }
}