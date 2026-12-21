public class SOQLQueriesDemo3 {
    
    //Sub Query
    public static void method1(){
        List<Account> accountList = [SELECT Name, (SELECT Name, StageName FROM Opportunities)
                                     FROM Account];
        
        for(Account account : accountList){
            for(Opportunity opportunity : account.Opportunities){
                System.debug('Account Name: ' + account.Name + ' Opportunity Name: ' + opportunity.Name);
            }
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    //DML Operation On Standard Object (One Account - Multiple Related Contact & Opportunities Records)
    public static void method2(){
        Account account = new Account();
        account.Name = 'Account Test - 1';
        
        try{
            insert account;
            System.debug('Account Record Inserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        //Adding Multiple Contact to Same Account
        List<Contact> contactList = new List<Contact>();
        for(Integer i = 1; i <= 3; i++){
            Contact contact = new Contact();
            contact.LastName = 'Smith - ' + i;
            contact.AccountId = account.Id;
            
            contactList.add(contact);
        }
        
        try{
            insert contactList;
            System.debug('Contact Record Inserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
        //Adding Multiple Opportunities to Same Account
        List<Opportunity> opportunityList = new List<Opportunity>();
        for(Integer i = 1; i <= 4; i++){
            Opportunity opportunity = new Opportunity();
            opportunity.Name = 'Opportunity Test - '+ i;
            opportunity.CloseDate = Date.newInstance(2025, 09, 02);
            opportunity.StageName = 'Proposal/Price Quote';
            opportunity.AccountId = account.Id;
            
            opportunityList.add(opportunity);
        }
        
        try{
            insert opportunityList;
            System.debug('Opportunity Record Inserted');
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
    }
    
    //------------------------------------------------------------------------------------------------------------------------------------------
    
    
    
        
        
        
        
        
}