//Every day at 9 AM, insert a log record into a custom object Daily_Log__c with today’s date.
global class DailyLogScheduler implements Schedulable {
    
    global void execute(SchedulableContext sc){
        Daily_Log__c log = new Daily_Log__c();
        log.Name = 'Log Created on ' + Date.today();
        
        try{
            insert log;
            System.debug('Log Inserted Successfully');
        }catch(DmlException ex){
            System.debug('Exception Occured: ' + ex.getMessage());
        }
    }
}