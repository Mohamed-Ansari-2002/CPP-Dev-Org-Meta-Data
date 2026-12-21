public class ExceptionHandlingDemo {
    
    //Basic try-catch-finally(Generic)
    public static void divideNumbers(Integer a, Integer b){
        try{
            Integer result = a / b;
            System.debug('Result : ' + result);
        }catch(Exception ex){
            System.debug('Error Message : ' + ex.getMessage());
        }finally{
            System.debug('This block always runs');
        }
    }
    
    //Handling Specific Exceptions
    public static void nullPointerException(){
        try{
            Account acc = null;
            System.debug(acc.Name);
        }catch(NullPointerException ex){
            System.debug('Error Message : ' + ex.getMessage());
        }
    }
    
    //Multiple catch Blocks
    public static void demoMethod(){
        try{
            List<Account> accountList = [SELECT Id 
                                         FROM Account
                                         WHERE Name = 'Test'];
            System.debug(accountList[5]);
        }catch(QueryException ex){
            System.debug('Query Exception : ' + ex.getMessage());
        }catch(ListException ex){
            System.debug('List Exception : ' + ex.getMessage());
        }catch(Exception ex){
            System.debug('Exception : ' + ex.getMessage());
        }
    }
}