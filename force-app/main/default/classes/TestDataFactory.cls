@isTest
public class TestDataFactory {

    public static Account createAccount(String name){
        Account acc = new Account(Name = name);
        insert acc;
        return acc;
    }
    
    public static Opportunity createOpportunity(String name, Date closeDate, String stageName){
        Opportunity opportunity = new Opportunity(Name = name, CloseDate = closeDate, StageName = stageName);
        
        insert opportunity;
        return opportunity;
    }
}