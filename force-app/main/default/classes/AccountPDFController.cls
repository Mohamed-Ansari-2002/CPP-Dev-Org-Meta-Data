public class AccountPDFController {

    public List<Account> accounts {
        get; 
        set; 
    }
    
    public AccountPDFController(){
        accounts = [SELECT Name, Phone, Industry, Website FROM Account LIMIT 10];
    }
}