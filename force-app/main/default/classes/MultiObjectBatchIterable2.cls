public class MultiObjectBatchIterable2 implements Database.Batchable<sObject>{

    public Iterable<sObject> start(Database.BatchableContext context){
        List<sObject> sObjectRecords = new List<sObject>();
        
        sObjectRecords.addAll([SELECT Id, Name FROM Account WHERE Name LIKE 'Account%']);
        sObjectRecords.addAll([SELECT Id, Name FROM Opportunity WHERE Name LIKE 'Demo%']);
        sObjectRecords.addAll([SELECT Id, Name, Role__c FROM Employee__c]);
        
        return sObjectRecords;
    }
    
    public void execute(Database.BatchableContext context, List<sObject> sObjectList){
        for(sObject sObjectRecord : sObjectList){
            if(sObjectRecord instanceOf Account){
                Account account = (Account) sObjectRecord;
                System.debug('Account Name : ' + account.Name);
            }else if(sObjectRecord instanceOf Opportunity){
                Opportunity opportunity = (Opportunity) sObjectRecord;
                System.debug('Opportunity Name : ' + opportunity.Name);
            }else if(sObjectRecord instanceOf Employee__c){
                Employee__c employee = (Employee__c) sObjectRecord;
                System.debug('Employee Name : ' + employee.Name);
            }
        }
    }
    
    public void finish(Database.BatchableContext context){
        System.debug('Successfully Completed');
    }
}