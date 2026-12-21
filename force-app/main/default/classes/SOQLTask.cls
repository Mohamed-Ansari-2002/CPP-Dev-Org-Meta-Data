public class SOQLTask {
    
    //1. Retrieve all Accounts that don’t have any Contacts associated with them.
    public static void allAccountsNotHaveContacts(){
        List<Account> accList = [SELECT Name
                                 FROM Account
                                 WHERE Id NOT IN (SELECT AccountId FROM Contact)];
        
        for(Account acc : accList){
            System.debug(acc.Name);
        }
    }
    
    //===========================================================================================================================
    
    //2. Find the top 5 Opportunities with the highest Amount for each Account.
    public static void topFiveOpportunities(){
        List<AggregateResult> aggResult = [SELECT AccountId, MAX(Amount) max_amount
                                           FROM Opportunity
                                           GROUP BY AccountId
                                           LIMIT 5];
        
        for(AggregateResult result : aggResult){
            System.debug('Account Id : ' + result.get('AccountId') + ' - Amount : ' + result.get('max_amount'));
        }
    }
    
    //===========================================================================================================================
    
    //3. Get all Contacts whose parent Account is in the 'Banking' industry.
    public static void allContactsAccountIsBanking(){
        List<Contact> conList = [SELECT Name, Account.Industry
                                 FROM Contact
                                 WHERE Account.Industry = 'Banking'];
        
        for(Contact con : conList){
            System.debug(con.Name);
        }
    }
    
    //===========================================================================================================================
    
    //4. Fetch all Accounts created in the last 30 days with at least one related Opportunity.
    
    public static void allAccounts(){
        List<Account> accountList = [SELECT Id, Name, CreatedDate
                                     FROM Account
                                     WHERE CreatedDate = LAST_N_DAYS :60 AND Id IN (SELECT AccountId FROM Opportunity)];
        
        for(Account account : accountList){
            System.debug('Account Name - ' + account.Name + ' Created Date - ' + account.CreatedDate);
        }
    }
    
    //===========================================================================================================================
    
    //5. Retrieve all Cases where the related Contact’s Account has more than 5 open Opportunities.
    
    public static void fetchAllCases(){
        
    }
    
    //===========================================================================================================================
    
    //6. Get all Leads that have never been converted and were created more than 1 year ago.
    public static void allLeadsNotConverted(){
        List<Lead> leadList = [SELECT Name
                               FROM Lead
                               WHERE IsConverted = FALSE AND CreatedDate > LAST_N_DAYS:10];//Doubt............Not Working!!!!!!!!!!!!!!!!!!!1
        
        for(Lead lead : leadList){
            System.debug('Name: ' + lead.Name);
        }
        
        System.debug('Size: ' + leadList.size());
    }
    
    //===========================================================================================================================
    
    //7. Find Accounts that have Opportunities in both 'Closed Won' and 'Closed Lost' stages.
    public static void fetchOpportunities(){
        List<Account> accountList = [SELECT Name, (SELECT Name, StageName FROM Opportunities WHERE StageName IN ('Closed Won', 'Closed Lost') AND AccountId != null)
                                     FROM Account];
        
        for(Account accountRecord : accountList){
            System.debug('Account Name : ' + accountRecord.Name);
            
            for(Opportunity opportunityRecord : accountRecord.Opportunities){
                System.debug('Opportunity Name : ' + opportunityRecord.Name + ' StageName : ' + opportunityRecord.StageName);
            }
        }
    }
    
    //===========================================================================================================================
    
    //8. Retrieve all Opportunities where the Owner’s Role is 'Sales Manager'.
    public static void fetchAllOpportunitiesByOwnersRole(){
        List<Opportunity> opportunityList = [SELECT Name, Owner.Name
                                             FROM Opportunity
                                             WHERE Owner.UserRole.Name = 'Support Manager'];
        
        for(Opportunity oppRecord : opportunityList){
            System.debug('Name : ' +oppRecord.Name + ' Record Owner : ' + oppRecord.Owner.Name);
        }
    }
    
    //===========================================================================================================================
    
    //9. Get all Accounts with no related Opportunities but with at least one Case.
    public static void getAllAccountsWithCase(){
        List<Account> accountList = [SELECT Name
                                     FROM Account
                                     WHERE Id NOT IN (SELECT AccountId FROM Opportunity) AND 
                                     Id IN (SELECT AccountId FROM Case)];
        
        for(Account account : accountList){
            System.debug('Account Name : ' + account.Name);
        }
    }
	   
    //===========================================================================================================================
    
    //10. Fetch all custom object records where a lookup field points to an inactive user.
    
    
    
    //===========================================================================================================================
}