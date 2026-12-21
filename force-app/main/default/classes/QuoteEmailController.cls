public with sharing class QuoteEmailController {
    
    // Fetch contacts related to the Quote's Account
    @AuraEnabled(cacheable=true)
    public static List<Contact> getRelatedContacts(Id quoteId) {
        Quote q = [SELECT AccountId FROM Quote WHERE Id = :quoteId LIMIT 1];
        return [SELECT Id, Name, Email FROM Contact WHERE AccountId = :q.AccountId AND Email != null];
    }
    
    @AuraEnabled
    public static void sendQuoteEmail(Id quoteId, Id contactId, String subject, String body) {
        // 1. Generate PDF content from Visualforce
        PageReference pdfPage = Page.QuotePDFTemplate;
        pdfPage.getParameters().put('id', quoteId);
        Blob pdfBlob = pdfPage.getContentAsPDF();
        
        // 2. Create Attachment
        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setFileName('Quote.pdf');
        attachment.setBody(pdfBlob);
        
        // 3. Construct Email
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        mail.setTargetObjectId(contactId); // Recipient
        mail.setWhatId(quoteId);           // Link to record for Activity Logging
        mail.setSubject(subject);
        mail.setHtmlBody(body);
        mail.setFileAttachments(new Messaging.EmailFileAttachment[] { attachment });
        mail.setSaveAsActivity(true);      // Logs email in Activity Timeline
        
        Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
    }
}