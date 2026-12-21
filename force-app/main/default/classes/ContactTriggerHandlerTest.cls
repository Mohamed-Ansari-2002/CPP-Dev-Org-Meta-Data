@isTest
public class ContactTriggerHandlerTest {

    @isTest
    static void testSendWelcomeEmail(){
        Contact contact = new Contact(FirstName = 'Test', LastName = 'User', Email = 'testuser@gmail.com');
        
        Test.startTest();
        insert contact;
        Test.stopTest();
        
        // Verify email was sent
        // Limits.getEmailInvocations() → checks how many times email was actually sent.
        System.assertEquals(1, Limits.getEmailInvocations(), 'One email should have been sent');
    }
    
    @isTest
    static void testNoEmailWhenNoEmailAddress(){
        // Contact without email
        Contact contact = new Contact(FirstName = 'No-Email', LastName = 'User');
        
        Test.startTest();
        insert contact;
        Test.stopTest();
        
        System.assertEquals(0, Limits.getEmailInvocations(), 'No email should be sent');
    }
}