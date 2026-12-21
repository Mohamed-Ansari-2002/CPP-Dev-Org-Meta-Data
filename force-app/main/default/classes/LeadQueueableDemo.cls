public class LeadQueueableDemo implements Queueable{

    public static void execute(QueueableContext queueContext){
        List<Lead> leadList = [SELECT Id
                               FROM Lead
                               WHERE Status = 'New Value'];
        
        for(Lead lead : leadList){
            lead.Status = 'Open - Not Contacted';
        }
        
        try{
            update leadList;
        }catch(DmlException ex){
            System.debug('Exception Occured : ' + ex.getMessage());
        }
    }
}