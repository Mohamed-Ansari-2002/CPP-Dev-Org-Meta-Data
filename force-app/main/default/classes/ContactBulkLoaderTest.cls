@isTest
class ContactBulkLoaderTest {
    
    @isTest
    static void bulkDataLoading(){
        List<Contact> contactList = (List <Contact>) Test.loadData(Contact.sObjectType, 'ContactData');
        insert contactList;
        
        System.assertEquals(2, contactList.size());
        
    }
}