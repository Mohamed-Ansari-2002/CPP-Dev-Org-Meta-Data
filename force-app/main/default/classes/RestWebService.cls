@RestResource(urlmapping = '/contact')
global class RestWebService {

    @HttpPost
    global static void insertContact(String firstName, String lastName){
        Contact contact = new Contact(FirstName = firstName, LastName = lastName);
        try{
            insert contact;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    @HttpPatch
    global static void updateContact(String email){
        List<Contact> contactList = [SELECT Id
                         FROM Contact
                         WHERE Name LIKE 'Demo%'];
        
        for(Contact contact : contactList){
            contact.Email = email;
        }
        
		try{
            update contactList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }        
    }
    
    /*
    @HttpGet
    global static String getContact(){
        List<Contact> contactList = [SELECT Name, AccountId		//NOT WORKING Properly
                                     FROM Contact
                                     WHERE Name LIKE 'Demo%'];
        
        return JSON.serialize(contactList);
    } 
	*/
    
    @HttpDelete
    global static void deleteContact(){
        List<Contact> contactList = [SELECT Id
                                     FROM Contact
                                     WHERE Name LIKE 'Demo%'] ;
        
        try{
            delete contactList;
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }   
    }
}