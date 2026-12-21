@isTest
public class AccountTriggerTest {
    
    @isTest
    static void testBeforeDelete(){
        Account acc = new Account(Name='Test Account');
        insert acc;
        
        // Add 5 contacts → deletion should fail
        List<Contact> contacts = new List<Contact>();
        for (Integer i=0; i<6; i++) {
            Contact con = new Contact();
            con.LastName = 'C' + i;
            con.AccountId = acc.Id;
        }
        insert contacts;
        
        Test.startTest();
        try{
            delete acc;
            System.assert(false, 'Delete Should have failed!');
        }catch (DmlException ex) {
            System.assert(ex.getMessage().contains('cannot delete'));
        }
        Test.stopTest();
    }
    
    @isTest
    static void testAfterDelete(){
        Account acc = new Account(Name='Test Account 2');
        insert acc;
        
        Test.startTest();
        delete acc; // deletion should succeed
        Test.stopTest();
        
        Account_Deletion_Log__c log = [SELECT Name 
                                       FROM Account_Deletion_Log__c LIMIT 1];
        System.assertEquals('Test Account 2', log.Name, 'Check the logic');
    }
}