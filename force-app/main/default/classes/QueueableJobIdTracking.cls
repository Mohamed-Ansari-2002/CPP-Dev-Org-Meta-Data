public class QueueableJobIdTracking implements Queueable{

    public void execute(QueueableContext context){
        System.debug('Running first job...');
        
        //Get and Print jobId of this execution
        Id currentJobId = context.getJobId();
        System.debug('Current JobId : ' + currentJobId);
        
        AsyncApexJob job = [SELECT Id, Status, CreatedDate
                            FROM AsyncApexJob
                            WHERE Id = :currentJobId];
        
        //if(job.Status == 'Processing' || job.Status == 'Holding'){
            Database.executeBatch(new BatchableJobIdTracking());
        //}	
    }
}