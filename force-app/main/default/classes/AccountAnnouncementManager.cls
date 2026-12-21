public class AccountAnnouncementManager {
    
    public static final String RECORD_TYPE_NAME = 'Customer Account';
    
    public static void makeAnnouncement(String message){
        Id varRecordTypeId = [SELECT Id
                              FROM RecordType 
                              WHERE Name = :RECORD_TYPE_NAME][0].Id;
        
        List<Account> newAccList = new List<Account>();
        
        for(Account acc : [SELECT Id
                           FROM Account
                           WHERE RecordTypeId = :varRecordTypeId]){
                               
                               Account newAcc = new Account(Id = acc.Id);
                               newAcc.Sales_Announcement__c = message;
                               newAccList.add(newAcc);
                           }
        
        try{
            update newAccList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
}