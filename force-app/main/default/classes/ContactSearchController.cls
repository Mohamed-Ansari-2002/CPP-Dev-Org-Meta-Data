//Runs under user mode - Respects sharing model - OWD and Sharing.
public with sharing class ContactSearchController {

    public String searchText { get; set; }
    public List<Contact> contactList { get; set; }
    
    public PageReference doSearch(){
        System.debug('Inside doSearch ' + searchText);
        List<List<sObject>> records = [FIND :searchText
                                       RETURNING Contact(FirstName, LastName, Email)];
        
        contactList = records[0];
        System.debug(contactList);
        return null;
    }
    
    
}