public class AccountManager {

    public void createAccount(){
        Account acc = new Account();
        acc.Name = 'Acme Chennai';
        acc.Industry = 'Banking';
        acc.BillingCity = 'Chennai';
        
        try{
            insert acc; //If there is a DML exception, the control will transfer to catch block;
        }catch(DMLException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public void createAccount(String name, String industry, String city){
        Account acc = new Account();
        acc.Name = name;
        acc.Industry = industry;
        acc.BillingCity = city;
        
        try{
            insert acc; //If there is a DML exception, the control will transfer to catch block;
        }catch(DMLException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public void updateAccount(Id accId){
        Account acc = new Account();
        acc.id = accId;
        acc.Industry = 'Agriculture';
        try{
            update acc;
        }catch(DMLException ex){
            System.debug(ex.getMessage());
        }
    }
    
     public void updateAccount(Id accId, String industry){
        Account acc = new Account();
        acc.id = accId;
        acc.Industry = industry;
        try{
            update acc;
        }catch(DMLException ex){
            System.debug(ex.getMessage());
        }
    }
    
    public void deleteAccount(Id accId){
        Account acc = new Account(Id = accId);
        try{
            delete acc;
        }catch(DMLException ex){
            System.debug(ex.getMessage());
        }
    }
}