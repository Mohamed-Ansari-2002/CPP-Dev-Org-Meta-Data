public class AccountRecursiveTriggerHandler {
    //Insert Account Record, Create two child account record using recursive allow 2 times.
    static Integer counter = 0;
    
    public static void createChildAccounts(List<Account> newAccountList){
        if(counter >= 2){
            return; //Stop Recursion After 2 Times...
        }
        counter ++;
        
        List<Account> accountList = new List<Account>();
        
        for(Account account : newAccountList){
            //if(account.ParentId == null){		//Its Stopping the Recursive Trigger.
            Account childAccount = new Account();
            childAccount.Name = 'Child Account Test ' + counter;
            childAccount.ParentId = account.Id;
            accountList.add(childAccount);
            // }
        }
        
        try{
            insert accountList;
            System.debug('Record Inserted Successfully!!!' + accountList);
        }catch(DmlException ex){
            System.debug(ex.getMessage());
        }
        
    }
    
}